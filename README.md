# S1X Custom ImGui

S1X is a Luau immediate-mode UI runtime for Roblox executors. It pairs the Dear ImGui API with the S1X Roblox renderer, responsive layouts, touch input and on-demand extensions.

## Quick start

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

## S1X Demo

Run the complete showcase:

~~~lua
loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/simplexserver/S1X/main/Examples/ImGuiDemo.lua"
))()
~~~

The demo includes the core Dear ImGui reference window, S1X widgets, custom draw-list rendering, runtime statistics and the extension gallery.

## Core API

The full core is exposed through S1X.ImGui. The raw module table is available through S1X.Core, including vector constructors, flags, helpers and renderer interfaces.

S1X.LoadExtension loads additional modules when required:

~~~lua
local ImPlot = S1X.LoadExtension("ImPlot")
ImPlot.CreateContext()

local ImGuizmo = S1X.LoadExtension("ImGuizmo")
local ImNodes = S1X.LoadExtension("ImNodes")
ImNodes.CreateContext()
~~~

Available extensions include ImCurveEdit, ImGradient, MemoryEditor, TextEditor, ImGuizmo, ImNodes, ImPlot, ImPlot3D and ImSequencer. ImPlot and ImPlot3D demo modules are available separately.

## Repository layout

| Folder | Contents |
| --- | --- |
| ImGui | Complete editable core, Roblox renderer, adapter, build tools and extensions |
| Project | Full S1X projects, including Aim Lab |
| Examples | Interactive examples and the S1X showcase |
| dist | Compiled runtime bundles |
| docs | API and runtime documentation |

## Executor support

S1X is built for Roblox executor runtimes that provide game:HttpGet, loadstring and the Roblox EditableImage / Content.fromObject APIs. The loader uses CDN fallback and retries. When file APIs are available, it caches the runtime and extension source locally.

TextProxy = true enables native text input when an ImGui text field is active. It supports desktop and mobile keyboard input. The renderer handles mouse, keyboard and single-finger touch.

## Build

With the Luau CLI available, run:

~~~bash
python3 ImGui/Tools/build.py
~~~

The build produces dist/ImGui.lua. GitHub Actions also runs source compilation and the Roblox renderer smoke tests.

## Community

**[Join the S1X Discord](https://discord.gg/Kr2pvPfEUR)**

## Licensing

S1X source is distributed with its project license. Bundled components retain their applicable license notices in ImGui/Core/LICENSE.txt and beside extension sources.
