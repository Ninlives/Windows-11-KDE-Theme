#!/bin/bash
# ───────────────────────────────────────────────────────────────────
#  install-themes.sh — Aurorae, color-schemes, Kvantum, Plasma, wallpapers
# ───────────────────────────────────────────────────────────────────
# shellcheck source=scripts/install-lib.sh
source "$(dirname "$0")/install-lib.sh"

info "Installing themes..."

# Prepare both renderer modes before replacing any installed files.
appearance_stage="$(mktemp -d)"
trap 'rm -rf -- "$appearance_stage"' EXIT
python3 "$SRC_DIR/scripts/theme/appearance-packages.py" "$appearance_stage" --component themes

step "Window decorations (Aurorae)"
ensure_dir "$AURORAE_DIR"
rm -rf "$AURORAE_DIR/Windows-modern"* "$AURORAE_DIR/__aurorae__svg__windows-modern"*
for mode in dark light; do
    package="windows-modern-$mode-aurorae"
    rm -rf "${AURORAE_DIR:?}/$package"
    cp -r "$appearance_stage/aurorae/$package" "$AURORAE_DIR/"
done

install_rounded_corners_effect() {
    prepare_module_sources
    local src="$SRC_DIR/plasma/kwineffects/org.kde.windowsmodern.roundedcorners"
    [ -f "$src/CMakeLists.txt" ] || return 0
    local dst_dir
    if [ "$UID" -eq 0 ]; then
        local sys_qt
        sys_qt="$(bash "$SRC_DIR/scripts/qt-plugin-dir.sh" 2>/dev/null || echo /usr/lib64/qt6/plugins)"
        dst_dir="$sys_qt/kwin/effects/plugins"
    else
        dst_dir="$HOME/.local/lib/qt6/plugins/kwin/effects/plugins"
        if [ -d "$HOME/.local/lib/qt-6/plugins" ] && [ ! -d "$HOME/.local/lib/qt6/plugins" ]; then
            dst_dir="$HOME/.local/lib/qt-6/plugins/kwin/effects/plugins"
        fi
    fi
    local stage_tmp
    stage_tmp="$(mktemp)"
    if fetch_prebuilt_plugin kwin_effect_windowsmodern_corners "$stage_tmp"; then
        local h16 dst
        h16="$(sha256sum "$stage_tmp" | cut -c1-16)"
        mkdir -p "$dst_dir"
        rm -f "$dst_dir"/kwin_effect_windowsmodern_corners*.so
        dst="$dst_dir/kwin_effect_windowsmodern_corners_${h16}.so"
        install -Dm755 "$stage_tmp" "$dst"
        rm -f -- "$stage_tmp"
        step "Window rounded corners (KWin compositor effect — prebuilt)"
        return 0
    fi
    rm -f -- "$stage_tmp"
    if ! command -v cmake &>/dev/null; then
        warn "cmake not found — keeping Aurorae top corners + shadow fallback."
        return 0
    fi
    local build_tmp built_so
    build_tmp="$(mktemp -d)"
    if cmake -S "$src" -B "$build_tmp" -DCMAKE_BUILD_TYPE=Release >/dev/null 2>&1 &&
       cmake --build "$build_tmp" --parallel "$(nproc 2>/dev/null || echo 2)" >/dev/null 2>&1; then
        built_so="$(find "$build_tmp" -name 'kwin_effect_windowsmodern_corners.so' -print -quit)"
        if [ -n "$built_so" ] && [ -s "$built_so" ]; then
            local h16 dst
            h16="$(sha256sum "$built_so" | cut -c1-16)"
            mkdir -p "$dst_dir"
            rm -f "$dst_dir"/kwin_effect_windowsmodern_corners*.so
            dst="$dst_dir/kwin_effect_windowsmodern_corners_${h16}.so"
            install -Dm755 "$built_so" "$dst"
            ensure_user_qt_plugin_env
            step "Window rounded corners (KWin compositor effect)"
        fi
    else
        warn "KWin development headers unavailable — keeping Aurorae top corners + shadow fallback."
    fi
    rm -rf -- "$build_tmp"
}
install_rounded_corners_effect

