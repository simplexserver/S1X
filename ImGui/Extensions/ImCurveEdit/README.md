# S1X Curve Editor

Curve editor module for S1X Custom ImGui. Supports multiple curves, point editing, selection, smooth interpolation and drag controls.

~~~lua
local ImCurveEdit = S1X.LoadExtension("ImCurveEdit")
local G = S1X.Core

local data = {
    Points = {
        { G.ImVec2(0, 0), G.ImVec2(50, 1), G.ImVec2(100, 0.4) }
    },
    Min = G.ImVec2(0, 0),
    Max = G.ImVec2(100, 1)
}

function data:GetCurveCount() return #self.Points end
function data:GetPointCount(curve) return #self.Points[curve] end
function data:GetCurveColor() return 0xFF4080FF end
function data:GetPoints(curve) return self.Points[curve] end
function data:EditPoint(curve, point, value)
    self.Points[curve][point] = value
    return point
end
function data:AddPoint(curve, value)
    table.insert(self.Points[curve], value)
end
function data:GetMin() return self.Min end
function data:GetMax() return self.Max end

ImCurveEdit.Edit(data, G.ImVec2(380, 220), "CurveEditor")
~~~
