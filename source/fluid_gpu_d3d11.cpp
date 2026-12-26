#include "fluid_gpu_d3d11.h"

#if !defined(_WIN32)

std::unique_ptr<IFluidSolver> make_d3d11_fluid_solver(const FluidSPHConfig&, const D3D11SolverOptions&,
                                                      std::string* error) {
    if (error) *error = "the D3D11 backend is only available on Windows";
    return nullptr;
}

#else  // _WIN32

#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#include <d3d11.h>
#include <d3dcompiler.h>
#include <dxgi.h>
#include <wrl/client.h>

#include "fluid_kernels_hlsl.h"
#include "fluid_sph_common.h"
#include "fluid_surface_mesh.h"

#include <algorithm>
#include <chrono>
#include <cstdio>
#include <cstring>
#include <vector>

#ifdef _MSC_VER
#pragma comment(lib, "d3d11.lib")
#pragma comment(lib, "dxgi.lib")
#pragma comment(lib, "d3dcompiler.lib")
#endif

using Microsoft::WRL::ComPtr;

namespace {

constexpr std::size_t kMaxParticles = 4000000;  // keeps every buffer under D3D11's 128 MB minimum limit
constexpr UINT kGroupSize = 64;                 // must match GROUP_SIZE in fluid_kernels.hlsl
constexpr UINT kMaxGroups = 65535;

// Must match the cbuffer in fluid_kernels.hlsl.
struct FluidGpuParams {
    float h2, inv_h, h, mass;
    float poly6, spiky, visc, stiffness;
    float rest, viscosity, restitution, vmax;
    float grav_x, grav_y, grav_z, dt;
    float bounds_min, bounds_max;
    std::uint32_t count, table_mask;
    std::uint32_t flags, table_size;
    float spin_response, max_spin;
    std::uint32_t fluid_count, body_count, sample_count;
    float visc_cap;
    float flow_index, shear_ref, visc_min, visc_max;
    float stir_x, stir_z, stir_r, stir_vx;
    float stir_vz, emit_x, emit_y, emit_z;
    float emit_vx, emit_vy, emit_vz, emit_r;
    std::uint32_t emit_first, emit_count, emit_seq;
    float emit_dt;
    float well_x, well_y, well_z, well_strength;
    float well_radius, well_swirl;
    std::uint32_t ghost_count, prop_count;
    float ghost_pos[kFluidMaxGhosts][4], ghost_vel[kFluidMaxGhosts][4];
    float separation;
    std::uint32_t emit_phase;
    float prop_margin;
    std::uint32_t pad_phase1;
    float phase[kFluidMaxPhases][4];
    float ter_x, ter_z, ter_step;
    std::uint32_t pad_ter1, ter_nx, ter_nz, pad_ter2, pad_ter3;
    float mesh_x, mesh_y, mesh_z, mesh_cell;
    std::uint32_t mesh_nx, mesh_ny, mesh_nz, mesh_max;
    float mesh_radius, mesh_norm, mesh_iso, mesh_drop;
    std::uint32_t mesh_hidden;
    float mesh_lonely;
    float mesh_grain, mesh_grain_length;
    float mesh_glow[4];
};
static_assert(sizeof(FluidGpuParams) == 928, "cbuffer layout mismatch");
static_assert(sizeof(FluidBodyState) == 64, "body state must be 16 words (gStats layout in fluid_kernels.hlsl)");
constexpr std::size_t kStatsWords = 4;     // gStats words before the first body state
constexpr std::size_t kBodyWords = 16;
constexpr std::size_t kBodyConstFloats = 18;
static_assert(sizeof(FluidParticle) == 32, "HLSL Particle layout mismatch");
static_assert(sizeof(FluidVec3) == 3 * sizeof(float), "FluidVec3 must be tightly packed");
static_assert(sizeof(FluidRenderState) == 52 && sizeof(FluidInstance) == 48, "HLSL RenderState/Instance layout mismatch");

std::string hr_string(HRESULT hr) {
    char buf[32];
    std::snprintf(buf, sizeof buf, "HRESULT 0x%08lX", static_cast<unsigned long>(hr));
    return buf;
}

std::string narrow(const wchar_t* w) {
    const int len = WideCharToMultiByte(CP_UTF8, 0, w, -1, nullptr, 0, nullptr, nullptr);
    if (len <= 1) return {};
    std::string s(static_cast<std::size_t>(len - 1), '\0');
    WideCharToMultiByte(CP_UTF8, 0, w, -1, &s[0], len, nullptr, nullptr);
    return s;
}

struct GpuBuffer {
    ComPtr<ID3D11Buffer> buffer;
    ComPtr<ID3D11UnorderedAccessView> uav;
};

struct GpuReadBuffer {
    ComPtr<ID3D11Buffer> buffer;
    ComPtr<ID3D11ShaderResourceView> srv;
};

class D3D11FluidSolver final : public IFluidSolver {
public:
    bool init(const FluidSPHConfig& config, const D3D11SolverOptions& options, std::string* error) {
        config_ = fluid_sanitize_config(config, config_);
        d_ = fluid_derive(config_);
        if (!create_device(options) || !compile_shaders() || !create_constant_buffer()) {
            if (error) *error = error_;
            return false;
        }
        return true;
    }

