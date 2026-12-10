# Runtime compatibility

The one-line loader uses game:HttpGet and loadstring to retrieve the S1X adapter and its bundled Dear ImGui core. The adapter then creates the Dear ImGui context and initializes the upstream Roblox renderer.

This is not a promise of compatibility with every executor. The selected renderer uses Roblox's EditableImage and Content.fromObject APIs. Roblox disables EditableImage use in published experiences unless the experience owner enables **Allow Mesh / Image APIs** in Studio or **Enable Mesh / Image APIs** in Creator Dashboard settings. S1X does not bypass that restriction.

The default renderer parent is the local player's PlayerGui. No executor-only Drawing API or hidden GUI parent is required by the adapter.

S1X supports mouse, keyboard and single-finger touch input. Multi-touch gestures and gamepad navigation are not implemented. The hidden TextBox text proxy is disabled on touch devices by default to prevent an unsolicited mobile keyboard. Set `MobileTextProxy = true` only when native iOS/Android text entry is needed; on desktop, `TextProxy = true` enables the proxy for alternate keyboard layouts and clipboard support.

The first application window and the built-in demo window are centered and sized against the renderer's actual display surface. Both remain movable and resizable after their initial layout.

For development in an experience you own, enable the required API and test with the bundled demo. For a regular Studio project, install the source as a ModuleScript and follow the upstream integration guide rather than using the executor loader.
