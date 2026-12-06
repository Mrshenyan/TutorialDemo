// Chapter 52: first NAPI module of the tutorial series.
//
// Four exports, one per demo page:
//   add(a, b)            -> number      (§A: basic round trip)
//   reverseString(s)     -> string      (§A: UTF-8 in/out)
//   sumBuffer(buf)       -> number      (§C: typed-array bulk sum, perf demo)
//   heavyTask(ms)        -> Promise<number>  (§B: AsyncWork, UI stays responsive)
//
// Everything is plain NAPI: no C++ templates, no helper libs — the article
// walks through these functions line by line.
#include "napi/native_api.h"
#include <string>
#include <thread>
#include <chrono>

// ---------- §A: add two numbers ----------
static napi_value Add(napi_env env, napi_callback_info info) {
    size_t argc = 2;
    napi_value args[2] = {nullptr};
    napi_get_cb_info(env, info, &argc, args, nullptr, nullptr);

    double a = 0;
    double b = 0;
    napi_get_value_double(env, args[0], &a);
    napi_get_value_double(env, args[1], &b);

    napi_value result;
    napi_create_double(env, a + b, &result);
    return result;
}

// ---------- §A: reverse a UTF-8 string ----------
static napi_value ReverseString(napi_env env, napi_callback_info info) {
    size_t argc = 1;
    napi_value args[1] = {nullptr};
    napi_get_cb_info(env, info, &argc, args, nullptr, nullptr);

    // Two-step read: first call yields the byte length, second fills the buffer.
    size_t len = 0;
    napi_get_value_string_utf8(env, args[0], nullptr, 0, &len);
    std::string str(len + 1, '\0');
    napi_get_value_string_utf8(env, args[0], &str[0], len + 1, &len);
    str.resize(len);

    // Reverse by code point is overkill here; the demo text is ASCII + we only
    // flip bytes so the article can keep the C++ short and readable.
    std::string reversed(str.rbegin(), str.rend());

    napi_value result;
    napi_create_string_utf8(env, reversed.c_str(), reversed.size(), &result);
    return result;
}

// ---------- §C: sum a Float64Array buffer ----------
static napi_value SumBuffer(napi_env env, napi_callback_info info) {
    size_t argc = 1;
    napi_value args[1] = {nullptr};
    napi_get_cb_info(env, info, &argc, args, nullptr, nullptr);

    // Unwrap the ArrayBuffer -> TypedArray view -> raw pointer + length.
    void *data = nullptr;
    size_t byteLen = 0;
    napi_get_arraybuffer_info(env, args[0], &data, &byteLen);

    const double *numbers = static_cast<const double *>(data);
    size_t count = byteLen / sizeof(double);

    double sum = 0;
    for (size_t i = 0; i < count; i++) {
        sum += numbers[i];
    }

    napi_value result;
    napi_create_double(env, sum, &result);
    return result;
}

// ---------- §B: AsyncWork — heavy task on a worker thread ----------
struct HeavyTaskContext {
    napi_async_work work = nullptr;
    napi_deferred deferred = nullptr;
    int sleepMs = 0;
    double elapsedMs = 0;
    std::string error;
};

// Runs on a worker thread: never touch JS values (napi_create_*) here.
static void HeavyTaskExecute(napi_env env, void *rawData) {
    HeavyTaskContext *ctx = static_cast<HeavyTaskContext *>(rawData);
    auto t0 = std::chrono::steady_clock::now();
    std::this_thread::sleep_for(std::chrono::milliseconds(ctx->sleepMs));
    ctx->elapsedMs = std::chrono::duration<double, std::milli>(
        std::chrono::steady_clock::now() - t0).count();
}

// Runs back on the JS thread: safe to create/resolve JS values here.
static void HeavyTaskComplete(napi_env env, napi_status status, void *rawData) {
    HeavyTaskContext *ctx = static_cast<HeavyTaskContext *>(rawData);
    napi_value elapsed;
    napi_create_double(env, ctx->elapsedMs, &elapsed);
    napi_resolve_deferred(env, ctx->deferred, elapsed);
    napi_delete_async_work(env, ctx->work);
    delete ctx;
}

static napi_value HeavyTask(napi_env env, napi_callback_info info) {
    size_t argc = 1;
    napi_value args[1] = {nullptr};
    napi_get_cb_info(env, info, &argc, args, nullptr, nullptr);
    int sleepMs = 0;
    napi_get_value_int32(env, args[0], &sleepMs);

    // Promise boilerplate: create -> keep the deferred -> queue the async work.
    napi_value resourceName;
    napi_create_string_utf8(env, "heavyTask", NAPI_AUTO_LENGTH, &resourceName);
    napi_deferred deferred;
    napi_value promise;
    napi_create_promise(env, &deferred, &promise);

    HeavyTaskContext *ctx = new HeavyTaskContext();
    ctx->sleepMs = sleepMs;
    ctx->deferred = deferred;
    napi_create_async_work(env, nullptr, resourceName,
                           HeavyTaskExecute, HeavyTaskComplete, ctx, &ctx->work);
    napi_queue_async_work(env, ctx->work);
    return promise;
}

// ---------- module registration ----------
EXTERN_C_START
static napi_value Init(napi_env env, napi_value exports) {
    napi_property_descriptor desc[] = {
        {"add", nullptr, Add, nullptr, nullptr, nullptr, napi_default, nullptr},
        {"reverseString", nullptr, ReverseString, nullptr, nullptr, nullptr, napi_default, nullptr},
        {"sumBuffer", nullptr, SumBuffer, nullptr, nullptr, nullptr, napi_default, nullptr},
        {"heavyTask", nullptr, HeavyTask, nullptr, nullptr, nullptr, napi_default, nullptr},
    };
    napi_define_properties(env, exports, sizeof(desc) / sizeof(desc[0]), desc);
    return exports;
}
EXTERN_C_END

// nm_modname "entry" is what maps this .so to `import x from 'libentry.so'`.
static napi_module ch52Module = {
    .nm_version = 1,
    .nm_flags = 0,
    .nm_filename = nullptr,
    .nm_register_func = Init,
    .nm_modname = "entry",
    .nm_priv = nullptr,
    .reserved = {0},
};

extern "C" __attribute__((constructor)) void RegisterCh52Module(void) {
    napi_module_register(&ch52Module);
}
