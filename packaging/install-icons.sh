#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# ───────────────────────────────────────────────────────────────────
#  install-icons.sh — Windows 11 26H2 icon pack (Dark base + Light overlay)
# ───────────────────────────────────────────────────────────────────
# shellcheck source=scripts/install-lib.sh
source "$(dirname "$0")/install-lib.sh"

THEME_NAME="windows-modern"
LIGHT_THEME_NAME="windows-modern-light"
PROJECT_DIR="$SRC_DIR"
DARK_META_DIR="$PROJECT_DIR/icons/$THEME_NAME"
LIGHT_META_DIR="$PROJECT_DIR/icons/$LIGHT_THEME_NAME"
THEME_DIR="$ICONS_DIR/$THEME_NAME"
LIGHT_THEME_DIR="$ICONS_DIR/$LIGHT_THEME_NAME"

if [ ! -f "$DARK_META_DIR/index.theme" ] || [ ! -f "$LIGHT_META_DIR/index.theme" ]; then
    err "Icon theme metadata missing in $PROJECT_DIR/icons/"
    exit 1
fi

ensure_native_assets || exit 1
python3 -I "$PROJECT_DIR/scripts/check-native-icon-import.py" --check-light \
    "$NATIVE_ASSETS_DIR" "$PROJECT_DIR/scripts/native-assets-map.json" || exit 1

info "Installing Windows 11 26H2 icon pack ($THEME_NAME + $LIGHT_THEME_NAME)..."
ensure_dir "$ICONS_DIR"

stage="$(mktemp -d "$ICONS_DIR/.windows-modern-icons.XXXXXX")"
cleanup() { rm -rf "$stage"; }
trap cleanup EXIT

cp -a "$DARK_META_DIR" "$stage/$THEME_NAME"
cp -a --remove-destination "$NATIVE_ASSETS_DIR/icons/." "$stage/$THEME_NAME/"

cp -a "$LIGHT_META_DIR" "$stage/$LIGHT_THEME_NAME"
cp -a --remove-destination "$NATIVE_ASSETS_DIR/icons-light/." "$stage/$LIGHT_THEME_NAME/"

rm -rf "$THEME_DIR" "$LIGHT_THEME_DIR"
mv "$stage/$THEME_NAME" "$THEME_DIR"
mv "$stage/$LIGHT_THEME_NAME" "$LIGHT_THEME_DIR"
trap - EXIT
rm -rf "$stage"

if [ "$UID" -eq 0 ]; then
    ensure_dir "/usr/share/windows-modern/native-assets"
    cp -f "$NATIVE_ASSETS_DIR/manifest.json" "/usr/share/windows-modern/native-assets/manifest.json"
    rm -rf "/usr/share/windows-modern/native-assets/icons"
    cp -a "$NATIVE_ASSETS_DIR/icons" "/usr/share/windows-modern/native-assets/icons"
fi

if command -v gtk-update-icon-cache &>/dev/null; then
    for dir in "$THEME_DIR" "$LIGHT_THEME_DIR"; do
        gtk-update-icon-cache -f "$dir" &>/dev/null || true
    done
fi
purge_plasma_svg_and_icon_caches

info "Icons installed ($THEME_NAME + $LIGHT_THEME_NAME)"

if is_batch || [ "$UID" -eq 0 ]; then
    exit 0
fi

if command -v kwriteconfig6 &>/dev/null; then
    active_theme="$THEME_NAME"
    if command -v kreadconfig6 >/dev/null &&
       [ "$(kreadconfig6 --file kdeglobals --group General --key ColorScheme)" = WindowsModernLight ]; then
        active_theme="$LIGHT_THEME_NAME"
    fi
    step "Applying icon theme ($active_theme)"
    kwriteconfig6 --file kdeglobals --group Icons --key Theme "$active_theme"
    kwriteconfig6 --file kcmicons --group Icons --key Theme "$active_theme"

    purge_plasma_svg_and_icon_caches
    if command -v kbuildsycoca6 &>/dev/null; then
        step "Refreshing KDE icon cache"
        kbuildsycoca6 --noincremental &>/dev/null || true
    fi
    if command -v busctl &>/dev/null; then
        busctl --user emit /KGlobalSettings org.kde.KGlobalSettings notifyChange ii 4 0 &>/dev/null || true
        for group in 0 1 2 3 4 5; do
            busctl --user emit /KIconLoader org.kde.KIconLoader iconChanged i "$group" &>/dev/null || true
        done
    fi
else
    warn "kwriteconfig6 not found — icon theme installed but not activated."
    warn "Set it manually in System Settings > Appearance > Icons."
fi
