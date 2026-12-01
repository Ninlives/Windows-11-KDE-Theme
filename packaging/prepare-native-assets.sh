#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Unified Windows 11 26H2 native asset preparation and cryptographic verification.
# Supports both:
#   - Maintainer checkouts with ./26H2 (or $WM_26H2_SOURCE / $WM_NATIVE_RESOURCE_SOURCE)
#   - Unified release archives containing pre-bundled ./native-assets/{core,cursors,shell-assets}
# Fails closed (exit 1) if any required asset group is missing or fails verification.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
# shellcheck source=scripts/cursor-assets.sh
source "$root/scripts/cursor-assets.sh"

[ "$EUID" -ne 0 ] || { echo "Prepare native resources as the desktop user, not root." >&2; exit 1; }

bundle_mode=0
bundle_root="$root/native-assets"
if [ "${1:-}" = "--bundle" ]; then
    bundle_mode=1
    if [ -n "${2:-}" ]; then
        bundle_root="$2"
    fi
fi

data="${XDG_DATA_HOME:-$HOME/.local/share}/windows-modern"
if [ "$bundle_mode" -eq 1 ]; then
    core_out="$bundle_root/core"
    cursor_out="$bundle_root/cursors"
    shell_out="$bundle_root/shell-assets"
else
    core_out="${WM_NATIVE_ASSETS_DIR:-$data/native-assets}"
    cursor_out="${WM_CURSOR_ASSETS_DIR:-$data/cursor-assets}"
    shell_out="${WM_SHELL_ASSETS_DIR:-$data/shell-assets}"
fi

raw_source="${WM_NATIVE_RESOURCE_SOURCE:-${WM_26H2_SOURCE:-}}"
if [ -z "$raw_source" ] && [ -f "$root/26H2/Windows/Fonts/SegoeIcons.ttf" ]; then
    raw_source="$root/26H2"
fi

bundled_core="$root/native-assets/core"
bundled_cursors="$root/native-assets/cursors"
bundled_shell="$root/native-assets/shell-assets"
build_id="${WM_26H2_BUILD:-26300.9974}"

verify_core() {
    local dir="$1"
    [ -f "$dir/manifest.json" ] &&
        [ -f "$dir/sounds/windows-modern/index.theme" ] &&
        [ -f "$dir/sounds/windows-modern-light/index.theme" ] &&
        [ -f "$dir/fonts/segoeui.ttf" ] &&
        [ -f "$dir/fonts/SegUIVar.ttf" ] &&
        [ -f "$dir/fonts/consola.ttf" ] &&
        [ -f "$dir/fonts/CascadiaMono.ttf" ] &&
        python3 -I "$root/scripts/check-native-icon-import.py" --check-light "$dir" "$root/scripts/native-assets-map.json" >/dev/null &&
        python3 -I "$root/scripts/check-native-wallpaper.py" "$dir" "$dir/wallpapers/Windows-modern" Windows-modern >/dev/null &&
        python3 -I "$root/scripts/check-native-wallpaper.py" "$dir" "$dir/wallpapers/Windows-modern-lock" Windows-modern-lock >/dev/null
}

verify_cursors() {
    local dir="$1"
    [ -f "$dir/manifest.json" ] &&
        cursor_assets_valid "$dir/$NATIVE_CURSOR_THEME" &&
        python3 -I "$root/scripts/import-cursor-assets.py" --verify "$dir" >/dev/null
}

verify_cursors_source() {
    local dir="$1"
    [ -f "$dir/manifest.json" ] &&
        cursor_assets_valid "$dir/$NATIVE_CURSOR_THEME" &&
        python3 -I "$root/scripts/import-cursor-assets.py" --verify-source "$dir" >/dev/null
}

verify_shell() {
    local dir="$1"
    [ -f "$dir/manifest.json" ] &&
        [ -f "$dir/account/default.png" ] &&
        python3 -I "$root/scripts/import-shell-assets.py" --verify "$dir" >/dev/null
}

copy_tree_atomic() {
    local src="$1" dst="$2" parent stage
    [ "$(cd "$src" && pwd -P)" != "$(mkdir -p "$dst" && cd "$dst" && pwd -P)" ] || return 0
    parent="$(dirname "$dst")"
    mkdir -p "$parent"
    stage="$(mktemp -d "$parent/.wm-assets.XXXXXX")"
    cp -a "$src" "$stage/new"
    if [ -e "$dst" ] || [ -L "$dst" ]; then
        mv "$dst" "$stage/prev"
    fi
    if mv "$stage/new" "$dst"; then
        rm -rf "$stage"
        return 0
    fi
    [ ! -e "$stage/prev" ] || mv "$stage/prev" "$dst" || true
    rm -rf "$stage"
    return 1
}

# ── 1. Core assets (icons, icons-light, fonts, wallpapers, sounds) ──
core_ready=0
if [ -n "$raw_source" ]; then
    if [ -d "$raw_source" ] && [ -f "$core_out/manifest.json" ] &&
       { [ "$bundle_mode" -eq 0 ] || ! grep -Fq '"source_path"' "$core_out/manifest.json"; } &&
       python3 -I "$root/scripts/check-nixos-assets.py" "$core_out" "$raw_source" "$root/scripts/native-assets-map.json" >/dev/null 2>&1 &&
       verify_core "$core_out"; then
        core_ready=1
    elif [ "$bundle_mode" -eq 0 ] && [ -d "$raw_source" ] && [ -f "$bundled_core/manifest.json" ] &&
         python3 -I "$root/scripts/check-nixos-assets.py" "$bundled_core" "$raw_source" "$root/scripts/native-assets-map.json" >/dev/null 2>&1 &&
         verify_core "$bundled_core"; then
        copy_tree_atomic "$bundled_core" "$core_out"
        verify_core "$core_out"
        core_ready=1
    else
        import_flags=()
        if [ "$bundle_mode" -eq 1 ]; then
            import_flags+=(--no-remember-source)
        fi
        python3 -I "$root/scripts/import-windows-assets.py" "$raw_source" "${import_flags[@]}" --output "$core_out"
        verify_core "$core_out"
        core_ready=1
    fi
