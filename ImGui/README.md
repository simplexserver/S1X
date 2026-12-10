# S1X Custom ImGui

The ImGui directory contains the complete editable UI runtime.

| Path | Contents |
| --- | --- |
| Core | Dear ImGui Luau source, widgets, tables, drawing, demo, fonts, tests and Roblox renderer |
| Adapter | S1X initialization, lifecycle and extension loading |
| Extensions | Optional ImPlot, ImNodes, ImGuizmo, editors and other modules |
| Tools | Build script for the distributable ImGui bundle |

The public entrypoint is S1X.ImGui. The raw core table is S1X.Core. The S1X adapter is built into dist/S1X.lua at runtime.