    // ---- IFluidSolver ----------------------------------------------------
    void set_config(const FluidSPHConfig& c) override {
        config_ = fluid_sanitize_config(c, config_);
        d_ = fluid_derive(config_);
        if (config_.mesh.max_triangles == 0) drop_meshes();
    }
    const FluidSPHConfig& config() const noexcept override { return config_; }
    const FluidStepStats& stats() const noexcept override { return stats_; }
    const char* backend_name() const noexcept override { return name_.c_str(); }
    const char* last_error() const noexcept override { return error_.c_str(); }
    FluidStateView state() const noexcept override {
        if (n_ == 0 || !error_.empty()) return {};
        return {FluidStateKind::D3D11Buffer, static_cast<std::uint32_t>(n_),
                static_cast<std::uint32_t>(sizeof(FluidParticle)), a_.buffer.Get(), device_.Get()};
    }

    void set_particles(std::vector<FluidParticle> particles) override {
        if (!error_.empty()) return;
        if (particles.size() > kMaxParticles) {
            fail("too many particles for the D3D11 backend");
            return;
        }
        stats_ = FluidStepStats{};
        max_speed_ = 0.0f;
        n_fluid_ = particles.size();
        body_states_.clear();
        body_local_.clear();
        body_consts_.clear();
        upload(std::move(particles), std::vector<FluidRenderState>(n_fluid_));
    }

    // ---- rigid bodies ------------------------------------------------------
    // Adding or removing a body is rare, so it reads everything back, edits the CPU
    // copies and uploads them again into fresh buffers.
    bool add_body(const FluidBodyDesc& d) override {
        if (!error_.empty() || n_fluid_ == 0) return false;
        if (n_ + d.samples.size() > kMaxParticles) return false;
        FluidBodyBuild built;
        if (!fluid_build_body(d, config_.rest_density, n_, built)) return false;
        if (!sync_all()) return false;
        const auto index = static_cast<float>(body_states_.size());
        std::vector<FluidParticle> particles = particles_cache_;
        std::vector<FluidRenderState> render = render_cache_;
        for (const FluidVec3& l : built.local) {
            FluidParticle p{};
            fluid_place_body_sample(built.state, l, p);
            particles.push_back(p);
            FluidRenderState rs{};
            rs.flags = kFluidFlagActive | kFluidFlagBody;
            render.push_back(rs);
            body_local_.insert(body_local_.end(), {l.x, l.y, l.z, index});
        }
        body_consts_.insert(body_consts_.end(), built.inertia, built.inertia + 9);
        body_consts_.insert(body_consts_.end(), built.inv_inertia, built.inv_inertia + 9);
        body_states_.push_back(built.state);
        upload(std::move(particles), std::move(render));
        return error_.empty();
    }

    void clear_bodies() override {
        if (body_states_.empty() || !error_.empty()) return;
        if (!sync_all()) return;
        std::vector<FluidParticle> particles(particles_cache_.begin(), particles_cache_.begin() + n_fluid_);
        std::vector<FluidRenderState> render(render_cache_.begin(), render_cache_.begin() + n_fluid_);
        body_states_.clear();
        body_local_.clear();
        body_consts_.clear();
        upload(std::move(particles), std::move(render));
    }

    const std::vector<FluidBodyState>& bodies() const noexcept override {
        auto* self = const_cast<D3D11FluidSolver*>(this);
        try { self->refresh_stats(true); } catch (...) {}  // body states ride on the stats readback
        return body_states_;
    }

    std::uint32_t body_particle_count() const noexcept override {
        return static_cast<std::uint32_t>(n_ - n_fluid_);
    }

    const std::vector<FluidParticle>& particles() const noexcept override {
        // Slow path (full readback); the per-frame path is download_positions().
        auto* self = const_cast<D3D11FluidSolver*>(this);
        try { self->sync_particle_cache(); } catch (...) {}
        return particles_cache_;
    }

