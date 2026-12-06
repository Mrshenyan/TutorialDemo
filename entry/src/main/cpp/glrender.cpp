// Chapter 57: XComponent + EGL / OpenGL ES renderer.
//
// Two ways into this .so:
//   1. XComponent({ libraryname: 'glrender' }) -> framework calls the NAPI
//      module Init once with `OH_NATIVE_XCOMPONENT_OBJ` injected in exports;
//      we unwrap it and register surface lifecycle callbacks.
//   2. `import glrender from 'libglrender.so'` -> same Init, no OBJ property,
//      exports the control methods (setSpeed / setColor / getStats).
//
// The render loop lives on its own std::thread. Rule: the EGLContext is bound
// (eglMakeCurrent) on that thread, so ALL GL calls happen there. NAPI methods
// only write atomic state; they never touch GL.
#include "napi/native_api.h"
#include "ace/xcomponent/native_interface_xcomponent.h"
#include <EGL/egl.h>
#include <GLES3/gl3.h>
#include <hilog/log.h>
#include <atomic>
#include <cmath>
#include <cstring>
#include <mutex>
#include <string>
#include <thread>
#include <unordered_map>
#include <vector>

#undef LOG_DOMAIN
#define LOG_DOMAIN 0x5727
#define LOGI(...) OH_LOG_Print(LOG_APP, LOG_INFO, LOG_DOMAIN, "ch57gl", __VA_ARGS__)
#define LOGE(...) OH_LOG_Print(LOG_APP, LOG_ERROR, LOG_DOMAIN, "ch57gl", __VA_ARGS__)

// ---------- shaders ----------
static const char *VERTEX_SHADER =
    "#version 300 es\n"
    "in vec2 aPosition;\n"
    "in vec3 aColor;\n"
    "uniform float uAngle;\n"
    "uniform float uAspect;\n"
    "out vec3 vColor;\n"
    "void main() {\n"
    "  float c = cos(uAngle), s = sin(uAngle);\n"
    "  mat2 rot = mat2(c, -s, s, c);\n"
    "  vec2 p = rot * aPosition;\n"
    "  p.x /= uAspect;\n"
    "  gl_Position = vec4(p, 0.0, 1.0);\n"
    "  vColor = aColor;\n"
    "}\n";

static const char *FRAGMENT_SHADER =
    "#version 300 es\n"
    "precision mediump float;\n"
    "in vec3 vColor;\n"
    "uniform float uTint;\n"
    "out vec4 fragColor;\n"
    "void main() {\n"
    "  fragColor = vec4(vColor * uTint, 1.0);\n"
    "}\n";

// Three vertices: x, y, r, g, b. A wide triangle with distinct corner colors.
static const GLfloat TRIANGLE[] = {
    -0.72f, -0.62f, 1.0f, 0.25f, 0.32f,
     0.72f, -0.62f, 0.25f, 0.62f, 1.0f,
     0.00f,  0.74f, 0.98f, 0.82f, 0.20f,
};

// ---------- per-instance state ----------
struct Renderer {
    std::string id;
    OH_NativeXComponent *component = nullptr;

    // Written from NAPI or touch callback, read on the render thread.
    std::atomic<bool> running{false};
    std::atomic<bool> renderRequested{false};
    std::atomic<float> speed{1.0f};
    std::atomic<float> tint{1.0f};
    std::atomic<uint64_t> frames{0};

    std::thread thread;
    std::mutex eglMutex;

    // EGL handles live only on the render thread.
    EGLDisplay display = EGL_NO_DISPLAY;
    EGLConfig config = nullptr;
    EGLSurface surface = EGL_NO_SURFACE;
    EGLContext context = EGL_NO_CONTEXT;
    // On x86_64 EGLNativeWindowType is an integer handle, not a pointer.
    EGLNativeWindowType window = 0;
    int width = 0;
    int height = 0;

    GLuint program = 0;
    GLuint vao = 0;
    GLuint vbo = 0;
    GLint angleLoc = -1;
    GLint aspectLoc = -1;
    GLint tintLoc = -1;
};

