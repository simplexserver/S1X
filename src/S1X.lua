return function(G)
    assert(type(G) == "table", "S1X core bundle did not return a table")

    local ImGui = assert(G.ImGui, "S1X core is missing ImGui")
    local Renderer = assert(G.ImGui_ImplRoblox, "S1X core is missing the Roblox renderer")
    local RunService = game:GetService("RunService")
    local UserInputService = game:GetService("UserInputService")
    local active = false

    local S1X = {
        Version = "0.2.0",
        DearImGuiVersion = "1.93 WIP",
        ImGui = ImGui,
        Renderer = Renderer,
        ImVec2 = G.ImVec2,
        ImVec4 = G.ImVec4,
        ImGuiCol = G.ImGuiCol,
        ImGuiStyleVar = G.ImGuiStyleVar,
        ImGuiConfigFlags = G.ImGuiConfigFlags,
        ImGuiWindowFlags = G.ImGuiWindowFlags,
        ImGuiTableFlags = G.ImGuiTableFlags,
        ImGuiTabBarFlags = G.ImGuiTabBarFlags,
        ImGuiTabItemFlags = G.ImGuiTabItemFlags,
        ImGuiCond = G.ImGuiCond,
        TouchEnabled = UserInputService.TouchEnabled
    }

    function S1X.Init(options)
        options = options or {}
        assert(not active, "S1X is already initialized")

        ImGui.CreateContext()

        local io = ImGui.GetIO()
        local configFlags = io.ConfigFlags

        if options.KeyboardNavigation ~= false then
            configFlags = bit32.bor(configFlags, G.ImGuiConfigFlags.NavEnableKeyboard)
        end

        if options.Docking ~= false then
            configFlags = bit32.bor(configFlags, G.ImGuiConfigFlags.DockingEnable)
        end

        io.ConfigFlags = configFlags

        local initialized, initError = pcall(Renderer.Init, options.Parent, options.RenderScale)

        if not initialized then
            ImGui.DestroyContext()
            error("S1X renderer initialization failed: " .. tostring(initError), 2)
        end

        if options.TextProxy == true then
            Renderer.SetTextProxy(true)
        end

        if options.RenderRate ~= nil then
            Renderer.SetRenderRate(options.RenderRate)
        end

        if options.BusyRenderRate ~= nil then
            Renderer.SetBusyRenderRate(options.BusyRenderRate)
        end

        if options.RedrawBudget ~= nil then
            Renderer.SetRedrawBudget(options.RedrawBudget)
        end

        local instance = {
            ImGui = ImGui,
            Renderer = Renderer,
            Destroyed = false,
            Connection = nil,
            InitialLayoutPending = options.AutoWindowLayout ~= false
        }

        local renderScale = options.RenderScale or 1

        local function applyInitialWindowLayout()
            if not instance.InitialLayoutPending then
                return
            end

            local camera = workspace.CurrentCamera
            if not camera then
                return
            end

            local viewport = camera.ViewportSize
            if viewport.X <= 0 or viewport.Y <= 0 then
                return
            end

            local touch = UserInputService.TouchEnabled
            local widthRatio = touch and 0.92 or 0.78
            local heightRatio = touch and 0.82 or 0.78
            local maxWidth = touch and 760 or 980
            local maxHeight = touch and 900 or 820
            local width = math.min(viewport.X * widthRatio, maxWidth)
            local height = math.min(viewport.Y * heightRatio, maxHeight)
            width = math.min(width, math.max(180, viewport.X - 24))
            height = math.min(height, math.max(180, viewport.Y - 24))

            ImGui.SetNextWindowPos(
                G.ImVec2(viewport.X * renderScale * 0.5, viewport.Y * renderScale * 0.5),
                G.ImGuiCond.Once,
                G.ImVec2(0.5, 0.5)
            )
            ImGui.SetNextWindowSize(
                G.ImVec2(width * renderScale, height * renderScale),
                G.ImGuiCond.Once
            )

            instance.InitialLayoutPending = false
        end

        active = true

        function instance:Step(draw)
            assert(type(draw) == "function", "S1X Step expects a draw callback")
            assert(not self.Destroyed, "S1X instance has been destroyed")

            Renderer.NewFrame()
            ImGui.NewFrame()
            applyInitialWindowLayout()
            draw(ImGui, S1X)
            ImGui.Render()
            Renderer.RenderDrawData(ImGui.GetDrawData())
        end

        function instance:Start(draw)
            assert(type(draw) == "function", "S1X Start expects a draw callback")
            assert(not self.Destroyed, "S1X instance has been destroyed")

            self:Stop()

            self.Connection = RunService.Stepped:Connect(function()
                local ok, stepError = pcall(self.Step, self, draw)

                if not ok then
                    self:Stop()
                    warn("[S1X] Render callback stopped: " .. tostring(stepError))
                end
            end)

            return self
        end

        function instance:Stop()
            if self.Connection then
                self.Connection:Disconnect()
                self.Connection = nil
            end

            return self
        end

        function instance:GetStats()
            return Renderer.GetStats()
        end

        function instance:Destroy()
            if self.Destroyed then
                return
            end

            self:Stop()
            pcall(Renderer.Shutdown)
            ImGui.DestroyContext()
            self.Destroyed = true
            active = false
        end

        return instance
    end

    return S1X
end