    void step(float dt) override {
        if (!error_.empty() || n_ == 0 || !(dt > 0.0f)) return;
        step_begin_ = std::chrono::steady_clock::now();
        refresh_stats(false);  // previous frame's stats; never stalls

        float sub_dt = 0.0f;
        const std::uint32_t substeps = fluid_plan_substeps(config_, dt, max_speed_, &sub_dt);

        FluidGpuParams p{};
        p.h2 = d_.h2; p.inv_h = d_.inv_h; p.h = config_.support_radius; p.mass = d_.mass;
        p.poly6 = d_.poly6; p.spiky = d_.spiky; p.visc = d_.visc; p.stiffness = d_.stiffness;
        p.rest = config_.rest_density; p.viscosity = config_.viscosity;
        p.restitution = config_.restitution; p.vmax = config_.sound_speed;
        p.grav_x = config_.gravity_x; p.grav_y = config_.gravity_y; p.grav_z = config_.gravity_z;
        p.dt = sub_dt;
        p.bounds_min = config_.bounds_min; p.bounds_max = config_.bounds_max;
        p.count = static_cast<std::uint32_t>(n_);
        p.table_mask = table_ - 1;
        p.flags = (config_.clamp_negative_pressure ? 1u : 0u) | (config_.wall_boundary ? 2u : 0u);
        p.table_size = table_;
        p.spin_response = config_.spin_response;
        p.max_spin = kFluidMaxSpin;
        p.fluid_count = static_cast<std::uint32_t>(n_fluid_);
        p.body_count = static_cast<std::uint32_t>(body_states_.size());
        p.sample_count = static_cast<std::uint32_t>(n_ - n_fluid_);
        if (fluid_particle_viscosity(config_)) p.flags |= 4u;
        if (fluid_phased(config_)) p.flags |= 8u;
        p.separation = config_.separation;
        p.emit_phase = config_.emit_phase < 0 ? 0xFFFFFFFFu
                       : std::min<std::uint32_t>(static_cast<std::uint32_t>(config_.emit_phase), config_.phase_count - 1);
        for (int i = 0; i < kFluidMaxPhases; ++i) {
            const FluidPhase& ph = config_.phases[i];
            const float row[4] = {ph.density_ratio, ph.viscosity, ph.flow_index, ph.gravity};
            std::memcpy(p.phase[i], row, sizeof row);
        }
        p.visc_cap = fluid_viscosity_cap(config_, sub_dt);
        p.flow_index = config_.flow_index; p.shear_ref = config_.shear_ref;
        p.visc_min = config_.visc_min; p.visc_max = config_.visc_max;
        p.stir_x = config_.stir_x; p.stir_z = config_.stir_z; p.stir_r = config_.stir_radius;
        p.stir_vx = config_.stir_vx; p.stir_vz = config_.stir_vz;
        const FluidEmitBatch batch = fluid_plan_emit(config_, dt, n_fluid_, emit_);
        p.emit_x = config_.emit_x; p.emit_y = config_.emit_y; p.emit_z = config_.emit_z;
        p.emit_vx = config_.emit_vx; p.emit_vy = config_.emit_vy; p.emit_vz = config_.emit_vz;
        p.emit_r = config_.emit_radius;
        p.well_x = config_.well_x; p.well_y = config_.well_y; p.well_z = config_.well_z;
        p.well_strength = config_.well_strength; p.well_radius = config_.well_radius; p.well_swirl = config_.well_swirl;
        p.ghost_count = static_cast<std::uint32_t>(fluid_ghost_count(config_));
        for (int i = 0; i < kFluidMaxGhosts; ++i) {
            const FluidGhost& g = config_.ghosts[i];
            const float pos[4] = {g.x, g.y, g.z, g.radius}, vel[4] = {g.vx, g.vy, g.vz, 0.0f};
            std::memcpy(p.ghost_pos[i], pos, sizeof pos);
            std::memcpy(p.ghost_vel[i], vel, sizeof vel);
        }
        p.prop_count = config_.prop_count;
        p.prop_margin = 0.4f * config_.particle_spacing;
        ctx_->UpdateSubresource(prop_buf_.buffer.Get(), 0, nullptr, config_.props, 0, 0);
        if (!update_terrain() || !update_mesh_buffers()) return;
        if (config_.terrain) {
            const FluidTerrain& t = *config_.terrain;
            p.flags |= 16u;
            p.ter_x = t.x0; p.ter_z = t.z0; p.ter_step = t.step;
            p.ter_nx = static_cast<std::uint32_t>(t.nx); p.ter_nz = static_cast<std::uint32_t>(t.nz);
        }
        const FluidMeshSpec& m = config_.mesh;
        const bool meshing = m.max_triangles > 0 && n_fluid_ > 0;
        if (meshing) {
            p.mesh_x = m.x0; p.mesh_y = m.y0; p.mesh_z = m.z0; p.mesh_cell = m.cell;
            p.mesh_nx = static_cast<std::uint32_t>(m.nx); p.mesh_ny = static_cast<std::uint32_t>(m.ny);
            p.mesh_nz = static_cast<std::uint32_t>(m.nz); p.mesh_max = m.max_triangles;
            p.mesh_radius = fluid_mesh_radius(config_);
            p.mesh_norm = fluid_lattice_norm(config_.particle_spacing, p.mesh_radius);
            p.mesh_iso = m.iso; p.mesh_drop = m.drop * config_.particle_spacing * 0.57735027f;
            p.mesh_hidden = fluid_mesh_hidden_phases(config_); p.mesh_lonely = kFluidMeshLonely;
            p.mesh_grain = m.grain; p.mesh_grain_length = m.grain_length;
            std::memcpy(p.mesh_glow, m.glow, sizeof p.mesh_glow);
        }
        p.emit_first = batch.first; p.emit_count = batch.count; p.emit_seq = batch.sequence; p.emit_dt = batch.dt;
        ctx_->UpdateSubresource(cb_.Get(), 0, nullptr, &p, 0, 0);

        bind_resources();

        if (batch.count > 0) dispatch(cs_emit_, batch.count);
        for (std::uint32_t s = 0; s < substeps; ++s) {
            dispatch(cs_clear_, table_);
            dispatch(cs_build_, n_);
            dispatch(cs_density_, n_);
            dispatch(cs_force_, n_);
            if (!body_states_.empty()) {
                dispatch(cs_body_integrate_, body_states_.size());
                dispatch(cs_body_samples_, n_ - n_fluid_);
            }
        }
        dispatch(cs_pack_, n_);

        unbind_resources();
        ctx_->CopyResource(stage_pos_.Get(), pos_buf_.buffer.Get());
        ctx_->CopyResource(stage_stats_.Get(), stats_buf_.buffer.Get());
        if (meshing) build_mesh();   // after the stats are copied: hashing the new positions clears them
        ctx_->Flush();  // submit without waiting

        pending_pos_ = pending_stats_ = true;
        cache_valid_ = false;
        render_cache_valid_ = false;
        gpu_ahead_ = true;
        stats_.substeps = substeps;
        stats_.dt_substep = sub_dt;
    }

