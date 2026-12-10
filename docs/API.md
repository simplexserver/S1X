# S1X Custom ImGui API

S1X exposes the full public Dear ImGui Luau API through a Roblox renderer and lifecycle adapter.

## Initialize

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

S1X.ImGui exposes the Dear ImGui API. S1X.Core exposes the complete core module table, including ImVec2, ImVec4, flags, enums, helpers and the Roblox renderer.

Parent defaults to the local player's PlayerGui. RenderScale defaults to 1. Renderer options are forwarded to the Roblox backend.

TextProxy = true enables native text entry for active ImGui text fields on desktop and mobile. MobileTextProxy can override this setting on touch devices.

Automatic window layout is enabled by default. The first window is centered and sized from the renderer's display surface. Set AutoWindowLayout = false to handle its initial position and size yourself.

## Lifecycle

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

## Extensions

S1X.LoadExtension(name, ...) fetches and initializes an extension module with the S1X core table as its first argument. Modules are cached when executor file APIs are available.

| Name | Module |
| --- | --- |
| ImCurveEdit | Curve editor |
| ImGradient | Gradient editor |
| MemoryEditor | Hex and memory editor |
| TextEditor | Syntax-highlighting text editor |
| ImGuizmo | 3D transform gizmos |
| ImNodes | Node editor |
| ImPlot | 2D plotting |
| ImPlotDemo | ImPlot demo module; pass the ImPlot module as the second argument |
| ImPlot3D | 3D plotting |
| ImPlot3DDemo | ImPlot3D demo module; pass the ImPlot3D module as the second argument |
| ImSequencer | Timeline and sequencer editor |

Example:

~~~lua
local ImPlot = S1X.LoadExtension("ImPlot")
ImPlot.CreateContext()
S1X.LoadExtension("ImPlotDemo", ImPlot)
~~~

## Full API

Use the raw API through S1X.ImGui. Common groups include:

- Windows and layout: Begin, End, BeginChild, EndChild, SameLine, Separator, Spacing
- Widgets: Button, Checkbox, RadioButton, SliderFloat, SliderInt, DragFloat, InputText, Combo, ColorEdit4
- Menus and popups: BeginMenuBar, BeginMenu, MenuItem, OpenPopup, BeginPopup, EndPopup
- Tables and tabs: BeginTable, TableNextRow, TableNextColumn, TableSetupColumn, BeginTabBar, BeginTabItem
- Drawing: GetWindowDrawList, GetForegroundDrawList, ImVec2, IM_COL32
- Debug tools: ShowDemoWindow, ShowMetricsWindow, ShowStyleEditor

Text buffers can be created with ImGui.NewTextBuffer(initialText, capacity) and read with ImGui.TextBufferToString(buffer).

Combo indices are zero-based. Luau pointer-style outputs are returned as values. For example:

~~~lua
local changed, enabled = ImGui.Checkbox("Enabled", enabled)
value = ImGui.SliderFloat("Value", value, 0, 100)
~~~

The full interactive API reference is available through Examples/ImGuiDemo.lua and ImGui.ShowDemoWindow().

## Renderer

The raw renderer is available as S1X.Renderer. It includes Init, Shutdown, NewFrame, RenderDrawData, SetRenderRate, SetBusyRenderRate, SetRedrawBudget, SetTextProxy and GetStats.
