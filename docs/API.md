# S1X Custom ImGui API

S1X provides two implementations of the ImGui interface: a Luau runtime for Roblox and a native C++ distribution for custom applications.

## Luau runtime

~~~lua
local S1X = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/simplexserver/S1X/main/loader.lua"
))()

local ui = S1X.Init({
    Parent = nil,
    RenderScale = 1,
    RenderRate = 60,
    BusyRenderRate = 0,
    RedrawBudget = 0,
    Docking = true,
    KeyboardNavigation = true,
    TextProxy = true,
    MobileTextProxy = nil,
    AutoWindowLayout = true
})

local ImGui = S1X.ImGui
~~~

S1X.ImGui exposes the Luau ImGui API. S1X.Core exposes the complete Luau core module table, including vector constructors, flags, enums, helpers and the Roblox renderer.

Parent defaults to the local player's PlayerGui. RenderScale defaults to 1. TextProxy enables native text entry for active ImGui text fields. Automatic window layout centers and sizes the first window against the renderer display surface.

## Luau lifecycle

~~~lua
ui:Start(function()
    local open, visible = ImGui.Begin("S1X | Settings")
    if visible then
        ImGui.Text("Hello from S1X")
    end
    ImGui.End()
end)
~~~

| Method | Description |
| --- | --- |
| S1X.Init(options) | Creates the ImGui context and initializes the renderer. |
| ui:Start(callback) | Starts automatic frame rendering. |
| ui:Step(callback) | Draws one frame. |
| ui:Stop() | Disconnects automatic rendering. |
| ui:GetStats() | Returns renderer statistics. |
| ui:Destroy() | Releases the renderer and context. |

## Luau extensions

S1X.LoadExtension(name, ...) loads an extension module on demand and passes the S1X core table as its first argument.

| Name | Module |
| --- | --- |
| ImCurveEdit | Curve editor |
| ImGradient | Gradient editor |
| MemoryEditor | Hex and memory editor |
| TextEditor | Syntax-highlighting editor |
| ImGuizmo | 3D transform gizmos |
| ImNodes | Node editor |
| ImPlot | 2D plotting |
| ImPlotDemo | ImPlot demo module |
| ImPlot3D | 3D plotting |
| ImPlot3DDemo | ImPlot3D demo module |
| ImSequencer | Timeline and sequencer editor |

## Native C++ runtime

The native implementation is under `ImGui/Native`.

- Public API: `ImGui::`
- Core headers: `ImGui/Native/Core/imgui.h` and `imgui_internal.h`
- Full C++ demo: `ImGui::ShowDemoWindow()`
- Renderer/platform bindings: `ImGui/Native/backends/`
- Build: `add_subdirectory(path/to/S1X/ImGui/Native)`
- Core target: `s1x_imgui`

The native core is C++ and can be linked into Android NDK, Windows, macOS, Linux and other C++ hosts. CMake adds Android, Apple Metal/macOS and Windows DirectX 11 targets when those toolchains are selected. Other included backends can be added manually.

See [ImGui/Native/INSTALL.md](../ImGui/Native/INSTALL.md) for full installation steps, Android integration, shared-library builds and custom platform backend guidance.

The C++ and Luau APIs follow the same Dear ImGui design, but language bindings are different. C++ uses references and pointer parameters; Luau uses return values for edited inputs.

## Luau API reference

Use the raw API through S1X.ImGui. Common groups include:

- Windows and layout: Begin, End, BeginChild, EndChild, SameLine, Separator, Spacing
- Widgets: Button, Checkbox, RadioButton, SliderFloat, SliderInt, DragFloat, InputText, Combo, ColorEdit4
- Menus and popups: BeginMenuBar, BeginMenu, MenuItem, OpenPopup, BeginPopup, EndPopup
- Tables and tabs: BeginTable, TableNextRow, TableNextColumn, TableSetupColumn, BeginTabBar, BeginTabItem
- Drawing: GetWindowDrawList, GetForegroundDrawList, ImVec2, IM_COL32
- Debug tools: ShowDemoWindow, ShowMetricsWindow, ShowStyleEditor

The full interactive Luau reference is available through Examples/ImGuiDemo.lua and ImGui.ShowDemoWindow().
