#include "ext.h"
#include "ext_obex.h"
#include "ext_systhread.h"
#include "jit.common.h"
#include "particle_system.h"
#include "fluid_surface_mesh.h"

#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdarg>
#include <cstddef>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <new>
#include <set>
#include <string>
#include <vector>

// One float32 matrix owned by this object and registered under a unique name,
// so the patch never has to create or name it.
struct OwnedMatrix {
    void* matrix = nullptr;
    t_symbol* name = nullptr;
    long planes = 0;
    long cells = 0;
};

// Instance output: one position, rotate and scale matrix per shape group.
struct InstanceOutputs {
    std::vector<InstanceGroup> groups;
    std::vector<OwnedMatrix> pos, rot, scl;  // indexed by shape
    std::set<std::string> warned;            // console messages already shown
    OwnedMatrix grid;                        // density field for jit.gl.isosurf
    long grid_dims[3] = {0, 0, 0};           // dimensions the grid matrix currently has
    std::vector<float> grid_values;
    OwnedMatrix mesh;                        // surface triangles for jit.gl.mesh
    std::vector<float> mesh_values;
};

typedef struct _fluid_compute {
    t_object ob;
    ParticleSystem* system;
    InstanceOutputs* inst;
    std::vector<FluidProp>* parts;  // gathered by bodypart until bodymake
    void* matrix_out;      // all particle positions, written into the user's named matrix
    void* inst_pos_out;    // instance positions   -> jit.gl.multiple @glparams position rotate scale
    void* inst_rot_out;    // instance rotations (angle in degrees + axis)
    void* inst_scl_out;    // instance scales
    void* grid_out;        // density field as a 3D float32 matrix, for jit.gl.isosurf
    void* status_out;
    t_symbol* matrix_name;
    void* mesh_out;        // surface triangles as a 12-plane matrix, for jit.gl.mesh
    long mesh_on;
    FluidMeshSpec* mesh;   // the box and settings kept while the mesh is off
    long instances_on;
    long grid_on;
    long grid_dim[3];
    float dt;
} t_fluid_compute;

static t_class* fluid_compute_class = nullptr;

static void fluid_compute_status(t_fluid_compute* x, const char* selector,
                                 long argc = 0, t_atom* argv = nullptr) {
    if (x && x->status_out)
        outlet_anything(x->status_out, gensym(selector), argc, argv);
}

// Shows each distinct message once, so a missing matrix does not flood the console every frame.
static void fluid_compute_error_once(t_fluid_compute* x, const char* fmt, ...) {
    char buf[512];
    va_list args;
    va_start(args, fmt);
    std::vsnprintf(buf, sizeof buf, fmt, args);
    va_end(args);
    if (x->inst && !x->inst->warned.insert(buf).second) return;
    object_error((t_object*)x, "%s", buf);
}

// Creates the matrix on first use and resizes it when the cell count or plane
// count changes; then copies `values` (planes floats per cell) into it.
static bool fluid_compute_fill_owned(t_fluid_compute* x, OwnedMatrix& m, long planes,
                                     const std::vector<float>& values) {
    const long cells = static_cast<long>(values.size() / static_cast<std::size_t>(planes));
    t_jit_matrix_info info;
    if (!m.matrix || m.planes != planes || m.cells != cells) {
        jit_matrix_info_default(&info);
        info.type = _jit_sym_float32;
        info.planecount = planes;
        info.dimcount = 1;
        info.dim[0] = cells;
        if (!m.matrix) {
            void* created = jit_object_new(_jit_sym_jit_matrix, &info);
            if (!created) {
                fluid_compute_error_once(x, "fluid.compute: could not create an instance matrix");
                return false;
            }
            m.name = jit_symbol_unique();
            m.matrix = jit_object_register(created, m.name);
        } else {
            jit_object_method(m.matrix, _jit_sym_setinfo, &info);
        }
        m.planes = planes;
        m.cells = cells;
    }
    const long saved_lock = (long)(t_ptr_int)jit_object_method(m.matrix, _jit_sym_lock, 1);
    char* data = nullptr;
    jit_object_method(m.matrix, _jit_sym_getinfo, &info);  // strides depend on the current size
    jit_object_method(m.matrix, _jit_sym_getdata, &data);
    const bool ok = data && info.dim[0] >= cells && info.planecount == planes;
    if (ok) {
        for (long i = 0; i < cells; ++i)
            std::memcpy(data + static_cast<std::ptrdiff_t>(i) * info.dimstride[0],
                        values.data() + static_cast<std::size_t>(i) * planes, sizeof(float) * planes);
    } else {
        fluid_compute_error_once(x, "fluid.compute: instance matrix has unexpected layout");
    }
    jit_object_method(m.matrix, _jit_sym_lock, saved_lock);
    return ok;
}

// The grid is a 3D, one-plane float32 matrix, created on first use and resized when its
// dimensions change. Cell (x, y, z) takes values[x + nx * (y + ny * z)].
static bool fluid_compute_fill_grid(t_fluid_compute* x, const long dims[3], const std::vector<float>& values) {
    InstanceOutputs& io = *x->inst;
    OwnedMatrix& m = io.grid;
    t_jit_matrix_info info;
    if (!m.matrix || io.grid_dims[0] != dims[0] || io.grid_dims[1] != dims[1] || io.grid_dims[2] != dims[2]) {
        jit_matrix_info_default(&info);
        info.type = _jit_sym_float32;
        info.planecount = 1;
        info.dimcount = 3;
        for (int a = 0; a < 3; ++a) info.dim[a] = dims[a];
        if (!m.matrix) {
            void* created = jit_object_new(_jit_sym_jit_matrix, &info);
            if (!created) {
                fluid_compute_error_once(x, "fluid.compute: could not create the density grid matrix");
                return false;
            }
            m.name = jit_symbol_unique();
            m.matrix = jit_object_register(created, m.name);
        } else {
            jit_object_method(m.matrix, _jit_sym_setinfo, &info);
        }
        for (int a = 0; a < 3; ++a) io.grid_dims[a] = dims[a];
    }
    const long saved_lock = (long)(t_ptr_int)jit_object_method(m.matrix, _jit_sym_lock, 1);
    char* data = nullptr;
    jit_object_method(m.matrix, _jit_sym_getinfo, &info);
    jit_object_method(m.matrix, _jit_sym_getdata, &data);
    const bool ok = data && info.dimcount == 3 && info.planecount == 1 && info.dim[0] == dims[0] &&
                    info.dim[1] == dims[1] && info.dim[2] == dims[2] &&
                    values.size() == static_cast<std::size_t>(dims[0]) * dims[1] * dims[2];
    if (ok) {
        for (long z = 0; z < dims[2]; ++z)
            for (long y = 0; y < dims[1]; ++y) {
                char* row = data + z * info.dimstride[2] + y * info.dimstride[1];
                const float* src = values.data() + static_cast<std::size_t>(dims[0]) * (y + static_cast<std::size_t>(dims[1]) * z);
                if (info.dimstride[0] == static_cast<long>(sizeof(float))) {
                    std::memcpy(row, src, sizeof(float) * dims[0]);
                } else {
                    for (long i = 0; i < dims[0]; ++i) std::memcpy(row + i * info.dimstride[0], src + i, sizeof(float));
                }
            }
    } else {
        fluid_compute_error_once(x, "fluid.compute: density grid matrix has unexpected layout");
    }
    jit_object_method(m.matrix, _jit_sym_lock, saved_lock);
    return ok;
}