    void set_render_state(std::vector<FluidRenderState> state) override {
        if (!error_.empty() || state.size() != n_ || n_ == 0) return;
        ctx_->UpdateSubresource(render_.buffer.Get(), 0, nullptr, state.data(), 0, 0);
        render_cache_ = std::move(state);
        render_cache_valid_ = true;
        if (gpu_ahead_) run_pack();  // refresh the readback record so it reflects the new attributes
    }

    const std::vector<FluidRenderState>& render_state() const noexcept override {
        auto* self = const_cast<D3D11FluidSolver*>(this);
        try { self->sync_render_cache(); } catch (...) {}
        return render_cache_;
    }

    void download_instances(std::vector<FluidInstance>& out) override {
        out.resize(n_);
        if (n_ == 0) return;
        if (!gpu_ahead_ || !error_.empty()) {  // nothing has run on the GPU since the last upload: use the CPU copies
            for (std::size_t i = 0; i < n_; ++i) {
                const auto& p = particles_cache_[i];
                const auto& r = render_cache_[i];
                out[i] = {p.px, p.py, p.pz, r.qx, r.qy, r.qz, r.qw, r.sx, r.sy, r.sz, r.shape, r.flags};
            }
            return;
        }
        ctx_->CopyResource(stage_inst_.Get(), inst_buf_.buffer.Get());
        D3D11_MAPPED_SUBRESOURCE m{};
        const HRESULT hr = ctx_->Map(stage_inst_.Get(), 0, D3D11_MAP_READ, 0, &m);  // blocks until the GPU is done
        if (FAILED(hr)) {
            fail("reading back instances failed (" + hr_string(hr) + removed_reason() + ")");
            return;
        }
        std::memcpy(out.data(), m.pData, n_ * sizeof(FluidInstance));
        ctx_->Unmap(stage_inst_.Get(), 0);
    }

    void download_positions(std::vector<FluidVec3>& out) override {
        out.resize(n_);
        if (n_ == 0) return;
        if (pending_pos_ && error_.empty()) {
            D3D11_MAPPED_SUBRESOURCE m{};
            const HRESULT hr = ctx_->Map(stage_pos_.Get(), 0, D3D11_MAP_READ, 0, &m);  // blocks until the GPU is done
            if (FAILED(hr)) {
                fail("reading back positions failed (" + hr_string(hr) + removed_reason() + ")");
            } else {
                std::memcpy(pos_cache_.data(), m.pData, n_ * sizeof(FluidVec3));
                ctx_->Unmap(stage_pos_.Get(), 0);
                pending_pos_ = false;
                refresh_stats(true);
                stats_.step_ms = std::chrono::duration<float, std::milli>(
                                     std::chrono::steady_clock::now() - step_begin_).count();
            }
        }
        std::memcpy(out.data(), pos_cache_.data(), n_ * sizeof(FluidVec3));
    }

    // Three copies take turns, so the newest finished mesh can be read while later ones are still being made.
    bool download_mesh(std::vector<float>& vertices, bool wait) override {
        if (config_.mesh.max_triangles == 0 || !error_.empty()) return false;
        for (std::uint64_t age = 0; age < kMeshCopies; ++age) {  // newest first
            if (mesh_serial_ < age + 1 || mesh_serial_ - age <= mesh_seen_) break;
            const std::uint64_t serial = mesh_serial_ - age;
            ID3D11Buffer* stage = stage_mesh_[serial % kMeshCopies].Get();
            D3D11_MAPPED_SUBRESOURCE mapped{};
            const bool must = wait || age + 1 == kMeshCopies;  // never fall further behind than there are copies
            const HRESULT hr = ctx_->Map(stage, 0, D3D11_MAP_READ, must ? 0 : D3D11_MAP_FLAG_DO_NOT_WAIT, &mapped);
            if (hr == DXGI_ERROR_WAS_STILL_DRAWING) continue;
            if (FAILED(hr)) {
                fail("reading back the mesh failed (" + hr_string(hr) + removed_reason() + ")");
                return false;
            }
            const auto* words = static_cast<const std::uint32_t*>(mapped.pData);
            // CSMesh and CSDrops stop writing at the limit, but the counter runs on.
            const std::size_t triangles = std::min<std::size_t>(words[0], mesh_capacity_);
            vertices.resize(triangles * 3 * kFluidMeshVertexFloats);
            if (!vertices.empty()) std::memcpy(vertices.data(), words + kFluidMeshHeaderWords, vertices.size() * sizeof(float));
            if (words[0] > mesh_capacity_) clear_unwritten(vertices);
            ctx_->Unmap(stage, 0);
            mesh_seen_ = serial;
            return true;
        }
        return false;
    }

