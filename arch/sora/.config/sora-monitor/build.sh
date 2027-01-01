#!/bin/bash
set -eu
cd "$(dirname "$0")"
gcc -O2 -Wall -Wextra -Wno-unused-parameter monitor.c -o monitor.new \
 -I/usr/include/{gtk-3.0,gtk-layer-shell,glib-2.0,cairo,pango-1.0,harfbuzz,gdk-pixbuf-2.0,atk-1.0,freetype2} \
 -I/usr/lib/glib-2.0/include -lgtk-layer-shell -lgtk-3 -lgdk-3 -lgdk_pixbuf-2.0 -lgobject-2.0 -lglib-2.0 -lcairo -lm
mv monitor.new "$HOME/.local/bin/sora-monitor"
