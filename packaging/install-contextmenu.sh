#!/bin/bash
# ───────────────────────────────────────────────────────────────────
#  install-contextmenu.sh — Windows 11 Desktop Context Menu (C++ ContainmentActions)
# ───────────────────────────────────────────────────────────────────
# shellcheck source=scripts/install-lib.sh
source "$(dirname "$0")/install-lib.sh"
prepare_module_sources

dir="$SRC_DIR/plasma/containmentactions/org.kde.windowsmodern.contextmenu"
[ -f "$dir/CMakeLists.txt" ] || { warn "Desktop Context Menu source not found — skipping."; exit 0; }

info "Installing Desktop Context Menu (C++)..."

plugin_id="org.kde.windowsmodern.contextmenu"
stage_dir="$(mktemp -d)"
trap 'rm -rf -- "$stage_dir"' EXIT
plugin_src=""

if fetch_prebuilt_plugin "$plugin_id" "$stage_dir/$plugin_id.so"; then
    plugin_src="$stage_dir/$plugin_id.so"
else
    if ! command -v cmake &>/dev/null; then
        warn "cmake not found — keeping stock Plasma desktop right-click menu."
        exit 0
    fi
    build_dir="$stage_dir/build"
    if cmake -S "$dir" -B "$build_dir" -DCMAKE_BUILD_TYPE=Release >/dev/null 2>&1 &&
       cmake --build "$build_dir" --parallel "$(nproc 2>/dev/null || echo 2)" >/dev/null 2>&1; then
        plugin_src="$(find "$build_dir" -name "$plugin_id.so" -print -quit)"
    else
        warn "Desktop Context Menu build skipped (missing KF6/Plasma dev headers) — keeping stock menu."
        exit 0
    fi
fi

[ -n "$plugin_src" ] && [ -s "$plugin_src" ] || {
    warn "Desktop Context Menu binary not produced — keeping stock menu."
    exit 0
}

installed_ok=0
if [ "$UID" -eq 0 ]; then
    qt_plug="$(bash "$SRC_DIR/scripts/qt-plugin-dir.sh" 2>/dev/null || echo /usr/lib64/qt6/plugins)"
    mkdir -p "$qt_plug/plasma/containmentactions"
    install -m 644 "$plugin_src" "$qt_plug/plasma/containmentactions/$plugin_id.so"
    installed_ok=1
else
    user_plug="$HOME/.local/lib/qt6/plugins/plasma/containmentactions"
    if [ -d "$HOME/.local/lib/qt-6/plugins" ] && [ ! -d "$HOME/.local/lib/qt6/plugins" ]; then
        user_plug="$HOME/.local/lib/qt-6/plugins/plasma/containmentactions"
    fi
    mkdir -p "$user_plug"
    install -m 755 "$plugin_src" "$user_plug/$plugin_id.so"
    ensure_user_qt_plugin_env
    installed_ok=1
fi

if [ "$installed_ok" -eq 1 ] && [ "$UID" -ne 0 ] && command -v kwriteconfig6 &>/dev/null; then
    layout_file="${XDG_CONFIG_HOME:-$HOME/.config}/plasma-org.kde.plasma.desktop-appletsrc"
    defaults_file="${XDG_DATA_HOME:-$HOME/.local/share}/plasma/shells/org.kde.plasma.desktop/contents/defaults"
    if ! is_batch; then
        stop_plasmashell
    fi
    python3 "$SRC_DIR/scripts/desktop-contextmenu.py" --layout "$layout_file" --defaults "$defaults_file" \
        || warn "Could not bind Desktop right-click to Windows 11 menu; select it in Desktop Folder Settings -> Mouse Actions."
    if ! is_batch; then
        restart_plasmashell
    fi
fi

step "Desktop Context Menu installed"
