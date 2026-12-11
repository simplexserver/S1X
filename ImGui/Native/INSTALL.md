# Building with S1X Custom ImGui

S1X ships two source runtimes:

| Runtime | Language | Target |
| --- | --- | --- |
| Luau | Luau | Roblox executors and Roblox projects |
| Native | C++ | Android NDK, Windows, macOS, Linux, iOS and custom native hosts |

Choose the runtime that matches the host application. The native C++ source is not loaded through the Roblox loader.

## 1. Get the source

Clone the repository:

~~~bash
git clone https://github.com/simplexserver/S1X.git
~~~

The editable native implementation is in `ImGui/Native/`. It contains the C++ core, full demo, stb helpers, all native backends, optional TTF assets, standard-library helpers and CMake build.

## 2. Add S1X to a CMake project

~~~cmake
add_subdirectory(path/to/S1X/ImGui/Native)
target_link_libraries(MyApplication PRIVATE s1x_imgui)
~~~

The `s1x_imgui` target publishes the Core include directory. Include the API in your C++ source:

~~~cpp
#include "imgui.h"

void BuildPanel()
{
    static bool enabled = true;
    static float amount = 0.5f;

    ImGui::Begin("S1X Custom ImGui");
    ImGui::Text("Native UI");
    ImGui::Checkbox("Enabled", &enabled);
    ImGui::SliderFloat("Amount", &amount, 0.0f, 1.0f);
    ImGui::End();
}
~~~

The demo source is included by default. Call `ImGui::ShowDemoWindow()` from your frame callback to open the full API showcase.

## 3. Build the core by itself

From the repository root:

~~~bash
cmake -S ImGui/Native -B build/s1x-imgui -DCMAKE_BUILD_TYPE=Release
cmake --build build/s1x-imgui --config Release
~~~

This builds the portable core as a static library. The library is position-independent so it can also be linked into a host shared library.

## 4. Android NDK

The native package has an Android platform target using the Android input backend and OpenGL ES 3 renderer.

In your Android app's CMake project:

~~~cmake
add_subdirectory(path/to/S1X/ImGui/Native)
target_link_libraries(MyAndroidApp PRIVATE s1x_imgui_android)
~~~

Use an Android NDK toolchain through Gradle's `externalNativeBuild` or CMake directly. The app owns the EGL context and frame loop.

The frame sequence is:

~~~cpp
ImGui_ImplOpenGL3_NewFrame();
ImGui_ImplAndroid_NewFrame();
ImGui::NewFrame();

BuildPanel();

ImGui::Render();
ImGui_ImplOpenGL3_RenderDrawData(ImGui::GetDrawData());
~~~

Initialize once after the native window and graphics context exist:

~~~cpp
IMGUI_CHECKVERSION();
ImGui::CreateContext();
ImGui::StyleColorsDark();

ImGui_ImplAndroid_Init(window);
ImGui_ImplOpenGL3_Init("#version 300 es");
~~~

Call the matching shutdown functions before destroying the context or graphics resources.

Android's native backend reports pointer and key events. Your Activity or input layer must forward Unicode characters and request the soft keyboard when `ImGuiIO::WantTextInput` becomes true. The example under `Examples/Android/` shows the NativeActivity setup and keyboard bridge.

## 5. Apple platforms

The native package includes Metal and macOS platform backends.

For iOS, compile `backends/imgui_impl_metal.mm` with the native core and link Metal, MetalKit and QuartzCore. The application supplies UIKit touch, keyboard and text input events to ImGuiIO.

For macOS, use the Metal renderer with `imgui_impl_osx.mm` for AppKit input and window integration. The `s1x_imgui_metal` and `s1x_imgui_macos` targets are available from the native CMake project on Apple toolchains.

## 6. Windows and desktop

On Windows, CMake exposes `s1x_imgui_win32_dx11`. Other included options include DirectX 9/10/12, Vulkan, OpenGL, SDL2, SDL3, GLFW, WebGPU and Allegro.

A backend is selected for the host's window/input system and graphics API. Link only the backends used by your project and their required SDKs.

## 7. Shared libraries and panels

To compile a panel module as a shared library, link the native core into the host-facing target:

~~~cmake
add_library(MyPanel SHARED Panel.cpp)
target_link_libraries(MyPanel PRIVATE s1x_imgui)
~~~

macOS CMake builds a `.dylib` for a shared target; Android builds an ABI-specific `.so`. A static library can also be linked directly into an application or a signed framework.

The host application must provide the window, graphics context, input events and frame loop. S1X supplies the UI core and the renderer/platform backend source. A plugin library is loaded by its host's documented plugin interface; S1X does not inject into another process.

iOS applications should link their UI code into the signed app or framework target instead of relying on arbitrary runtime-loaded dylibs.

## 8. Port the UI to another host

A host integration has two parts:

1. A platform backend sends mouse, touch, keyboard, text and display-size events to `ImGuiIO`.
2. A renderer backend consumes `ImDrawData`, uploads the font atlas/textures and draws the command lists with the host graphics API.

The official backend sources in `backends/` are working references. For a new host, implement the same NewFrame, input-event and RenderDrawData lifecycle, then call the same `ImGui::` widgets from your application code.

The C++ and Luau APIs follow the same Dear ImGui design, but the language bindings differ. Native C++ uses references and pointer parameters; the Luau API returns updated values.

## Source layout

| Path | Contents |
| --- | --- |
| `Core/` | Native Dear ImGui C++ implementation and headers |
| `backends/` | Platform and renderer backends |
| `misc/cpp/` | Optional C++ string helpers |
| `Examples/` | S1X native panel and Android NativeActivity example |
| `CMakeLists.txt` | Core build and detected platform targets |
| `SOURCE.lock` | Pinned native source version |

The native core is pinned to Dear ImGui v1.93.1. Optional TTF files are in `misc/fonts/`; see `docs/FONTS.md` for loading them. The API and backend reference docs are in `docs/`. License notices are included in `Core/LICENSE.txt`.
