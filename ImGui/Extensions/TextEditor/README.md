# S1X Code Editor

Syntax-highlighting text editor for S1X Custom ImGui. Includes language definitions, cursor navigation, selection, undo/redo and text editing controls.

~~~lua
local TextEditor = S1X.LoadExtension("TextEditor")
local editor = TextEditor.new()

editor:SetLanguage(TextEditor.Language.Lua())
editor:SetText("local value = 1\nprint(value)")

ImGui.Begin("S1X | Editor")
editor:Render("Source")
ImGui.End()
~~~

Text input uses the S1X native text proxy when TextProxy is enabled.
