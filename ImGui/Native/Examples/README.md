# Native C++ Integration

S1X Custom ImGui includes the native C++ source tree and official platform backends pinned to v1.93.1.

Read [INSTALL.md](INSTALL.md) for CMake, Android NDK, Apple Metal, Windows, desktop and shared-library integration.

The complete native demo API is compiled into the core by default. Use `ImGui::ShowDemoWindow()` in an active frame to browse the native widget reference.

The core target is named `s1x_imgui`. Platform targets are added when the matching toolchain is detected:

- Android: `s1x_imgui_android`
- Apple Metal: `s1x_imgui_metal`
- macOS AppKit: `s1x_imgui_macos`
- Windows DirectX 11: `s1x_imgui_win32_dx11`

Other backends remain available under `backends/` for manual integration.
