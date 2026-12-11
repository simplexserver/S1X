# GLFW + OpenGL 3

A native desktop example using GLFW for window/input handling and OpenGL 3 for rendering.

## Requirements

- CMake 3.21 or later
- C++11 compiler
- GLFW 3 development package with its CMake config
- OpenGL development libraries

## Build

~~~bash
cmake -S ImGui/Native/Examples/GLFW -B build/s1x-glfw
cmake --build build/s1x-glfw --config Release
~~~

Run the generated `s1x_glfw_demo` executable. It opens the full native ImGui demo and an example application window.
