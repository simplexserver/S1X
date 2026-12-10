# Roblox executor support

S1X includes a loader intended for Roblox executor environments. It retrieves the adapter and Dear ImGui bundle, initializes the renderer, then exposes the API as S1X.ImGui.

## Requirements

The executor runtime must provide:

- game:HttpGet and loadstring
- Roblox EditableImage support
- Content.fromObject

The loader tries jsDelivr first and GitHub's raw host as a fallback. It retries failed downloads. When the executor provides readfile, writefile and makefolder, the large ImGui bundle is cached under S1X/0.3.0/ for subsequent launches.

## Mobile and text input

S1X maps a single active finger to ImGui pointer input. Taps activate controls, dragging moves windows, and scrollable regions respond to touch.

Pass TextProxy = true to enable native keyboard input for ImGui text fields. The proxy stays inactive until a text field is selected, so opening S1X or tapping ordinary controls will not summon the keyboard.

## Layout and rendering

The first application window is centered and sized against the renderer's actual display surface. It can be moved and resized after the initial frame.

Renderer tuning options are available through S1X.Init:

| Option | Effect |
| --- | --- |
| RenderScale | Controls display resolution used by the renderer. |
| RenderRate | Maximum tile redraw rate. |
| BusyRenderRate | Optional redraw rate while moving, resizing or scrolling. |
| RedrawBudget | Optional per-frame time budget for rasterizing changed tiles. |

The backend uses Luau software rasterization and EditableImage tiles. Rendering cost depends on the number of changed tiles and the complexity of the interface.
