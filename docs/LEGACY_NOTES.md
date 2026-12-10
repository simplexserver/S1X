# Legacy notes

The first S1X implementation used retained Roblox GUI instances and exposed CreateWindow, AddTab and AddSection. That implementation has been removed from the active source tree.

The current S1X API wraps the Dear ImGui Luau port. Applications call ImGui functions every frame; the Roblox backend renders Dear ImGui draw data through EditableImages.

Old retained-mode examples and their icon registry are not compatible with the current API. Use example.lua and vendor/imgui-luau/examples/example_roblox for current examples.
