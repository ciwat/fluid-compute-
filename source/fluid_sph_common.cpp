#include "fluid_sph_common.h"
#include <algorithm>
#include <cmath>

namespace { constexpr double kPi = 3.14159265358979323846; }

FluidSPHConfig fluid_sanitize_config(const FluidSPHConfig& c, const FluidSPHConfig& previous) {
    FluidSPHConfig out = c;
    out.support_radius = std::max(c.support_radius, 1.0e-4f);
    out.rest_density = std::max(c.rest_density, 1.0e-4f);
    out.particle_spacing = std::max(c.particle_spacing, 1.0e-4f);
    out.sound_speed = std::max(c.sound_speed, 1.0e-3f);
    out.viscosity = std::max(c.viscosity, 0.0f);
    out.restitution = std::clamp(c.restitution, 0.0f, 1.0f);
    out.cfl = std::clamp(c.cfl, 0.05f, 1.0f);
    out.max_substeps = std::clamp<std::uint32_t>(c.max_substeps, 1, 64);
    out.threads = std::min<std::uint32_t>(c.threads, 16);
    out.spin_response = std::max(c.spin_response, 0.0f);
    out.flow_index = std::clamp(c.flow_index, 0.05f, 8.0f);
    out.shear_ref = std::max(c.shear_ref, 1.0e-2f);
    out.visc_min = std::clamp(c.visc_min, 0.0f, 1000.0f);
    out.visc_max = std::clamp(c.visc_max, out.visc_min, 1000.0f);
    out.stir_radius = std::max(c.stir_radius, 0.0f);
    for (auto& g : out.ghosts) g.radius = std::clamp(g.radius, 0.0f, 6.0f);
    out.well_strength = std::clamp(c.well_strength, -400.0f, 400.0f);
    out.well_radius = std::max(c.well_radius, 0.05f);
    out.emit_radius = std::clamp(c.emit_radius, 0.0f, 4.0f);
    out.emit_phase = std::clamp(c.emit_phase, -1, kFluidMaxPhases - 1);
    out.phase_count = std::clamp<std::uint32_t>(c.phase_count, 1, kFluidMaxPhases);
    for (auto& ph : out.phases) {
        ph.density_ratio = std::clamp(ph.density_ratio, 0.1f, 10.0f);
        ph.viscosity = std::clamp(ph.viscosity, 0.0f, 10000.0f);
        ph.flow_index = std::clamp(ph.flow_index, 0.05f, 8.0f);
        ph.gravity = std::clamp(ph.gravity, -4.0f, 4.0f);
    }
    out.separation = std::clamp(c.separation, 0.0f, 6.0f);
    out.prop_count = std::min<std::uint32_t>(c.prop_count, kFluidMaxProps);
    for (std::uint32_t i = 0; i < out.prop_count; ++i) {
        FluidProp& s = out.props[i];
        s.type = static_cast<float>(std::clamp(static_cast<int>(s.type), 0, 2 * kPropFluidOnly - 1));
        s.a = std::clamp(s.a, 0.01f, 10.0f); s.b = std::clamp(s.b, 0.01f, 10.0f); s.c = std::clamp(s.c, 0.0f, 10.0f);
        if (fluid_prop_kind(s.type) == kPropBox || fluid_prop_kind(s.type) == kPropEllipsoid) s.c = std::max(s.c, 0.01f);
        s.thick = std::clamp(s.thick, 0.0f, 1.0f);
        s.bound = fluid_prop_bound(s);
    }
    if (out.terrain && !fluid_terrain_valid(*out.terrain)) out.terrain.reset();
    FluidMeshSpec& m = out.mesh;
    m.cell = std::max(m.cell, 1.0e-3f);
    m.nx = std::clamp(m.nx, 4, kFluidMeshMaxDim); m.ny = std::clamp(m.ny, 4, kFluidMeshMaxDim); m.nz = std::clamp(m.nz, 4, kFluidMeshMaxDim);
    if (static_cast<std::size_t>(m.nx) * m.ny * m.nz > kFluidMeshMaxPoints || !std::isfinite(m.x0 + m.y0 + m.z0 + m.cell)) m.max_triangles = 0;
    m.max_triangles = std::min(m.max_triangles, kFluidMeshMaxTriangles);
    m.radius = std::clamp(m.radius, 1.2f, 4.0f);
    m.iso = std::clamp(m.iso, 0.05f, 0.95f);
    m.drop = std::clamp(m.drop, 0.0f, 2.0f);
    m.grain = std::clamp(m.grain, 0.0f, 0.2f);
    m.grain_length = std::max(m.grain_length, 1.0e-2f);
    if (!(c.bounds_min < c.bounds_max)) {
        out.bounds_min = previous.bounds_min;
        out.bounds_max = previous.bounds_max;
    }
    return out;
}

