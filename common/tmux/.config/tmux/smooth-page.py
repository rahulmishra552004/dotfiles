"""Animate a tmux copy-mode page with quadratic easing."""
import subprocess
import sys
import time

pane, direction, height = sys.argv[1:4]
distance = max(1, int(height) if sys.argv[4:] == ["full"] else int(height) // 2)
start = time.monotonic()
moved = 0
for frame in range(1, 13):
    t = frame / 12
    eased = 2*t*t if t < .5 else 1 - 2*(1-t)**2
    target = round(distance * eased)
    if target == moved:
        continue
    time.sleep(max(0, start + .20*t - time.monotonic()))
    result = subprocess.run([
        "tmux", "send-keys", "-t", pane, "-X", "-N", str(target - moved),
        "scroll-" + direction, ";", "send-keys", "-t", pane, "-X", "middle-line"
    ])
    if result.returncode:
        break
    moved = target
