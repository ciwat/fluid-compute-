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

// Must match the cbuffer in fluid_kernels.hlsl: six rows of four 32-bit values.
struct FluidGpuParams {
    float h2, inv_h, h, mass;
    float poly6, spiky, visc, stiffness;
    float rest, viscosity, restitution, vmax;
    float grav_x, grav_y, grav_z, dt;
    float bounds_min, bounds_max;
    std::uint32_t count, table_mask;
    std::uint32_t flags, table_size;
    float spin_response, max_spin;
};
static_assert(sizeof(FluidGpuParams) == 96, "cbuffer layout mismatch");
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
        n_ = particles.size();
        table_ = fluid_table_size(n_);
        stats_ = FluidStepStats{};
        max_speed_ = 0.0f;
        pending_pos_ = pending_stats_ = false;
        gpu_ahead_ = false;
        render_cache_.assign(n_, FluidRenderState{});
        render_cache_valid_ = true;

        pos_cache_.resize(n_);
        for (std::size_t i = 0; i < n_; ++i) pos_cache_[i] = {particles[i].px, particles[i].py, particles[i].pz};
        particles_cache_ = std::move(particles);
        cache_valid_ = true;
        if (n_ == 0) return;
        create_buffers();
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
        ctx_->UpdateSubresource(cb_.Get(), 0, nullptr, &p, 0, 0);

        bind_resources();

        for (std::uint32_t s = 0; s < substeps; ++s) {
            dispatch(cs_clear_, table_);
            dispatch(cs_build_, n_);
            dispatch(cs_density_, n_);
            dispatch(cs_force_, n_);
        }
        dispatch(cs_pack_, n_);

        unbind_resources();
        ctx_->CopyResource(stage_pos_.Get(), pos_buf_.buffer.Get());
        ctx_->CopyResource(stage_stats_.Get(), stats_buf_.buffer.Get());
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

    bool compile_one(const char* entry, ComPtr<ID3D11ComputeShader>& out) {
        ComPtr<ID3DBlob> code, errors;
        // IEEE strictness keeps NaN/Inf semantics so the kernels' isfinite() guard works.
        const UINT flags = D3DCOMPILE_OPTIMIZATION_LEVEL3 | D3DCOMPILE_IEEE_STRICTNESS;
        HRESULT hr = D3DCompile(kFluidKernelsHlsl, sizeof(kFluidKernelsHlsl) - 1, "fluid_kernels.hlsl",
                                nullptr, nullptr, entry, "cs_5_0", flags, 0, &code, &errors);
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
               compile_one("CSPack", cs_pack_);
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

    bool create_buffers() {
        const auto n = static_cast<UINT>(n_);
        return make_structured(sizeof(FluidParticle), n, particles_cache_.data(), a_) &&
               make_structured(sizeof(FluidParticle), n, nullptr, b_) &&
               make_structured(sizeof(int), table_, nullptr, head_) &&
               make_structured(sizeof(int), n, nullptr, next_) &&
               make_structured(sizeof(std::uint32_t), 4, nullptr, stats_buf_) &&
               make_structured(sizeof(float), 3 * n, nullptr, pos_buf_) &&
               make_structured(sizeof(FluidRenderState), n, render_cache_.data(), render_) &&
               make_structured(sizeof(FluidInstance), n, nullptr, inst_buf_) &&
               make_staging(sizeof(float), 3 * n, stage_pos_) &&
               make_staging(sizeof(std::uint32_t), 4, stage_stats_) &&
               make_staging(sizeof(FluidParticle), n, stage_particles_) &&
               make_staging(sizeof(FluidRenderState), n, stage_render_) &&
               make_staging(sizeof(FluidInstance), n, stage_inst_);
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
    }

    void unbind_resources() {
        ID3D11UnorderedAccessView* none[8] = {};
        ctx_->CSSetUnorderedAccessViews(0, 8, none, nullptr);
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
    ComPtr<ID3D11ComputeShader> cs_clear_, cs_build_, cs_density_, cs_force_, cs_pack_;
    ComPtr<ID3D11Buffer> cb_, stage_pos_, stage_stats_, stage_particles_, stage_render_, stage_inst_;
    GpuBuffer a_, b_, head_, next_, stats_buf_, pos_buf_, render_, inst_buf_;

    std::size_t n_ = 0;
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