FluidDerived fluid_derive(const FluidSPHConfig& config) {
    FluidDerived d;
    const double h = config.support_radius;
    const double h6 = h * h * h * h * h * h;
    d.h2 = static_cast<float>(h * h);
    d.inv_h = static_cast<float>(1.0 / h);
    d.poly6 = static_cast<float>(315.0 / (64.0 * kPi * h6 * h * h * h));
    d.spiky = static_cast<float>(-45.0 / (kPi * h6));
    d.visc = static_cast<float>(45.0 / (kPi * h6));
    const double spacing = config.particle_spacing;
    d.mass = config.particle_mass > 0.0f
                 ? std::max(config.particle_mass, 1.0e-8f)
                 : static_cast<float>(config.rest_density * spacing * spacing * spacing);
    d.stiffness = config.rest_density * config.sound_speed * config.sound_speed;
    return d;
}

float fluid_wall_density_fraction(float d, float h) {
    const float x = std::clamp(d / h, 0.0f, 1.0f);
    const float x2 = x * x;
    const float p = x * (1.0f - x2 * (4.0f / 3.0f - x2 * (6.0f / 5.0f - x2 * (4.0f / 7.0f - x2 / 9.0f))));
    return std::max(0.5f - (315.0f / 256.0f) * p, 0.0f);
}

float fluid_wall_force_factor(float d, float h) {
    const float x = std::clamp(d / h, 0.0f, 1.0f);
    const float u = 1.0f - x;
    return 1.5f * u * u * u * u * (1.0f + 4.0f * x) / h;
}

float fluid_wall_drag_factor(float d, float h) {
    const float x = std::clamp(d / h, 0.0f, 1.0f);
    return std::max(7.5f * (1.0f - x * (2.0f - x * x * (2.0f - x))), 0.0f) / (h * h);
}

std::uint32_t fluid_plan_substeps(const FluidSPHConfig& config, float dt, float max_speed, float* sub_dt) {
    dt = std::min(dt, kFluidMaxStepDt);
    float lightest = 1.0f;  // a light phase answers pressure faster, like a higher speed of sound
    if (fluid_phased(config))
        for (std::uint32_t i = 0; i < config.phase_count; ++i) lightest = std::min(lightest, config.phases[i].density_ratio);
    const float dt_cfl = config.cfl * config.support_radius / (config.sound_speed / std::sqrt(lightest) + max_speed);
    auto wanted = static_cast<std::uint32_t>(std::ceil(dt / dt_cfl));
    if (fluid_particle_viscosity(config)) {  // thick fluid needs shorter substeps to reach its peak viscosity
        const float h = config.support_radius;
        float peak = config.viscosity * config.visc_max;
        if (fluid_phased(config)) {
            peak = 0.0f;
            for (std::uint32_t i = 0; i < config.phase_count; ++i) {
                const FluidPhase& ph = config.phases[i];
                peak = std::max(peak, ph.viscosity * (ph.flow_index != 1.0f ? config.visc_max : 1.0f) / ph.density_ratio);
            }
        }
        const float need = std::ceil(dt * 15.0f * peak / (0.5f * config.rest_density * h * h));
        wanted = std::max(wanted, static_cast<std::uint32_t>(std::min(need, 64.0f)));
    }
    const std::uint32_t substeps = std::clamp<std::uint32_t>(wanted, 1, config.max_substeps);
    *sub_dt = dt / static_cast<float>(substeps);
    return substeps;
}

