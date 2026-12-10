# S1X Gradient Editor

Gradient stop editor for S1X Custom ImGui. Select, move and add colour stops along a gradient bar.

~~~lua
local ImGradient = S1X.LoadExtension("ImGradient")
local G = S1X.Core

local gradient = {
    Points = {
        G.ImVec4(1, 0, 0, 0),
        G.ImVec4(0, 0, 1, 1)
    }
}

function gradient:GetPointCount() return #self.Points end
function gradient:GetPoints() return self.Points end
function gradient:EditPoint(index, value)
    self.Points[index] = value
    return index
end
function gradient:GetPoint(t)
    return G.ImVec4(1 - t, 0, t, 1)
end
function gradient:AddPoint(value)
    table.insert(self.Points, value)
end

local changed, selection = ImGradient.Edit(gradient, G.ImVec2(360, 24), -1)
~~~