static void fluid_compute_emit_grid(t_fluid_compute* x) {
    if (!x->grid_on || !x->inst) return;
    if (!x->system->build_density_grid(x->grid_dim[0], x->grid_dim[1], x->grid_dim[2], x->inst->grid_values)) {
        fluid_compute_error_once(x, "fluid.compute: invalid gridsize %ld %ld %ld (each 2 to 256)",
                                 x->grid_dim[0], x->grid_dim[1], x->grid_dim[2]);
        return;
    }
    if (!fluid_compute_fill_grid(x, x->grid_dim, x->inst->grid_values)) return;
    t_atom a;
    atom_setsym(&a, x->inst->grid.name);
    outlet_anything(x->grid_out, gensym("jit_matrix"), 1, &a);
}

// Sends the newest finished surface, if there is one since the last call. The matrix keeps
// its size while the triangle count wanders; unused cells are zero-area triangles.
static void fluid_compute_emit_mesh(t_fluid_compute* x) {
    if (!x->mesh_on || !x->inst) return;
    InstanceOutputs& io = *x->inst;
    if (!x->system->download_mesh(io.mesh_values)) return;
    const long planes = kFluidMeshVertexFloats, step = 1536;
    const long used = static_cast<long>(io.mesh_values.size() / static_cast<std::size_t>(planes));
    long cells = io.mesh.cells;
    if (used > cells || used * 3 < cells || cells < step) cells = (used + used / 8 + step) / step * step;
    io.mesh_values.resize(static_cast<std::size_t>(cells) * planes, 0.0f);
    if (!fluid_compute_fill_owned(x, io.mesh, planes, io.mesh_values)) return;
    t_atom a;
    atom_setlong(&a, used / 3);
    fluid_compute_status(x, "triangles", 1, &a);
    atom_setsym(&a, io.mesh.name);
    outlet_anything(x->mesh_out, gensym("jit_matrix"), 1, &a);
}

static void fluid_compute_free_owned(std::vector<OwnedMatrix>& v, std::size_t keep) {
    for (std::size_t i = keep; i < v.size(); ++i)
        if (v[i].matrix) jit_object_free(v[i].matrix);
    if (keep < v.size()) v.resize(keep);
}

// One shape: each instance outlet sends "jit_matrix NAME".
// N shapes:  each sends "K jit_matrix NAME" for K = 0..N-1, so [route 0 1 2 ...]
//            can feed one jit.gl.multiple per shape.
static void fluid_compute_emit_instances(t_fluid_compute* x) {
    if (!x->instances_on || !x->inst) return;
    InstanceOutputs& io = *x->inst;
    x->system->build_instances(io.groups);
    const std::size_t shapes = io.groups.size();
    for (auto* v : {&io.pos, &io.rot, &io.scl}) {
        fluid_compute_free_owned(*v, shapes);  // drop matrices of removed shapes
        v->resize(shapes);
    }
    const bool indexed = shapes > 1;
    struct Kind { std::vector<OwnedMatrix>* slots; long planes; void* outlet; };
    const Kind kinds[3] = {{&io.scl, 3, x->inst_scl_out}, {&io.rot, 4, x->inst_rot_out}, {&io.pos, 3, x->inst_pos_out}};
    for (std::size_t k = 0; k < shapes; ++k) {
        const InstanceGroup& g = io.groups[k];
        const std::vector<float>* data[3] = {&g.scale, &g.rotate, &g.position};
        for (int a = 0; a < 3; ++a) {  // right to left: scale, rotate, position
            OwnedMatrix& m = (*kinds[a].slots)[k];
            if (!fluid_compute_fill_owned(x, m, kinds[a].planes, *data[a])) continue;
            if (indexed) {
                t_atom atoms[3];
                atom_setlong(atoms, static_cast<t_atom_long>(k));
                atom_setsym(atoms + 1, gensym("jit_matrix"));
                atom_setsym(atoms + 2, m.name);
                outlet_list(kinds[a].outlet, nullptr, 3, atoms);
            } else {
                t_atom atom;
                atom_setsym(&atom, m.name);
                outlet_anything(kinds[a].outlet, gensym("jit_matrix"), 1, &atom);
            }
        }
    }
}

static bool fluid_compute_write_matrix(t_fluid_compute* x) {
    if (!x || !x->system || !x->matrix_name || x->matrix_name == _jit_sym_nothing) return false;

    void* matrix = jit_object_findregistered(x->matrix_name);
    if (!matrix || !jit_object_method(matrix, _jit_sym_class_jit_matrix)) {
        fluid_compute_error_once(x, "fluid.compute: no jit.matrix named \"%s\" (send \"matrix none\" to turn this output off)",
                                 x->matrix_name->s_name);
        return false;
    }

    const long saved_lock = (long)(t_ptr_int)jit_object_method(matrix, _jit_sym_lock, 1);
    t_jit_matrix_info info;
    char* data = nullptr;
    jit_object_method(matrix, _jit_sym_getinfo, &info);
    jit_object_method(matrix, _jit_sym_getdata, &data);

    const auto particle_count = x->system->count();
    // Accept 1-D (dim[0] >= count) or 2-D matrices (dim[0]*dim[1] >= count, row-major fill).
    const long dim0 = info.dimcount >= 1 ? info.dim[0] : 0;
    const long dim1 = info.dimcount >= 2 ? info.dim[1] : 1;
    const bool two_d = info.dimcount >= 2 && dim1 > 1;
    const long long capacity = static_cast<long long>(dim0) * (two_d ? dim1 : 1);
    if (!data || info.type != _jit_sym_float32 || info.planecount != 3 ||
        info.dimcount < 1 || dim0 < 1 || capacity < static_cast<long long>(particle_count)) {
        fluid_compute_error_once(x,
            "fluid.compute: matrix \"%s\" must be 3-plane float32 with dim[0]*dim[1] >= particle count",
            x->matrix_name->s_name);
        jit_object_method(matrix, _jit_sym_lock, saved_lock);
        return false;
    }

    const auto& positions = x->system->positions();
    for (std::uint32_t i = 0; i < particle_count; ++i) {
        const long col = static_cast<long>(i % static_cast<std::uint32_t>(dim0));
        const long row = static_cast<long>(i / static_cast<std::uint32_t>(dim0));
        char* cell = data + static_cast<std::ptrdiff_t>(col) * info.dimstride[0] +
                     (two_d ? static_cast<std::ptrdiff_t>(row) * info.dimstride[1] : 0);
        auto* xyz = reinterpret_cast<float*>(cell);
        xyz[0] = positions[i].x;
        xyz[1] = positions[i].y;
        xyz[2] = positions[i].z;
    }

    jit_object_method(matrix, _jit_sym_lock, saved_lock);
    t_atom matrix_atom;
    atom_setsym(&matrix_atom, x->matrix_name);
    outlet_anything(x->matrix_out, gensym("jit_matrix"), 1, &matrix_atom);
    return true;
}