std::uint32_t fluid_table_size(std::size_t n) {
    std::size_t table = 1024;
    while (table < n && table < (std::size_t{1} << 22)) table <<= 1;
    return static_cast<std::uint32_t>(table);
}

void fluid_update_spin(FluidRenderState& rs, float tx, float ty, float tz, float response, float dt) {
    const float blend = std::min(1.0f, response * dt);
    rs.wx += (tx - rs.wx) * blend;
    rs.wy += (ty - rs.wy) * blend;
    rs.wz += (tz - rs.wz) * blend;

    const float wmag = std::sqrt(rs.wx * rs.wx + rs.wy * rs.wy + rs.wz * rs.wz);
    if (wmag > kFluidMaxSpin) {
        const float s = kFluidMaxSpin / wmag;
        rs.wx *= s; rs.wy *= s; rs.wz *= s;
    }
    const float w = std::min(wmag, kFluidMaxSpin);
    const float angle = w * dt;
    if (angle > 1.0e-8f) {
        const float half_angle = 0.5f * angle;
        const float k = std::sin(half_angle) / w;
        const float dx = rs.wx * k, dy = rs.wy * k, dz = rs.wz * k, dw = std::cos(half_angle);
        // q = dq * q (rotation by w about the world axes, applied after the current orientation)
        const float nx = dw * rs.qx + dx * rs.qw + dy * rs.qz - dz * rs.qy;
        const float ny = dw * rs.qy - dx * rs.qz + dy * rs.qw + dz * rs.qx;
        const float nz = dw * rs.qz + dx * rs.qy - dy * rs.qx + dz * rs.qw;
        const float nw = dw * rs.qw - dx * rs.qx - dy * rs.qy - dz * rs.qz;
        const float inv = 1.0f / std::sqrt(nx * nx + ny * ny + nz * nz + nw * nw);
        rs.qx = nx * inv; rs.qy = ny * inv; rs.qz = nz * inv; rs.qw = nw * inv;
    }
}

void fluid_quaternion_to_angle_axis(float qx, float qy, float qz, float qw, float out[4]) {
    // atan2 form: acos(w) and sqrt(1 - w^2) lose most of their float precision
    // for small rotations (w near 1), which is the common per-frame case.
    constexpr float kRadToDeg = 57.29577951308232f;
    const float sign = qw < 0.0f ? -1.0f : 1.0f;  // take the shorter rotation
    const float s = std::sqrt(qx * qx + qy * qy + qz * qz);
    out[0] = 0.0f; out[1] = 0.0f; out[2] = 0.0f; out[3] = 1.0f;
    if (s > 1.0e-12f) {
        out[0] = 2.0f * std::atan2(s, sign * qw) * kRadToDeg;
        out[1] = sign * qx / s; out[2] = sign * qy / s; out[3] = sign * qz / s;
    }
}

