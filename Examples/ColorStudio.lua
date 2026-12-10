local S1X = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/simplexserver/S1X/main/loader.lua"
))()

local ui = S1X.Init({
    Docking = true,
    KeyboardNavigation = true,
    TextProxy = true,
    RenderScale = 1
})

local ImGui = S1X.ImGui
local color = { 0.20, 0.62, 1.00, 1.00 }
local presets = {
    { "Ocean", 0.20, 0.62, 1.00 },
    { "Rose", 1.00, 0.25, 0.42 },
    { "Mint", 0.20, 0.90, 0.62 },
    { "Amber", 1.00, 0.67, 0.18 }
}

ui:Start(function()
    local open, visible = ImGui.Begin("S1X | Color Studio")

    if visible then
        ImGui.Text("Build a colour palette.")
        ImGui.Separator()

        ImGui.ColorEdit4("Main colour", color)
        ImGui.Text("R  %.2f", color[1])
        ImGui.Text("G  %.2f", color[2])
        ImGui.Text("B  %.2f", color[3])
        ImGui.Text("A  %.2f", color[4])

        ImGui.Separator()
        ImGui.Text("PRESETS")

        for _, preset in ipairs(presets) do
            if ImGui.Button(preset[1]) then
                color[1] = preset[2]
                color[2] = preset[3]
                color[3] = preset[4]
                color[4] = 1
            end
            ImGui.SameLine()
        end

        ImGui.NewLine()

        if ImGui.Button("Randomise") then
            color[1] = math.random()
            color[2] = math.random()
            color[3] = math.random()
            color[4] = 1
        end

        ImGui.SameLine()
        if ImGui.Button("Reset") then
            color[1], color[2], color[3], color[4] = 0.20, 0.62, 1.00, 1.00
        end
    end

    ImGui.End()
end)
