local S1X = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/simplexserver/S1X/main/loader.lua"
))()

local ui = S1X.Init({
    Docking = true,
    KeyboardNavigation = true,
    TextProxy = true,
    RenderScale = 1,
    RenderRate = 60
})

local ImGui = S1X.ImGui
local state = {
    name = ImGui.NewTextBuffer("S1X Developer", 64),
    note = ImGui.NewTextBuffer("S1X Custom ImGui", 128),
    enabled = true,
    speed = 6.5,
    count = 0,
    mode = 0,
    modes = { "Default", "Compact", "Detailed" },
    color = { 0.23, 0.55, 1.0, 1.0 },
    referenceDemo = false,
    plotDemo = false,
    plot3DDemo = false,
    showEditor = false,
    showMemory = false,
    showNodes = false,
    extensions = {},
    status = "Ready",
    fps = 0,
    frames = 0,
    lastFPS = os.clock()
}

local function loadExtension(name, ...)
    local ok, result = pcall(S1X.LoadExtension, name, ...)
    if ok then
        state.extensions[name] = result or true
        state.status = name .. " loaded"
        return result
    end

    state.status = tostring(result)
    return nil
end

local function extensionButton(name, label)
    if ImGui.Button(label) then
        local module = loadExtension(name)
        if module then
            if name == "ImPlot" then
                module.CreateContext()
                loadExtension("ImPlotDemo", module)
            elseif name == "ImPlot3D" then
                module.CreateContext()
                loadExtension("ImPlot3DDemo", module)
            elseif name == "ImNodes" then
                module.CreateContext()
                state.showNodes = true
            elseif name == "TextEditor" then
                state.editor = module.new()
                state.editor:SetLanguage(module.Language.Lua())
                state.editor:SetText("local S1X = require(S1X)\n\nprint(\"Hello from S1X\")")
                state.showEditor = true
            elseif name == "MemoryEditor" then
                state.memoryEditor = module.new()
                state.memoryData = buffer.create(256)
                for index = 0, 255 do
                    buffer.writeu8(state.memoryData, index, (index * 17) % 256)
                end
                state.showMemory = true
            elseif name == "ImPlot" then
                state.plotDemo = true
            elseif name == "ImPlot3D" then
                state.plot3DDemo = true
            end
        end
    end
end

