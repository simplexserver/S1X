# S1X Native C++ Runtime

This directory contains the native C++ source distribution and platform backend collection.

- Core contains the native Dear ImGui core, public/internal headers, full demo and stb helpers.
- backends contains all 55 platform and renderer source files from the pinned release.
- misc/cpp contains optional C++ standard-library helpers.
- misc/fonts contains optional font assets and the font conversion utility.
- docs contains the native API, backend, font and integration reference material.
- Examples contains Android NativeActivity and GLFW desktop applications plus a sample panel.
- CMakeLists.txt builds the portable core and creates platform targets when the matching toolchain is active.
- INSTALL.md covers native installation, CMake, Android NDK, Metal, Windows, desktop and shared libraries.
- PORTING.md describes the platform/renderer contracts for custom hosts and language bindings.
- SOURCE.lock pins the source revision.

The native API is exposed through ImGui::. The Luau API under ImGui/Core is a separate runtime.

Build the C++ core:

~~~bash
cmake -S ImGui/Native -B build/s1x-imgui -DCMAKE_BUILD_TYPE=Release
cmake --build build/s1x-imgui --config Release
~~~

The native demo is compiled by default. Call ImGui::ShowDemoWindow() from an active frame.

Optional TTF assets are in misc/fonts. See docs/FONTS.md for font atlas setup and memory-loaded fonts.
