-- Regression test: map Roblox touch/mouse screen coordinates into the ScreenGui's local space.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local G = require(ReplicatedStorage:WaitForChild("ImGui"))
local ImGui = G.ImGui
local UIS = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")

UIS.TouchEnabled = true
GuiService.TopLeftInset = Vector2.new(30, 10)

ImGui.CreateContext()
G.ImGui_ImplRoblox.Init()
G.ImGui_ImplRoblox.SetRenderRate(0)

local io = ImGui.GetIO()
local backend = io.BackendPlatformUserData
backend.Gui.AbsolutePosition = Vector2.new(-20, -5)

local function stepAndRead()
    G.ImGui_ImplRoblox.NewFrame()
    ImGui.NewFrame()
    local position = ImGui.GetMousePos()
    local x, y = position.x, position.y
    ImGui.Render()
    return x, y
end

local touch = { Position = Vector3.new(80, 45, 0) }
UIS.TouchStarted:Fire(touch, false)
local x, y = stepAndRead()
assert(x == 100 and y == 50, string.format("touch start mapped to %.1f, %.1f", x, y))

-- Dear ImGui trickles touch-down before subsequent pointer movement.
stepAndRead()

touch.Position = Vector3.new(101, 55, 0)
UIS.TouchMoved:Fire(touch, false)
x, y = stepAndRead()
assert(x == 121 and y == 60, string.format("touch move mapped to %.1f, %.1f", x, y))

UIS:SetMouseLocation(Vector2.new(130, 70))
UIS.TouchEnded:Fire(touch, false)
-- Flush the touch release and the subsequent mouse-position event.
stepAndRead()
stepAndRead()
x, y = stepAndRead()
assert(x == 120 and y == 65, string.format("mouse mapped to %.1f, %.1f", x, y))

print("TOUCH COORDINATES OK")
