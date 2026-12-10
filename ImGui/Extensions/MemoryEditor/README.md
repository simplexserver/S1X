# S1X Memory Editor

Hex editor for Luau buffers and byte tables. Includes address display, data preview, ASCII view and editable memory regions.

~~~lua
local MemoryEditor = S1X.LoadExtension("MemoryEditor")
local editor = MemoryEditor.new()
local data = buffer.create(0x1000)

editor:DrawWindow("S1X | Memory", data)
~~~

Use DrawContents when embedding the editor into an existing ImGui window.
