# S1X Native C++ Runtime

This directory contains the native C++ Dear ImGui source package and platform bindings.

- Core contains the native C++ core, public API, internal API, demo and stb helpers.
- backends contains the complete platform and renderer backend set from the pinned source release.
- misc/cpp contains optional C++ standard-library helpers.
- Examples contains native integration samples.
- CMakeLists.txt builds the portable core and creates platform backend targets when the matching toolchain is active.

The native C++ API is used directly through ImGui::. It is separate from the Luau API under ImGui/Core and can be integrated into C++, Objective-C++, Android NDK and desktop applications.

Run the demo with ImGui::ShowDemoWindow().
