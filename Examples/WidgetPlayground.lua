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
local name = ImGui.NewTextBuffer("Developer", 48)
local clicks = 0
local power = 50
local enabled = true
local showDemo = false
local status = "Ready"

ui:Start(function()
    local open, visible = ImGui.Begin("S1X | Widget Playground")

    if visible then
        ImGui.Text("S1X  /  WIDGET PLAYGROUND")
        ImGui.Text("Try the controls and build something.")
        ImGui.Separator()

        ImGui.InputText("Display name", name, 48)
        power = ImGui.SliderInt("Power", power, 0, 100)

        local changed
        changed, enabled = ImGui.Checkbox("Enabled", enabled)

        if ImGui.Button("Click me") then
            clicks += 1
        end

        ImGui.SameLine()
        ImGui.Text("Clicks: %d", clicks)

        if ImGui.Button("Reset counter") then
            clicks = 0
        end

        ImGui.SameLine()
        if ImGui.Button("Join S1X Discord") then
            if type(setclipboard) == "function" then
                setclipboard("https://discord.gg/Kr2pvPfEUR")
                status = "Discord invite copied"
            else
                status = "discord.gg/Kr2pvPfEUR"
            end
        end

        ImGui.TextDisabled(status)
        ImGui.Separator()
        ImGui.Text("Hello, %s", ImGui.TextBufferToString(name))
        ImGui.Text("Power: %d%%", power)
        ImGui.Text("State: %s", enabled and "ON" or "OFF")

        local demoChanged
        demoChanged, showDemo = ImGui.Checkbox("Open Dear ImGui demo", showDemo)
    end

    ImGui.End()

    if showDemo then
        ImGui.ShowDemoWindow()
    end
end)
