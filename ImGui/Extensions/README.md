# S1X Custom ImGui Extensions

Load extension modules only when a project needs them. Each module is stored with its source, usage notes and license.

| Module | Features |
| --- | --- |
| ImCurveEdit | Multi-curve editing, points, selection and curve handles |
| ImGradient | Gradient stops and colour editing |
| MemoryEditor | Hex editor for Luau buffers and byte tables |
| TextEditor | Syntax highlighting, cursor editing, undo and redo |
| ImGuizmo | 3D translate, rotate and scale gizmos with Roblox camera helpers |
| ImNodes | Node graphs, pins, links, selection and minimap |
| ImPlot | 2D plots, axes, legends, subplots and plot demo |
| ImPlot3D | 3D plots, axes, surfaces and 3D plot demo |
| ImSequencer | Timeline and sequencer controls |

## Load a module

~~~lua
local S1X = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/simplexserver/S1X/main/loader.lua"
))()

local ui = S1X.Init({ TextProxy = true })
local ImGui = S1X.ImGui
local ImPlot = S1X.LoadExtension("ImPlot")

ImPlot.CreateContext()

ui:Start(function()
    local open, visible = ImGui.Begin("S1X | Plot")
    if visible and ImPlot.BeginPlot("Samples") then
        ImPlot.PlotLine("Signal", values)
        ImPlot.EndPlot()
    end
    ImGui.End()
end)
~~~

The module loader uses the S1X CDN mirror fallback and caches source files when the executor supports file access. Demo modules are loaded separately:

~~~lua
S1X.LoadExtension("ImPlotDemo", ImPlot)
S1X.LoadExtension("ImPlot3DDemo", ImPlot3D)
~~~

The complete Dear ImGui core remains available through S1X.ImGui, with its raw module table exposed as S1X.Core.
