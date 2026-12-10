# S1X

S1X is a Luau interface library for Roblox with a familiar immediate-mode workflow, a native Roblox GUI renderer, reusable controls, icon handling, and runtime diagnostics.

## Features

- Draggable, responsive windows with desktop and touch input
- Tabs, sections, labels, paragraphs, buttons, toggles, sliders, dropdowns, text inputs, keybinds, and color presets
- Theme customization and a small built-in icon registry
- FPS, ping, and memory diagnostics
- Explicit cleanup for connections and UI instances
- Readable source modules and a generated executor bundle

S1X uses Roblox GUI instances as its rendering backend. Its API is inspired by Dear ImGui's immediate-mode workflow; it is not a source-compatible port of Dear ImGui's C++ API.

## Quick start

```lua
local S1X = loadstring(game:HttpGet("https://raw.githubusercontent.com/simplexserver/S1X/main/loader.lua"))()

local window = S1X.CreateWindow({
    Title = "S1X"
})

local tab = window:AddTab("Main", "home")
local section = tab:AddSection("Controls")

section:AddToggle("Enabled", true, function(value)
    print("Enabled:", value)
end)

section:AddButton("Notify", function()
    window:Notify("S1X", "The interface is running.")
end)
```

## Repository layout

```text
S1X/
  src/
    UI/
    Features/
  dist/
  examples/
  docs/
  tools/
  loader.lua
  example.lua
```

- `src/` contains the readable source modules.
- `dist/S1X.lua` is the generated single-file bundle.
- `loader.lua` downloads and executes the bundle.
- `example.lua` demonstrates the main API.
- `examples/TrainingPanel.lua` demonstrates a practice settings panel.

## Build

Run from the repository root:

```bash
python tools/build.py
```

The build script concatenates the source modules into `dist/S1X.lua`.

## Documentation

- [API reference](docs/API.md)
- [Runtime notes](docs/EXECUTORS.md)
- [Icons](docs/ICONS.md)
- [Legacy source notes](docs/LEGACY_NOTES.md)

## Development status

S1X is an early development build. Test it in your target Roblox client and executor before depending on it. Executor APIs differ, so hidden GUI behavior and HTTP support may vary between environments.