# Scheme and Kvantum paints form one runtime palette. Serialize both
# replacements against the tray and the mode switch.
(
    lock_appearance_writes || exit 1
    step "Color schemes"
    ensure_dir "$SCHEMES_DIR"
    rm -f "$SCHEMES_DIR/WindowsModern"*.colors
    cp -- "$appearance_stage/color-schemes/"*.colors "$SCHEMES_DIR/"
    step "Kvantum themes"
    ensure_dir "$KVANTUM_DIR"
    rm -rf "$KVANTUM_DIR/Windows-modern"*
    cp -r "$appearance_stage/Kvantum/Windows-modern" "$KVANTUM_DIR/"
)
# Keep "Transparency effects: off" (./install.sh transparency) across reinstalls.
if [ -f "$TRANSPARENCY_OFF_FILE" ]; then
    kvantum_transparency false
    step "Transparency effects stay off"
fi

step "Kvantum theme selection"
if [ "$UID" -ne 0 ]; then
    # Kvantum reads ~/.config/Kvantum/kvantum.kvconfig (capital K), not ~/.config/kvantum.kvconfig.
    if command -v kwriteconfig6 &>/dev/null; then
        kwriteconfig6 --file Kvantum/kvantum.kvconfig --group General --key theme Windows-modern
    else
        ensure_dir "$HOME/.config/Kvantum"
        KVANTUM_CONFIG="$HOME/.config/Kvantum/kvantum.kvconfig"
        if [ -f "$KVANTUM_CONFIG" ] && grep -q "^theme=" "$KVANTUM_CONFIG"; then
            sed -i 's/^theme=.*/theme=Windows-modern/' "$KVANTUM_CONFIG"
        else
            echo "[General]" > "$KVANTUM_CONFIG"
            echo "theme=Windows-modern" >> "$KVANTUM_CONFIG"
        fi
    fi
    # Remove stray config written by earlier versions of this installer.
    [ -f "$HOME/.config/kvantum.kvconfig" ] && rm -f "$HOME/.config/kvantum.kvconfig"
else
    warn "Installed system-wide: select Windows-modern in Kvantum Manager"
fi

step "Plasma desktop themes"
ensure_dir "$PLASMA_DIR"
for mode in dark light; do
    rm -rf "$PLASMA_DIR/Windows-modern-$mode"
    cp -r "$appearance_stage/desktoptheme/Windows-modern-$mode" "$PLASMA_DIR/"
done
rm -rf "$appearance_stage"
trap - EXIT

# The global themes name this cursor theme.
install_cursor_theme
install_native_shell_assets

step "Wallpapers"
ensure_dir "$WALLPAPER_DIR"
if [ "$UID" -ne 0 ] && {
    [ -n "${WM_NATIVE_RESOURCE_SOURCE:-}" ] ||
    [ -f "${WM_26H2_SOURCE:-$SRC_DIR/26H2}/Windows/Fonts/SegoeIcons.ttf" ] ||
    [ -f "$SRC_DIR/native-resources/resource-manifest.json" ] ||
    [ -f "$NATIVE_ASSETS_DIR/manifest.json" ];
}; then
    bash "$SRC_DIR/scripts/prepare-native-assets.sh" || warn "Local 26H2 asset import skipped; using bundled public fallback."
