local S1X = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/simplexserver/S1X/main/loader.lua"
))()

local ui = S1X.Init({
    Docking = true,
    KeyboardNavigation = true,
    TextProxy = true,
    RenderScale = 1,
    RenderRate = 60,
    AutoWindowLayout = true
})

local ImGui = S1X.ImGui
local HttpService = game:GetService("HttpService")

local config = {
    enabled = true,
    aimStrength = 5,
    fovRadius = 120,
    targetPart = 0,
    prediction = true,
    predictionStrength = 0.08,
    wallCheck = true,
    teamCheck = false,
    autoTeam = false,
    espEnabled = true,
    tracerMode = 1,
    showFPS = true,
    showPing = true,
    renderRate = 60,
    espColor = { 1.0, 0.22, 0.22, 1.0 }
}

local targetParts = { "Head", "Chest", "Head + Chest" }
local tracerModes = { "Off", "Center", "Bottom", "Top" }
local profileName = ImGui.NewTextBuffer("Default", 48)
local status = "Ready"
local frameCount = 0
local lastFPSUpdate = os.clock()
local fps = 0
local ping = "--"
local lastPingUpdate = 0

local function checkbox(label, key)
    local changed, value = ImGui.Checkbox(label, config[key])
    if changed then
        config[key] = value
    end
end

local function resetConfig()
    config.enabled = true
    config.aimStrength = 5
    config.fovRadius = 120
    config.targetPart = 0
    config.prediction = true
    config.predictionStrength = 0.08
    config.wallCheck = true
    config.teamCheck = false
    config.autoTeam = false
    config.espEnabled = true
    config.tracerMode = 1
    config.showFPS = true
    config.showPing = true
    config.renderRate = 60
    config.espColor = { 1.0, 0.22, 0.22, 1.0 }
    status = "Defaults restored"
end

local function saveProfile()
    local payload = {
        profile = ImGui.TextBufferToString(profileName),
        settings = config
    }

    print("[S1X] " .. HttpService:JSONEncode(payload))
    status = "Profile printed to console"
end

ui:Start(function()
    frameCount += 1
    local now = os.clock()

    if now - lastFPSUpdate >= 1 then
        fps = frameCount
        frameCount = 0
        lastFPSUpdate = now
    end

    if now - lastPingUpdate >= 0.5 then
        local ok, value = pcall(function()
            local stats = game:GetService("Stats")
            local network = stats.Network
            local serverToClient = network.ServerToClientPing:GetValue()
            local clientToServer = network.ClientToServerPing:GetValue()
            return math.floor(((serverToClient + clientToServer) * 0.5) * 1000 + 0.5)
        end)
        ping = ok and tostring(value) or "--"
        lastPingUpdate = now
    end

    local open, visible = ImGui.Begin("S1X | Aim Lab")

    if visible then
        ImGui.Text("S1X  /  AIM LAB")
        ImGui.SameLine()
        ImGui.TextDisabled("PROJECT")
        ImGui.Separator()

        if ImGui.BeginTabBar("AimLabTabs") then
            if ImGui.BeginTabItem("Aim") then
                ImGui.Text("AIM SETTINGS")
                ImGui.Separator()
                checkbox("Enabled", "enabled")
                config.aimStrength = ImGui.SliderFloat("Aim strength", config.aimStrength, 0.1, 20)
                config.fovRadius = ImGui.SliderInt("FOV radius", config.fovRadius, 20, 360)
                config.targetPart = ImGui.Combo("Target part", config.targetPart, targetParts, #targetParts)

                ImGui.Spacing()
                ImGui.Text("PREDICTION")
                ImGui.Separator()
                checkbox("Predict movement", "prediction")
                config.predictionStrength = ImGui.SliderFloat(
                    "Prediction amount",
                    config.predictionStrength,
                    0.01,
                    0.2,
                    "%.3f"
                )
                ImGui.EndTabItem()
            end

            if ImGui.BeginTabItem("Visuals") then
                ImGui.Text("OVERLAY OPTIONS")
                ImGui.Separator()
                checkbox("ESP enabled", "espEnabled")
                config.tracerMode = ImGui.Combo("Tracer origin", config.tracerMode, tracerModes, #tracerModes)
                ImGui.ColorEdit4("ESP colour", config.espColor)

                ImGui.Spacing()
                checkbox("Show FPS", "showFPS")
                checkbox("Show ping", "showPing")
                ImGui.EndTabItem()
            end

            if ImGui.BeginTabItem("Filters") then
                ImGui.Text("FILTER SETTINGS")
                ImGui.Separator()
                checkbox("Wall check", "wallCheck")
                checkbox("Team check", "teamCheck")
                checkbox("Automatic team detection", "autoTeam")
                ImGui.EndTabItem()
            end

            if ImGui.BeginTabItem("Profiles") then
                ImGui.Text("PROFILE")
                ImGui.Separator()
                ImGui.InputText("Profile name", profileName, 48)

                if ImGui.Button("Save profile") then
                    saveProfile()
                end

                ImGui.SameLine()
                if ImGui.Button("Reset") then
                    resetConfig()
                end

                ImGui.Spacing()
                ImGui.TextDisabled(status)

                if ImGui.Button("Copy Discord invite") then
                    if type(setclipboard) == "function" then
                        setclipboard("https://discord.gg/Kr2pvPfEUR")
                        status = "Discord invite copied"
                    else
                        status = "discord.gg/Kr2pvPfEUR"
                    end
                end
                ImGui.EndTabItem()
            end

            if ImGui.BeginTabItem("Performance") then
                ImGui.Text("LIVE UI STATS")
                ImGui.Separator()
                if config.showFPS then
                    ImGui.Text("Frame rate: %d FPS", fps)
                end
                if config.showPing then
                    ImGui.Text("Ping: %sms", ping)
                end

                local renderRate = ImGui.SliderInt("Render rate", config.renderRate, 15, 60)
                if renderRate ~= config.renderRate then
                    config.renderRate = renderRate
                    S1X.Renderer.SetRenderRate(renderRate)
                end

                local stats = ui:GetStats()
                if type(stats) == "table" then
                    ImGui.Text("Tiles: %s", tostring(stats.Tiles or 0))
                    ImGui.Text("EditableImage memory: %s bytes", tostring(stats.EditableImageBytes or 0))
                end

                ImGui.EndTabItem()
            end

            ImGui.EndTabBar()
        end

        ImGui.Separator()
        ImGui.TextDisabled("S1X  |  Dear ImGui for Roblox")
    end

    ImGui.End()
end)
