#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
SOURCE_ICON="$PROJECT_DIR/LittleSpud/Assets.xcassets/AppIcon.appiconset/LittleSpudIcon-Light.png"
RES_DIR="$PROJECT_DIR/android/app/src/main/res"
STORE_DIR="$PROJECT_DIR/android/store-assets"

if [[ ! -f "$SOURCE_ICON" ]]; then
  echo "Missing iOS source icon: $SOURCE_ICON" >&2
  exit 1
fi

if ! command -v ffmpeg >/dev/null; then
  echo "FFmpeg is required to export the 32-bit Google Play listing icon." >&2
  exit 1
fi

densities=(mdpi hdpi xhdpi xxhdpi xxxhdpi)
legacy_sizes=(48 72 96 144 192)
adaptive_sizes=(108 162 216 324 432)
adaptive_background=111418

for index in "${!densities[@]}"; do
  output_dir="$RES_DIR/mipmap-${densities[$index]}"
  mkdir -p "$output_dir"
  sips --resampleHeightWidth "${legacy_sizes[$index]}" "${legacy_sizes[$index]}" \
    "$SOURCE_ICON" --out "$output_dir/ic_launcher.png" >/dev/null
  cp "$output_dir/ic_launcher.png" "$output_dir/ic_launcher_round.png"
  # The launcher masks the center 72dp of each 108dp adaptive layer.
  # Fit the complete approved composition there, with padding for launcher motion.
  adaptive_size="${adaptive_sizes[$index]}"
  artwork_size=$((adaptive_size * 2 / 3))
  foreground="$output_dir/ic_launcher_foreground.png"
  sips --resampleHeightWidth "$artwork_size" "$artwork_size" \
    "$SOURCE_ICON" --out "$foreground" >/dev/null
  sips --padToHeightWidth "$adaptive_size" "$adaptive_size" --padColor "$adaptive_background" \
    "$foreground" >/dev/null
done

mkdir -p "$STORE_DIR"
# Google Play requires RGBA PNG, even though the artwork itself is opaque.
play_icon_dir="$(mktemp -d "${TMPDIR:-/tmp}/tater-play-icon.XXXXXX")"
play_icon_rgb="$play_icon_dir/icon.png"
trap 'rm -f -- "$play_icon_rgb"; rmdir -- "$play_icon_dir"' EXIT
sips --resampleHeightWidth 512 512 -s format png "$SOURCE_ICON" --out "$play_icon_rgb" >/dev/null
ffmpeg -hide_banner -loglevel error -y -i "$play_icon_rgb" -frames:v 1 -vf format=rgba \
  -color_primaries bt709 -color_trc iec61966-2-1 -colorspace rgb -update 1 \
  "$STORE_DIR/little-spud-play-icon-512.png"

echo "Generated Android launcher icons and $STORE_DIR/little-spud-play-icon-512.png"