    // ---- setup -------------------------------------------------------------
    bool create_device(const D3D11SolverOptions& options) {
        const D3D_FEATURE_LEVEL levels[] = {D3D_FEATURE_LEVEL_11_0};
        D3D_FEATURE_LEVEL got{};
        HRESULT hr = E_FAIL;
        name_ = "d3d11";

        if (options.use_warp) {
            hr = D3D11CreateDevice(nullptr, D3D_DRIVER_TYPE_WARP, nullptr, 0, levels, 1, D3D11_SDK_VERSION,
                                   &device_, &got, &ctx_);
            name_ = "d3d11:WARP";
        } else {
            ComPtr<IDXGIFactory1> factory;
            ComPtr<IDXGIAdapter1> first_hw, nvidia;
            std::string first_name, nvidia_name;
            if (SUCCEEDED(CreateDXGIFactory1(IID_PPV_ARGS(&factory)))) {
                ComPtr<IDXGIAdapter1> ad;
                for (UINT i = 0; factory->EnumAdapters1(i, &ad) != DXGI_ERROR_NOT_FOUND; ++i) {
                    DXGI_ADAPTER_DESC1 desc{};
                    ad->GetDesc1(&desc);
                    if (!(desc.Flags & DXGI_ADAPTER_FLAG_SOFTWARE)) {
                        if (!first_hw) { first_hw = ad; first_name = narrow(desc.Description); }
                        if (desc.VendorId == 0x10DE && !nvidia) { nvidia = ad; nvidia_name = narrow(desc.Description); }
                    }
                    ad.Reset();
                }
            }
            IDXGIAdapter1* chosen = (options.prefer_nvidia && nvidia) ? nvidia.Get() : first_hw.Get();
            if (chosen) {
                hr = D3D11CreateDevice(chosen, D3D_DRIVER_TYPE_UNKNOWN, nullptr, 0, levels, 1,
                                       D3D11_SDK_VERSION, &device_, &got, &ctx_);
                name_ = "d3d11:" + ((options.prefer_nvidia && nvidia) ? nvidia_name : first_name);
            } else {
                hr = D3D11CreateDevice(nullptr, D3D_DRIVER_TYPE_HARDWARE, nullptr, 0, levels, 1,
                                       D3D11_SDK_VERSION, &device_, &got, &ctx_);
            }
        }
        if (FAILED(hr)) return fail("no D3D11 feature level 11.0 device (" + hr_string(hr) + ")");
        return true;
    }

    bool compile_one(const char* entry, ComPtr<ID3D11ComputeShader>& out, bool mesh = false) {
        ComPtr<ID3DBlob> code, errors;
        // IEEE strictness keeps NaN/Inf semantics so the kernels' isfinite() guard works.
        const UINT flags = D3DCOMPILE_OPTIMIZATION_LEVEL3 | D3DCOMPILE_IEEE_STRICTNESS;
        const D3D_SHADER_MACRO mesh_macros[] = {{"FLUID_MESH", "1"}, {nullptr, nullptr}};
        HRESULT hr = D3DCompile(kFluidKernelsHlsl, sizeof(kFluidKernelsHlsl) - 1, "fluid_kernels.hlsl",
                                mesh ? mesh_macros : nullptr, nullptr, entry, "cs_5_0", flags, 0, &code, &errors);
        if (FAILED(hr)) {
            std::string msg = std::string("compiling ") + entry + " failed";
            if (errors) msg += ": " + std::string(static_cast<const char*>(errors->GetBufferPointer()),
                                                  errors->GetBufferSize());
            return fail(msg);
        }
        hr = device_->CreateComputeShader(code->GetBufferPointer(), code->GetBufferSize(), nullptr, &out);
        if (FAILED(hr)) return fail(std::string("CreateComputeShader ") + entry + " failed (" + hr_string(hr) + ")");
        return true;
    }

    bool compile_shaders() {
        return compile_one("CSClear", cs_clear_) && compile_one("CSBuild", cs_build_) &&
               compile_one("CSDensity", cs_density_) && compile_one("CSForce", cs_force_) &&
               compile_one("CSBodyIntegrate", cs_body_integrate_) && compile_one("CSBodySamples", cs_body_samples_) &&
               compile_one("CSPack", cs_pack_) && compile_one("CSEmit", cs_emit_);
    }

    bool create_constant_buffer() {
        D3D11_BUFFER_DESC bd{};
        bd.ByteWidth = sizeof(FluidGpuParams);
        bd.Usage = D3D11_USAGE_DEFAULT;
        bd.BindFlags = D3D11_BIND_CONSTANT_BUFFER;
        const HRESULT hr = device_->CreateBuffer(&bd, nullptr, &cb_);
        return SUCCEEDED(hr) || fail("creating the constant buffer failed (" + hr_string(hr) + ")");
    }

    bool make_structured(UINT stride, UINT count, const void* init, GpuBuffer& out) {
        D3D11_BUFFER_DESC bd{};
        bd.ByteWidth = stride * count;
        bd.Usage = D3D11_USAGE_DEFAULT;
        bd.BindFlags = D3D11_BIND_UNORDERED_ACCESS;
        bd.MiscFlags = D3D11_RESOURCE_MISC_BUFFER_STRUCTURED;
        bd.StructureByteStride = stride;
        D3D11_SUBRESOURCE_DATA sd{};
        sd.pSysMem = init;
        HRESULT hr = device_->CreateBuffer(&bd, init ? &sd : nullptr, &out.buffer);
        if (FAILED(hr)) return fail("creating a buffer failed (" + hr_string(hr) + ")");
        D3D11_UNORDERED_ACCESS_VIEW_DESC ud{};
        ud.Format = DXGI_FORMAT_UNKNOWN;
        ud.ViewDimension = D3D11_UAV_DIMENSION_BUFFER;
        ud.Buffer.NumElements = count;
        hr = device_->CreateUnorderedAccessView(out.buffer.Get(), &ud, &out.uav);
        return SUCCEEDED(hr) || fail("creating a UAV failed (" + hr_string(hr) + ")");
    }