bool fluid_build_body(const FluidBodyDesc& d, float rest_density, std::size_t first, FluidBodyBuild& out) {
    const std::size_t n = d.samples.size();
    if (n == 0 || n > kFluidMaxBodySamples) return false;
    if (!(d.spacing > 0.0f) || !std::isfinite(d.spacing) || !std::isfinite(d.density_ratio)) return false;
    const FluidVec3 pv[3] = {d.position, d.velocity, d.omega};
    for (const auto& v : pv)
        if (!std::isfinite(v.x + v.y + v.z)) return false;
    double cx = 0, cy = 0, cz = 0;
    for (const auto& s : d.samples) {
        if (!std::isfinite(s.x + s.y + s.z)) return false;
        cx += s.x; cy += s.y; cz += s.z;
    }
    cx /= n; cy /= n; cz /= n;
    float qn = std::sqrt(d.qx * d.qx + d.qy * d.qy + d.qz * d.qz + d.qw * d.qw);
    if (!std::isfinite(qn) || qn < 1.0e-6f) qn = 0.0f;

    out.local.clear();
    out.local.reserve(n);
    for (const auto& s : d.samples)
        out.local.push_back({static_cast<float>(s.x - cx), static_cast<float>(s.y - cy), static_cast<float>(s.z - cz)});
    const float ratio = std::clamp(d.density_ratio, kFluidMinBodyRatio, kFluidMaxBodyRatio);
    const double volume = static_cast<double>(n) * d.spacing * d.spacing * d.spacing;
    const double mass = ratio * rest_density * volume;
    const double ms = mass / static_cast<double>(n);  // mass per sample for the inertia sum
    double I[9] = {0, 0, 0, 0, 0, 0, 0, 0, 0};
    for (const auto& r : out.local) {
        const double r2 = double(r.x) * r.x + double(r.y) * r.y + double(r.z) * r.z;
        const double v[3] = {r.x, r.y, r.z};
        for (int i = 0; i < 3; ++i)
            for (int j = 0; j < 3; ++j) I[3 * i + j] += ms * ((i == j ? r2 : 0.0) - v[i] * v[j]);
    }
    const double self = ms * double(d.spacing) * d.spacing / 6.0 * static_cast<double>(n);  // each sample is a small cube
    for (int i = 0; i < 3; ++i) I[4 * i] += self;
    for (int i = 0; i < 9; ++i) out.inertia[i] = static_cast<float>(I[i]);

    // Inverse of the (float) inertia; reject a (near) singular one.
    const double A = out.inertia[0], B = out.inertia[1], C = out.inertia[2], D = out.inertia[3], E = out.inertia[4],
                 F = out.inertia[5], G = out.inertia[6], H = out.inertia[7], K = out.inertia[8];
    const double c00 = E * K - F * H, c01 = F * G - D * K, c02 = D * H - E * G;
    const double det = A * c00 + B * c01 + C * c02;
    if (!(std::abs(det) > 1.0e-30) || !std::isfinite(det)) return false;
    const double inv = 1.0 / det;
    const double m[9] = {c00, C * H - B * K, B * F - C * E, c01, A * K - C * G, C * D - A * F, c02, B * G - A * H, A * E - B * D};
    for (int i = 0; i < 9; ++i) out.inv_inertia[i] = static_cast<float>(m[i] * inv);

    FluidBodyState st;
    st.px = d.position.x; st.py = d.position.y; st.pz = d.position.z;
    st.vx = d.velocity.x; st.vy = d.velocity.y; st.vz = d.velocity.z;
    st.wx = d.omega.x; st.wy = d.omega.y; st.wz = d.omega.z;
    if (qn > 0.0f) { st.qx = d.qx / qn; st.qy = d.qy / qn; st.qz = d.qz / qn; st.qw = d.qw / qn; }
    st.mass = static_cast<float>(mass);
    st.first = static_cast<std::uint32_t>(first);
    st.count = static_cast<std::uint32_t>(n);
    out.state = st;
    return true;
}

