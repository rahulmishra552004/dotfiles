#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
case ${1-} in
  arch) extra=(desktop kitty yazi) ;;
  wsl) extra=() ;;
  *) echo "Usage: ./install.sh arch|wsl [--dry-run|--plugins]" >&2; exit 2 ;;
esac
case ${2-} in ''|--plugins|--dry-run) ;; *) exit 2 ;; esac
command -v stow >/dev/null || { echo "Install GNU Stow first" >&2; exit 1; }
link_configs() {
  stow --no-folding -t "$HOME" -d common "$@" bash git nvim tmux yazi
  if (( ${#extra[@]} )); then
    stow --no-folding -t "$HOME" -d arch "$@" "${extra[@]}"
  fi
}
link_configs -nv
if [[ ${2-} == --dry-run ]]; then exit 0; fi
link_configs
if [[ ${2-} == --plugins ]]; then
  python3 - <<'PY'
import json, os, subprocess
from pathlib import Path
home = Path.home()
nvim = Path(os.environ.get("XDG_DATA_HOME") or home / ".local/share") / "nvim"
pack = nvim / "site/pack/core/opt"
plugins = json.loads(Path("common/nvim/.config/nvim/nvim-pack-lock.json").read_text())["plugins"]
def install(path, url, rev):
    if path.exists():
        if not (path / ".git").exists():
            raise SystemExit(f"Inspect existing directory: {path}")
        return
    path.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run(["git", "clone", "--no-checkout", url, str(path)], check=True)
    subprocess.run(["git", "-C", str(path), "checkout", "--detach", rev], check=True)
for name, spec in plugins.items():
    install(pack / name, spec["src"], spec["rev"])
lazy = json.loads(Path("common/nvim/.config/nvim/lazy-lock.json").read_text())
for line in Path("lazy-plugins.txt").read_text().splitlines():
    name, url = line.split()
    install(nvim / "lazy" / name, url, lazy[name]["commit"])
for line in Path("tmux-plugins.lock").read_text().splitlines():
    repo, rev = line.split()
    install(home / ".tmux/plugins" / repo.split("/")[-1], "https://github.com/" + repo, rev)
PY
fi
