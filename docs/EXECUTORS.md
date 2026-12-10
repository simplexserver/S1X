# Roblox executor support

S1X includes a loader for Roblox executor environments. It retrieves the compiled UI runtime, initializes the Roblox renderer and exposes the API through S1X.ImGui.

## Runtime

The executor must provide:

- game:HttpGet
- loadstring
- Roblox EditableImage support
- Content.fromObject

The loader tries jsDelivr and GitHub raw endpoints, retries failed downloads and uses a versioned source cache when readfile, writefile and makefolder are available.

## Input

S1X maps mouse, keyboard and single-finger touch input to Dear ImGui. Taps activate controls, dragging moves windows, and scrolling regions respond to touch.

Set TextProxy = true to enable native keyboard entry for ImGui text fields. The proxy remains inactive until a text field is selected.

## Layout and rendering

The first application window is centered and sized against the renderer's actual display surface. It can be moved and resized after the initial frame.

Renderer options are available through S1X.Init:

| Option | Effect |
| --- | --- |
| RenderScale | Controls the display resolution used by the renderer. |
| RenderRate | Maximum tile redraw rate. |
| BusyRenderRate | Optional redraw rate while moving, resizing or scrolling. |
| RedrawBudget | Optional per-frame time budget for rasterizing changed tiles. |

S1X uses Luau software rasterization and EditableImage tiles. Rendering cost depends on the number of changed tiles and interface complexity.