// ---------- GL helpers (render thread only) ----------
static GLuint compileShader(GLenum type, const char *src) {
    GLuint shader = glCreateShader(type);
    glShaderSource(shader, 1, &src, nullptr);
    glCompileShader(shader);
    GLint ok = 0;
    glGetShaderiv(shader, GL_COMPILE_STATUS, &ok);
    if (!ok) {
        char buf[512] = {0};
        glGetShaderInfoLog(shader, sizeof(buf), nullptr, buf);
        LOGE("shader compile failed: %{public}s", buf);
        glDeleteShader(shader);
        return 0;
    }
    return shader;
}

static GLuint createProgram() {
    GLuint vs = compileShader(GL_VERTEX_SHADER, VERTEX_SHADER);
    GLuint fs = compileShader(GL_FRAGMENT_SHADER, FRAGMENT_SHADER);
    if (vs == 0 || fs == 0) {
        return 0;
    }
    GLuint program = glCreateProgram();
    glAttachShader(program, vs);
    glAttachShader(program, fs);
    glLinkProgram(program);
    GLint ok = 0;
    glGetProgramiv(program, GL_LINK_STATUS, &ok);
    if (!ok) {
        char buf[512] = {0};
        glGetProgramInfoLog(program, sizeof(buf), nullptr, buf);
        LOGE("program link failed: %{public}s", buf);
        glDeleteProgram(program);
        program = 0;
    }
    glDeleteShader(vs);
    glDeleteShader(fs);
    return program;
}

static bool initEGL(Renderer *r) {
    const EGLint attribs[] = {
        EGL_SURFACE_TYPE, EGL_WINDOW_BIT,
        EGL_RED_SIZE, 8,
        EGL_GREEN_SIZE, 8,
        EGL_BLUE_SIZE, 8,
        EGL_ALPHA_SIZE, 8,
        EGL_RENDERABLE_TYPE, EGL_OPENGL_ES3_BIT,
        EGL_NONE
    };
    const EGLint ctxAttribs[] = {
        EGL_CONTEXT_CLIENT_VERSION, 3,
        EGL_NONE
    };

    r->display = eglGetDisplay(EGL_DEFAULT_DISPLAY);
    if (r->display == EGL_NO_DISPLAY) {
        LOGE("eglGetDisplay failed");
        return false;
    }
    EGLint major = 0, minor = 0;
    if (!eglInitialize(r->display, &major, &minor)) {
        LOGE("eglInitialize failed");
        return false;
    }
    EGLint numConfigs = 0;
    if (!eglChooseConfig(r->display, attribs, &r->config, 1, &numConfigs) || numConfigs == 0) {
        LOGE("eglChooseConfig failed, num=%{public}d", numConfigs);
        return false;
    }
    r->surface = eglCreateWindowSurface(r->display, r->config, r->window, nullptr);
    if (r->surface == EGL_NO_SURFACE) {
        LOGE("eglCreateWindowSurface failed, err=0x%{public}x", eglGetError());
        return false;
    }
    r->context = eglCreateContext(r->display, r->config, EGL_NO_CONTEXT, ctxAttribs);
    if (r->context == EGL_NO_CONTEXT) {
        LOGE("eglCreateContext failed, err=0x%{public}x", eglGetError());
        return false;
    }
    if (!eglMakeCurrent(r->display, r->surface, r->surface, r->context)) {
        LOGE("eglMakeCurrent failed, err=0x%{public}x", eglGetError());
        return false;
    }
    LOGI("EGL %{public}d.%{public}d ready, surface=%{public}dx%{public}d",
         major, minor, r->width, r->height);

    r->program = createProgram();
    if (r->program == 0) {
        return false;
    }
    r->angleLoc = glGetUniformLocation(r->program, "uAngle");
    r->aspectLoc = glGetUniformLocation(r->program, "uAspect");
    r->tintLoc = glGetUniformLocation(r->program, "uTint");

    glGenVertexArrays(1, &r->vao);
    glBindVertexArray(r->vao);
    glGenBuffers(1, &r->vbo);
    glBindBuffer(GL_ARRAY_BUFFER, r->vbo);
    glBufferData(GL_ARRAY_BUFFER, sizeof(TRIANGLE), TRIANGLE, GL_STATIC_DRAW);
    glEnableVertexAttribArray(0);
    glVertexAttribPointer(0, 2, GL_FLOAT, GL_FALSE, 5 * sizeof(GLfloat), (void *)0);
    glEnableVertexAttribArray(1);
    glVertexAttribPointer(1, 3, GL_FLOAT, GL_FALSE, 5 * sizeof(GLfloat),
                          (void *)(2 * sizeof(GLfloat)));
    glBindVertexArray(0);
    return true;
}

