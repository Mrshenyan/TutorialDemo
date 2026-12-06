cmake_minimum_required(VERSION 3.5.0)
project(entry)

set(NATIVERENDER_ROOT_PATH ${CMAKE_CURRENT_SOURCE_DIR})

# ch52: plain NAPI module (add / reverseString / sumBuffer / heavyTask).
add_library(entry SHARED entry.cpp)
target_link_libraries(entry PUBLIC libace_napi.z.so)

# ch57: XComponent + EGL / OpenGL ES renderer. The .so is loaded two ways:
# `import ... from 'libglrender.so'` (NAPI methods) and by XComponent's
# libraryname (surface callbacks injected into exports under
# OH_NATIVE_XCOMPONENT_OBJ).
add_library(glrender SHARED glrender.cpp)
target_link_libraries(glrender PUBLIC
    libace_napi.z.so
    libace_ndk.z.so
    libEGL.so
    libGLESv3.so
    libhilog_ndk.z.so
)