    bool make_read(UINT stride, UINT count, const void* init, GpuReadBuffer& out) {
        D3D11_BUFFER_DESC bd{};
        bd.ByteWidth = stride * count;
        bd.Usage = D3D11_USAGE_DEFAULT;
        bd.BindFlags = D3D11_BIND_SHADER_RESOURCE;
        bd.MiscFlags = D3D11_RESOURCE_MISC_BUFFER_STRUCTURED;
        bd.StructureByteStride = stride;
        D3D11_SUBRESOURCE_DATA sd{};
        sd.pSysMem = init;
        HRESULT hr = device_->CreateBuffer(&bd, init ? &sd : nullptr, &out.buffer);
        if (FAILED(hr)) return fail("creating a read-only buffer failed (" + hr_string(hr) + ")");
        D3D11_SHADER_RESOURCE_VIEW_DESC sv{};
        sv.Format = DXGI_FORMAT_UNKNOWN;
        sv.ViewDimension = D3D11_SRV_DIMENSION_BUFFER;
        sv.Buffer.FirstElement = 0;
        sv.Buffer.NumElements = count;
        hr = device_->CreateShaderResourceView(out.buffer.Get(), &sv, &out.srv);
        return SUCCEEDED(hr) || fail("creating an SRV failed (" + hr_string(hr) + ")");
    }

    bool make_staging(UINT stride, UINT count, ComPtr<ID3D11Buffer>& out) {
        D3D11_BUFFER_DESC bd{};
        bd.ByteWidth = stride * count;
        bd.Usage = D3D11_USAGE_STAGING;
        bd.CPUAccessFlags = D3D11_CPU_ACCESS_READ;
        bd.MiscFlags = D3D11_RESOURCE_MISC_BUFFER_STRUCTURED;  // must match the copy source
        bd.StructureByteStride = stride;
        const HRESULT hr = device_->CreateBuffer(&bd, nullptr, &out);
        return SUCCEEDED(hr) || fail("creating a staging buffer failed (" + hr_string(hr) + ")");
    }

    // Replaces the whole GPU state with these particles and render states (bodies come
    // from body_states_ / body_local_ / body_consts_). Caches are valid afterwards.
    void upload(std::vector<FluidParticle> particles, std::vector<FluidRenderState> render) {
        n_ = particles.size();
        table_ = fluid_table_size(n_);
        pending_pos_ = pending_stats_ = false;
        gpu_ahead_ = false;
        render.resize(n_);
        render_cache_ = std::move(render);
        render_cache_valid_ = true;
        pos_cache_.resize(n_);
        for (std::size_t i = 0; i < n_; ++i) pos_cache_[i] = {particles[i].px, particles[i].py, particles[i].pz};
        particles_cache_ = std::move(particles);
        cache_valid_ = true;
        if (n_ == 0) return;
        create_buffers();
    }

    // Brings every CPU copy (particles, render state, body states) up to date.
    bool sync_all() {
        sync_particle_cache();
        sync_render_cache();
        refresh_stats(true);
        return error_.empty();
    }

    bool create_buffers() {
        const auto n = static_cast<UINT>(n_);
        stats_words_ = kStatsWords + kBodyWords * body_states_.size();
        std::vector<std::uint32_t> words(stats_words_, 0u);
        if (!body_states_.empty())
            std::memcpy(words.data() + kStatsWords, body_states_.data(), body_states_.size() * sizeof(FluidBodyState));
        body_data_ = {};
        if (body_consts_.size() != kBodyConstFloats * body_states_.size() || body_local_.size() != 4 * (n_ - n_fluid_))
            return fail("internal: rigid-body data is inconsistent");
        if (!body_states_.empty()) {
            std::vector<float> data(body_local_);
            data.insert(data.end(), body_consts_.begin(), body_consts_.end());
            if (!make_read(sizeof(float), static_cast<UINT>(data.size()), data.data(), body_data_)) return false;
        }
        constexpr UINT kPropFloats = kFluidMaxProps * sizeof(FluidProp) / sizeof(float);
        if (!make_read(sizeof(float), kPropFloats, config_.props, prop_buf_)) return false;
        return make_structured(sizeof(FluidParticle), n, particles_cache_.data(), a_) &&
               make_structured(sizeof(FluidParticle), n, nullptr, b_) &&
               make_structured(sizeof(int), table_, nullptr, head_) &&
               make_structured(sizeof(int), n, nullptr, next_) &&
               make_structured(sizeof(std::uint32_t), static_cast<UINT>(stats_words_), words.data(), stats_buf_) &&
               make_structured(sizeof(float), 3 * n, nullptr, pos_buf_) &&
               make_structured(sizeof(FluidRenderState), n, render_cache_.data(), render_) &&
               make_structured(sizeof(FluidInstance), n, nullptr, inst_buf_) &&
               make_staging(sizeof(float), 3 * n, stage_pos_) &&
               make_staging(sizeof(std::uint32_t), static_cast<UINT>(stats_words_), stage_stats_) &&
               make_staging(sizeof(FluidParticle), n, stage_particles_) &&
               make_staging(sizeof(FluidRenderState), n, stage_render_) &&
               make_staging(sizeof(FluidInstance), n, stage_inst_);
    }

    // Uploads the ground when it has been replaced.
    bool update_terrain() {
        if (terrain_ == config_.terrain) return true;
        terrain_ = config_.terrain;
        terrain_buf_ = {};
        if (!terrain_) return true;
        return make_read(sizeof(float), static_cast<UINT>(terrain_->height.size()), terrain_->height.data(), terrain_buf_);
    }

