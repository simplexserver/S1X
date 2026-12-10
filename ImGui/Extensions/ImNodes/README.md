# S1X Node Editor

Node graph module for S1X Custom ImGui. Supports nodes, input and output attributes, links, selection, minimap and style controls.

~~~lua
local ImNodes = S1X.LoadExtension("ImNodes")
ImNodes.CreateContext()

ImNodes.BeginNodeEditor()
ImNodes.BeginNode(1)
ImNodes.BeginNodeTitleBar()
ImGui.Text("Input")
ImNodes.EndNodeTitleBar()
ImNodes.BeginOutputAttribute(2)
ImGui.Text("Value")
ImNodes.EndOutputAttribute()
ImNodes.EndNode()
ImNodes.EndNodeEditor()
~~~
