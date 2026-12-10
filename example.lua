local S1X = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/simplexserver/S1X/main/loader.lua"
))()

local ui = S1X.Init({
    Docking = true,
    KeyboardNavigation = true,
    TextProxy = true,
    RenderScale = 1,
    AutoWindowLayout = true
})

local ImGui = S1X.ImGui
local state = {
    enabled = true,
    speed = 5,
    count = 0,
    showDemo = false
}

ui:Start(function()
    local open, visible = ImGui.Begin("S1X | Dear ImGui")

    if visible then
        ImGui.Text("Immediate-mode UI running in Roblox")
        ImGui.Separator()

        if ImGui.Button("Increment") then
            state.count += 1
        end

        ImGui.SameLine()
        ImGui.Text("Count: %d", state.count)

        local pressed, enabled = ImGui.Checkbox("Enabled", state.enabled)
        if pressed then
            state.enabled = enabled
        end

        state.speed = ImGui.SliderFloat("Speed", state.speed, 1, 20)

        local demoPressed, showDemo = ImGui.Checkbox("Show Dear ImGui demo", state.showDemo)
        if demoPressed then
            state.showDemo = showDemo
        end
    end

    ImGui.End()

    if state.showDemo then
        ImGui.ShowDemoWindow()
    end
end)