static void disposeEGL(Renderer *r) {
    if (r->program != 0) {
        glDeleteProgram(r->program);
        r->program = 0;
    }
    if (r->vbo != 0) {
        glDeleteBuffers(1, &r->vbo);
        r->vbo = 0;
    }
    if (r->vao != 0) {
        glDeleteVertexArrays(1, &r->vao);
        r->vao = 0;
    }
    if (r->display != EGL_NO_DISPLAY) {
        eglMakeCurrent(r->display, EGL_NO_SURFACE, EGL_NO_SURFACE, EGL_NO_CONTEXT);
        if (r->surface != EGL_NO_SURFACE) {
            eglDestroySurface(r->display, r->surface);
            r->surface = EGL_NO_SURFACE;
        }
        if (r->context != EGL_NO_CONTEXT) {
            eglDestroyContext(r->display, r->context);
            r->context = EGL_NO_CONTEXT;
        }
        eglTerminate(r->display);
        r->display = EGL_NO_DISPLAY;
    }
}

static void renderLoop(Renderer *r) {
    if (!initEGL(r)) {
        r->running = false;
        return;
    }
    float angle = 0.0f;
    while (r->running.load()) {
        float aspect = r->height > 0 ? (float)r->width / (float)r->height : 1.0f;
        glViewport(0, 0, r->width, r->height);
        glClearColor(0.055f, 0.067f, 0.11f, 1.0f);
        glClear(GL_COLOR_BUFFER_BIT);

        glUseProgram(r->program);
        glUniform1f(r->angleLoc, angle);
        glUniform1f(r->aspectLoc, aspect);
        glUniform1f(r->tintLoc, r->tint.load());
        glBindVertexArray(r->vao);
        glDrawArrays(GL_TRIANGLES, 0, 3);
        glBindVertexArray(0);
        eglSwapBuffers(r->display, r->surface);

        r->frames.fetch_add(1);
        angle += 0.016f * r->speed.load();
    }
    disposeEGL(r);
    LOGI("render loop stopped, frames=%{public}llu",
         (unsigned long long)r->frames.load());
}

// ---------- registry ----------
static std::mutex gMutex;
static std::unordered_map<std::string, Renderer *> gRenderers;

static Renderer *getRenderer(const std::string &id) {
    std::lock_guard<std::mutex> lock(gMutex);
    auto it = gRenderers.find(id);
    if (it != gRenderers.end()) {
        return it->second;
    }
    Renderer *r = new Renderer();
    r->id = id;
    gRenderers[id] = r;
    return r;
}

static void removeRenderer(const std::string &id) {
    std::lock_guard<std::mutex> lock(gMutex);
    auto it = gRenderers.find(id);
    if (it != gRenderers.end()) {
        delete it->second;
        gRenderers.erase(it);
    }
}

// ---------- XComponent callbacks ----------
static void onSurfaceCreated(OH_NativeXComponent *component, void *window) {
    char id[OH_XCOMPONENT_ID_LEN_MAX + 1] = {0};
    uint64_t idSize = OH_XCOMPONENT_ID_LEN_MAX + 1;
    if (OH_NativeXComponent_GetXComponentId(component, id, &idSize) !=
        OH_NATIVEXCOMPONENT_RESULT_SUCCESS) {
        LOGE("GetXComponentId failed");
        return;
    }
    Renderer *r = getRenderer(std::string(id));
    r->component = component;
    // reinterpret_cast works for both pointer (arm64) and integer (x86_64)
    // definitions of EGLNativeWindowType.
    r->window = reinterpret_cast<EGLNativeWindowType>(window);

    uint64_t w = 0, h = 0;
    OH_NativeXComponent_GetXComponentSize(component, window, &w, &h);
    r->width = w > 0 ? (int)w : 300;
    r->height = h > 0 ? (int)h : 300;
    LOGI("surface created: id=%{public}s, %{public}dx%{public}d", id, r->width, r->height);

    if (!r->running.load()) {
        r->running = true;
        r->thread = std::thread(renderLoop, r);
    }
}

