cmake_minimum_required(VERSION 3.21)

project(S1XGLFWDemo LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 11)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

find_package(glfw3 CONFIG REQUIRED)
find_package(OpenGL REQUIRED)

set(S1X_NATIVE_ROOT ${CMAKE_CURRENT_LIST_DIR}/../..)

add_executable(s1x_glfw_demo
    main.cpp
    ${S1X_NATIVE_ROOT}/Core/imgui.cpp
    ${S1X_NATIVE_ROOT}/Core/imgui_draw.cpp
    ${S1X_NATIVE_ROOT}/Core/imgui_tables.cpp
    ${S1X_NATIVE_ROOT}/Core/imgui_widgets.cpp
    ${S1X_NATIVE_ROOT}/Core/imgui_demo.cpp
    ${S1X_NATIVE_ROOT}/backends/imgui_impl_glfw.cpp
    ${S1X_NATIVE_ROOT}/backends/imgui_impl_opengl3.cpp
)

target_include_directories(s1x_glfw_demo PRIVATE
    ${S1X_NATIVE_ROOT}/Core
    ${S1X_NATIVE_ROOT}/backends
)

if(TARGET glfw)
    target_link_libraries(s1x_glfw_demo PRIVATE glfw OpenGL::GL)
elseif(TARGET glfw3::glfw)
    target_link_libraries(s1x_glfw_demo PRIVATE glfw3::glfw OpenGL::GL)
else()
    message(FATAL_ERROR "A GLFW CMake target was not found")
endif()
