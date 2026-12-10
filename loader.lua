local mirrors = {
    "https://cdn.jsdelivr.net/gh/simplexserver/S1X@main/",
    "https://raw.githubusercontent.com/simplexserver/S1X/main/",
    "https://github.com/simplexserver/S1X/raw/refs/heads/main/"
}

local lastError = "no response"

for attempt = 1, 3 do
    for _, baseUrl in ipairs(mirrors) do
        local ok, source = pcall(function()
            return game:HttpGet(baseUrl .. "dist/S1X.lua")
        end)

        if ok and type(source) == "string" and #source > 100 then
            local chunk, compileError = loadstring(source)
            if chunk then
                return chunk()
            end
            lastError = compileError
        else
            lastError = source
        end
    end

    if attempt < 3 then
        task.wait(0.35 * attempt)
    end
end

error("[S1X] Unable to download the loader after 3 attempts: " .. tostring(lastError), 0)
