local S1X = loadstring(game:HttpGet("https://raw.githubusercontent.com/simplexserver/S1X/main/loader.lua"))()

local window = S1X.CreateWindow({
    Title = "S1X"
})

local overview = window:AddTab("Overview", "home")
local general = overview:AddSection("General")

general:AddParagraph("S1X interface", "A compact Luau UI layer with a familiar immediate-mode workflow and a native Roblox rendering backend.")
general:AddToggle("Example toggle", true, function(value)
    window:Notify("Example", value and "Enabled" or "Disabled")
end, "example_toggle")
general:AddSlider("Example value", 0, 100, 35, function(value)
    print("Example value", value)
end, 1, "example_value")
general:AddDropdown("Display mode", {"Compact", "Comfortable", "Expanded"}, "Comfortable", function(value)
    print("Display mode", value)
end)
general:AddInput("Profile name", "Default", function(value)
    print("Profile name", value)
end, "Enter a name")
general:AddColorPicker("Accent color", S1X.Theme.Accent, function(value)
    print("Accent color", value)
end)
general:AddKeybind("Toggle window", Enum.KeyCode.RightShift, function(key, pressed)
    if pressed then
        window:Toggle()
    end
end)
general:AddButton("Show notification", function()
    window:Notify("S1X", "The interface is running.")
end)

general:AddDivider()
general:AddLabel("Use the tabs to organize your own features.")

local diagnosticsTab = window:AddTab("Diagnostics", "activity")
local diagnosticsSection = diagnosticsTab:AddSection("Runtime")
S1X.Diagnostics.Attach(diagnosticsSection)

diagnosticsSection:AddButton("Print current config", function()
    for key, value in pairs(window:GetConfig()) do
        print(key, value)
    end
end)

local settingsTab = window:AddTab("Settings", "settings")
local settingsSection = settingsTab:AddSection("Interface")

settingsSection:AddButton("Close S1X", function()
    window:Destroy()
end)
