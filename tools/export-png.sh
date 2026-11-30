#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"

if ! command -v rsvg-convert &> /dev/null; then
    echo "Error: rsvg-convert not found. Install librsvg2-bin:"
    echo "  sudo apt install librsvg2-bin"
    exit 1
fi

RESOLUTIONS=("1920x1080" "2560x1440" "3840x2160")

# source:installed KDE theme
WALLPAPERS=(
    "origin-deep:LinxiraOS"
    "origin-glass:LinxiraOS-glass"
    "origin-light:LinxiraOS-light"
)

for entry in "${WALLPAPERS[@]}"; do
    source_name="${entry%%:*}"
    theme_name="${entry##*:}"
    svg="$ROOT_DIR/assets/wallpaper/${source_name}.svg"
    output_dir="$ROOT_DIR/usr/share/wallpapers/${theme_name}/contents/images"

    if [ ! -f "$svg" ]; then
        echo "Error: wallpaper SVG not found at $svg"
        exit 1
    fi

    mkdir -p "$output_dir"
    for res in "${RESOLUTIONS[@]}"; do
        width="${res%x*}"
        height="${res#*x}"
        output="$output_dir/${res}.png"
        echo "Exporting ${source_name} ${res} → $output"
        rsvg-convert -w "$width" -h "$height" "$svg" -o "$output"
        size=$(stat -f%z "$output" 2>/dev/null || stat -c%s "$output" 2>/dev/null)
        if [ "$size" -lt 10000 ]; then
            echo "  Warning: File size ($size bytes) is suspiciously small"
        fi
    done

    # cosmic-bg's image loader does not decode SVG; ship a 2560x1440 PNG for
    # the COSMIC background config as well as the KDE theme.
    background_dir="$ROOT_DIR/usr/share/backgrounds/linxira"
    mkdir -p "$background_dir"
    rsvg-convert -w 2560 -h 1440 "$svg" -o "$background_dir/${source_name}.png"
done

echo "Done. Exported ${#WALLPAPERS[@]} wallpapers at ${#RESOLUTIONS[@]} resolutions plus COSMIC PNGs."
