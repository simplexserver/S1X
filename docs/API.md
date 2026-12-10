# S1X API

S1X exposes Dear ImGui's Luau API through a small Roblox renderer and lifecycle adapter.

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
    TextProxy = true,
    MobileTextProxy = nil,
    AutoWindowLayout = true
})
~~~

Parent defaults to the local player's PlayerGui. RenderScale defaults to 1. Renderer options are forwarded to the Roblox backend.

TextProxy = true enables native text entry when an ImGui text field is active. It works on desktop and touch devices. On mobile, the backend keeps its transparent TextBox focus target inside the screen so the OS keyboard can open. MobileTextProxy can override the TextProxy value on touch devices.

Automatic window layout is enabled by default. The first window is centered and sized from the renderer's display surface. Set AutoWindowLayout = false to handle the initial position and size yourself.

## Frame loop

~~~lua
local ImGui = S1X.ImGui
local profileName = ImGui.NewTextBuffer("Default", 48)
local enabled = true
local strength = 5

ui:Start(function()
    local open, visible = ImGui.Begin("S1X | Settings")

    if visible then
        ImGui.InputText("Profile", profileName, 48)

        local changed
        changed, enabled = ImGui.Checkbox("Enabled", enabled)
        strength = ImGui.SliderFloat("Strength", strength, 0, 10)

        if ImGui.Button("Print profile") then
            print(ImGui.TextBufferToString(profileName), enabled, strength)
        end
    end

    ImGui.End()
end)
~~~

The callback is called each frame. Keep UI state outside the callback and pass the current values into widgets on every frame.

## Lifecycle methods

| Method | Description |
| --- | --- |
| S1X.Init(options) | Creates the ImGui context and initializes the Roblox renderer. |
| ui:Start(callback) | Starts automatic frame rendering. |
| ui:Step(callback) | Draws one frame. |
| ui:Stop() | Disconnects automatic rendering. |
| ui:GetStats() | Returns renderer statistics. |
| ui:Destroy() | Disconnects rendering and releases the backend and context. |

## Dear ImGui calls

Use the raw API through S1X.ImGui.

- Windows and layout: Begin, End, BeginChild, EndChild, SameLine, Separator, Spacing
- Widgets: Button, Checkbox, RadioButton, SliderFloat, SliderInt, DragFloat, InputText, Combo, ColorEdit4
- Menus and popups: BeginMenuBar, BeginMenu, MenuItem, OpenPopup, BeginPopup, EndPopup
- Tables and tabs: BeginTable, TableNextRow, TableNextColumn, TableSetupColumn, BeginTabBar, BeginTabItem
- Drawing: GetWindowDrawList, GetForegroundDrawList, ImVec2, IM_COL32
- Debug tools: ShowDemoWindow, ShowMetricsWindow, ShowStyleEditor

Text buffers can be created with ImGui.NewTextBuffer(initialText, capacity) and read with ImGui.TextBufferToString(buffer).

Luau out-parameters are returned as values. For example:

~~~lua
local changed, value = ImGui.Checkbox("Enabled", enabled)
local value = ImGui.SliderFloat("Strength", strength, 0, 10)
~~~

Combo indices are zero-based. For a full reference, see vendor/imgui-luau/README.md and vendor/imgui-luau/imgui_demo.lua.

## Renderer

The raw renderer is available as S1X.Renderer. It includes Init, Shutdown, NewFrame, RenderDrawData, SetRenderRate, SetBusyRenderRate, SetRedrawBudget, SetTextProxy and GetStats.