static void fluid_compute_emit(t_fluid_compute* x) {
    if (!x || !x->system) return;
    fluid_compute_emit_mesh(x);
    fluid_compute_emit_grid(x);       // right to left: mesh, grid, then instances, then the leftmost matrix outlet
    fluid_compute_emit_instances(x);
    if (fluid_compute_write_matrix(x)) {
        t_atom count_atom;
        atom_setlong(&count_atom, static_cast<t_atom_long>(x->system->count()));
        fluid_compute_status(x, "emitted", 1, &count_atom);
    }
}

static void fluid_compute_report_errors(t_fluid_compute* x) {
    const std::string err = x->system->take_error();
    if (!err.empty()) {
        object_error((t_object*)x, "fluid.compute: %s", err.c_str());
        t_atom a;
        atom_setsym(&a, gensym(x->system->backend_name()));
        fluid_compute_status(x, "backend", 1, &a);
    }
}

static void fluid_compute_bang(t_fluid_compute* x) {
    if (!x || !x->system) return;
    x->system->step(x->dt);
    fluid_compute_report_errors(x);
    fluid_compute_emit(x);
}
static void fluid_compute_step(t_fluid_compute* x) { fluid_compute_bang(x); }

static void fluid_compute_reset(t_fluid_compute* x) {
    if (!x || !x->system) return;
    x->system->reset();
    fluid_compute_report_errors(x);
    fluid_compute_emit(x);
    fluid_compute_status(x, "reset");
}

static void fluid_compute_init(t_fluid_compute* x, t_atom_long count) {
    if (!x || !x->system) return;
    const auto safe_count = static_cast<std::uint32_t>(
        std::clamp<t_atom_long>(count, 1, 1000000));
    x->system->resize(safe_count);
    fluid_compute_report_errors(x);
    fluid_compute_emit(x);
    t_atom count_atom;
    atom_setlong(&count_atom, static_cast<t_atom_long>(safe_count));
    fluid_compute_status(x, "initialized", 1, &count_atom);
}

static void fluid_compute_matrix(t_fluid_compute* x, t_symbol* name) {
    if (!x || !name) return;
    x->matrix_name = (name == gensym("none")) ? _jit_sym_nothing : name;
    if (x->inst) x->inst->warned.clear();
    if (x->matrix_name != _jit_sym_nothing && jit_object_findregistered(name))
        fluid_compute_write_matrix(x);  // quiet if the matrix does not exist yet
}
static void fluid_compute_dt(t_fluid_compute* x, double value) {
    if (x) x->dt = static_cast<float>(std::clamp(value, 0.0, 0.02));
}
static void fluid_compute_gravity(t_fluid_compute* x, double gx, double gy, double gz) {
    if (x && x->system)
        x->system->set_gravity(static_cast<float>(gx), static_cast<float>(gy), static_cast<float>(gz));
}
// tilt roll pitch [g]: rotates gravity as if the container were turned (degrees).
static void fluid_compute_tilt(t_fluid_compute* x, double roll, double pitch, double g) {
    if (x && x->system)
        x->system->set_tilt(static_cast<float>(roll), static_cast<float>(pitch), static_cast<float>(g));
}
static void fluid_compute_bounds(t_fluid_compute* x, double lo, double hi) {
    if (x && x->system)
        x->system->set_bounds(static_cast<float>(lo), static_cast<float>(hi));
}
static void fluid_compute_status_float(t_fluid_compute* x, const char* selector, double value) {
    t_atom a;
    atom_setfloat(&a, value);
    fluid_compute_status(x, selector, 1, &a);
}

static void fluid_compute_param(t_fluid_compute* x, t_symbol* name, double value) {
    if (!x || !x->system || !name) return;
    if (!x->system->set_param(name->s_name, static_cast<float>(value)))
        object_error((t_object*)x, "fluid.compute: unknown or invalid param \"%s\"", name->s_name);
}

static void fluid_compute_backend(t_fluid_compute* x, t_symbol* name) {
    if (!x || !x->system || !name) return;
    FluidBackend wanted;
    if (name == gensym("cpu")) wanted = FluidBackend::Cpu;
    else if (name == gensym("gpu") || name == gensym("d3d11")) wanted = FluidBackend::GpuD3D11;
    else {
        object_error((t_object*)x, "fluid.compute: backend must be cpu or gpu");
        return;
    }
    std::string error;
    if (!x->system->set_backend(wanted, &error))
        object_error((t_object*)x, "fluid.compute: could not switch backend: %s", error.c_str());
    t_atom a;
    atom_setsym(&a, gensym(x->system->backend_name()));
    fluid_compute_status(x, "backend", 1, &a);
    fluid_compute_emit(x);
}

static void fluid_compute_instances(t_fluid_compute* x, t_atom_long on) {
    if (x) x->instances_on = on ? 1 : 0;
}

static void fluid_compute_objects(t_fluid_compute* x, t_atom_long count) {
    if (!x || !x->system) return;
    x->system->set_object_count(static_cast<std::uint32_t>(std::clamp<t_atom_long>(count, 0, 1000000)));
    fluid_compute_report_errors(x);
}

static void fluid_compute_shapes(t_fluid_compute* x, t_atom_long count) {
    if (!x || !x->system) return;
    x->system->set_shape_count(static_cast<std::uint32_t>(std::clamp<t_atom_long>(count, 1, 64)));
    fluid_compute_report_errors(x);
}

// phases N
static void fluid_compute_phases(t_fluid_compute* x, t_atom_long count, t_atom_long dealt) {
    if (!x || !x->system) return;
    x->system->set_phase_count(static_cast<std::uint32_t>(std::clamp<t_atom_long>(count, 1, 4)),
                               static_cast<std::uint32_t>(std::clamp<t_atom_long>(dealt, 0, 4)));
    fluid_compute_report_errors(x);
}

