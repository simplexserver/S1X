# Runtime compatibility

The one-line loader uses game:HttpGet and loadstring to retrieve the S1X adapter and its bundled Dear ImGui core. The adapter then creates the Dear ImGui context and initializes the upstream Roblox renderer.

This is not a promise of compatibility with every executor. The selected renderer uses Roblox's EditableImage and Content.fromObject APIs. Roblox disables EditableImage use in published experiences unless the experience owner enables **Allow Mesh / Image APIs** in Studio or **Enable Mesh / Image APIs** in Creator Dashboard settings. S1X does not bypass that restriction.

The default renderer parent is the local player's PlayerGui. No executor-only Drawing API or hidden GUI parent is required by the adapter.

The upstream backend currently provides mouse and keyboard input. Touch and gamepad input are not wired up. Text input can use the optional hidden TextBox proxy through S1X.Init({TextProxy = true}).

For development in an experience you own, enable the required API and test with the bundled demo. For a regular Studio project, install the source as a ModuleScript and follow the upstream integration guide rather than using the executor loader.
