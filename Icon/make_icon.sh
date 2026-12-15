#!/bin/zsh
# Turns the square artwork in Icon/glow-icon.jpg into Icon/Glow.icns, the iPhone app icon and docs/icon.png.
set -euo pipefail
cd "$(dirname "$0")"
WORK=$(mktemp -d)
ICONSET="$WORK/Glow.iconset"
mkdir "$ICONSET"
swift make_icon.swift glow-icon.jpg "$WORK/icon_1024.png"
for size in 16 32 128 256 512; do
  sips -z $size $size "$WORK/icon_1024.png" --out "$ICONSET/icon_${size}x${size}.png" >/dev/null
  sips -z $((size * 2)) $((size * 2)) "$WORK/icon_1024.png" --out "$ICONSET/icon_${size}x${size}@2x.png" >/dev/null
done
iconutil -c icns -o Glow.icns "$ICONSET"
# iOS rounds the corners itself, so its icon is the full square.
sips -s format png -z 1024 1024 glow-icon.jpg --out ../iOS/Glow/Assets.xcassets/AppIcon.appiconset/icon.png >/dev/null
sips -s format png -z 256 256 glow-icon.jpg --out ../docs/icon.png >/dev/null
rm -rf "$WORK"