void fluid_place_body_sample(const FluidBodyState& st, const FluidVec3& l, FluidParticle& p) {
    const float x = st.qx, y = st.qy, z = st.qz, w = st.qw;
    const float rx = (1 - 2 * (y * y + z * z)) * l.x + 2 * (x * y - z * w) * l.y + 2 * (x * z + y * w) * l.z;
    const float ry = 2 * (x * y + z * w) * l.x + (1 - 2 * (x * x + z * z)) * l.y + 2 * (y * z - x * w) * l.z;
    const float rz = 2 * (x * z - y * w) * l.x + 2 * (y * z + x * w) * l.y + (1 - 2 * (x * x + y * y)) * l.z;
    p.px = st.px + rx; p.py = st.py + ry; p.pz = st.pz + rz;
    p.vx = st.vx + st.wy * rz - st.wz * ry;
    p.vy = st.vy + st.wz * rx - st.wx * rz;
    p.vz = st.vz + st.wx * ry - st.wy * rx;
}

float fluid_viscosity_cap(const FluidSPHConfig& config, float sub_dt) {
    const float h = config.support_radius;
    // The SPH viscosity term relaxes velocity at about 15 mu / (rho h^2) per second.
    return 0.5f * config.rest_density * h * h / (15.0f * std::max(sub_dt, 1.0e-6f));
}

FluidEmitBatch fluid_plan_emit(const FluidSPHConfig& config, float frame_dt, std::size_t fluid_count, FluidEmitState& state) {
    FluidEmitBatch batch;
    const float speed = std::sqrt(config.emit_vx * config.emit_vx + config.emit_vy * config.emit_vy +
                                  config.emit_vz * config.emit_vz);
    if (!(config.emit_radius > 0.0f) || !(speed > 0.0f) || !(frame_dt > 0.0f) || fluid_count == 0) {
        state.pending = 0.0f;
        return batch;
    }
    const float dt = std::min(frame_dt, kFluidMaxStepDt);
    const float spacing = config.particle_spacing;
    // particles per second that fill the jet at the lattice spacing
    state.pending += 3.14159265f * config.emit_radius * config.emit_radius * speed / (spacing * spacing * spacing) * dt;
    const float whole = std::floor(std::min(state.pending, 2000.0f));
    state.pending -= whole;
    const auto n = static_cast<std::uint32_t>(fluid_count);
    batch.count = std::min(static_cast<std::uint32_t>(whole), n);
    batch.first = state.cursor % n;
    batch.sequence = state.sequence;
    batch.dt = dt;
    state.cursor = (batch.first + batch.count) % n;
    state.sequence = (state.sequence + batch.count) % 1024u;
    return batch;
}

void fluid_emit_particle(const FluidSPHConfig& config, const FluidEmitBatch& batch, std::uint32_t k, FluidParticle& p) {
    const float vx = config.emit_vx, vy = config.emit_vy, vz = config.emit_vz;
    const float inv = 1.0f / std::max(std::sqrt(vx * vx + vy * vy + vz * vz), 1.0e-6f);
    const float dx = vx * inv, dy = vy * inv, dz = vz * inv;
    // u, w span the disc across the stream
    float ux, uy, uz;
    if (std::abs(dy) < 0.9f) { ux = -dz; uy = 0.0f; uz = dx; }   // dir x up
    else                     { ux = 0.0f; uy = dz; uz = -dy; }   // dir x +x
    const float ui = 1.0f / std::sqrt(ux * ux + uy * uy + uz * uz);
    ux *= ui; uy *= ui; uz *= ui;
    const float wx = dy * uz - dz * uy, wy = dz * ux - dx * uz, wz = dx * uy - dy * ux;
    const float t = (static_cast<float>(k) + 0.5f) / static_cast<float>(batch.count);
    const float radius = config.emit_radius * std::sqrt(t);
    const float angle = static_cast<float>((batch.sequence + k) % 1024u) * 2.3999632f;  // golden angle
    const float c = std::cos(angle) * radius, s = std::sin(angle) * radius;
    const float along = batch.dt * t;  // spread over this frame's travel
    const float lo = config.bounds_min, hi = config.bounds_max;
    p.px = std::clamp(config.emit_x + ux * c + wx * s + vx * along, lo, hi);
    p.py = std::clamp(config.emit_y + uy * c + wy * s + vy * along, lo, hi);
    p.pz = std::clamp(config.emit_z + uz * c + wz * s + vz * along, lo, hi);
    p.vx = vx; p.vy = vy; p.vz = vz;
    p.density = 0.0f; p.pressure = 0.0f;
}

