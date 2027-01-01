#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
root="$HOME/.config/mozilla/firefox"
if [[ ! -f "$root/profiles.ini" ]]; then
    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT
    timeout 60 firefox --headless --no-remote --screenshot "$tmp/first.png" about:blank
fi
python3 - "$root" <<'PY'
import configparser, sys
from pathlib import Path
root = Path(sys.argv[1])
ini = configparser.RawConfigParser()
ini.read(root / "profiles.ini")
profiles = {ini[s]["Default"] for s in ini if s.startswith("Install") and "Default" in ini[s]}
if len(profiles) != 1:
    sys.exit("Cannot identify a unique default Firefox profile. Install setup/firefox files manually.")
profile = (root / profiles.pop()).resolve()
if not profile.is_relative_to(root.resolve()) or not profile.is_dir():
    sys.exit("Expected a local Firefox profile")
for src in Path("firefox").rglob("*"):
    if not src.is_file():
        continue
    dst = profile / src.relative_to("firefox")
    dst.parent.mkdir(exist_ok=True)
    if dst.is_symlink() and dst.resolve() == src.resolve():
        continue
    if dst.exists() or dst.is_symlink():
        sys.exit(f"Firefox config conflict: {dst}")
    dst.symlink_to(src.resolve())
PY
