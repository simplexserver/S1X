from pathlib import Path
import os
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
UPSTREAM = ROOT / "vendor" / "imgui-luau"
BUNDLE = UPSTREAM / "build" / "ImGui.luau"
OUTPUT = ROOT / "dist" / "ImGui.lua"

if not (UPSTREAM / "tools" / "bundle.py").is_file():
    raise SystemExit("Missing vendor/imgui-luau. Run the S1X vendor workflow first.")

environment = os.environ.copy()
environment.setdefault("IMGUI_BUNDLE_STRICT", "1")

subprocess.run(
    [sys.executable, "tools/bundle.py"],
    cwd=UPSTREAM,
    env=environment,
    check=True
)

if not BUNDLE.is_file():
    raise SystemExit("Dear ImGui build did not produce build/ImGui.luau.")

OUTPUT.parent.mkdir(parents=True, exist_ok=True)
OUTPUT.write_bytes(BUNDLE.read_bytes())

print(f"Built {OUTPUT.relative_to(ROOT)} ({OUTPUT.stat().st_size:,} bytes)")