void fluid_well_accel(const FluidSPHConfig& c, const FluidParticle& p, float& ax, float& ay, float& az) {
    if (c.well_strength == 0.0f && c.well_swirl == 0.0f) return;
    const float rx = p.px - c.well_x, ry = p.py - c.well_y, rz = p.pz - c.well_z;
    const float d = std::sqrt(rx * rx + ry * ry + rz * rz);
    const float k = c.well_strength / std::max(d, c.well_radius);
    ax -= k * rx; ay -= k * ry; az -= k * rz;
    ay -= p.vy;  // mild drag, so the captured fluid settles instead of overshooting for ever
    if (c.well_swirl != 0.0f) {  // relax toward turning at well_swirl rad/s about the vertical axis
        ax += 2.0f * (c.well_swirl * rz - p.vx);
        az += 2.0f * (-c.well_swirl * rx - p.vz);
    } else {
        ax -= p.vx; az -= p.vz;
    }
}

void fluid_ghost_push(const FluidSPHConfig& c, FluidParticle& p) {
    for (const FluidGhost& g : c.ghosts) {
        if (!(g.radius > 0.0f)) continue;
        const float dx = p.px - g.x, dy = p.py - g.y, dz = p.pz - g.z;
        const float d2 = dx * dx + dy * dy + dz * dz;
        if (d2 >= g.radius * g.radius) continue;
        const float d = std::sqrt(d2);
        const float nx = d > 1.0e-6f ? dx / d : 0.0f, ny = d > 1.0e-6f ? dy / d : 1.0f, nz = d > 1.0e-6f ? dz / d : 0.0f;
        p.px = g.x + nx * g.radius; p.py = g.y + ny * g.radius; p.pz = g.z + nz * g.radius;
        const float vn = (p.vx - g.vx) * nx + (p.vy - g.vy) * ny + (p.vz - g.vz) * nz;
        if (vn < 0.0f) { p.vx -= vn * nx; p.vy -= vn * ny; p.vz -= vn * nz; }
    }
}

int fluid_ghost_count(const FluidSPHConfig& c) {
    int n = 0;
    for (int i = 0; i < kFluidMaxGhosts; ++i)
        if (c.ghosts[i].radius > 0.0f) n = i + 1;
    return n;
}

float fluid_prop_bound(const FluidProp& s) {
    switch (fluid_prop_kind(s.type)) {
        case kPropSphere: return s.a;
        case kPropBox: return std::sqrt(s.a * s.a + s.b * s.b + s.c * s.c);
        case kPropCapsule: return s.a + s.b;
        case kPropCone: { const float r = std::max(s.a, s.c); return std::sqrt(r * r + s.b * s.b); }
        case kPropShell: { const float r = std::max(s.a, s.c); return std::sqrt(r * r + s.b * s.b) + s.thick; }
        case kPropTorus: return s.a + s.b;
        case kPropBowl: return s.a + s.thick;
        default: return std::max(s.a, std::max(s.b, s.c));
    }
}