ui:Start(function()
    state.frames += 1
    local now = os.clock()
    if now - state.lastFPS >= 1 then
        state.fps = state.frames
        state.frames = 0
        state.lastFPS = now
    end

    local open, visible = ImGui.Begin("S1X Custom ImGui")

    if visible then
        ImGui.Text("S1X CUSTOM IMGUI")
        ImGui.SameLine()
        ImGui.TextDisabled("ROBLOX RUNTIME")
        ImGui.Separator()

        if ImGui.BeginTabBar("S1XMainTabs") then
            if ImGui.BeginTabItem("Overview") then
                ImGui.Text("A complete ImGui workspace for Roblox.")
                ImGui.TextDisabled("Core widgets, drawing, docking and extension modules.")
                ImGui.Separator()

                ImGui.Text("QUICK CONTROLS")
                local changed
                changed, state.enabled = ImGui.Checkbox("Enabled", state.enabled)
                state.speed = ImGui.SliderFloat("Speed", state.speed, 0, 20)
                state.mode = ImGui.Combo("Layout", state.mode, state.modes, #state.modes)

                if ImGui.Button("Increment") then
                    state.count += 1
                end
                ImGui.SameLine()
                ImGui.Text("Count: %d", state.count)

                ImGui.Separator()
                ImGui.Text("PROFILE")
                ImGui.InputText("Display name", state.name, 64)
                ImGui.InputText("Note", state.note, 128)
                ImGui.Text("Hello, %s", ImGui.TextBufferToString(state.name))

                ImGui.Separator()
                if ImGui.Button("Open Dear ImGui demo") then
                    state.referenceDemo = not state.referenceDemo
                end
                ImGui.SameLine()
                ImGui.TextDisabled("Complete widget and layout showcase")
                ImGui.EndTabItem()
            end

            if ImGui.BeginTabItem("Widgets") then
                ImGui.Text("WIDGET GALLERY")
                ImGui.Separator()

                local changed
                changed, state.enabled = ImGui.Checkbox("Checkbox", state.enabled)
                state.speed = ImGui.SliderFloat("SliderFloat", state.speed, 0, 20)
                state.mode = ImGui.Combo("Combo", state.mode, state.modes, #state.modes)
                ImGui.InputText("Text input", state.note, 128)
                ImGui.ColorEdit4("Colour editor", state.color)

                if ImGui.Button("Press button") then
                    state.count += 1
                end
                ImGui.SameLine()
                ImGui.Text("Pressed %d times", state.count)

                ImGui.Separator()
                ImGui.Text("Text buffer: %s", ImGui.TextBufferToString(state.note))
                ImGui.Text("Toggle: %s", state.enabled and "ON" or "OFF")
                ImGui.Text("Selected mode: %s", state.modes[state.mode + 1])
                ImGui.EndTabItem()
            end

            if ImGui.BeginTabItem("Drawing") then
                ImGui.Text("CUSTOM DRAW LIST")
                ImGui.Separator()

                local drawList = ImGui.GetWindowDrawList()
                local origin = ImGui.GetCursorScreenPos()
                drawList:AddRectFilled(
                    origin,
                    origin + S1X.ImVec2(260, 110),
                    ImGui.GetColorU32(S1X.ImVec4(state.color[1], state.color[2], state.color[3], 1)),
                    12
                )
                drawList:AddCircleFilled(
                    origin + S1X.ImVec2(48, 55),
                    25,
                    ImGui.GetColorU32(S1X.ImVec4(1, 1, 1, 0.95))
                )
                drawList:AddLine(
                    origin + S1X.ImVec2(90, 82),
                    origin + S1X.ImVec2(230, 28),
                    ImGui.GetColorU32(S1X.ImVec4(1, 1, 1, 1)),
                    3
                )
                ImGui.Dummy(S1X.ImVec2(260, 120))

                ImGui.Text("Everything is drawn through the S1X renderer.")
                ImGui.Text("No per-widget Roblox GUI instances are created.")
                ImGui.EndTabItem()
            end

            if ImGui.BeginTabItem("Extensions") then
                ImGui.Text("S1X EXTENSION GALLERY")
                ImGui.TextDisabled("Modules load on demand and are cached after download.")
                ImGui.Separator()

                extensionButton("ImPlot", "Load ImPlot")
                ImGui.SameLine()
                extensionButton("ImPlot3D", "Load ImPlot3D")

                extensionButton("TextEditor", "Load Text Editor")
                ImGui.SameLine()
                extensionButton("MemoryEditor", "Load Memory Editor")

                extensionButton("ImNodes", "Load Node Editor")
                ImGui.SameLine()
                extensionButton("ImGuizmo", "Load ImGuizmo")

                extensionButton("ImCurveEdit", "Load Curve Editor")
                ImGui.SameLine()
                extensionButton("ImGradient", "Load Gradient Editor")

                extensionButton("ImSequencer", "Load Sequencer")

                ImGui.Separator()
                ImGui.TextDisabled(state.status)
                ImGui.Text("Loaded modules: %d", (function()
                    local total = 0
                    for _ in pairs(state.extensions) do
                        total += 1
                    end
                    return total
                end)())
                ImGui.EndTabItem()
            end

            if ImGui.BeginTabItem("Runtime") then
                ImGui.Text("RENDERER STATUS")
                ImGui.Separator()
                ImGui.Text("Version: %s", S1X.Version)
                ImGui.Text("Frame rate: %d FPS", state.fps)
                ImGui.Text("Touch input: %s", S1X.TouchEnabled and "Available" or "Unavailable")

                local stats = ui:GetStats()
                if type(stats) == "table" then
                    ImGui.Text("Tiles: %s", tostring(stats.Tiles or 0))
                    ImGui.Text("EditableImage memory: %s bytes", tostring(stats.EditableImageBytes or 0))
                    ImGui.Text("Image instances: %s", tostring(stats.Instances or 0))
                end

                ImGui.Separator()
                ImGui.Text("Discord")
                ImGui.TextDisabled("discord.gg/Kr2pvPfEUR")
                ImGui.EndTabItem()
            end

            ImGui.EndTabBar()
        end

        ImGui.Separator()
        ImGui.TextDisabled("S1X  |  Custom ImGui for Roblox")
    end

    ImGui.End()

    if state.referenceDemo then
        ImGui.ShowDemoWindow()
    end

    if state.plotDemo and state.extensions.ImPlot then
        state.extensions.ImPlot.ShowDemoWindow(true)
    end

    if state.plot3DDemo and state.extensions.ImPlot3D then
        state.extensions.ImPlot3D.ShowDemoWindow(true)
    end

    if state.showEditor and state.editor then
        ImGui.Begin("S1X | Code Editor")
        state.editor:Render("TextEditor")
        ImGui.End()
    end

    if state.showMemory and state.memoryEditor then
        state.memoryEditor:DrawWindow("S1X | Memory Editor", state.memoryData)
    end

    if state.showNodes and state.extensions.ImNodes then
        local ImNodes = state.extensions.ImNodes
        ImGui.Begin("S1X | Node Editor")
        ImNodes.BeginNodeEditor()

        ImNodes.BeginNode(1)
        ImNodes.BeginNodeTitleBar()
        ImGui.Text("Input")
        ImNodes.EndNodeTitleBar()
        ImNodes.BeginOutputAttribute(2)
        ImGui.Text("Value")
        ImNodes.EndOutputAttribute()
        ImNodes.EndNode()

        ImNodes.BeginNode(3)
        ImNodes.BeginNodeTitleBar()
        ImGui.Text("Output")
        ImNodes.EndNodeTitleBar()
        ImNodes.BeginInputAttribute(4)
        ImGui.Text("Input")
        ImNodes.EndInputAttribute()
        ImNodes.EndNode()

        ImNodes.Link(1, 2, 4)
        ImNodes.EndNodeEditor()
        ImGui.End()
    end
end)
