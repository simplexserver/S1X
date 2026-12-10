# Icons

S1X accepts built-in icon names, Unicode glyphs, and Roblox image assets.

Register an image asset before creating a tab:

```lua
S1X.Icons.Register("custom", "rbxassetid://1234567890")
local tab = window:AddTab("Custom", "custom")
```

Useful icon catalogs:

- [Lucide](https://lucide.dev/icons/)
- [Iconsax](https://app.iconsax.io/)
- [Font Awesome](https://fontawesome.com/icons/)
- [Iconify](https://icon-sets.iconify.design/)
- [Heroicons](https://heroicons.com/)

Upload or use assets through Roblox and register their asset IDs. Review the license for each icon pack before redistributing artwork with S1X.
