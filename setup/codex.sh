#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
if [[ ! -e ~/.codex/config.toml && ! -L ~/.codex/config.toml ]]; then
    python3 - <<'PY'
import json
from pathlib import Path
home = Path.home()
with (home / ".codex/config.toml").open("x") as out:
    out.write(Path("codex.toml").read_text().replace("@HOME@",json.dumps(str(home),ensure_ascii=False)[1:-1]))
PY
fi
if ! command -v codex >/dev/null && [[ ! -e ~/.local/bin/codex ]]; then
    npm install --global --prefix "$HOME/.local" @openai/codex@0.180.0
fi