// phase INDEX DENSITY_RATIO VISCOSITY [FLOW_INDEX [GRAVITY]]
static void fluid_compute_phase(t_fluid_compute* x, t_symbol*, long argc, t_atom* argv) {
    if (!x || !x->system) return;
    float v[5] = {0, 1, 50, 1, 1};
    bool ok = argc >= 3 && argc <= 5;
    for (long i = 0; ok && i < argc; ++i) {
        ok = atom_gettype(argv + i) != A_SYM;
        v[i] = static_cast<float>(atom_getfloat(argv + i));
    }
    if (!ok || v[0] < 0.0f || !x->system->set_phase(static_cast<std::uint32_t>(v[0]), v[1], v[2], v[3], v[4]))
        object_error((t_object*)x, "fluid.compute: phase INDEX(0-3) DENSITY_RATIO VISCOSITY [FLOW_INDEX [GRAVITY]]");
}

// fill layers | columns | mixed | core | diagonal | slabs | sectors | stripes | checker
static void fluid_compute_fill(t_fluid_compute* x, t_symbol* how) {
    if (!x || !x->system) return;
    static const char* const names[] = {"layers", "columns", "mixed", "core", "diagonal",
                                        "slabs", "sectors", "stripes", "checker"};  // order of ParticleSystem::Fill
    for (int i = 0; i < 9; ++i)
        if (how == gensym(names[i])) {
            x->system->set_fill(static_cast<ParticleSystem::Fill>(i));
            fluid_compute_report_errors(x);
            return;
        }
    object_error((t_object*)x, "fluid.compute: fill layers|columns|mixed|core|diagonal|slabs|sectors|stripes|checker");
}

static void fluid_compute_assignshape(t_fluid_compute* x, t_atom_long particle, t_atom_long shape) {
    if (!x || !x->system) return;
    if (particle < 0 || shape < 0 ||
        !x->system->assign_shape(static_cast<std::uint32_t>(particle), static_cast<std::uint32_t>(shape)))
        object_error((t_object*)x, "fluid.compute: assignshape needs a particle below %u and a shape below %u",
                     x->system->count(), x->system->shape_count());
}

static void fluid_compute_shape_scale(t_fluid_compute* x, t_atom_long shape, double sx, double sy, double sz) {
    if (!x || !x->system) return;
    if (shape < 0 || !x->system->set_shape_scale(static_cast<std::uint32_t>(shape), static_cast<float>(sx),
                                                 static_cast<float>(sy), static_cast<float>(sz)))
        object_error((t_object*)x, "fluid.compute: shape_scale needs a shape from 0 to 63");
}

static void fluid_compute_shape_offset(t_fluid_compute* x, t_atom_long shape, double ox, double oy, double oz) {
    if (!x || !x->system) return;
    if (shape < 0 || !x->system->set_shape_offset(static_cast<std::uint32_t>(shape), static_cast<float>(ox),
                                                  static_cast<float>(oy), static_cast<float>(oz)))
        object_error((t_object*)x, "fluid.compute: shape_offset needs a shape from 0 to 63");
}

static void fluid_compute_grid(t_fluid_compute* x, t_atom_long on) {
    if (x) x->grid_on = on ? 1 : 0;
}

static void fluid_compute_gridrange(t_fluid_compute* x, double lo, double hi) {
    if (x && x->system) x->system->set_grid_range(static_cast<float>(lo), static_cast<float>(hi));
}

static void fluid_compute_gridsize(t_fluid_compute* x, t_atom_long nx, t_atom_long ny, t_atom_long nz) {
    if (!x) return;
    const t_atom_long v[3] = {nx, ny, nz};
    for (t_atom_long d : v) {
        if (d < kFluidGridMinDim || d > kFluidGridMaxDim) {
            object_error((t_object*)x, "fluid.compute: gridsize needs three sizes from %d to %d", kFluidGridMinDim, kFluidGridMaxDim);
            return;
        }
    }
    for (int a = 0; a < 3; ++a) x->grid_dim[a] = static_cast<long>(v[a]);
}

// body sphere RADIUS X Y Z RATIO [SHAPE]
// body box HX HY HZ X Y Z RATIO [SHAPE]
// RATIO is the body's density divided by the fluid's (below 1 floats, above 1 sinks).
static void fluid_compute_body(t_fluid_compute* x, t_symbol*, long argc, t_atom* argv) {
    if (!x || !x->system) return;
    const char* usage = "fluid.compute: body sphere RADIUS X Y Z RATIO [SHAPE]  or  body box HX HY HZ X Y Z RATIO [SHAPE]";
    if (argc < 1 || atom_gettype(argv) != A_SYM) { object_error((t_object*)x, "%s", usage); return; }
    const std::string kind = atom_getsym(argv)->s_name;
    const long need = kind == "sphere" ? 5 : (kind == "box" ? 7 : -1);
    if (need < 0 || argc < 1 + need || argc > 2 + need) { object_error((t_object*)x, "%s", usage); return; }
    float v[7] = {0, 0, 0, 0, 0, 0, 0};
    for (long i = 0; i < need; ++i) {
        const long type = atom_gettype(argv + 1 + i);
        if (type != A_FLOAT && type != A_LONG) { object_error((t_object*)x, "%s", usage); return; }
        v[i] = static_cast<float>(atom_getfloat(argv + 1 + i));
    }
    t_atom_long shape = 0;
    if (argc == 2 + need) {
        if (atom_gettype(argv + 1 + need) != A_LONG || atom_getlong(argv + 1 + need) < 0) { object_error((t_object*)x, "%s", usage); return; }
        shape = atom_getlong(argv + 1 + need);
    }
    const bool ok = kind == "sphere"
        ? x->system->add_body_sphere(v[0], v[1], v[2], v[3], v[4], static_cast<std::uint32_t>(shape))
        : x->system->add_body_box(v[0], v[1], v[2], v[3], v[4], v[5], v[6], static_cast<std::uint32_t>(shape));
    if (!ok)
        object_error((t_object*)x, "fluid.compute: could not add the body (sizes must be positive, the shape must be below %u "
                                   "and the body must fit the particle limit)", x->system->shape_count());
}

static void fluid_compute_clearbodies(t_fluid_compute* x) {
    if (x && x->system) x->system->clear_bodies();
}

// stirrer X Z RADIUS   or  stirrer off
static void fluid_compute_stirrer(t_fluid_compute* x, t_symbol*, long argc, t_atom* argv) {
    if (!x || !x->system) return;
    if (argc == 1 && atom_gettype(argv) == A_SYM && atom_getsym(argv) == gensym("off")) {
        x->system->set_stirrer(0.0f, 0.0f, 0.0f);
        return;
    }
    if (argc != 3 || atom_gettype(argv) == A_SYM) {
        object_error((t_object*)x, "fluid.compute: stirrer X Z RADIUS  or  stirrer off");
        return;
    }
    x->system->set_stirrer(static_cast<float>(atom_getfloat(argv)), static_cast<float>(atom_getfloat(argv + 1)),
                           static_cast<float>(atom_getfloat(argv + 2)));
}

