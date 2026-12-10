# S1X

S1X is a Luau implementation of Dear ImGui for Roblox. It uses the Dear ImGui immediate-mode API and the Roblox EditableImage renderer from the upstream 4DBug/imgui-luau project.

This is not the old retained-mode S1X interface with a different theme. UI is declared every frame with Dear ImGui calls such as Begin, Button, Checkbox, SliderFloat, BeginTable and End.

## Load

~~~lua
local S1X = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/simplexserver/S1X/main/loader.lua"
))()

local ui = S1X.Init({
    Docking = true,
    KeyboardNavigation = true,
    RenderScale = 1,
    AutoWindowLayout = true
})

local ImGui = S1X.ImGui
local state = {
    enabled = true,
    speed = 5,
    count = 0
}

ui:Start(function()
    local open, visible = ImGui.Begin("S1X | Dear ImGui")

    if visible then
        ImGui.Text("Immediate-mode UI running in Roblox")

        if ImGui.Button("Increment") then
            state.count += 1
        end

        ImGui.SameLine()
        ImGui.Text("Count: %d", state.count)

        local pressed, enabled = ImGui.Checkbox("Enabled", state.enabled)
        if pressed then
            state.enabled = enabled
        end

        state.speed = ImGui.SliderFloat("Speed", state.speed, 1, 20)
        ImGui.Separator()
        ImGui.Text("S1X uses Dear ImGui's draw list and widget system.")
    end

    ImGui.End()
end)
~~~

Open the full built-in reference window with ImGui.ShowDemoWindow() inside the render callback. It demonstrates the available widgets, tables, docking, popups, styling and custom drawing.

## Lifecycle

S1X.Init(options) creates the ImGui context and initializes the Roblox renderer. It returns an instance with:

| Method | Purpose |
| --- | --- |
| Start(drawCallback) | Runs the immediate-mode draw callback each frame. |
| Step(drawCallback) | Renders one frame manually. |
| Stop() | Disconnects the automatic frame loop. |
| GetStats() | Returns renderer resource and frame statistics. |
| Destroy() | Disconnects the loop and releases the renderer and context. |

The raw API is available at S1X.ImGui. Renderer controls are exposed at S1X.Renderer. Vector constructors and common flag tables are also available on S1X.

## Mobile input and layout

S1X maps a single active finger to Dear ImGui's pointer input. Taps activate controls, dragging moves windows and dragging within scrollable regions can scroll their contents. The first window is centered and sized from the renderer's actual screen surface, so the layout follows the device's usable viewport instead of the camera's potentially different viewport. The built-in Dear ImGui demo is also centered and sized to fit.

The backend uses Roblox TouchStarted, TouchMoved and TouchEnded events. Only one finger is used as the ImGui pointer at a time. Multi-touch gestures, pinch zoom and gamepad navigation are not implemented.

The hidden TextBox used for native text entry is disabled on touch devices by default, so starting S1X or tapping controls will not open the iOS/Android keyboard. Set `MobileTextProxy = true` only when you want the native keyboard for ImGui text fields. On desktop, `TextProxy = true` enables the native text proxy for alternate keyboard layouts and clipboard support.

## Runtime requirements

The Roblox backend renders Dear ImGui draw data into EditableImage tiles. Roblox disables these APIs in published experiences by default. The experience owner must enable **Allow Mesh / Image APIs** in Studio or **Enable Mesh / Image APIs** in Creator Dashboard settings. S1X does not bypass that Roblox permission.

The S1X backend supports mouse, keyboard and single-finger touch input. Gamepad navigation is not implemented. EditableImage updates also have Roblox-side rate and memory constraints, so rendering cost depends on how much of the interface changes.

For a Roblox experience you own, the library is best suited to developer tools, inspectors, debug panels and in-game editors. The executor bootstrap is only a delivery convenience; it does not remove experience permissions or guarantee compatibility with every game or executor.

## Build from source

The upstream source is pinned under vendor/imgui-luau. Run:

~~~bash
python3 tools/build.py
~~~

The build requires the Luau CLI on PATH. It produces dist/ImGui.lua, the bundled Roblox implementation used by the loader. The upstream source, renderer, fonts, examples, tests and documentation remain in vendor/imgui-luau.

## Upstream

S1X vendors 4DBug/imgui-luau at commit 6e9790bf2a00a8b829d36a499bf83d8358221bec. It is a Luau port of Dear ImGui's docking branch, following upstream function by function. See docs/THIRD_PARTY_NOTICES.md for attribution and license details.

S1X's loader and lifecycle adapter are maintained in this repository. Dear ImGui and the Luau port remain credited to their respective authors.
