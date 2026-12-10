local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")

local Diagnostics = {}

local function readPing()
    local ok, value = pcall(function()
        local network = Stats.Network
        local incoming = network.ServerToClientPing:GetValue()
        local outgoing = network.ClientToServerPing:GetValue()
        return math.floor(((incoming + outgoing) * 0.5) * 1000 + 0.5)
    end)

    if ok then
        return value
    end

    return nil
end

local function readMemory()
    local ok, value = pcall(function()
        return math.floor(Stats:GetTotalMemoryUsageMb() + 0.5)
    end)

    if ok then
        return value
    end

    return nil
end

function Diagnostics.Attach(section)
    local fpsLabel = section:AddLabel("FPS: N/A")
    local pingLabel = section:AddLabel("Ping: N/A")
    local memoryLabel = section:AddLabel("Memory: N/A")
    local frames = 0
    local elapsed = 0
    local stopped = false
    local connection

    connection = RunService.RenderStepped:Connect(function(deltaTime)
        if stopped then
            return
        end

        frames += 1
        elapsed += deltaTime

        if elapsed >= 1 then
            local fps = math.floor(frames / elapsed + 0.5)
            local ping = readPing()
            local memory = readMemory()

            fpsLabel:Set("FPS: " .. tostring(fps))
            pingLabel:Set("Ping: " .. (ping and (tostring(ping) .. " ms") or "unavailable"))
            memoryLabel:Set("Memory: " .. (memory and (tostring(memory) .. " MB") or "unavailable"))

            frames = 0
            elapsed = 0
        end
    end)

    local handle = {
        Stop = function()
            if stopped then
                return
            end
            stopped = true
            if connection then
                connection:Disconnect()
                connection = nil
            end
        end
    }

    if section._window and section._window._RegisterCleanup then
        section._window:_RegisterCleanup(handle.Stop)
    end

    return handle
end

return Diagnostics
