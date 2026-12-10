# S1X

**S1X brings Dear ImGui to Roblox executors.** A Luau UI layer with a custom EditableImage renderer, responsive windows and a familiar immediate-mode API.

Build interfaces with the widgets you need, keep the state in your own Luau code, and render the whole UI through S1X.

## Features

- Dear ImGui API running in Luau
- Custom Roblox EditableImage renderer
- Mouse, keyboard and single-finger touch input
- Native mobile keyboard support for ImGui text fields
- Centered, screen-aware first-window layout
- Docking, tabs, tables, popups, sliders and custom drawing
- Retryable loader with CDN fallback and optional executor file cache
- Separate project and example folders

## Quick start

Paste this into your executor:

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
local name = ImGui.NewTextBuffer("S1X", 48)
local value = 50

ui:Start(function()
    local open, visible = ImGui.Begin("S1X | First Window")

    if visible then
        ImGui.Text("Welcome to S1X")
        ImGui.InputText("Name", name, 48)
        value = ImGui.SliderFloat("Value", value, 0, 100)

        if ImGui.Button("Print") then
            print(ImGui.TextBufferToString(name), value)
        end
    end

    ImGui.End()
end)
~~~

TextProxy = true enables native text entry on desktop and mobile. On phones, the keyboard is requested only while an ImGui text field is active.

## Project and examples

Use **Project/** for complete S1X interfaces and **Examples/** for smaller demos that show individual widgets and patterns.

| Path | Description |
| --- | --- |
| Project/AimLab.lua | A multi-tab settings dashboard built from the configuration in the original Universal Aimbot script. |
| Examples/WidgetPlayground.lua | Interactive widget demo with text input, sliders, toggles and counters. |
| Examples/ColorStudio.lua | Live colour editor and palette presets. |

## Run a project

To launch the included Aim Lab interface directly:

~~~lua
loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/simplexserver/S1X/main/Project/AimLab.lua"
))()
~~~

Browse the `Project/` and `Examples/` folders for more interfaces.

## Executor support

S1X is designed to run through Roblox executors that provide game:HttpGet, loadstring and Roblox's EditableImage / Content.fromObject APIs. The loader tries jsDelivr first, falls back to GitHub's raw host, and caches the compiled source when the executor exposes readfile, writefile and makefolder.

## API

The Dear ImGui functions are available through S1X.ImGui. The adapter handles the renderer and frame lifecycle:

| Method | Purpose |
| --- | --- |
| S1X.Init(options) | Creates the ImGui context and initializes the renderer. |
| ui:Start(callback) | Runs the UI callback every frame. |
| ui:Step(callback) | Renders one frame manually. |
| ui:Stop() | Stops automatic rendering. |
| ui:GetStats() | Returns renderer resource and frame statistics. |
| ui:Destroy() | Stops rendering and releases the context. |

See docs/API.md for options and common calls.

## Build

The upstream source is pinned under vendor/imgui-luau. With the Luau CLI installed, run:

~~~bash
python3 tools/build.py
~~~

This produces dist/ImGui.lua.

## Community

Questions, updates and project showcases:

**[Join the S1X Discord](https://discord.gg/Kr2pvPfEUR)**

## Upstream

S1X vendors [4DBug/imgui-luau](https://github.com/4DBug/imgui-luau) at commit 6e9790bf2a00a8b829d36a499bf83d8358221bec. Dear ImGui and the Luau port remain credited to their respective authors. See docs/THIRD_PARTY_NOTICES.md.