// pour X Y Z VX VY VZ RADIUS   or  pour off
static void fluid_compute_pour(t_fluid_compute* x, t_symbol*, long argc, t_atom* argv) {
    if (!x || !x->system) return;
    float v[7] = {0, 0, 0, 0, 0, 0, 0};
    if (!(argc == 1 && atom_gettype(argv) == A_SYM && atom_getsym(argv) == gensym("off"))) {
        bool numbers = argc == 7;
        for (long i = 0; numbers && i < 7; ++i) {
            numbers = atom_gettype(argv + i) != A_SYM;
            v[i] = static_cast<float>(atom_getfloat(argv + i));
        }
        if (!numbers) {
            object_error((t_object*)x, "fluid.compute: pour X Y Z VX VY VZ RADIUS  or  pour off");
            return;
        }
    }
    x->system->set_pour({v[0], v[1], v[2]}, {v[3], v[4], v[5]}, v[6]);
}

// Reads argc numbers into v; false if the count differs or any is a symbol.
static bool fluid_compute_numbers(long argc, t_atom* argv, float* v, long count) {
    if (argc != count) return false;
    for (long i = 0; i < count; ++i) {
        if (atom_gettype(argv + i) == A_SYM) return false;
        v[i] = static_cast<float>(atom_getfloat(argv + i));
    }
    return true;
}

// ghost INDEX X Y Z RADIUS  |  ghost INDEX off  |  ghost off
static void fluid_compute_ghost(t_fluid_compute* x, t_symbol*, long argc, t_atom* argv) {
    if (!x || !x->system) return;
    const t_symbol* off = gensym("off");
    float v[5];
    if (argc == 1 && atom_gettype(argv) == A_SYM && atom_getsym(argv) == off) {
        x->system->clear_ghosts();
    } else if (argc == 2 && atom_gettype(argv) != A_SYM && atom_gettype(argv + 1) == A_SYM && atom_getsym(argv + 1) == off) {
        x->system->set_ghost(static_cast<int>(atom_getlong(argv)), {0, 0, 0}, 0.0f);
    } else if (fluid_compute_numbers(argc, argv, v, 5) && v[0] >= 0 && v[0] < kFluidMaxGhosts) {
        x->system->set_ghost(static_cast<int>(v[0]), {v[1], v[2], v[3]}, v[4]);
    } else {
        object_error((t_object*)x, "fluid.compute: ghost INDEX(0-15) X Y Z RADIUS, ghost INDEX off, or ghost off");
    }
}

// prim INDEX TYPE  x y z  qx qy qz qw  a b c thick  spin_x y z  pivot_x y z  pull swirl  vel_x y z   |  prim off
// TYPE: 0 sphere, 1 box, 2 capsule, 3 cone, 4 shell (tube/funnel), 5 torus, 6 bowl, 7 ellipsoid.
static void fluid_compute_prim(t_fluid_compute* x, t_symbol*, long argc, t_atom* argv) {
    if (!x || !x->system) return;
    float v[24];
    if (argc == 1 && atom_gettype(argv) == A_SYM && atom_getsym(argv) == gensym("off")) {
        x->system->clear_props();
    } else if (fluid_compute_numbers(argc, argv, v, 24) && v[0] >= 0 && v[0] < kFluidMaxProps && v[1] >= 0 &&
               v[1] < 2 * kPropFluidOnly) {
        FluidProp p;
        p.type = v[1];
        p.cx = v[2]; p.cy = v[3]; p.cz = v[4];
        p.qx = v[5]; p.qy = v[6]; p.qz = v[7]; p.qw = v[8];
        p.a = v[9]; p.b = v[10]; p.c = v[11]; p.thick = v[12];
        p.wx = v[13]; p.wy = v[14]; p.wz = v[15];
        p.ox = v[16]; p.oy = v[17]; p.oz = v[18];
        p.pull = v[19]; p.swirl = v[20];
        p.vx = v[21]; p.vy = v[22]; p.vz = v[23];
        x->system->set_prop(static_cast<int>(v[0]), p);
    } else {
        object_error((t_object*)x, "fluid.compute: prim INDEX(0-255) TYPE(0-15) and 22 numbers, or prim off");
    }
}

// A rigid body in the shape of a dropped object:
//   bodypart TYPE x y z  qx qy qz qw  a b c thick   (each part, about the object's own origin)
//   bodymake TAG RATIO X Y Z                        (builds it from the parts sent since the last one)
//   bodydrop TAG
//   poses                                           (status outlet: pose TAG x y z qx qy qz qw, one each)
static void fluid_compute_bodypart(t_fluid_compute* x, t_symbol*, long argc, t_atom* argv) {
    if (!x || !x->system || !x->parts) return;
    float v[12];
    if (!fluid_compute_numbers(argc, argv, v, 12) || v[0] < 0 || v[0] >= kPropTypeCount || x->parts->size() >= kFluidMaxProps) {
        object_error((t_object*)x, "fluid.compute: bodypart TYPE(0-7) and 11 numbers");
        return;
    }
    FluidProp p;
    p.type = v[0];
    p.cx = v[1]; p.cy = v[2]; p.cz = v[3];
    p.qx = v[4]; p.qy = v[5]; p.qz = v[6]; p.qw = v[7];
    p.a = v[8]; p.b = v[9]; p.c = v[10]; p.thick = v[11];
    x->parts->push_back(p);
}

static void fluid_compute_bodymake(t_fluid_compute* x, t_symbol*, long argc, t_atom* argv) {
    if (!x || !x->system || !x->parts) return;
    float v[5];
    if (!fluid_compute_numbers(argc, argv, v, 5) ||
        !x->system->add_body_parts(*x->parts, v[2], v[3], v[4], v[1], static_cast<int>(v[0])))
        object_error((t_object*)x, "fluid.compute: bodymake TAG RATIO X Y Z, after at least one bodypart");
    x->parts->clear();
}

static void fluid_compute_bodydrop(t_fluid_compute* x, t_atom_long tag) {
    if (x && x->system) x->system->remove_body(static_cast<int>(tag));
}

static void fluid_compute_poses(t_fluid_compute* x) {
    if (!x || !x->system) return;
    for (const auto& p : x->system->body_poses()) {
        t_atom a[9];
        atom_setlong(a, p.tag);
        atom_setlong(a + 8, 2);  // 2: fluid-only parts (type + 8) are accepted
        const float v[7] = {p.x, p.y, p.z, p.qx, p.qy, p.qz, p.qw};
        for (int i = 0; i < 7; ++i) atom_setfloat(a + 1 + i, v[i]);
        fluid_compute_status(x, "pose", 9, a);
    }
}

// well X Y Z STRENGTH RADIUS [SWIRL]  |  well off
static void fluid_compute_well(t_fluid_compute* x, t_symbol*, long argc, t_atom* argv) {
    if (!x || !x->system) return;
    float v[6] = {0, 0, 0, 0, 1, 0};
    if (!(argc == 1 && atom_gettype(argv) == A_SYM && atom_getsym(argv) == gensym("off")) &&
        !fluid_compute_numbers(argc, argv, v, argc == 5 ? 5 : 6)) {
        object_error((t_object*)x, "fluid.compute: well X Y Z STRENGTH RADIUS [SWIRL]  or  well off");
        return;
    }
    x->system->set_well({v[0], v[1], v[2]}, v[3], v[4], v[5]);
}

