# S1X 3D Gizmos

3D translate, rotate and scale controls for S1X Custom ImGui, including Roblox Camera and CFrame conversion helpers.

~~~lua
local ImGuizmo = S1X.LoadExtension("ImGuizmo")
local Roblox = ImGuizmo.Roblox
local Camera = workspace.CurrentCamera

ImGuizmo.BeginFrame()
ImGuizmo.SetDrawlist(S1X.ImGui.GetForegroundDrawList())
ImGuizmo.SetRect(0, 0, Camera.ViewportSize.X, Camera.ViewportSize.Y)

local view = Roblox.ViewFromCamera(Camera)
local projection = Roblox.ProjFromCamera(Camera)
local matrix = Roblox.MatrixFromCFrame(Part.CFrame)

if ImGuizmo.Manipulate(
    view,
    projection,
    ImGuizmo.OPERATION.TRANSLATE,
    ImGuizmo.MODE.WORLD,
    matrix
) then
    Part.CFrame = Roblox.CFrameFromMatrix(matrix)
end
~~~
