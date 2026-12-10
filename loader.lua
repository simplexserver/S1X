local url = "https://raw.githubusercontent.com/simplexserver/S1X/main/dist/S1X.lua"
local source = game:HttpGet(url)
local chunk, compileError = loadstring(source)

assert(chunk, "S1X loader compile failed: " .. tostring(compileError))

return chunk()
