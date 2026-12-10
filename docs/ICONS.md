# Icons and fonts

The old S1X icon registry belonged to the retained-mode UI and is no longer part of the active API. Dear ImGui renders text and symbols through its font atlas instead of assigning icons to tab objects.

The upstream bundle includes ProggyClean, ProggyTiny, ProggyForever, Cousine, DroidSans, Karla and Roboto. See [the upstream font notes](../vendor/imgui-luau/README.md).

For custom icon sets, use a font that contains the required glyphs and integrate it with Dear ImGui's font atlas. Check the font's license before distributing it with a project.
