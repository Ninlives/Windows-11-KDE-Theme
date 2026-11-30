#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
data="${XDG_DATA_HOME:-$HOME/.local/share}/windows-modern"
output="${WM_NATIVE_ASSETS_DIR:-$data/native-assets}"
source="${WM_NATIVE_RESOURCE_SOURCE:-}"
[ "$EUID" -ne 0 ] || { echo "Import resources as the desktop user." >&2; exit 1; }
if [ -z "$source" ] && [ -n "${WM_26H2_SOURCE:-}" ]; then
    source="$WM_26H2_SOURCE"
elif [ -z "$source" ] && [ -f "$root/26H2/Windows/Fonts/SegoeIcons.ttf" ]; then
    source="$root/26H2"
elif [ -z "$source" ] && [ -f "$root/native-resources/resource-manifest.json" ]; then
    source="$root/native-resources"
    bash "$root/scripts/stage-native-resources.sh" --verify "$source"
fi
verify_output() {
    [ -f "$output/sounds/windows-modern/index.theme" ] &&
        [ -f "$output/sounds/windows-modern-light/index.theme" ] &&
        python3 "$root/scripts/check-native-icon-import.py" "$output" "$root/scripts/native-assets-map.json" &&
        python3 "$root/scripts/check-native-wallpaper.py" "$output" "$output/wallpapers/Windows-modern" Windows-modern &&
        python3 "$root/scripts/check-native-wallpaper.py" "$output" "$output/wallpapers/Windows-modern-lock" Windows-modern-lock
}
# A selected source must match the imported input, not just the output
# hashes and mapping. Never let an older valid cache override a new source.
if [ -f "$output/manifest.json" ]; then
    if [ -n "$source" ]; then
        if [ -d "$source" ] &&
            python3 "$root/scripts/check-nixos-assets.py" "$output" "$source" "$root/scripts/native-assets-map.json" &&
            verify_output; then
            exit 0
        fi
    else
        if verify_output; then
            exit 0
        fi
        if python3 "$root/scripts/import-windows-assets.py" --reuse --output "$output" && verify_output; then
            exit 0
        fi
    fi
fi
if [ -z "$source" ]; then
    source="$(bash "$root/scripts/stage-native-resources.sh" --resolve)"
fi
python3 "$root/scripts/import-windows-assets.py" "$source" --output "$output"
verify_output