// terrain MATRIX X0 Z0 STEP  |  terrain off
// MATRIX: 2D, one plane, float32; cell (i, k) is the ground's height at (X0 + i STEP, Z0 + k STEP). It is copied.
static void fluid_compute_terrain(t_fluid_compute* x, t_symbol*, long argc, t_atom* argv) {
    if (!x || !x->system) return;
    if (argc == 1 && atom_gettype(argv) == A_SYM && atom_getsym(argv) == gensym("off")) {
        x->system->set_terrain(nullptr);
        return;
    }
    float v[3];
    if (argc != 4 || atom_gettype(argv) != A_SYM || !fluid_compute_numbers(3, argv + 1, v, 3)) {
        object_error((t_object*)x, "fluid.compute: terrain MATRIX X0 Z0 STEP  or  terrain off");
        return;
    }
    void* matrix = jit_object_findregistered(atom_getsym(argv));
    if (!matrix || !jit_object_method(matrix, _jit_sym_class_jit_matrix)) {
        object_error((t_object*)x, "fluid.compute: no jit.matrix named \"%s\"", atom_getsym(argv)->s_name);
        return;
    }
    const long saved_lock = (long)(t_ptr_int)jit_object_method(matrix, _jit_sym_lock, 1);
    t_jit_matrix_info info;
    char* data = nullptr;
    jit_object_method(matrix, _jit_sym_getinfo, &info);
    jit_object_method(matrix, _jit_sym_getdata, &data);
    auto t = std::make_shared<FluidTerrain>();
    if (data && info.type == _jit_sym_float32 && info.planecount == 1 && info.dimcount == 2 &&
        info.dim[0] <= kFluidTerrainMaxDim && info.dim[1] <= kFluidTerrainMaxDim) {
        t->nx = static_cast<int>(info.dim[0]); t->nz = static_cast<int>(info.dim[1]);
        t->x0 = v[0]; t->z0 = v[1]; t->step = v[2];
        t->height.reserve(static_cast<std::size_t>(t->nx) * t->nz);
        for (long k = 0; k < t->nz; ++k)
            for (long i = 0; i < t->nx; ++i) {
                float h;
                std::memcpy(&h, data + k * info.dimstride[1] + i * info.dimstride[0], sizeof h);
                t->height.push_back(h);
            }
    }
    jit_object_method(matrix, _jit_sym_lock, saved_lock);
    if (!x->system->set_terrain(t))
        object_error((t_object*)x, "fluid.compute: terrain needs a 2D one-plane float32 matrix (2 to %d a side, finite) and a step above 0",
                     static_cast<int>(kFluidTerrainMaxDim));
    fluid_compute_report_errors(x);
}

// pool X Z LEVEL: replaces the particles by still fluid filling the hollow around (X, Z) up to LEVEL.  |  pool off
// Status outlet: pool PARTICLES OVERFLOW (1 if the fluid would run over the edge of the terrain).
static void fluid_compute_pool(t_fluid_compute* x, t_symbol*, long argc, t_atom* argv) {
    if (!x || !x->system) return;
    if (argc == 1 && atom_gettype(argv) == A_SYM && atom_getsym(argv) == gensym("off")) {
        x->system->clear_pool();
        return;
    }
    float v[3];
    if (!fluid_compute_numbers(argc, argv, v, 3)) {
        object_error((t_object*)x, "fluid.compute: pool X Z LEVEL  or  pool off");
        return;
    }
    const auto fill = x->system->fill_pool(v[0], v[1], v[2]);
    if (!fill.particles)
        object_error((t_object*)x, "fluid.compute: no pool: needs a terrain with ground below that level at X Z, and at most a million particles");
    fluid_compute_report_errors(x);
    t_atom a[2];
    atom_setlong(a, static_cast<t_atom_long>(fill.particles));
    atom_setlong(a + 1, fill.overflow ? 1 : 0);
    fluid_compute_status(x, "pool", 2, a);
}

static void fluid_compute_apply_mesh(t_fluid_compute* x) {
    FluidMeshSpec spec = *x->mesh;
    if (!x->mesh_on) spec.max_triangles = 0;
    x->system->set_mesh(spec);
    fluid_compute_report_errors(x);
}

// mesh 0|1: builds the fluid's surface (on the GPU with backend gpu) and sends it from the rightmost outlet.
static void fluid_compute_mesh(t_fluid_compute* x, t_atom_long on) {
    if (!x || !x->system || !x->mesh) return;
    x->mesh_on = on ? 1 : 0;
    fluid_compute_apply_mesh(x);
}

// meshbox X0 Y0 Z0 CELL NX NY NZ [MAX_TRIANGLES]: where to look for the surface, and how finely.
static void fluid_compute_meshbox(t_fluid_compute* x, t_symbol*, long argc, t_atom* argv) {
    if (!x || !x->system || !x->mesh) return;
    float v[8];
    bool ok = (argc == 7 || argc == 8) && fluid_compute_numbers(argc, argv, v, argc) && v[3] > 0.0f;
    double points = 1.0;
    for (int a = 4; ok && a < 7; ++a) { ok = v[a] >= 2.0f && v[a] <= kFluidMeshMaxDim; points *= std::floor(v[a]); }
    if (ok && argc == 8) ok = v[7] >= 1.0f && v[7] <= kFluidMeshMaxTriangles;
    if (!ok || points > kFluidMeshMaxPoints) {
        object_error((t_object*)x, "fluid.compute: meshbox X0 Y0 Z0 CELL NX NY NZ [MAX_TRIANGLES] (2 to %d points a side, %d in all, %d triangles)",
                     static_cast<int>(kFluidMeshMaxDim), static_cast<int>(kFluidMeshMaxPoints), static_cast<int>(kFluidMeshMaxTriangles));
        return;
    }
    FluidMeshSpec& m = *x->mesh;
    m.x0 = v[0]; m.y0 = v[1]; m.z0 = v[2]; m.cell = v[3];
    m.nx = static_cast<int>(v[4]); m.ny = static_cast<int>(v[5]); m.nz = static_cast<int>(v[6]);
    if (argc == 8) m.max_triangles = static_cast<std::uint32_t>(v[7]);
    if (x->mesh_on) fluid_compute_apply_mesh(x);
}

// meshshape RADIUS ISO DROP: smoothing radius in particle spacings, level of the surface, size of lone drops.
static void fluid_compute_meshshape(t_fluid_compute* x, double radius, double iso, double drop) {
    if (!x || !x->system || !x->mesh) return;
    x->mesh->radius = static_cast<float>(radius); x->mesh->iso = static_cast<float>(iso); x->mesh->drop = static_cast<float>(drop);
    if (x->mesh_on) fluid_compute_apply_mesh(x);
}

