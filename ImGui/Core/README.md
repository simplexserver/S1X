# S1X Custom ImGui Core

This directory contains the complete Luau ImGui core and the Roblox rendering backend.

## Source

- imgui.lua: core context, frame lifecycle and API
- imgui_widgets.lua: widgets and controls
- imgui_tables.lua: table API
- imgui_draw.lua: draw lists and rendering data
- imgui_internal.lua and imgui_h.lua: internal structures and declarations
- imgui_demo.lua: full interactive demo and reference implementations
- imstb_*.lua: font, text-editing and rectangle-packing implementations
- backends/roblox: EditableImage tile renderer, input, layers, rasterization and textures
- backends/love: alternate LÖVE backend
- fonts: embedded font files and font atlas data
- tools: bundling, code generation, port comparison and automated tests

## Build

Run from the repository root:

~~~bash
python3 ImGui/Tools/build.py
~~~

The build writes dist/ImGui.lua. The adapter and loader are maintained under ImGui/Adapter and dist.

## Demo

Run Examples/ImGuiDemo.lua for the S1X showcase. The complete core widget reference remains available through ImGui.ShowDemoWindow().

The full source and test suite remain editable in this directory.
