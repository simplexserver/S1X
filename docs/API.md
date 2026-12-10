# S1X API

S1X exposes a Luau UI API inspired by Dear ImGui's immediate-mode workflow. Roblox GUI instances provide the rendering backend. This is not a source-compatible port of Dear ImGui's C++ API.

## Load

```lua
local S1X = loadstring(game:HttpGet("https://raw.githubusercontent.com/simplexserver/S1X/main/loader.lua"))()
```

## Window

```lua
local window = S1X.CreateWindow({
    Title = "My window",
    Size = UDim2.fromOffset(690, 478),
    Theme = S1X.Theme
})
```

| Method | Description |
| --- | --- |
| `AddTab(name, icon)` | Adds a page and returns a tab. |
| `SetTitle(title)` | Changes the title. |
| `SetVisible(boolean)` | Shows or hides the window. |
| `Toggle()` | Toggles visibility. |
| `GetConfig()` | Returns registered control values. |
| `Notify(title, message, duration)` | Shows a notification. |
| `Destroy()` | Disconnects events and removes the UI. |

## Sections

```lua
local tab = window:AddTab("General", "settings")
local section = tab:AddSection("Main")
```

| Method | Description |
| --- | --- |
| `AddLabel(text)` | Adds a label with Set, Get, and Destroy methods. |
| `AddParagraph(title, content)` | Adds a heading and wrapped text. |
| `AddDivider()` | Adds a divider. |
| `AddSpacer(height)` | Adds vertical spacing. |
| `AddButton(text, callback)` | Adds a button. |
| `AddToggle(text, default, callback, id)` | Adds a boolean control. |
| `AddSlider(text, min, max, default, callback, step, id)` | Adds a numeric slider. |
| `AddDropdown(text, options, default, callback, id)` | Adds a cycling selection control. |
| `AddInput(text, default, callback, placeholder, id)` | Adds a text input. |
| `AddKeybind(text, default, callback, id)` | Adds a keyboard binding. |
| `AddColorPicker(text, default, callback, id)` | Adds a preset color selector. |

Stateful controls return `Get()` and `Set(value)` methods. Use colon syntax: `toggle:Set(false)`.

## Diagnostics

```lua
local diagnostics = S1X.Diagnostics.Attach(section)
diagnostics:Stop()
```

Diagnostics attach FPS, ping, and memory labels. The returned handle stops its update connection. Destroying the parent window also stops registered diagnostics.

## Icons

Tab icons accept a built-in name, a Unicode glyph, or an `rbxassetid://` image. Add aliases with:

```lua
S1X.Icons.Register("custom", "rbxassetid://123456789")
local tab = window:AddTab("Custom", "custom")
```

## Theme

Pass a theme table through `CreateWindow({Theme = theme})`. The default theme is available as `S1X.Theme`. Theme fields include `Background`, `Surface`, `SurfaceRaised`, `SurfaceHover`, `Border`, `Text`, `Muted`, `Accent`, `AccentSoft`, `Success`, `Danger`, `Warning`, and font values.