static void onSurfaceChanged(OH_NativeXComponent *component, void *window) {
    char id[OH_XCOMPONENT_ID_LEN_MAX + 1] = {0};
    uint64_t idSize = OH_XCOMPONENT_ID_LEN_MAX + 1;
    if (OH_NativeXComponent_GetXComponentId(component, id, &idSize) !=
        OH_NATIVEXCOMPONENT_RESULT_SUCCESS) {
        return;
    }
    Renderer *r = getRenderer(std::string(id));
    uint64_t w = 0, h = 0;
    OH_NativeXComponent_GetXComponentSize(component, window, &w, &h);
    {
        std::lock_guard<std::mutex> lock(r->eglMutex);
        r->width = w > 0 ? (int)w : r->width;
        r->height = h > 0 ? (int)h : r->height;
    }
    LOGI("surface changed: %{public}dx%{public}d", r->width, r->height);
}

static void onSurfaceDestroyed(OH_NativeXComponent *component, void *window) {
    char id[OH_XCOMPONENT_ID_LEN_MAX + 1] = {0};
    uint64_t idSize = OH_XCOMPONENT_ID_LEN_MAX + 1;
    if (OH_NativeXComponent_GetXComponentId(component, id, &idSize) !=
        OH_NATIVEXCOMPONENT_RESULT_SUCCESS) {
        return;
    }
    std::string key(id);
    Renderer *r = getRenderer(key);
    if (r->running.load()) {
        r->running = false;
        if (r->thread.joinable()) {
            r->thread.join();
        }
    }
    removeRenderer(key);
    LOGI("surface destroyed: %{public}s", id);
}

static void onTouch(OH_NativeXComponent *component, void *window) {
    char id[OH_XCOMPONENT_ID_LEN_MAX + 1] = {0};
    uint64_t idSize = OH_XCOMPONENT_ID_LEN_MAX + 1;
    if (OH_NativeXComponent_GetXComponentId(component, id, &idSize) !=
        OH_NATIVEXCOMPONENT_RESULT_SUCCESS) {
        return;
    }
    Renderer *r = getRenderer(std::string(id));
    OH_NativeXComponent_TouchEvent event;
    if (OH_NativeXComponent_GetTouchEvent(component, window, &event) !=
        OH_NATIVEXCOMPONENT_RESULT_SUCCESS) {
        return;
    }
    if (event.type == OH_NativeXComponent_TouchEventType::OH_NATIVEXCOMPONENT_UP) {
        // Tap cycles the tint: 1.0 -> 0.55 -> 1.0 ...
        float t = r->tint.load();
        r->tint.store(t > 0.8f ? 0.55f : 1.0f);
        LOGI("tap -> tint=%{public}.2f", r->tint.load());
    }
}

static OH_NativeXComponent_Callback gCallbacks = {
    onSurfaceCreated,
    onSurfaceChanged,
    onSurfaceDestroyed,
    onTouch,
};

// ---------- NAPI methods ----------
static Renderer *rendererFromThis(napi_env env, napi_callback_info info) {
    napi_value thisArg;
    if (napi_get_cb_info(env, info, nullptr, nullptr, &thisArg, nullptr) != napi_ok) {
        return nullptr;
    }
    napi_value xcObj;
    if (napi_get_named_property(env, thisArg, OH_NATIVE_XCOMPONENT_OBJ, &xcObj) != napi_ok) {
        return nullptr;
    }
    OH_NativeXComponent *component = nullptr;
    if (napi_unwrap(env, xcObj, reinterpret_cast<void **>(&component)) != napi_ok) {
        return nullptr;
    }
    char id[OH_XCOMPONENT_ID_LEN_MAX + 1] = {0};
    uint64_t idSize = OH_XCOMPONENT_ID_LEN_MAX + 1;
    if (OH_NativeXComponent_GetXComponentId(component, id, &idSize) !=
        OH_NATIVEXCOMPONENT_RESULT_SUCCESS) {
        return nullptr;
    }
    return getRenderer(std::string(id));
}

