# S1X API

S1X exposes Dear ImGui's immediate-mode API through a small Roblox lifecycle adapter.

## Load

~~~lua
local S1X = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/simplexserver/S1X/main/loader.lua"
))()
~~~

## Initialize

~~~lua
local ui = S1X.Init({
    Parent = nil,
    RenderScale = 1,
    RenderRate = 60,
    BusyRenderRate = 0,
    RedrawBudget = 0,
    Docking = true,
    KeyboardNavigation = true,
    TextProxy = false,
    MobileTextProxy = false,
    AutoWindowLayout = true
})
~~~

Parent defaults to the local player's PlayerGui. RenderScale defaults to 1. Optional renderer settings are forwarded to the upstream Roblox backend. TextProxy is off by default; enable it on desktop for native keyboard-layout and clipboard support. On touch devices, use MobileTextProxy = true to explicitly allow the iOS/Android keyboard when an ImGui text field is active.

## Frame loop

~~~lua
local ImGui = S1X.ImGui

ui:Start(function()
    local open, visible = ImGui.Begin("Window")

    if visible then
        ImGui.Text("Hello from S1X")

        if ImGui.Button("Save") then
            print("Saved")
        end
    end

    ImGui.End()
end)
~~~

Start connects the callback to RunService.Stepped. Use ui:Stop() to pause it and ui:Start(callback) to resume. Call ui:Step(callback) when managing the frame loop yourself.

## Lifecycle methods

| Method | Description |
| --- | --- |
| S1X.Init(options) | Creates the ImGui context and initializes the Roblox renderer. |
| ui:Start(callback) | Starts automatic frame rendering. |
| ui:Step(callback) | Draws one frame. |
| ui:Stop() | Disconnects automatic rendering. |
| ui:GetStats() | Returns renderer statistics. |
| ui:Destroy() | Disconnects rendering and releases the backend and context. |

## Dear ImGui API

Use the raw table exposed as S1X.ImGui. The API is the Luau port of Dear ImGui, not the former CreateWindow / AddTab / AddSection API.

Common calls include:

- Layout and windows: Begin, End, BeginChild, EndChild, SameLine, Separator, Spacing, Dummy
- Widgets: Button, SmallButton, Checkbox, RadioButton, SliderFloat, SliderInt, DragFloat, InputText, Combo, ColorEdit4
- Menus and popups: BeginMenuBar, BeginMenu, MenuItem, OpenPopup, BeginPopup, EndPopup
- Tables and tabs: BeginTable, TableNextRow, TableNextColumn, TableSetupColumn, BeginTabBar, BeginTabItem
- Drawing: GetWindowDrawList, GetForegroundDrawList, ImVec2, IM_COL32
- Debugging: ShowDemoWindow, ShowMetricsWindow, ShowStyleEditor

The port follows the upstream API closely. Luau out-parameters are returned as values: for example, pressed, value = ImGui.Checkbox(label, value), while value, changed = ImGui.SliderFloat(label, value, min, max). Combo indices are 0-based. See vendor/imgui-luau/README.md and vendor/imgui-luau/imgui_demo.lua for the full reference.

## Renderer

The raw Roblox renderer is available as S1X.Renderer. It includes Init, Shutdown, NewFrame, RenderDrawData, SetRenderRate, SetRedrawBudget, SetTextProxy, GetStats and additional tuning methods.


## Automatic first-window layout

Automatic layout is enabled by default. Before the first window in the render callback, S1X centers it and chooses a size from the renderer's actual display surface (the same dimensions Dear ImGui uses for drawing and pointer input). Touch devices receive a screen-relative layout. The built-in demo window uses the same responsive, centered approach. This is applied once, so users can move and resize windows afterward.

Set `AutoWindowLayout = false` in `S1X.Init` to control your first window's position and size yourself.
