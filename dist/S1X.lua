local baseUrl = "https://raw.githubusercontent.com/simplexserver/S1X/main/"

local function execute(path)
    local source = game:HttpGet(baseUrl .. path)
    local chunk, compileError = loadstring(source)

    assert(chunk, "S1X failed to compile " .. path .. ": " .. tostring(compileError))

    return chunk()
end

local core = execute("dist/ImGui.lua")
local createS1X = execute("src/S1X.lua")

return createS1X(core)
