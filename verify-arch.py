#!/usr/bin/env python3
"""Read-only checks for the Sora desktop after login."""
import json
import os
from pathlib import Path
import subprocess

root = Path(__file__).resolve().parent
home = Path.home()
errors = []


def check(label, items, valid):
    failed = [str(item) for item in items if not valid(item)]
    print(f"{label}: {len(items)-len(failed)}/{len(items)}")
    errors.extend(f"{label}: {item}" for item in failed)


def output(*args):
    return subprocess.run(args, cwd=root, capture_output=True, text=True, check=True).stdout


links = {}
for name in output("git", "ls-files", "-z", "common", "arch").split("\0"):
    if name:
        target = home.joinpath(*Path(name).parts[2:])
        links[target] = root / name
check("Stow links", links, lambda p: p.is_symlink() and p.is_file() and p.resolve() == links[p])

nvim = Path(os.getenv("XDG_DATA_HOME") or home / ".local/share") / "nvim"
config = root / "common/nvim/.config/nvim"
plugins = {}
for name, spec in json.loads((config / "nvim-pack-lock.json").read_text())["plugins"].items():
    plugins[nvim / "site/pack/core/opt" / name] = spec["rev"]
for name, spec in json.loads((config / "lazy-lock.json").read_text()).items():
    plugins[nvim / "lazy" / name] = spec["commit"]
for line in (root / "tmux-plugins.lock").read_text().splitlines():
    repo, revision = line.split()
    plugins[home / ".tmux/plugins" / Path(repo).name] = revision


def matches(path):
    try:
        return (path / ".git").exists() and output("git", "-C", path, "rev-parse", "HEAD").strip() == plugins[path]
    except subprocess.CalledProcessError:
        return False


check("Plugin revisions", plugins, matches)
installed = set(output("pacman", "-Qq").splitlines())
check("Arch packages", (root / "setup/packages.txt").read_text().split(), installed.__contains__)
check("Sora executables", "clip focus fuzzel lock monitor network power session shot volume".split(),
      lambda name: os.access(home / ".local/bin" / ("sora-" + name), os.X_OK))
units = "hypridle sora-arch sora-monitor sora-stats sora-clipboard@text sora-clipboard@image".split()
check("Active desktop services", units, lambda unit: subprocess.run(
    ["systemctl", "--user", "is-active", "--quiet", unit]).returncode == 0)
for error in errors:
    print("Check", error)
raise SystemExit(bool(errors))