    void drop_meshes() {
        mesh_serial_ = mesh_seen_ = 0;
        mesh_capacity_ = 0;
        mesh_points_ = 0;
    }

    bool update_mesh_buffers() {
        const FluidMeshSpec& m = config_.mesh;
        if (m.max_triangles == 0) return true;
        // The mesh kernels are only compiled when somebody wants a mesh.
        if (!cs_drops_ && !(compile_one("CSField", cs_field_, true) && compile_one("CSMesh", cs_mesh_, true) &&
                            compile_one("CSDrops", cs_drops_, true)))
            return false;
        const std::size_t points = static_cast<std::size_t>(m.nx) * m.ny * m.nz;
        if (points != mesh_points_) {
            if (!make_structured(4 * sizeof(float), static_cast<UINT>(points), nullptr, field_)) return false;
            mesh_points_ = points;
        }
        if (m.max_triangles != mesh_capacity_) {
            const auto words = static_cast<UINT>(kFluidMeshHeaderWords + std::size_t{3} * kFluidMeshVertexFloats * m.max_triangles);
            if (!make_structured(sizeof(std::uint32_t), words, nullptr, mesh_buf_)) return false;
            for (auto& s : stage_mesh_)
                if (!make_staging(sizeof(std::uint32_t), words, s)) return false;
            mesh_capacity_ = m.max_triangles;
            mesh_serial_ = mesh_seen_ = 0;
        }
        return true;
    }

    void build_mesh() {
        ID3D11UnorderedAccessView* uavs[8] = {a_.uav.Get(), b_.uav.Get(), head_.uav.Get(), next_.uav.Get(),
                                              stats_buf_.uav.Get(), field_.uav.Get(), render_.uav.Get(), mesh_buf_.uav.Get()};
        ctx_->CSSetUnorderedAccessViews(0, 8, uavs, nullptr);
        ID3D11Buffer* cbs[1] = {cb_.Get()};
        ctx_->CSSetConstantBuffers(0, 1, cbs);
        ID3D11ShaderResourceView* srvs[3] = {nullptr, nullptr, terrain_buf_.srv.Get()};
        ctx_->CSSetShaderResources(0, 3, srvs);
        dispatch(cs_clear_, table_);   // these two do not touch slots 5 and 7
        dispatch(cs_build_, n_);
        dispatch(cs_field_, mesh_points_);
        dispatch(cs_mesh_, mesh_points_);
        dispatch(cs_drops_, n_fluid_);
        unbind_resources();
        ++mesh_serial_;
        ctx_->CopyResource(stage_mesh_[mesh_serial_ % kMeshCopies].Get(), mesh_buf_.buffer.Get());
    }

    // At the limit, a pair or a drop that did not fit leaves slots of an older frame behind: fold any that are not
    // certain to be new. The kernels hand out slots in order, so only the last three can be affected.
    static void clear_unwritten(std::vector<float>& v) {
        const std::size_t tail = std::min<std::size_t>(v.size(), 3 * 3 * kFluidMeshVertexFloats);
        std::fill(v.end() - static_cast<std::ptrdiff_t>(tail), v.end(), 0.0f);
    }

    // ---- runtime ---------------------------------------------------------
    // D3D11 compute allows 8 UAVs; all eight slots are used (u0..u7 in fluid_kernels.hlsl).
    void bind_resources() {
        ID3D11UnorderedAccessView* uavs[8] = {a_.uav.Get(), b_.uav.Get(), head_.uav.Get(), next_.uav.Get(),
                                              stats_buf_.uav.Get(), pos_buf_.uav.Get(), render_.uav.Get(),
                                              inst_buf_.uav.Get()};
        ctx_->CSSetUnorderedAccessViews(0, 8, uavs, nullptr);
        ID3D11Buffer* cbs[1] = {cb_.Get()};
        ctx_->CSSetConstantBuffers(0, 1, cbs);
        ID3D11ShaderResourceView* srvs[3] = {body_data_.srv.Get(),   // null without bodies; only body kernels read it
                                             prop_buf_.srv.Get(), terrain_buf_.srv.Get()};
        ctx_->CSSetShaderResources(0, 3, srvs);
    }

    void unbind_resources() {
        ID3D11UnorderedAccessView* none[8] = {};
        ctx_->CSSetUnorderedAccessViews(0, 8, none, nullptr);
        ID3D11ShaderResourceView* no_srv[3] = {};
        ctx_->CSSetShaderResources(0, 3, no_srv);
    }

    void run_pack() {
        bind_resources();
        dispatch(cs_pack_, n_);
        unbind_resources();
    }

    void sync_render_cache() {
        if (render_cache_valid_ || n_ == 0 || !error_.empty()) return;
        ctx_->CopyResource(stage_render_.Get(), render_.buffer.Get());
        D3D11_MAPPED_SUBRESOURCE m{};
        const HRESULT hr = ctx_->Map(stage_render_.Get(), 0, D3D11_MAP_READ, 0, &m);
        if (FAILED(hr)) { fail("reading back render state failed (" + hr_string(hr) + removed_reason() + ")"); return; }
        render_cache_.resize(n_);
        std::memcpy(static_cast<void*>(render_cache_.data()), m.pData, n_ * sizeof(FluidRenderState));
        ctx_->Unmap(stage_render_.Get(), 0);
        render_cache_valid_ = true;
    }

