from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MODULES = [
    ("Theme", "src/UI/Theme.lua"),
    ("Icons", "src/UI/Icons.lua"),
    ("Components", "src/UI/Components.lua"),
    ("Diagnostics", "src/Features/Diagnostics.lua"),
    ("UI", "src/UI/init.lua"),
]

parts = [
    "local module_sources = {}",
    "local module_cache = {}",
]

for name, relative_path in MODULES:
    source = (ROOT / relative_path).read_text(encoding="utf-8").strip()
    parts.append(
        f'module_sources["{name}"] = function(require_module)\n{source}\nend'
    )

parts.extend([
    "local function require_module(name)",
    "    if module_cache[name] ~= nil then",
    "        return module_cache[name]",
    "    end",
    '    local factory = module_sources[name]',
    '    assert(factory, "S1X module not found: " .. tostring(name))',
    "    local result = factory(require_module)",
    "    module_cache[name] = result",
    "    return result",
    "end",
    'return require_module("UI")',
    "",
])

output = ROOT / "dist" / "S1X.lua"
output.parent.mkdir(parents=True, exist_ok=True)
output.write_text("\n\n".join(parts), encoding="utf-8")
print(f"Built {output.relative_to(ROOT)}")
