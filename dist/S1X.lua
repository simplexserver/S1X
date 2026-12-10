local base = "https://raw.githubusercontent.com/simplexserver/S1X/main/src/"
local paths = {
    Theme = "UI/Theme.lua",
    Icons = "UI/Icons.lua",
    Components = "UI/Components.lua",
    Diagnostics = "Features/Diagnostics.lua",
    UI = "UI/init.lua"
}
local cache = {}

local function require_module(name)
    if cache[name] ~= nil then
        return cache[name]
    end

    local path = paths[name]
    assert(path, "S1X module not found: " .. tostring(name))

    local source = game:HttpGet(base .. path)
    local wrapped = "return function(require_module)\n" .. source .. "\nend"
    local compile, compileError = loadstring(wrapped)

    assert(compile, "S1X module compile failed (" .. name .. "): " .. tostring(compileError))

    local factory = compile()
    local result = factory(require_module)
    cache[name] = result

    return result
end

return require_module("UI")
