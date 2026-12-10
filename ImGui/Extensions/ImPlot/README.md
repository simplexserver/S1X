# S1X 2D Plotting

Immediate-mode 2D plotting for S1X Custom ImGui. Includes plot types, axes, scales, legends, subplots, drag tools, styles and the full interactive demo.

~~~lua
local ImPlot = S1X.LoadExtension("ImPlot")
ImPlot.CreateContext()
S1X.LoadExtension("ImPlotDemo", ImPlot)

if ImPlot.BeginPlot("Signal") then
    ImPlot.PlotLine("Values", values)
    ImPlot.EndPlot()
end
~~~

Call ImPlot.ShowDemoWindow() to open the plotting reference.