    void dispatch(const ComPtr<ID3D11ComputeShader>& cs, std::size_t threads) {
        const UINT groups = static_cast<UINT>((threads + kGroupSize - 1) / kGroupSize);
        if (groups > kMaxGroups) { fail("dispatch too large"); return; }
        ctx_->CSSetShader(cs.Get(), nullptr, 0);
        ctx_->Dispatch(groups, 1, 1);
    }

    void refresh_stats(bool block) {
        if (!pending_stats_ || !error_.empty()) return;
        D3D11_MAPPED_SUBRESOURCE m{};
        const HRESULT hr = ctx_->Map(stage_stats_.Get(), 0, D3D11_MAP_READ,
                                     block ? 0 : D3D11_MAP_FLAG_DO_NOT_WAIT, &m);
        if (hr == DXGI_ERROR_WAS_STILL_DRAWING) return;  // not ready yet: keep last known values
        if (FAILED(hr)) { fail("reading back stats failed (" + hr_string(hr) + removed_reason() + ")"); return; }
        const auto* s = static_cast<const std::uint32_t*>(m.pData);
        std::uint32_t bits = s[0];
        std::memcpy(&max_speed_, &bits, sizeof bits);
        stats_.max_speed = max_speed_;
        stats_.mean_density_ratio = static_cast<float>(s[1]) / 64.0f / static_cast<float>(n_);
        if (!body_states_.empty() && stats_words_ >= kStatsWords + kBodyWords * body_states_.size())
            std::memcpy(static_cast<void*>(body_states_.data()), s + kStatsWords, body_states_.size() * sizeof(FluidBodyState));
        ctx_->Unmap(stage_stats_.Get(), 0);
        pending_stats_ = false;
    }

    void sync_particle_cache() {
        if (cache_valid_ || n_ == 0 || !error_.empty()) return;
        ctx_->CopyResource(stage_particles_.Get(), a_.buffer.Get());
        D3D11_MAPPED_SUBRESOURCE m{};
        const HRESULT hr = ctx_->Map(stage_particles_.Get(), 0, D3D11_MAP_READ, 0, &m);
        if (FAILED(hr)) { fail("reading back particles failed (" + hr_string(hr) + removed_reason() + ")"); return; }
        particles_cache_.resize(n_);
        std::memcpy(particles_cache_.data(), m.pData, n_ * sizeof(FluidParticle));
        ctx_->Unmap(stage_particles_.Get(), 0);
        cache_valid_ = true;
    }

    std::string removed_reason() const {
        if (!device_) return {};
        const HRESULT r = device_->GetDeviceRemovedReason();
        return SUCCEEDED(r) ? std::string() : ", device removed: " + hr_string(r);
    }

    bool fail(const std::string& message) {
        if (error_.empty()) error_ = message;
        return false;
    }

private:
    FluidSPHConfig config_{};
    FluidDerived d_{};
    FluidStepStats stats_{};
    std::string name_ = "d3d11";
    std::string error_;

    ComPtr<ID3D11Device> device_;
    ComPtr<ID3D11DeviceContext> ctx_;
    ComPtr<ID3D11ComputeShader> cs_clear_, cs_build_, cs_density_, cs_force_, cs_body_integrate_, cs_body_samples_, cs_pack_, cs_emit_;
    FluidEmitState emit_;
    ComPtr<ID3D11Buffer> cb_, stage_pos_, stage_stats_, stage_particles_, stage_render_, stage_inst_;
    GpuBuffer a_, b_, head_, next_, stats_buf_, pos_buf_, render_, inst_buf_;
    GpuReadBuffer body_data_;
    GpuReadBuffer prop_buf_;
    GpuReadBuffer terrain_buf_;
    std::shared_ptr<const FluidTerrain> terrain_;  // what terrain_buf_ holds

    static constexpr std::uint64_t kMeshCopies = 3;
    ComPtr<ID3D11ComputeShader> cs_field_, cs_mesh_, cs_drops_;
    GpuBuffer field_, mesh_buf_;
    ComPtr<ID3D11Buffer> stage_mesh_[kMeshCopies];
    std::size_t mesh_points_ = 0, mesh_capacity_ = 0;
    std::uint64_t mesh_serial_ = 0, mesh_seen_ = 0;  // meshes made, and the last one handed out

    std::size_t n_ = 0;
    std::size_t n_fluid_ = 0;     // particles before the first body sample
    std::size_t stats_words_ = kStatsWords;
    std::vector<FluidBodyState> body_states_;  // CPU copy, refreshed with the stats readback
    std::vector<float> body_local_;            // per sample: body-frame x, y, z, body index (gBodyData)
    std::vector<float> body_consts_;           // per body: inertia, inverse inertia (gBodyData after the samples)
    std::uint32_t table_ = 1024;
    float max_speed_ = 0.0f;
    bool pending_pos_ = false, pending_stats_ = false, cache_valid_ = true;
    bool render_cache_valid_ = true, gpu_ahead_ = false;  // gpu_ahead_: the GPU has run since the last upload
    std::vector<FluidVec3> pos_cache_;
    std::vector<FluidParticle> particles_cache_;
    std::vector<FluidRenderState> render_cache_;
    std::chrono::steady_clock::time_point step_begin_{};
};

}  // namespace

std::unique_ptr<IFluidSolver> make_d3d11_fluid_solver(const FluidSPHConfig& config,
                                                      const D3D11SolverOptions& options,
                                                      std::string* error) {
    auto solver = std::make_unique<D3D11FluidSolver>();
    if (!solver->init(config, options, error)) return nullptr;
    return solver;
}

#endif  // _WIN32