float fluid_prop_distance(const FluidProp& s, float x, float y, float z) {
    // into the prop's frame: rotate by the conjugate of its quaternion
    const float rx = x - s.cx, ry = y - s.cy, rz = z - s.cz;
    const float qx = -s.qx, qy = -s.qy, qz = -s.qz, qw = s.qw;
    const float tx = 2.0f * (qy * rz - qz * ry), ty = 2.0f * (qz * rx - qx * rz), tz = 2.0f * (qx * ry - qy * rx);
    const float px = rx + qw * tx + (qy * tz - qz * ty);
    const float py = ry + qw * ty + (qz * tx - qx * tz);
    const float pz = rz + qw * tz + (qx * ty - qy * tx);
    const int type = fluid_prop_kind(s.type);
    const float radial = std::sqrt(px * px + pz * pz);
    if (type == kPropSphere) return std::sqrt(radial * radial + py * py) - s.a;
    if (type == kPropBox) {
        const float dx = std::abs(px) - s.a, dy = std::abs(py) - s.b, dz = std::abs(pz) - s.c;
        const float ox = std::max(dx, 0.0f), oy = std::max(dy, 0.0f), oz = std::max(dz, 0.0f);
        return std::sqrt(ox * ox + oy * oy + oz * oz) + std::min(std::max(dx, std::max(dy, dz)), 0.0f);
    }
    if (type == kPropCapsule) {
        const float yy = py - std::clamp(py, -s.b, s.b);
        return std::sqrt(radial * radial + yy * yy) - s.a;
    }
    if (type == kPropCone) {  // capped cone: radius a at y = -b, radius c at y = +b
        const float k2x = s.c - s.a, k2y = 2.0f * s.b;
        const float cax = radial - std::min(radial, py < 0.0f ? s.a : s.c), cay = std::abs(py) - s.b;
        const float t = std::clamp(((s.c - radial) * k2x + (s.b - py) * k2y) / std::max(k2x * k2x + k2y * k2y, 1.0e-9f), 0.0f, 1.0f);
        const float cbx = radial - s.c + k2x * t, cby = py - s.b + k2y * t;
        const float sign = (cbx < 0.0f && cay < 0.0f) ? -1.0f : 1.0f;
        return sign * std::sqrt(std::min(cax * cax + cay * cay, cbx * cbx + cby * cby));
    }
    if (type == kPropShell) {  // open tube or funnel wall
        const float ex = s.c - s.a, ey = 2.0f * s.b, fx = radial - s.a, fy = py + s.b;
        const float t = std::clamp((fx * ex + fy * ey) / std::max(ex * ex + ey * ey, 1.0e-9f), 0.0f, 1.0f);
        const float gx = fx - ex * t, gy = fy - ey * t;
        return std::sqrt(gx * gx + gy * gy) - s.thick;
    }
    if (type == kPropTorus) {
        const float u = radial - s.a;
        return std::sqrt(u * u + py * py) - s.b;
    }
    if (type == kPropBowl) {  // lower half of a spherical shell
        if (py <= 0.0f) return std::abs(std::sqrt(radial * radial + py * py) - s.a) - s.thick;
        const float u = radial - s.a;
        return std::sqrt(u * u + py * py) - s.thick;
    }
    const float ux = px / s.a, uy = py / s.b, uz = pz / s.c;
    const float k0 = std::sqrt(ux * ux + uy * uy + uz * uz);
    const float vx = ux / s.a, vy = uy / s.b, vz = uz / s.c;
    const float k1 = std::sqrt(vx * vx + vy * vy + vz * vz);
    if (k1 > 1.0e-6f) return k0 * (k0 - 1.0f) / k1;
    return -std::min(s.a, std::min(s.b, s.c));
}

namespace {
void prop_normal(const FluidProp& s, float x, float y, float z, float n[3]) {
    const float e = 0.002f;
    n[0] = fluid_prop_distance(s, x + e, y, z) - fluid_prop_distance(s, x - e, y, z);
    n[1] = fluid_prop_distance(s, x, y + e, z) - fluid_prop_distance(s, x, y - e, z);
    n[2] = fluid_prop_distance(s, x, y, z + e) - fluid_prop_distance(s, x, y, z - e);
    const float len = std::sqrt(n[0] * n[0] + n[1] * n[1] + n[2] * n[2]);
    if (len > 1.0e-7f) { n[0] /= len; n[1] /= len; n[2] /= len; }
    else { n[0] = 0.0f; n[1] = 1.0f; n[2] = 0.0f; }
}
bool prop_near(const FluidProp& s, float x, float y, float z, float margin) {
    const float dx = x - s.cx, dy = y - s.cy, dz = z - s.cz, r = s.bound + margin;
    return dx * dx + dy * dy + dz * dz < r * r;
}
}  // namespace

