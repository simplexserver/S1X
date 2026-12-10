# S1X 3D Plotting

Three-dimensional plots for S1X Custom ImGui, with axes, line and scatter plots, surfaces, markers and an interactive demo.

~~~lua
local ImPlot3D = S1X.LoadExtension("ImPlot3D")
ImPlot3D.CreateContext()
S1X.LoadExtension("ImPlot3DDemo", ImPlot3D)

ImPlot3D.ShowDemoWindow()
~~~
