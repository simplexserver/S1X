# S1X Custom ImGui Source

The ImGui directory contains both the Luau runtime and native C++ source distribution.

| Path | Contents |
| --- | --- |
| Core | Complete editable Luau core, widget/table/drawing code, demo, fonts, tests and Roblox renderer |
| Adapter | S1X Luau initialization, lifecycle and extension loader |
| Extensions | Optional Luau editors, plots, gizmos and sequencer modules |
| Tools | Luau bundle build script |
| Native/Core | Native C++ ImGui core, headers, complete demo and stb helpers |
| Native/backends | Full native platform and renderer backend collection |
| Native/Examples | Android NDK, GLFW desktop and native panel examples |
| Native/misc | Optional native C++ standard-library helpers |

## Luau

The Roblox runtime exposes S1X.ImGui and the raw module table as S1X.Core. The adapter is bundled into dist/S1X.lua.

Build it with:

~~~bash
python3 ImGui/Tools/build.py
~~~

## Native C++

The C++ implementation exposes ImGui:: and is built through ImGui/Native/CMakeLists.txt.

~~~bash
cmake -S ImGui/Native -B build/s1x-imgui
cmake --build build/s1x-imgui --config Release
~~~

See ImGui/Native/INSTALL.md and ImGui/Native/PORTING.md for platform setup and custom backend integration.
