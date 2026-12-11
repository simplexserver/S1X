# S1X Custom ImGui

S1X is a multi-runtime immediate-mode UI framework built around the ImGui API. It ships a Roblox/Luau runtime and a native C++ source package for applications that need their own renderer and platform integration.

## Runtimes

| Runtime | Language | Target |
| --- | --- | --- |
| Roblox | Luau | Roblox executors and Roblox projects |
| Native | C++ | Android NDK, Windows, macOS, Linux, iOS and custom native hosts |

The runtimes are separate builds. The Luau adapter uses the S1X Roblox EditableImage renderer. The native package uses the C++ API and the platform backends selected by the host application.

## Roblox quick start

~~~lua
local S1X = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/simplexserver/S1X/main/loader.lua"
))()

local ui = S1X.Init({
    Docking = true,
    KeyboardNavigation = true,
    TextProxy = true,
    RenderScale = 1
})

local ImGui = S1X.ImGui
local value = 50

ui:Start(function()
    local open, visible = ImGui.Begin("S1X | First Window")

    if visible then
        ImGui.Text("S1X Custom ImGui")
        value = ImGui.SliderFloat("Value", value, 0, 100)
    end

    ImGui.End()
end)
~~~

## S1X Roblox Demo

~~~lua
loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/simplexserver/S1X/main/Examples/ImGuiDemo.lua"
))()
~~~

The showcase includes the full core widget demo, S1X widgets, custom draw-list rendering, runtime statistics and the extension gallery.

## Native C++ quick start

Clone the repository and add the native source tree to your CMake project:

~~~bash
git clone https://github.com/simplexserver/S1X.git
~~~

~~~cmake
add_subdirectory(path/to/S1X/ImGui/Native)
target_link_libraries(MyApplication PRIVATE s1x_imgui)
~~~

Include the native API with `#include "imgui.h"`. The C++ core, demo and platform backends are in [ImGui/Native](ImGui/Native). See [the native installation guide](ImGui/Native/INSTALL.md) for Android NDK, Metal, Windows, desktop, shared-library and custom-backend setup.

## Source layout

| Folder | Contents |
| --- | --- |
| ImGui/Core | Complete editable Luau core, demo, fonts, Roblox renderer and tests |
| ImGui/Adapter | S1X Luau lifecycle and extension loader |
| ImGui/Extensions | Optional Luau extension modules |
| ImGui/Native | Native C++ core, full official backend set, CMake and Android example |
| Roblox Projects | Complete Roblox/Luau interfaces |
| Examples | Roblox runtime demos and the S1X showcase |
| dist | Compiled Roblox runtime bundles |
| docs | API and runtime documentation |

## Extensions

The Luau runtime can load extensions on demand:

~~~lua
local ImPlot = S1X.LoadExtension("ImPlot")
ImPlot.CreateContext()

local ImNodes = S1X.LoadExtension("ImNodes")
ImNodes.CreateContext()
~~~

Available modules include ImCurveEdit, ImGradient, MemoryEditor, TextEditor, ImGuizmo, ImNodes, ImPlot, ImPlot3D and ImSequencer.

## Build

Build the Luau runtime:

~~~bash
python3 ImGui/Tools/build.py
~~~

Build the native C++ core:

~~~bash
cmake -S ImGui/Native -B build/s1x-imgui -DCMAKE_BUILD_TYPE=Release
cmake --build build/s1x-imgui --config Release
~~~

GitHub Actions compiles both runtimes and runs the Roblox renderer smoke tests.

## Community

**[Join the S1X Discord](https://discord.gg/Kr2pvPfEUR)**

## Licensing

S1X Custom ImGui is the project and distribution name. The Luau and native C++ source trees retain their applicable license notices in their source directories. Keep those notices when redistributing the bundled source or substantial portions of it.