void fluid_prop_push(const FluidSPHConfig& c, FluidParticle& p, float margin) {
    for (std::uint32_t i = 0; i < c.prop_count; ++i) {
        const FluidProp& s = c.props[i];
        if (!prop_near(s, p.px, p.py, p.pz, margin)) continue;
        const float d = fluid_prop_distance(s, p.px, p.py, p.pz);
        if (d >= margin) continue;
        float n[3];
        prop_normal(s, p.px, p.py, p.pz, n);
        p.px += n[0] * (margin - d); p.py += n[1] * (margin - d); p.pz += n[2] * (margin - d);
        const float rx = p.px - s.ox, ry = p.py - s.oy, rz = p.pz - s.oz;
        const float sx = s.vx + s.wy * rz - s.wz * ry, sy = s.vy + s.wz * rx - s.wx * rz, sz = s.vz + s.wx * ry - s.wy * rx;
        const float vn = (p.vx - sx) * n[0] + (p.vy - sy) * n[1] + (p.vz - sz) * n[2];
        if (vn < 0.0f) { p.vx -= vn * n[0]; p.vy -= vn * n[1]; p.vz -= vn * n[2]; }
    }
}

void fluid_terrain_push(const FluidSPHConfig& c, FluidParticle& p) {
    if (!c.terrain) return;
    float n[3];
    const float d = fluid_terrain_distance(*c.terrain, p.px, p.py, p.pz, n);
    if (d >= 0.0f) return;
    p.px -= d * n[0]; p.py -= d * n[1]; p.pz -= d * n[2];
    const float vn = p.vx * n[0] + p.vy * n[1] + p.vz * n[2];
    if (vn < 0.0f) {
        const float k = (1.0f + c.restitution) * vn;
        p.vx -= k * n[0]; p.vy -= k * n[1]; p.vz -= k * n[2];
    }
}

void fluid_prop_accel(const FluidSPHConfig& c, const FluidParticle& p, float& ax, float& ay, float& az) {
    for (std::uint32_t i = 0; i < c.prop_count; ++i) {
        const FluidProp& s = c.props[i];
        if (s.pull == 0.0f && s.swirl == 0.0f) continue;
        const float rx = p.px - s.cx, ry = p.py - s.cy, rz = p.pz - s.cz;
        const float d = std::sqrt(rx * rx + ry * ry + rz * rz);
        const float fade = 1.0f - d / 1.8f;  // reaches 1.8 units
        if (fade <= 0.0f) continue;
        const float k = s.pull * fade / std::max(d, 0.3f);
        const float turn = s.swirl * fade / std::max(d, 0.3f);
        ax += -k * rx + turn * rz - 1.5f * fade * p.vx;
        ay += -k * ry - 1.5f * fade * p.vy;
        az += -k * rz - turn * rx - 1.5f * fade * p.vz;
    }
}

float fluid_prop_depth(const FluidSPHConfig& c, float x, float y, float z, float margin, float out_normal[3]) {
    float depth = 0.0f;
    for (std::uint32_t i = 0; i < c.prop_count; ++i) {
        const FluidProp& s = c.props[i];
        if (s.type >= kPropFluidOnly || !prop_near(s, x, y, z, margin)) continue;
        const float d = margin - fluid_prop_distance(s, x, y, z);
        if (d > depth) { depth = d; prop_normal(s, x, y, z, out_normal); }
    }
    if (c.terrain) {
        float n[3];
        const float d = margin - fluid_terrain_distance(*c.terrain, x, y, z, n);
        if (d > depth) { depth = d; out_normal[0] = n[0]; out_normal[1] = n[1]; out_normal[2] = n[2]; }
    }
    return depth;
}
