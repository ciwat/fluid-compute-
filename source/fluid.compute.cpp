#include "ext.h"
#include "ext_obex.h"
#include "jit.common.h"
#include "particle_system.h"

#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <new>
#include <string>
#include <cstdio>

typedef struct _fluid_compute {
    t_object ob;
    ParticleSystem* system;
    void* matrix_out;
    void* status_out;
    t_symbol* matrix_name;
    float dt;
} t_fluid_compute;

static t_class* fluid_compute_class = nullptr;

static void fluid_compute_status(t_fluid_compute* x, const char* selector,
                                 long argc = 0, t_atom* argv = nullptr) {
    if (x && x->status_out)
        outlet_anything(x->status_out, gensym(selector), argc, argv);
}

static bool fluid_compute_write_matrix(t_fluid_compute* x) {
    if (!x || !x->system || !x->matrix_name || x->matrix_name == _jit_sym_nothing) {
        object_error((t_object*)x, "fluid.compute: set a named output matrix first");
        return false;
    }

    void* matrix = jit_object_findregistered(x->matrix_name);
    if (!matrix || !jit_object_method(matrix, _jit_sym_class_jit_matrix)) {
        object_error((t_object*)x, "fluid.compute: named Jitter matrix not found");
        return false;
    }

    const long saved_lock = (long)jit_object_method(matrix, _jit_sym_lock, 1);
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
        object_error((t_object*)x,
            "fluid.compute: output matrix must be 3-plane float32 with dim[0]*dim[1] >= particle count");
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
    x->matrix_name = name;
    if (jit_object_findregistered(name)) fluid_compute_emit(x);  // quiet if not created yet
}
static void fluid_compute_dt(t_fluid_compute* x, double value) {
    if (x) x->dt = static_cast<float>(std::clamp(value, 0.0, 0.02));
}
static void fluid_compute_gravity(t_fluid_compute* x, double gx, double gy, double gz) {
    if (x && x->system)
        x->system->set_gravity(static_cast<float>(gx), static_cast<float>(gy), static_cast<float>(gz));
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
    if (jit_object_findregistered(x->matrix_name)) fluid_compute_emit(x);
}

static void fluid_compute_info(t_fluid_compute* x) {
    if (!x || !x->system) return;
    const FluidStepStats& st = x->system->stats();
    t_atom a;
    atom_setsym(&a, gensym(x->system->backend_name()));
    fluid_compute_status(x, "backend", 1, &a);
    atom_setlong(&a, static_cast<t_atom_long>(x->system->count()));
    fluid_compute_status(x, "particle_count", 1, &a);
    atom_setlong(&a, static_cast<t_atom_long>(st.substeps));
    fluid_compute_status(x, "substeps", 1, &a);
    fluid_compute_status_float(x, "max_speed", st.max_speed);
    fluid_compute_status_float(x, "density_ratio", st.mean_density_ratio);
    fluid_compute_status_float(x, "step_ms", st.step_ms);
}
static void fluid_compute_assist(t_fluid_compute*, void* /*b*/, long m, long, char* s) {
    if (m == ASSIST_INLET)
        snprintf(s, 256, "bang/step, init, reset, gravity, dt, bounds, param, backend, matrix, emit, info");
    else
        snprintf(s, 256, "jit_matrix output (left); status messages (right)");
}
static void fluid_compute_free(t_fluid_compute* x) {
    if (x && x->system) {
        delete x->system;
        x->system = nullptr;
    }
}

static void* fluid_compute_new(t_symbol*, long argc, t_atom* argv) {
    auto* x = static_cast<t_fluid_compute*>(object_alloc(fluid_compute_class));
    if (!x) return nullptr;
    x->system = nullptr;
    x->matrix_name = gensym("fluid_positions");
    x->dt = 1.0f / 120.0f;

    long count = 10000;
    if (argc > 0 && atom_gettype(argv) == A_LONG) count = atom_getlong(argv);
    if (argc > 1 && atom_gettype(argv + 1) == A_SYM) x->matrix_name = atom_getsym(argv + 1);
    count = std::clamp<long>(count, 1, 1000000);

    x->system = new (std::nothrow) ParticleSystem(static_cast<std::uint32_t>(count));
    if (!x->system) {
        object_free(x);
        return nullptr;
    }

    // Max creates outlets right-to-left: create status first so matrix is leftmost.
    x->status_out = outlet_new((t_object*)x, nullptr);
    x->matrix_out = outlet_new((t_object*)x, nullptr);
    return x;
}

C74_EXPORT void ext_main(void*) {
    t_class* c = class_new("fluid.compute",
        (method)fluid_compute_new, (method)fluid_compute_free,
        (long)sizeof(t_fluid_compute), nullptr, A_GIMME, 0);

    class_addmethod(c, (method)fluid_compute_assist, "assist", A_CANT, 0);
    class_addmethod(c, (method)fluid_compute_bang, "bang", 0);
    class_addmethod(c, (method)fluid_compute_step, "step", 0);
    class_addmethod(c, (method)fluid_compute_reset, "reset", 0);
    class_addmethod(c, (method)fluid_compute_init, "init", A_LONG, 0);
    class_addmethod(c, (method)fluid_compute_matrix, "matrix", A_SYM, 0);
    class_addmethod(c, (method)fluid_compute_dt, "dt", A_FLOAT, 0);
    class_addmethod(c, (method)fluid_compute_gravity, "gravity", A_FLOAT, A_FLOAT, A_FLOAT, 0);
    class_addmethod(c, (method)fluid_compute_bounds, "bounds", A_FLOAT, A_FLOAT, 0);
    class_addmethod(c, (method)fluid_compute_param, "param", A_SYM, A_FLOAT, 0);
    class_addmethod(c, (method)fluid_compute_backend, "backend", A_SYM, 0);
    class_addmethod(c, (method)fluid_compute_emit, "emit", 0);
    class_addmethod(c, (method)fluid_compute_info, "info", 0);
    class_register(CLASS_BOX, c);
    fluid_compute_class = c;
}
