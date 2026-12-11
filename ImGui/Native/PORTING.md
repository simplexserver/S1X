# Porting S1X Custom ImGui to Another Host

The native C++ core is independent of a window system and graphics API. A host integration supplies a platform backend and a renderer backend, then calls the ImGui API from its own UI code.

## Runtime layers

| Layer | Responsibility |
| --- | --- |
| Core | Widgets, layout, navigation, tables, drawing commands and state |
| Platform backend | Window lifecycle, display size, timing, keyboard, pointer, touch, text input and clipboard |
| Renderer backend | Font atlas and texture upload, vertex/index buffers, clip rectangles and draw calls |
| Application | Creates the context, owns the event/render loop and declares the UI every frame |

The platform and renderer are independent. A renderer can be paired with different window/input systems.

## Frame lifecycle

Create the context once:

~~~cpp
IMGUI_CHECKVERSION();
ImGui::CreateContext();
ImGui::StyleColorsDark();
~~~

Initialize the host platform and renderer backends after the window and graphics context exist.

For each frame:

~~~cpp
PlatformNewFrame();
RendererNewFrame();
ImGui::NewFrame();

BuildPanel();

ImGui::Render();
RendererRenderDrawData(ImGui::GetDrawData());
~~~

On shutdown, release renderer resources, platform resources and the ImGui context in that order.

## Platform backend

A platform backend should update:

- `io.DisplaySize` and `io.DisplayFramebufferScale`
- `io.DeltaTime`
- Mouse position, button state, wheel and pointer source
- Key down/up and modifier state
- UTF-8 text input and text composition where the host supports it
- Clipboard callbacks and cursor state when available
- Gamepad inputs when required

Use the event APIs on `ImGuiIO` rather than writing widget state directly. Touch input should identify its source and map to pointer events. Text entry is separate from key events; forward committed Unicode text through `AddInputCharactersUTF8`.

## Renderer backend

A renderer backend consumes `ImDrawData` after `ImGui::Render()`.

It should:

1. Create or update a GPU texture for the font atlas.
2. Support application textures through `ImTextureID`.
3. Upload command-list vertex and index buffers.
4. Apply each command's clip rectangle using framebuffer coordinates.
5. Submit indexed triangles with the command texture.
6. Handle device/context loss and recreate GPU resources when required.

The renderer must preserve draw-command order. Custom callbacks in draw lists need their documented callback handling.

## Existing backend combinations

| Host | Platform backend | Renderer backend |
| --- | --- | --- |
| Android NativeActivity | imgui_impl_android | imgui_impl_opengl3 |
| macOS | imgui_impl_osx | imgui_impl_metal |
| iOS | Host UIKit event bridge | imgui_impl_metal |
| Windows | imgui_impl_win32 | imgui_impl_dx11 |
| Desktop | imgui_impl_glfw | imgui_impl_opengl3 |
| SDL desktop | imgui_impl_sdl3 | OpenGL3, Vulkan, SDL GPU or SDL renderer |
| Vulkan host | Host input backend | imgui_impl_vulkan |
| WebGPU host | Host input backend | imgui_impl_wgpu |

The complete backend sources are in `backends/`.

## Binding another language

The native public API is C++. A new language binding can:

- call the C++ API through that language's supported FFI/C++ interop, or
- provide a small `extern "C"` facade with opaque context handles and plain C types.

Keep the binding thin. Let Dear ImGui own widget behavior and state, and let the host backend own platform input and drawing. The existing Luau implementation is a separate port with Luau-native value and callback conventions; it is not a binary binding to the C++ runtime.

## Custom backend checklist

- Create and destroy all backend resources with the graphics device.
- Set display dimensions and framebuffer scale correctly.
- Keep frame timing valid when the app pauses or resumes.
- Forward pointer, keyboard, modifier and text events.
- Trigger native text input when `io.WantTextInput` requests it.
- Upload font atlas changes and support user textures.
- Respect clip rectangles, index offsets and vertex offsets.
- Test window resize, DPI changes, touch and device/context loss.