// meshgrain AMOUNT LENGTH: lets the texture coordinate wander by AMOUNT (0 to 0.2) there and back within LENGTH.
static void fluid_compute_meshgrain(t_fluid_compute* x, double amount, double length) {
    if (!x || !x->system || !x->mesh) return;
    x->mesh->grain = static_cast<float>(amount); x->mesh->grain_length = static_cast<float>(length);
    if (x->mesh_on) fluid_compute_apply_mesh(x);
}

// glow G0 [G1 G2 G3]: light each fluid adds to its own surface (the mesh's vertex colour).
static void fluid_compute_glow(t_fluid_compute* x, t_symbol*, long argc, t_atom* argv) {
    if (!x || !x->system || !x->mesh) return;
    float v[4] = {0, 0, 0, 0};
    if (argc < 1 || argc > 4 || !fluid_compute_numbers(argc, argv, v, argc)) {
        object_error((t_object*)x, "fluid.compute: glow takes one to four numbers, one for each fluid");
        return;
    }
    for (int i = 0; i < 4; ++i) x->mesh->glow[i] = v[i];
    if (x->mesh_on) fluid_compute_apply_mesh(x);
}

// bench N: runs N steps, waiting for the GPU each time, and reports the mean as bench_ms. The mesh counts if it is on.
static void fluid_compute_bench(t_fluid_compute* x, t_atom_long steps) {
    if (!x || !x->system || !x->inst) return;
    const long n = static_cast<long>(std::clamp<t_atom_long>(steps, 1, 2000));
    x->system->positions();  // finish what is under way
    const auto start = std::chrono::steady_clock::now();
    for (long i = 0; i < n; ++i) {
        x->system->step(x->dt);
        if (x->mesh_on) x->system->download_mesh(x->inst->mesh_values, true);
        else x->system->positions();
    }
    const double ms = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - start).count() / n;
    fluid_compute_report_errors(x);
    fluid_compute_status_float(x, "bench_ms", ms);
}

static void fluid_compute_info(t_fluid_compute* x) {
    if (!x || !x->system) return;
    const FluidStepStats& st = x->system->stats();
    t_atom a;
    atom_setsym(&a, gensym(x->system->backend_name()));
    fluid_compute_status(x, "backend", 1, &a);
    atom_setlong(&a, static_cast<t_atom_long>(x->system->count()));
    fluid_compute_status(x, "particle_count", 1, &a);
    atom_setlong(&a, static_cast<t_atom_long>(x->system->object_count()));
    fluid_compute_status(x, "objects", 1, &a);
    atom_setlong(&a, static_cast<t_atom_long>(x->system->shape_count()));
    fluid_compute_status(x, "shapes", 1, &a);
    atom_setlong(&a, static_cast<t_atom_long>(x->system->body_count()));
    fluid_compute_status(x, "bodies", 1, &a);
    atom_setlong(&a, static_cast<t_atom_long>(st.substeps));
    fluid_compute_status(x, "substeps", 1, &a);
    fluid_compute_status_float(x, "max_speed", st.max_speed);
    fluid_compute_status_float(x, "density_ratio", st.mean_density_ratio);
    fluid_compute_status_float(x, "step_ms", st.step_ms);
    t_atom g[4];
    atom_setlong(g, x->grid_on);
    for (int a = 0; a < 3; ++a) atom_setlong(g + 1 + a, x->grid_dim[a]);
    fluid_compute_status(x, "grid", 4, g);
}
static void fluid_compute_assist(t_fluid_compute*, void* /*b*/, long m, long a, char* s) {
    if (m == ASSIST_INLET) {
        snprintf(s, 256, "bang/step, init, reset, gravity, dt, bounds, param, backend, matrix, instances, "
                         "objects, shapes, phases, phase, fill, assignshape, shape_scale, shape_offset, tilt, grid, gridsize, gridrange, body, clearbodies, terrain, pool, mesh, meshbox, meshshape, meshgrain, glow, bench, emit, info");
        return;
    }
    switch (a) {
        case 0: snprintf(s, 256, "jit_matrix: all particle positions"); break;
        case 1: snprintf(s, 256, "instance position (shape index first when shapes > 1)"); break;
        case 2: snprintf(s, 256, "instance rotate: degrees + axis (shape index first when shapes > 1)"); break;
        case 3: snprintf(s, 256, "instance scale (shape index first when shapes > 1)"); break;
        case 4: snprintf(s, 256, "jit_matrix: density field for jit.gl.isosurf (grid 1)"); break;
        case 6: snprintf(s, 256, "jit_matrix: surface triangles for jit.gl.mesh @draw_mode triangles (mesh 1)"); break;
        default: snprintf(s, 256, "status messages"); break;
    }
}
static void fluid_compute_free(t_fluid_compute* x) {
    if (!x) return;
    if (x->inst) {
        for (auto* v : {&x->inst->pos, &x->inst->rot, &x->inst->scl}) fluid_compute_free_owned(*v, 0);
        if (x->inst->grid.matrix) jit_object_free(x->inst->grid.matrix);
        if (x->inst->mesh.matrix) jit_object_free(x->inst->mesh.matrix);
        delete x->inst;
        x->inst = nullptr;
    }
    delete x->system;
    x->system = nullptr;
    delete x->parts;
    x->parts = nullptr;
    delete x->mesh;
    x->mesh = nullptr;
}

static void* fluid_compute_new(t_symbol*, long argc, t_atom* argv) {
    auto* x = static_cast<t_fluid_compute*>(object_alloc(fluid_compute_class));
    if (!x) return nullptr;
    x->system = nullptr;
    x->inst = nullptr;
    x->parts = nullptr;
    x->mesh = nullptr;
    x->mesh_on = 0;
    x->matrix_name = gensym("fluid_positions");
    x->instances_on = 1;
    x->grid_on = 0;
    x->grid_dim[0] = x->grid_dim[1] = x->grid_dim[2] = 32;
    x->dt = 1.0f / 120.0f;

    long count = 10000;
    if (argc > 0 && atom_gettype(argv) == A_LONG) count = atom_getlong(argv);
    if (argc > 1 && atom_gettype(argv + 1) == A_SYM) x->matrix_name = atom_getsym(argv + 1);
    if (x->matrix_name == gensym("none")) x->matrix_name = _jit_sym_nothing;
    count = std::clamp<long>(count, 1, 1000000);

    x->system = new (std::nothrow) ParticleSystem(static_cast<std::uint32_t>(count));
    x->inst = new (std::nothrow) InstanceOutputs();
    x->parts = new (std::nothrow) std::vector<FluidProp>();
    x->mesh = new (std::nothrow) FluidMeshSpec();
    if (x->mesh) x->mesh->max_triangles = 8000;
    if (!x->system || !x->inst || !x->parts || !x->mesh) {
        object_free(x);  // runs fluid_compute_free, which deletes whatever was allocated
        return nullptr;
    }

    // Max creates outlets right to left: the mesh is rightmost (so older patch cords keep their outlets), the particle matrix leftmost.
    x->mesh_out = outlet_new((t_object*)x, nullptr);
    x->status_out = outlet_new((t_object*)x, nullptr);
    x->grid_out = outlet_new((t_object*)x, nullptr);
    x->inst_scl_out = outlet_new((t_object*)x, nullptr);
    x->inst_rot_out = outlet_new((t_object*)x, nullptr);
    x->inst_pos_out = outlet_new((t_object*)x, nullptr);
    x->matrix_out = outlet_new((t_object*)x, nullptr);
    return x;
}

