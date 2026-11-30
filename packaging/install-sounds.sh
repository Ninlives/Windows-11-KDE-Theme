#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# shellcheck source=scripts/install-lib.sh
source "$(dirname "$0")/install-lib.sh"

if [ "$UID" -eq 0 ]; then
    err "Run the sound theme installer as your desktop user."
    exit 1
fi
ensure_native_assets || exit 1
SOURCE="$NATIVE_ASSETS_DIR/sounds/windows-modern"
SOURCE_LIGHT="$NATIVE_ASSETS_DIR/sounds/windows-modern-light"
if [ ! -f "$SOURCE/index.theme" ] || [ ! -f "$SOURCE_LIGHT/index.theme" ]; then
    err "Missing verified Windows 11 26H2 sound themes in $NATIVE_ASSETS_DIR/sounds."
    exit 1
fi
SOUND_BASE="${XDG_DATA_HOME:-$HOME/.local/share}/sounds"
SOUND_DIR="$SOUND_BASE/windows-modern"
SOUND_DIR_LIGHT="$SOUND_BASE/windows-modern-light"
BACKUP_DIR="$HOME/.local/share/windows-modern/backup"
BACKUP="$BACKUP_DIR/sound-theme"
NOTIFYRC_FILE="${XDG_CONFIG_HOME:-$HOME/.config}/plasma_workspace.notifyrc"
NOTIFYRC_BACKUP="$BACKUP_DIR/plasma_workspace.notifyrc"
NOTIFYRC_NONE="$BACKUP_DIR/plasma_workspace.notifyrc.none"

ensure_dir "$SOUND_BASE"
rm -rf "$SOUND_DIR" "$SOUND_DIR_LIGHT"
cp -a "$SOURCE" "$SOUND_DIR"
if [ -f "$SOURCE_LIGHT/index.theme" ]; then
    cp -a "$SOURCE_LIGHT" "$SOUND_DIR_LIGHT"
fi

if command -v kwriteconfig6 >/dev/null && command -v kreadconfig6 >/dev/null; then
    ensure_dir "$BACKUP_DIR"
    if [ ! -f "$BACKUP" ]; then
        kreadconfig6 --file kdeglobals --group Sounds --key Theme --default ocean > "$BACKUP"
    fi
    target_sound_theme="windows-modern"
    if [ -f "$SOUND_DIR_LIGHT/index.theme" ] &&
       [ "$(kreadconfig6 --file kdeglobals --group General --key ColorScheme)" = "WindowsModernLight" ]; then
        target_sound_theme="windows-modern-light"
    fi
    kwriteconfig6 --notify --file kdeglobals --group Sounds --key Theme "$target_sound_theme"

    # Configure desktop session login chime (startkde -> desktop-login = imageres WAVE:5080)
    # and generic KNotification sound while keeping firmware/Plymouth/greeter/logout silent
    # and preserving any explicit user notification or mute preferences.
    if [ ! -L "$NOTIFYRC_FILE" ]; then
        if [ ! -f "$NOTIFYRC_BACKUP" ] && [ ! -f "$NOTIFYRC_NONE" ]; then
            if [ -f "$NOTIFYRC_FILE" ]; then
                cp -a "$NOTIFYRC_FILE" "$NOTIFYRC_BACKUP"
            else
                : > "$NOTIFYRC_NONE"
            fi
        fi
        if [ -z "$(kreadconfig6 --file plasma_workspace.notifyrc --group Event/startkde --key Action)" ]; then
            kwriteconfig6 --file plasma_workspace.notifyrc --group Event/startkde --key Action Sound
        fi
        if [ -z "$(kreadconfig6 --file plasma_workspace.notifyrc --group Event/notification --key Action)" ]; then
            kwriteconfig6 --file plasma_workspace.notifyrc --group Event/notification --key Action "Popup|Sound"
            kwriteconfig6 --file plasma_workspace.notifyrc --group Event/notification --key Sound "message-new-instant"
        fi
    fi
else
    warn "Select Windows 11 Dark / Windows 11 Light in System Settings > System Sounds."
fi
info "Windows 11 26H2 sound theme installed. Existing volume, mute, and per-event notification preferences preserved."
