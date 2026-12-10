# Legacy source notes

The previous script contains reusable interface and diagnostics ideas:

- FPS and ping display
- Configurable FOV and target-point values
- Prediction values as editable settings
- Team classification controls
- Guide color and tracer-origin settings
- A compact draggable panel with mobile touch input

The old script combines UI construction, player enumeration, visibility checks, overlays, team handling, and camera steering in a single render loop. S1X separates reusable controls and diagnostics from feature implementation so that developers can connect controls to systems in their own experiences.
