return function(G)
    assert(type(G) == "table", "S1X core bundle did not return a table")

    local ImGui = assert(G.ImGui, "S1X core is missing ImGui")
    local Renderer = assert(G.ImGui_ImplRoblox, "S1X core is missing the Roblox renderer")
    local RunService = game:GetService("RunService")
    local UserInputService = game:GetService("UserInputService")
    local active = false

    local S1X = {
        Version = "0.4.0",
        DearImGuiVersion = "1.93 WIP",
        Core = G,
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


    local extensionPaths = {
        ImCurveEdit = "ImCurveEdit/ImCurveEdit.lua",
        ImGradient = "ImGradient/ImGradient.lua",
        MemoryEditor = "MemoryEditor/MemoryEditor.lua",
        TextEditor = "TextEditor/TextEditor.lua",
        ImGuizmo = "ImGuizmo/ImGuizmo.lua",
        ImNodes = "ImNodes/ImNodes.lua",
        ImPlot = "ImPlot/ImPlot.lua",
        ImPlotDemo = "ImPlot/ImPlotDemo.lua",
        ImPlot3D = "ImPlot3D/ImPlot3D.lua",
        ImPlot3DDemo = "ImPlot3D/ImPlot3DDemo.lua",
        ImSequencer = "ImSequencer/ImSequencer.lua"
    }

    function S1X.LoadExtension(name, ...)
        local extensionPath = extensionPaths[name]
        assert(extensionPath, "Unknown S1X extension: " .. tostring(name))

        local cachePath = "S1X/0.4.0/extensions/" .. name .. ".lua"
        local source

        if type(readfile) == "function" then
            local ok, cached = pcall(readfile, cachePath)
            if ok and type(cached) == "string" and #cached > 100 then
                if loadstring(cached) then
                    source = cached
                end
            end
        end

        local lastError = "no response"
        if not source then
            local mirrors = {
                "https://cdn.jsdelivr.net/gh/simplexserver/S1X@main/ImGui/Extensions/",
                "https://raw.githubusercontent.com/simplexserver/S1X/main/ImGui/Extensions/"
            }

            for attempt = 1, 3 do
                for _, baseUrl in ipairs(mirrors) do
                    local ok, result = pcall(function()
                        return game:HttpGet(baseUrl .. extensionPath)
                    end)

                    if ok and type(result) == "string" and #result > 100 then
                        local chunk, compileError = loadstring(result)
                        if chunk then
                            source = result
                            if type(writefile) == "function" then
                                if type(makefolder) == "function" then
                                    pcall(makefolder, "S1X")
                                    pcall(makefolder, "S1X/0.4.0")
                                    pcall(makefolder, "S1X/0.4.0/extensions")
                                end
                                pcall(writefile, cachePath, source)
                            end
                            break
                        end
                        lastError = compileError
                    else
                        lastError = result
                    end
                end

                if source then
                    break
                end

                if attempt < 3 then
                    task.wait(0.35 * attempt)
                end
            end
        end

        if not source then
            error("[S1X] Failed to load extension " .. name .. ": " .. tostring(lastError), 2)
        end

        local chunk, compileError = loadstring(source)
        assert(chunk, "[S1X] Extension compile failed: " .. tostring(compileError))
        local factory = chunk()
        assert(type(factory) == "function", "[S1X] Extension did not return a module factory: " .. name)
        return factory(G, ...)
    end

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

        local textProxyEnabled = options.TextProxy == true
        if UserInputService.TouchEnabled and options.MobileTextProxy ~= nil then
            textProxyEnabled = options.MobileTextProxy == true
        end

        if textProxyEnabled then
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

        local function applyInitialWindowLayout()
            if not instance.InitialLayoutPending then
                return
            end

            -- Use the exact display size supplied to Dear ImGui by the renderer.
            -- Camera.ViewportSize can differ from ScreenGui.AbsoluteSize on mobile.
            local display = ImGui.GetIO().DisplaySize
            local viewportWidth = display.x
            local viewportHeight = display.y
            if viewportWidth <= 0 or viewportHeight <= 0 then
                return
            end

            local touch = UserInputService.TouchEnabled
            local widthRatio = touch and 0.92 or 0.78
            local heightRatio = touch and 0.82 or 0.78
            local maxWidth = touch and 760 or 980
            local maxHeight = touch and 900 or 820
            local width = math.min(viewportWidth * widthRatio, maxWidth, math.max(1, viewportWidth - 24))
            local height = math.min(viewportHeight * heightRatio, maxHeight, math.max(1, viewportHeight - 24))

            ImGui.SetNextWindowPos(
                G.ImVec2(viewportWidth * 0.5, viewportHeight * 0.5),
                G.ImGuiCond.Once,
                G.ImVec2(0.5, 0.5)
            )
            ImGui.SetNextWindowSize(
                G.ImVec2(width, height),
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
