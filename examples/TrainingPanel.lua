local S1X = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/simplexserver/S1X/main/loader.lua"
))()

local ui = S1X.Init({
    Docking = true,
    KeyboardNavigation = true,
    TextProxy = true
})

local ImGui = S1X.ImGui

local profile = {
    sensitivity = 1,
    targetSize = 32,
    roundLength = 60,
    showGuide = true
}

ui:Start(function()
    local open, visible = ImGui.Begin("S1X | Practice Profile")

    if visible then
        ImGui.Text("Settings for a local aim-training scene")
        ImGui.Separator()

        local pressed, showGuide = ImGui.Checkbox("Show practice guide", profile.showGuide)
        if pressed then
            profile.showGuide = showGuide
        end

        profile.sensitivity = ImGui.SliderFloat("Sensitivity", profile.sensitivity, 0.1, 5)
        profile.targetSize = ImGui.SliderFloat("Target size", profile.targetSize, 8, 100)
        profile.roundLength = ImGui.SliderFloat("Round length", profile.roundLength, 15, 180)

        if ImGui.Button("Print profile") then
            for key, value in pairs(profile) do
                print(key, value)
            end
        end

        ImGui.Text("This example stores practice settings only.")
    end

    ImGui.End()
end)
