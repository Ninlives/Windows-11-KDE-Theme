#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# ───────────────────────────────────────────────────────────────────
#  install-fonts.sh — Windows 11 26H2 fonts & text smoothing
#
#    UI font        Segoe UI / Segoe UI Variable (imported from 26H2).
#                   Your UI font changes only if it is still a distro default.
#    Monospace      Cascadia Mono / Consolas (imported from 26H2), unless you
#                   picked your own fixed-width font.
#    Smoothing      Greyscale text, matching Windows 11 DirectWrite UI text,
#                   unless you explicitly chose a sub-pixel layout.
#
#  Previous settings are backed up; ./uninstall.sh fonts restores them.
# ───────────────────────────────────────────────────────────────────
# shellcheck source=scripts/install-lib.sh
source "$(dirname "$0")/install-lib.sh"

if [ "$UID" -eq 0 ]; then
    warn "Fonts are set up per user — run this as yourself, not root. Skipping."
    exit 0
fi

BACKUP_DIR="$HOME/.local/share/windows-modern/backup"
LOCAL_26H2_FONT_DIR="$HOME/.local/share/fonts/windows-modern-26h2"
LEGACY_SELAWIK_DIR="$HOME/.local/share/fonts/selawik"
LEGACY_ALIAS="$HOME/.config/fontconfig/conf.d/60-windows-modern-segoe.conf"
ensure_dir "$BACKUP_DIR"

has_font() { [ -n "$(fc-list "$1" family 2>/dev/null)" ]; }

ensure_native_assets || exit 1
[ -d "$NATIVE_ASSETS_DIR/fonts" ] || {
    err "Missing verified Windows 11 26H2 fonts in $NATIVE_ASSETS_DIR/fonts."
    exit 1
}

info "Installing Windows 11 26H2 fonts..."

# Retire legacy Selawik substitute and fontconfig alias from older versions.
rm -rf "$LEGACY_SELAWIK_DIR" "$LEGACY_ALIAS" 2>/dev/null || true

ensure_dir "$LOCAL_26H2_FONT_DIR"
copied_26h2_fonts=0
for f in "$NATIVE_ASSETS_DIR/fonts/"*.ttf; do
    [ -f "$f" ] && [ ! -L "$f" ] || continue
    cp -f "$f" "$LOCAL_26H2_FONT_DIR/"
    copied_26h2_fonts=1
done
[ "$copied_26h2_fonts" -eq 1 ] || {
    err "No TrueType fonts found in $NATIVE_ASSETS_DIR/fonts."
    exit 1
}
fc-cache -f "$LOCAL_26H2_FONT_DIR" &>/dev/null || fc-cache -f &>/dev/null || true
step "Installed Windows 11 26H2 fonts (Segoe UI / Segoe UI Variable / Cascadia Mono / Consolas)"

set_font_if_default() {
    local key="$1" value="$2"; shift 2
    local current family d
    current="$(kreadconfig6 --group General --key "$key")"
    family="${current%%,*}"
    [ "$family" = "${value%%,*}" ] && return 0
    for d in "" "$@"; do
        if [ "$family" = "$d" ]; then
            [ -f "$BACKUP_DIR/kdeglobals.$key" ] || echo "$current" > "$BACKUP_DIR/kdeglobals.$key"
            kwriteconfig6 --notify --group General --key "$key" "$value"
            step "Font ($key): ${value%%,*}"
            return 0
        fi
    done
    step "Font ($key): keeping your $family"
}

if ! has_font "Segoe UI"; then
    err "Segoe UI could not be registered with fontconfig."
    exit 1
fi
set_font_if_default font "Segoe UI,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1" \
    "Noto Sans" "Cantarell" "DejaVu Sans" "Selawik"

if has_font "Cascadia Mono"; then
    set_font_if_default fixed "Cascadia Mono,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1" \
        "Noto Sans Mono" "Hack" "DejaVu Sans Mono" "Monospace" "Liberation Mono"
fi

TYPOGRAPHY_FC="$HOME/.config/fontconfig/conf.d/25-windows-modern-typography.conf"
TYPOGRAPHY_ENV="$HOME/.config/plasma-workspace/env/windows-modern-typography.sh"
TYPOGRAPHY_SYSTEMD_ENV="$HOME/.config/environment.d/90-windows-modern-fonts.conf"
ensure_dir "$(dirname "$TYPOGRAPHY_FC")"
cat > "$TYPOGRAPHY_FC" <<'EOF'
<?xml version="1.0"?>
<!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
<!-- Windows 11 Theme for KDE Plasma: preserve true Variable/Multi-weight font
     instances (Medium / SemiBold / Bold) when kdeglobals carries style=Regular,
     avoid FreeType synthetic double-emboldening, and order Segoe UI CJK fallbacks.
     ./uninstall.sh fonts removes this file. -->