// The solver and its D3D11 context are single-threaded, but Max may deliver a
// message on the scheduler thread (Overdrive: metro, delay, MIDI) while the main
// thread is stepping. Every message therefore enters here and runs on the main
// thread; the typed handler is registered under the same name with a "_" prefix.
static void fluid_compute_entry(t_fluid_compute* x, t_symbol* s, long argc, t_atom* argv) {
    if (!x || !s) return;
    if (!systhread_ismainthread()) {
        defer_low(x, (method)fluid_compute_entry, s, static_cast<short>(argc), argv);
        return;
    }
    object_method_typed(x, gensym((std::string("_") + s->s_name).c_str()), argc, argv, nullptr);
}

template <typename... Types>
static void fluid_compute_add(t_class* c, method handler, const char* name, Types... types) {
    class_addmethod(c, (method)fluid_compute_entry, name, A_GIMME, 0);
    class_addmethod(c, handler, (std::string("_") + name).c_str(), types...);
}

C74_EXPORT void ext_main(void*) {
    t_class* c = class_new("fluid.compute",
        (method)fluid_compute_new, (method)fluid_compute_free,
        (long)sizeof(t_fluid_compute), nullptr, A_GIMME, 0);

    class_addmethod(c, (method)fluid_compute_assist, "assist", A_CANT, 0);
    fluid_compute_add(c, (method)fluid_compute_bang, "bang", 0);
    fluid_compute_add(c, (method)fluid_compute_step, "step", 0);
    fluid_compute_add(c, (method)fluid_compute_reset, "reset", 0);
    fluid_compute_add(c, (method)fluid_compute_init, "init", A_LONG, 0);
    fluid_compute_add(c, (method)fluid_compute_matrix, "matrix", A_SYM, 0);
    fluid_compute_add(c, (method)fluid_compute_dt, "dt", A_FLOAT, 0);
    fluid_compute_add(c, (method)fluid_compute_gravity, "gravity", A_FLOAT, A_FLOAT, A_FLOAT, 0);
    fluid_compute_add(c, (method)fluid_compute_bounds, "bounds", A_FLOAT, A_FLOAT, 0);
    fluid_compute_add(c, (method)fluid_compute_tilt, "tilt", A_FLOAT, A_FLOAT, A_DEFFLOAT, 0);
    fluid_compute_add(c, (method)fluid_compute_body, "body", A_GIMME, 0);
    fluid_compute_add(c, (method)fluid_compute_clearbodies, "clearbodies", 0);
    fluid_compute_add(c, (method)fluid_compute_grid, "grid", A_LONG, 0);
    fluid_compute_add(c, (method)fluid_compute_gridrange, "gridrange", A_FLOAT, A_FLOAT, 0);
    fluid_compute_add(c, (method)fluid_compute_gridsize, "gridsize", A_LONG, A_LONG, A_LONG, 0);
    fluid_compute_add(c, (method)fluid_compute_param, "param", A_SYM, A_FLOAT, 0);
    fluid_compute_add(c, (method)fluid_compute_backend, "backend", A_SYM, 0);
    fluid_compute_add(c, (method)fluid_compute_instances, "instances", A_LONG, 0);
    fluid_compute_add(c, (method)fluid_compute_objects, "objects", A_LONG, 0);
    fluid_compute_add(c, (method)fluid_compute_shapes, "shapes", A_LONG, 0);
    fluid_compute_add(c, (method)fluid_compute_phases, "phases", A_LONG, A_DEFLONG, 0);
    fluid_compute_add(c, (method)fluid_compute_phase, "phase", A_GIMME, 0);
    fluid_compute_add(c, (method)fluid_compute_fill, "fill", A_SYM, 0);
    fluid_compute_add(c, (method)fluid_compute_assignshape, "assignshape", A_LONG, A_LONG, 0);
    fluid_compute_add(c, (method)fluid_compute_shape_scale, "shape_scale", A_LONG, A_FLOAT, A_FLOAT, A_FLOAT, 0);
    fluid_compute_add(c, (method)fluid_compute_shape_offset, "shape_offset", A_LONG, A_FLOAT, A_FLOAT, A_FLOAT, 0);
    fluid_compute_add(c, (method)fluid_compute_emit, "emit", 0);
    fluid_compute_add(c, (method)fluid_compute_info, "info", 0);
    fluid_compute_add(c, (method)fluid_compute_stirrer, "stirrer", A_GIMME, 0);
    fluid_compute_add(c, (method)fluid_compute_pour, "pour", A_GIMME, 0);
    fluid_compute_add(c, (method)fluid_compute_ghost, "ghost", A_GIMME, 0);
    fluid_compute_add(c, (method)fluid_compute_well, "well", A_GIMME, 0);
    fluid_compute_add(c, (method)fluid_compute_prim, "prim", A_GIMME, 0);
    fluid_compute_add(c, (method)fluid_compute_bodypart, "bodypart", A_GIMME, 0);
    fluid_compute_add(c, (method)fluid_compute_bodymake, "bodymake", A_GIMME, 0);
    fluid_compute_add(c, (method)fluid_compute_bodydrop, "bodydrop", A_LONG, 0);
    fluid_compute_add(c, (method)fluid_compute_poses, "poses", 0);
    fluid_compute_add(c, (method)fluid_compute_terrain, "terrain", A_GIMME, 0);
    fluid_compute_add(c, (method)fluid_compute_pool, "pool", A_GIMME, 0);
    fluid_compute_add(c, (method)fluid_compute_mesh, "mesh", A_LONG, 0);
    fluid_compute_add(c, (method)fluid_compute_meshbox, "meshbox", A_GIMME, 0);
    fluid_compute_add(c, (method)fluid_compute_meshshape, "meshshape", A_FLOAT, A_FLOAT, A_FLOAT, 0);
    fluid_compute_add(c, (method)fluid_compute_meshgrain, "meshgrain", A_FLOAT, A_FLOAT, 0);
    fluid_compute_add(c, (method)fluid_compute_glow, "glow", A_GIMME, 0);
    fluid_compute_add(c, (method)fluid_compute_bench, "bench", A_LONG, 0);
    class_register(CLASS_BOX, c);
    fluid_compute_class = c;
}
