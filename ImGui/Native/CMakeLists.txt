cmake_minimum_required(VERSION 3.21)

project(S1XCustomImGui LANGUAGES CXX)

option(S1X_IMGUI_BUILD_DEMO "Compile the Dear ImGui demo window" ON)
option(S1X_IMGUI_BUILD_PLATFORM_BACKENDS "Build detected native platform backends" ON)
option(S1X_IMGUI_BUILD_SAMPLE_PANEL "Compile the S1X sample panel" OFF)

set(S1X_IMGUI_CORE
    Core/imgui.cpp
    Core/imgui_draw.cpp
    Core/imgui_tables.cpp
    Core/imgui_widgets.cpp
)

if(S1X_IMGUI_BUILD_DEMO)
    list(APPEND S1X_IMGUI_CORE Core/imgui_demo.cpp)
endif()

add_library(s1x_imgui STATIC ${S1X_IMGUI_CORE})

target_include_directories(s1x_imgui PUBLIC
    ${CMAKE_CURRENT_SOURCE_DIR}/Core
)

target_compile_features(s1x_imgui PUBLIC cxx_std_11)
set_target_properties(s1x_imgui PROPERTIES POSITION_INDEPENDENT_CODE ON)

if(S1X_IMGUI_BUILD_SAMPLE_PANEL)
    add_library(s1x_imgui_sample_panel OBJECT Examples/SamplePanel.cpp)
    target_link_libraries(s1x_imgui_sample_panel PUBLIC s1x_imgui)
endif()

if(S1X_IMGUI_BUILD_PLATFORM_BACKENDS AND ANDROID)
    add_library(s1x_imgui_android STATIC
        backends/imgui_impl_android.cpp
        backends/imgui_impl_opengl3.cpp
    )

    target_include_directories(s1x_imgui_android PUBLIC
        ${CMAKE_CURRENT_SOURCE_DIR}/Core
        ${CMAKE_CURRENT_SOURCE_DIR}/backends
    )

    target_compile_definitions(s1x_imgui_android PRIVATE IMGUI_IMPL_OPENGL_ES3)
    target_compile_features(s1x_imgui_android PUBLIC cxx_std_11)
    target_link_libraries(s1x_imgui_android PUBLIC s1x_imgui android EGL GLESv3 log)
endif()

if(S1X_IMGUI_BUILD_PLATFORM_BACKENDS AND APPLE)
    enable_language(OBJCXX)

    add_library(s1x_imgui_metal STATIC
        backends/imgui_impl_metal.mm
    )

    target_include_directories(s1x_imgui_metal PUBLIC
        ${CMAKE_CURRENT_SOURCE_DIR}/Core
        ${CMAKE_CURRENT_SOURCE_DIR}/backends
    )

    target_compile_features(s1x_imgui_metal PUBLIC cxx_std_11)
    target_link_libraries(s1x_imgui_metal PUBLIC
        s1x_imgui
        "-framework Metal"
        "-framework MetalKit"
        "-framework QuartzCore"
    )

    if(NOT IOS)
        add_library(s1x_imgui_macos STATIC
            backends/imgui_impl_osx.mm
        )

        target_include_directories(s1x_imgui_macos PUBLIC
            ${CMAKE_CURRENT_SOURCE_DIR}/Core
            ${CMAKE_CURRENT_SOURCE_DIR}/backends
        )

        target_link_libraries(s1x_imgui_macos PUBLIC
            s1x_imgui
            s1x_imgui_metal
            "-framework AppKit"
        )
    endif()
endif()

if(S1X_IMGUI_BUILD_PLATFORM_BACKENDS AND WIN32)
    add_library(s1x_imgui_win32_dx11 STATIC
        backends/imgui_impl_win32.cpp
        backends/imgui_impl_dx11.cpp
    )

    target_include_directories(s1x_imgui_win32_dx11 PUBLIC
        ${CMAKE_CURRENT_SOURCE_DIR}/Core
        ${CMAKE_CURRENT_SOURCE_DIR}/backends
    )

    target_link_libraries(s1x_imgui_win32_dx11 PUBLIC
        s1x_imgui
        d3d11
        dxgi
        d3dcompiler
    )
endif()

set(S1X_IMGUI_SOURCE_REVISION "v1.93.1")
