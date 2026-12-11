cmake_minimum_required(VERSION 3.21)

project(S1XAndroidDemo LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 11)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

set(S1X_NATIVE_ROOT ${CMAKE_CURRENT_LIST_DIR}/../..)
set(S1X_ANDROID_GLUE ${CMAKE_ANDROID_NDK}/sources/android/native_app_glue/android_native_app_glue.c)

add_library(s1x_android_demo SHARED
    main.cpp
    ${S1X_NATIVE_ROOT}/Core/imgui.cpp
    ${S1X_NATIVE_ROOT}/Core/imgui_draw.cpp
    ${S1X_NATIVE_ROOT}/Core/imgui_tables.cpp
    ${S1X_NATIVE_ROOT}/Core/imgui_widgets.cpp
    ${S1X_NATIVE_ROOT}/Core/imgui_demo.cpp
    ${S1X_NATIVE_ROOT}/backends/imgui_impl_android.cpp
    ${S1X_NATIVE_ROOT}/backends/imgui_impl_opengl3.cpp
    ${S1X_ANDROID_GLUE}
)

target_compile_definitions(s1x_android_demo PRIVATE IMGUI_IMPL_OPENGL_ES3)

target_include_directories(s1x_android_demo PRIVATE
    ${S1X_NATIVE_ROOT}/Core
    ${S1X_NATIVE_ROOT}/backends
    ${CMAKE_ANDROID_NDK}/sources/android/native_app_glue
)

target_link_options(s1x_android_demo PRIVATE "-u" "ANativeActivity_onCreate")
target_link_libraries(s1x_android_demo PRIVATE android EGL GLESv3 log)
