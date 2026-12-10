local S1X = loadstring(game:HttpGet("https://raw.githubusercontent.com/simplexserver/S1X/main/loader.lua"))()

local profile = {
    fieldOfView = 120,
    smoothing = 5,
    prediction = 0.08,
    targetPoint = "Head",
    showGuide = true,
    visibilityCheck = true,
    teamFilter = false,
    autoTeam = false,
    tracerOrigin = "Center"
}

local window = S1X.CreateWindow({Title = "S1X Training Panel"})
local training = window:AddTab("Training", "crosshair")
local controls = training:AddSection("Practice profile")

controls:AddParagraph("Practice settings", "These controls store a training profile. Connect them to your own practice dummies and training scene.")
controls:AddToggle("Show FOV guide", profile.showGuide, function(value)
    profile.showGuide = value
end)
controls:AddToggle("Visibility check", profile.visibilityCheck, function(value)
    profile.visibilityCheck = value
end)
controls:AddToggle("Team filter", profile.teamFilter, function(value)
    profile.teamFilter = value
end)
controls:AddToggle("Automatic team", profile.autoTeam, function(value)
    profile.autoTeam = value
end)
controls:AddSlider("FOV radius", 40, 300, profile.fieldOfView, function(value)
    profile.fieldOfView = value
end, 1)
controls:AddSlider("Smoothing", 1, 20, profile.smoothing, function(value)
    profile.smoothing = value
end, 0.5)
controls:AddSlider("Prediction", 0, 0.2, profile.prediction, function(value)
    profile.prediction = value
end, 0.01)
controls:AddDropdown("Practice point", {"Head", "Chest", "Center"}, profile.targetPoint, function(value)
    profile.targetPoint = value
end)
controls:AddDropdown("Guide origin", {"Center", "Top", "Bottom", "Off"}, profile.tracerOrigin, function(value)
    profile.tracerOrigin = value
end)
controls:AddColorPicker("Guide color", S1X.Theme.Accent, function(value)
    profile.guideColor = value
end)
controls:AddButton("Print profile", function()
    for key, value in pairs(profile) do
        print(key, value)
    end
end)
