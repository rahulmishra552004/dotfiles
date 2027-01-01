#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
export PKG_CONFIG_PATH="$PWD/fuzzel:/usr/lib/pkgconfig:/usr/share/pkgconfig"
build=$(mktemp -d)
trap 'rm -rf "$build"' EXIT
meson setup "$build" fuzzel --wrap-mode=nodownload -Dsvg-backend=resvg -Denable-cairo=enabled --buildtype=release
ninja -C "$build" fuzzel
install -Dm755 "$build/fuzzel" "$HOME/.local/bin/sora-fuzzel"
bash ../arch/sora/.config/sora-monitor/build.sh