static napi_value setSpeed(napi_env env, napi_callback_info info) {
    size_t argc = 1;
    napi_value args[1] = {nullptr};
    napi_get_cb_info(env, info, &argc, args, nullptr, nullptr);
    double v = 1.0;
    napi_get_value_double(env, args[0], &v);
    Renderer *r = rendererFromThis(env, info);
    if (r != nullptr) {
        r->speed.store((float)v);
    }
    return nullptr;
}

static napi_value setColor(napi_env env, napi_callback_info info) {
    size_t argc = 1;
    napi_value args[1] = {nullptr};
    napi_get_cb_info(env, info, &argc, args, nullptr, nullptr);
    double v = 1.0;
    napi_get_value_double(env, args[0], &v);
    Renderer *r = rendererFromThis(env, info);
    if (r != nullptr) {
        r->tint.store((float)(v / 255.0));
    }
    return nullptr;
}

static napi_value getStats(napi_env env, napi_callback_info info) {
    Renderer *r = rendererFromThis(env, info);
    uint64_t frames = r == nullptr ? 0 : r->frames.load();
    napi_value result;
    napi_create_object(env, &result);
    napi_value framesValue;
    napi_create_double(env, (double)frames, &framesValue);
    napi_set_named_property(env, result, "frames", framesValue);
    napi_value widthValue;
    napi_create_double(env, r == nullptr ? 0 : r->width, &widthValue);
    napi_set_named_property(env, result, "width", widthValue);
    napi_value heightValue;
    napi_create_double(env, r == nullptr ? 0 : r->height, &heightValue);
    napi_set_named_property(env, result, "height", heightValue);
    return result;
}

// Also export module-level helpers that work without XComponent this-binding,
// used by the perf page to read global counters.
static napi_value moduleGetStats(napi_env env, napi_callback_info info) {
    uint64_t total = 0;
    {
        std::lock_guard<std::mutex> lock(gMutex);
        for (auto &kv : gRenderers) {
            total += kv.second->frames.load();
        }
    }
    napi_value result;
    napi_create_object(env, &result);
    napi_value value;
    napi_create_double(env, (double)total, &value);
    napi_set_named_property(env, result, "totalFrames", value);
    return result;
}

// ---------- module init ----------
// The framework calls Init with `OH_NATIVE_XCOMPONENT_OBJ` on exports when
// loading via XComponent(libraryname). Plain `import` calls it without that
// property. One Init serves both cases.
static void exportXComponentMethods(napi_env env, napi_value exports) {
    napi_property_descriptor desc[] = {
        {"setSpeed", nullptr, setSpeed, nullptr, nullptr, nullptr, napi_default, nullptr},
        {"setColor", nullptr, setColor, nullptr, nullptr, nullptr, napi_default, nullptr},
        {"getStats", nullptr, getStats, nullptr, nullptr, nullptr, napi_default, nullptr},
    };
    napi_define_properties(env, exports, sizeof(desc) / sizeof(desc[0]), desc);
}

static napi_value Init(napi_env env, napi_value exports) {
    napi_value xcObj;
    if (napi_get_named_property(env, exports, OH_NATIVE_XCOMPONENT_OBJ, &xcObj) == napi_ok &&
        xcObj != nullptr) {
        OH_NativeXComponent *component = nullptr;
        if (napi_unwrap(env, xcObj, reinterpret_cast<void **>(&component)) == napi_ok &&
            component != nullptr) {
            OH_NativeXComponent_RegisterCallback(component, &gCallbacks);
            LOGI("XComponent callbacks registered via libraryname");
        }
    }

    napi_property_descriptor moduleDesc[] = {
        {"getGlobalStats", nullptr, moduleGetStats, nullptr, nullptr, nullptr, napi_default, nullptr},
    };
    napi_define_properties(env, exports, sizeof(moduleDesc) / sizeof(moduleDesc[0]), moduleDesc);
    exportXComponentMethods(env, exports);
    return exports;
}

EXTERN_C_START
static napi_module glrenderModule = {
    .nm_version = 1,
    .nm_flags = 0,
    .nm_filename = nullptr,
    .nm_register_func = Init,
    .nm_modname = "glrender",
    .nm_priv = nullptr,
    .reserved = {0},
};

extern "C" __attribute__((constructor)) void RegisterGlrenderModule(void) {
    napi_module_register(&glrenderModule);
}
EXTERN_C_END