elif [ "$bundle_mode" -eq 0 ] && [ -f "$bundled_core/manifest.json" ]; then
    verify_core "$bundled_core" || { echo "Bundled native-assets/core failed integrity verification." >&2; exit 1; }
    if ! verify_core "$core_out" 2>/dev/null ||
       ! cmp -s "$bundled_core/manifest.json" "$core_out/manifest.json"; then
        copy_tree_atomic "$bundled_core" "$core_out"
    fi
    verify_core "$core_out"
    core_ready=1
elif verify_core "$core_out" 2>/dev/null; then
    core_ready=1
fi
[ "$core_ready" -eq 1 ] || {
    echo "Missing verified Windows 11 26H2 core assets (expected bundled ./native-assets/core or local ./26H2)." >&2
    exit 1
}

# ── 2. Cursor assets (Windows-Modern-26H2) ──
cursor_source="${WM_CURSOR_SOURCE:-$raw_source}"
cursor_ready=0
if [ -n "${WM_CURSOR_SOURCE:-}" ]; then
    python3 -I "$root/scripts/import-cursor-assets.py" "$cursor_source" --build "$build_id" --output "$cursor_out"
    verify_cursors "$cursor_out"
    cursor_ready=1
elif [ "$bundle_mode" -eq 0 ] && [ -f "$bundled_cursors/manifest.json" ]; then
    verify_cursors_source "$bundled_cursors" || { echo "Bundled native-assets/cursors failed integrity verification." >&2; exit 1; }
    if [ -w "$bundled_cursors/$NATIVE_CURSOR_THEME/cursors" ]; then
        python3 -I "$root/scripts/import-cursor-assets.py" --repair-symlinks "$bundled_cursors" >/dev/null 2>&1 || true
    fi
    if ! verify_cursors "$cursor_out" 2>/dev/null ||
       ! cmp -s "$bundled_cursors/manifest.json" "$cursor_out/manifest.json"; then
        copy_tree_atomic "$bundled_cursors" "$cursor_out"
        python3 -I "$root/scripts/import-cursor-assets.py" --repair-symlinks "$cursor_out" >/dev/null
    fi
    verify_cursors "$cursor_out"
    cursor_ready=1
elif verify_cursors "$cursor_out" 2>/dev/null; then
    cursor_ready=1
elif [ -f "$cursor_out/manifest.json" ] && [ -w "$cursor_out/$NATIVE_CURSOR_THEME/cursors" ] &&
     python3 -I "$root/scripts/import-cursor-assets.py" --repair-symlinks "$cursor_out" >/dev/null 2>&1 &&
     verify_cursors "$cursor_out" 2>/dev/null; then
    cursor_ready=1
elif [ -n "$cursor_source" ] && [ -f "$cursor_source/Windows/Cursors/aero_arrow.cur" ]; then
    python3 -I "$root/scripts/import-cursor-assets.py" "$cursor_source" --build "$build_id" --output "$cursor_out"
    verify_cursors "$cursor_out"
    cursor_ready=1
fi
[ "$cursor_ready" -eq 1 ] || {
    echo "Missing verified Windows 11 26H2 cursor assets (expected bundled ./native-assets/cursors or local ./26H2)." >&2
    exit 1
}

# ── 3. Shell assets (Sysbatt, SearchIcons, TaskView, default portrait, Explorer menu) ──
shell_ready=0
if [ -n "${WM_26H2_SOURCE:-}" ] &&
   [ -f "$raw_source/Windows/SystemApps/MicrosoftWindows.Client.Core_cw5n1h2txyewy/SystemTray/Assets/Sysbatt.ttf" ]; then
    python3 -I "$root/scripts/import-shell-assets.py" "$raw_source" --build "$build_id" --output "$shell_out"
    verify_shell "$shell_out"
    shell_ready=1
elif [ "$bundle_mode" -eq 0 ] && [ -f "$bundled_shell/manifest.json" ]; then
    verify_shell "$bundled_shell" || { echo "Bundled native-assets/shell-assets failed integrity verification." >&2; exit 1; }
    if ! verify_shell "$shell_out" 2>/dev/null ||
       ! cmp -s "$bundled_shell/manifest.json" "$shell_out/manifest.json"; then
        copy_tree_atomic "$bundled_shell" "$shell_out"
    fi
    verify_shell "$shell_out"
    shell_ready=1
elif verify_shell "$shell_out" 2>/dev/null; then
    shell_ready=1
elif [ -n "$raw_source" ] &&
     [ -f "$raw_source/Windows/SystemApps/MicrosoftWindows.Client.Core_cw5n1h2txyewy/SystemTray/Assets/Sysbatt.ttf" ]; then
    python3 -I "$root/scripts/import-shell-assets.py" "$raw_source" --build "$build_id" --output "$shell_out"
    verify_shell "$shell_out"
    shell_ready=1
fi
[ "$shell_ready" -eq 1 ] || {
    echo "Missing verified Windows 11 26H2 shell assets (expected bundled ./native-assets/shell-assets or local ./26H2)." >&2
    exit 1
}