fi
if [ "$UID" -ne 0 ] && [ -f "$NATIVE_ASSETS_DIR/manifest.json" ] && [ -d "$NATIVE_ASSETS_DIR/wallpapers/Windows-modern" ]; then
    step "Installing original Windows wallpaper packages"
    # Replace each owned package, not every similarly named wallpaper.
    for package in "$NATIVE_ASSETS_DIR/wallpapers/"*; do
        [[ -d "$package" && -f "$package/metadata.json" ]] || continue
        name="$(basename "$package")"
        case "$name" in Windows-modern*) ;; *) continue ;; esac
        python3 "$SRC_DIR/scripts/check-native-wallpaper.py" "$NATIVE_ASSETS_DIR" "$package" "$name" || exit 1
        stage="$(mktemp -d "$WALLPAPER_DIR/.windows-modern-wallpaper.XXXXXX")"
        if ! cp -a "$package" "$stage/new" ||
            ! python3 "$SRC_DIR/scripts/check-native-wallpaper.py" "$NATIVE_ASSETS_DIR" "$stage/new" "$name"; then
            rm -rf "$stage"; exit 1
        fi
        if [ -e "$WALLPAPER_DIR/$name" ] || [ -L "$WALLPAPER_DIR/$name" ]; then
            mv "$WALLPAPER_DIR/$name" "$stage/previous" || { rm -rf "$stage"; exit 1; }
        fi
        if ! mv "$stage/new" "$WALLPAPER_DIR/$name"; then
            [ ! -e "$stage/previous" ] || mv "$stage/previous" "$WALLPAPER_DIR/$name"
            rm -rf "$stage"
            exit 1
        fi
        rm -rf "$stage"
    done
elif [ -d "$SRC_DIR/wallpaper/Windows-modern" ]; then
    step "Installing bundled Windows-modern wallpaper package"
    rm -rf "$WALLPAPER_DIR/Windows-modern"
    cp -a "$SRC_DIR/wallpaper/Windows-modern" "$WALLPAPER_DIR/"
fi

if [ "$UID" -ne 0 ]; then
    if [ -f "$TRANSPARENCY_OFF_FILE" ]; then
        apply_window_materials false || warn "Neutral window material update incomplete."
        apply_popup_materials false
    else
        apply_window_materials true || warn "Optional wallpaper tint update incomplete."
    fi
fi

info "Themes installed."

# ── Standalone: make the change visible ─────────────────────────────
# In batch mode the parent 'all' driver applies everything once at the
# end, so we only apply here when running standalone.
if ! is_batch && [ "$UID" -ne 0 ]; then
    step "Applying Kvantum engine & desktop theme"
    mode=dark
    if command -v kreadconfig6 &>/dev/null &&
       [ "$(kreadconfig6 --file kdeglobals --group General --key ColorScheme)" = WindowsModernLight ]; then
        mode=light
    fi
    apply_kvantum_engine "$mode"
    if command -v plasma-apply-desktoptheme &>/dev/null; then plasma-apply-desktoptheme "Windows-modern-$mode" 2>/dev/null || true; fi
    if cursor_assets_valid "$ICONS_DIR/$NATIVE_CURSOR_THEME" && command -v kwriteconfig6 &>/dev/null; then
        current_cursor="$(kreadconfig6 --file kcminputrc --group Mouse --key cursorTheme 2>/dev/null || true)"
        if [ -z "$current_cursor" ] || [ "$current_cursor" = "$CURSOR_THEME" ] || [ "$current_cursor" = "$NATIVE_CURSOR_THEME" ]; then
            kwriteconfig6 --notify --file kcminputrc --group Mouse --key cursorTheme "$NATIVE_CURSOR_THEME"
        fi
    fi
    if [ -f "$NATIVE_ASSETS_DIR/manifest.json" ]; then
        bash "$SRC_DIR/scripts/set-wallpaper.sh" || exit 1
    else
        bash "$SRC_DIR/scripts/set-wallpaper.sh" --allow-fallback || warn "Wallpaper not applied; set it manually in Desktop Settings."
    fi
    bash "$SRC_DIR/scripts/theme/switch-mode.sh" --sync-accent || warn "Kvantum accent synchronization incomplete."
fi