<fontconfig>
  <match target="pattern">
    <test name="weight" compare="not_eq">
      <const>regular</const>
    </test>
    <test name="style" compare="eq">
      <string>Regular</string>
    </test>
    <edit name="style" mode="delete"/>
  </match>
  <match target="pattern">
    <test name="weight" compare="not_eq">
      <const>regular</const>
    </test>
    <test name="style" compare="eq">
      <string>Normal</string>
    </test>
    <edit name="style" mode="delete"/>
  </match>
  <match target="pattern">
    <test name="slant" compare="not_eq">
      <const>roman</const>
    </test>
    <test name="style" compare="eq">
      <string>Regular</string>
    </test>
    <edit name="style" mode="delete"/>
  </match>
  <match target="pattern">
    <test name="family"><string>Segoe UI</string></test>
    <test name="lang" compare="contains"><string>ja</string></test>
    <edit name="family" mode="append" binding="same">
      <string>Yu Gothic UI</string>
      <string>Noto Sans CJK JP</string>
    </edit>
  </match>
  <match target="pattern">
    <test name="family"><string>Segoe UI</string></test>
    <test name="lang" compare="contains"><string>ko</string></test>
    <edit name="family" mode="append" binding="same">
      <string>Malgun Gothic</string>
      <string>Noto Sans CJK KR</string>
    </edit>
  </match>
  <match target="pattern">
    <test name="family"><string>Segoe UI</string></test>
    <test name="lang" compare="contains"><string>zh-tw</string></test>
    <edit name="family" mode="append" binding="same">
      <string>Microsoft JhengHei UI</string>
      <string>Noto Sans CJK TC</string>
    </edit>
  </match>
  <match target="pattern">
    <test name="family"><string>Segoe UI</string></test>
    <test name="lang" compare="contains"><string>zh-hk</string></test>
    <edit name="family" mode="append" binding="same">
      <string>Microsoft JhengHei UI</string>
      <string>Noto Sans CJK HK</string>
      <string>Noto Sans CJK TC</string>
    </edit>
  </match>
  <match target="pattern">
    <test name="family"><string>Segoe UI</string></test>
    <edit name="family" mode="append" binding="same">
      <string>Microsoft YaHei UI</string>
      <string>Microsoft YaHei</string>
      <string>Noto Sans CJK SC</string>
      <string>Noto Sans CJK TC</string>
      <string>Noto Sans CJK JP</string>
      <string>Noto Sans CJK KR</string>
    </edit>
  </match>
  <match target="pattern">
    <test name="family"><string>Segoe UI Variable</string></test>
    <edit name="family" mode="append" binding="same">
      <string>Microsoft YaHei UI</string>
      <string>Microsoft YaHei</string>
      <string>Noto Sans CJK SC</string>
      <string>Noto Sans CJK TC</string>
      <string>Noto Sans CJK JP</string>
      <string>Noto Sans CJK KR</string>
    </edit>
  </match>
</fontconfig>
EOF
ensure_dir "$(dirname "$TYPOGRAPHY_ENV")"
cat > "$TYPOGRAPHY_ENV" <<'EOF'
# Windows 11 Theme for KDE Plasma: prevent Qt FreeType from applying synthetic
# FT_GlyphSlot_Embolden on top of OpenType Variable Font Bold/SemiBold instances.
# ./uninstall.sh fonts removes this file.
export QT_NO_SYNTHESIZED_BOLD=1
EOF
ensure_dir "$(dirname "$TYPOGRAPHY_SYSTEMD_ENV")"
cat > "$TYPOGRAPHY_SYSTEMD_ENV" <<'EOF'
QT_NO_SYNTHESIZED_BOLD=1
EOF
if command -v systemctl &>/dev/null; then
    systemctl --user set-environment QT_NO_SYNTHESIZED_BOLD=1 &>/dev/null || true
fi

SMOOTHING_FC="$HOME/.config/fontconfig/conf.d/20-windows-modern-greyscale.conf"
SMOOTHING_ENV="$HOME/.config/plasma-workspace/env/windows-modern-greyscale-text.sh"
subpixel="$(kreadconfig6 --group General --key XftSubPixel 2>/dev/null || true)"
if [ -z "$subpixel" ] || [ "$subpixel" = "none" ]; then
    ensure_dir "$(dirname "$SMOOTHING_FC")"
    cat > "$SMOOTHING_FC" <<'EOF'
<?xml version="1.0"?>
<!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
<!-- Windows 11 Theme for KDE Plasma: greyscale font smoothing matching Windows 11 UI.
     ./uninstall.sh fonts removes this file. -->
<fontconfig>
  <match target="font">
    <edit name="rgba" mode="assign"><const>none</const></edit>
    <edit name="lcdfilter" mode="assign"><const>lcdnone</const></edit>
  </match>
</fontconfig>
EOF
    ensure_dir "$(dirname "$SMOOTHING_ENV")"
    cat > "$SMOOTHING_ENV" <<'EOF'
# Windows 11 Theme for KDE Plasma: greyscale text smoothing in Qt Quick (Plasma, KWin).
# ./uninstall.sh fonts removes this file.
export QSG_DISTANCEFIELD_ANTIALIASING=gray
EOF
    fc-cache &>/dev/null || true
    step "Text smoothing & weight hierarchy: greyscale + native font weights"
else
    fc-cache &>/dev/null || true
    step "Text smoothing: keeping your sub-pixel setting ($subpixel); native font weights enabled"
fi

info "Fonts set up."
