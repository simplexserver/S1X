local BUILD = "0.4.0"

local mirrors = {
    "https://cdn.jsdelivr.net/gh/simplexserver/S1X@main/",
    "https://raw.githubusercontent.com/simplexserver/S1X/main/",
    "https://github.com/simplexserver/S1X/raw/refs/heads/main/"
}

local function waitBeforeRetry(attempt)
    task.wait(0.4 * attempt)
end

local function readCache(path, minimumSize)
    if type(readfile) ~= "function" then
        return nil
    end

    local ok, source = pcall(function()
        return readfile(path)
    end)

    if ok and type(source) == "string" and #source >= minimumSize then
        local chunk = loadstring(source)
        if chunk then
            return chunk
        end
    end

    return nil
end

local function writeCache(path, source)
    if type(writefile) ~= "function" then
        return
    end

    if type(makefolder) == "function" then
        pcall(makefolder, "S1X")
        pcall(makefolder, "S1X/" .. BUILD)
    end

    pcall(writefile, path, source)
end

local function execute(path, cachePath, minimumSize)
    local cachedChunk = readCache(cachePath, minimumSize)
    if cachedChunk then
        return cachedChunk()
    end

    local lastError = "no response"

    for attempt = 1, 3 do
        for _, baseUrl in ipairs(mirrors) do
            local ok, source = pcall(function()
                return game:HttpGet(baseUrl .. path)
            end)

            if ok and type(source) == "string" and #source >= minimumSize then
                local chunk, compileError = loadstring(source)
                if chunk then
                    writeCache(cachePath, source)
                    return chunk()
                end
                lastError = compileError
            else
                lastError = source
            end
        end

        if attempt < 3 then
            waitBeforeRetry(attempt)
        end
    end

    error("[S1X] Failed to load " .. path .. ": " .. tostring(lastError), 0)
end

local core = execute(
    "dist/ImGui.lua",
    "S1X/" .. BUILD .. "/ImGui.lua",
    1000000
)

local createS1X = execute(
    "ImGui/Adapter/S1X.lua",
    "S1X/" .. BUILD .. "/Adapter.lua",
    1000
)

return createS1X(core)
