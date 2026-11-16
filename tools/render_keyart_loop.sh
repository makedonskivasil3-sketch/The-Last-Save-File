#!/bin/sh
# Renders the key-art loop to an MP4 (H.264) and a WebM (VP9), 8 s, 30 fps,
# 1344x752, seamless when played on repeat. Needs Godot 4.3 and ffmpeg (and
# xvfb-run on a server).
#   tools/render_keyart_loop.sh [out_dir]
set -e
cd "$(dirname "$0")/.."
OUT=${1:-build/keyart_loop}
GODOT=${GODOT:-godot}
mkdir -p "$OUT"
TMP=$(mktemp -d)
RUN="$GODOT --path . --rendering-driver opengl3 --fixed-fps 30 --resolution 1344x752"
command -v xvfb-run >/dev/null && [ -z "$DISPLAY" ] && RUN="xvfb-run -a -s '-screen 0 1400x800x24' $RUN"
"$GODOT" --headless --path . --import >/dev/null 2>&1 || true
eval "$RUN --write-movie '$TMP/loop.avi' -s res://tools/render_keyart_loop.gd"
# The recorder writes one frame past the loop; keep exactly 240.
ffmpeg -loglevel error -y -i "$TMP/loop.avi" -frames:v 240 -an -c:v libx264 -preset slow -crf 16 -pix_fmt yuv420p -movflags +faststart "$OUT/keyart_loop.mp4"
ffmpeg -loglevel error -y -i "$TMP/loop.avi" -frames:v 240 -an -c:v libvpx-vp9 -b:v 0 -crf 28 -row-mt 1 "$OUT/keyart_loop.webm"
rm -rf "$TMP"
echo "Written: $OUT/keyart_loop.mp4 $OUT/keyart_loop.webm"
