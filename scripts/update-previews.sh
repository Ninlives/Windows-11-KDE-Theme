#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# ───────────────────────────────────────────────────────────────────
#  update-previews.sh — regenerate the unified Global Theme preview
#
#  Generates the unified "Windows 11" Global Theme (org.kde.windowsmodern.dark)
#  Breeze-Twilight-style split preview: left half Light (desktop-light.png)
#  + right half Dark (desktop.png).
#
#  Usage: ./scripts/update-previews.sh
# ───────────────────────────────────────────────────────────────────
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SRC_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

BOLD="\033[1m"; GREEN="\033[32m"; CYAN="\033[36m"; RED="\033[31m"; RESET="\033[0m"
info() { echo -e "${GREEN}==>${RESET} ${BOLD}$*${RESET}"; }
step() { echo -e "${CYAN}  >>${RESET} $*"; }
err()  { echo -e "${RED}==>${RESET} $*" >&2; }

SHOT_DIR="$SRC_DIR/docs/screenshots"
DARK_SRC="${WM_DARK_PREVIEW_SRC:-$SHOT_DIR/desktop.png}"
LIGHT_SRC="${WM_LIGHT_PREVIEW_SRC:-$SHOT_DIR/desktop-light.png}"
UNIFIED_DIR="$SRC_DIR/plasma/look-and-feel/org.kde.windowsmodern.dark/contents/previews"

for src in "$DARK_SRC" "$LIGHT_SRC"; do
    [[ -s "$src" ]] || { err "Missing $src — capture both Light and Dark live desktop screenshots first."; exit 1; }
done

mkdir -p "$UNIFIED_DIR"

if command -v python3 &>/dev/null && python3 -c "import PIL.Image" &>/dev/null; then
    info "Generating Light/Dark split Global Theme previews (left Light + right Dark)..."
    python3 - "$LIGHT_SRC" "$DARK_SRC" "$UNIFIED_DIR" <<'PY'
import sys
from pathlib import Path
from PIL import Image

light_path, dark_path, unified_dir = (Path(p) for p in sys.argv[1:4])

light_im = Image.open(light_path).convert("RGB")
dark_im = Image.open(dark_path).convert("RGB")
if light_im.size != dark_im.size:
    dark_im = dark_im.resize(light_im.size, Image.Resampling.LANCZOS)

w, h = light_im.size
mid = w // 2

split_im = Image.new("RGB", (w, h))
split_im.paste(light_im.crop((0, 0, mid, h)), (0, 0))
split_im.paste(dark_im.crop((mid, 0, w, h)), (mid, 0))

for y in range(h):
    lp = light_im.getpixel((mid - 1, y))
    dp = dark_im.getpixel((mid, y))
    b0 = tuple((3 * lp[c] + dp[c] + 2) // 4 for c in range(3))
    b1 = tuple((lp[c] + 3 * dp[c] + 2) // 4 for c in range(3))
    split_im.putpixel((mid - 1, y), b0)
    split_im.putpixel((mid, y), b1)

thumb_w = 640
thumb_h = max(1, round(thumb_w * h / w))

split_im.save(unified_dir / "fullscreenpreview.jpg", format="JPEG", quality=92, subsampling=0, optimize=True)
split_im.resize((thumb_w, thumb_h), Image.Resampling.LANCZOS).save(unified_dir / "preview.png", format="PNG", optimize=True)
PY
else
    CONVERT="$(command -v magick || command -v convert || true)"
    [[ -n "$CONVERT" ]] || { err "Neither Python Pillow nor ImageMagick found."; exit 1; }
    info "Generating Light/Dark split Global Theme previews via ImageMagick..."
    "$CONVERT" \
        \( "$LIGHT_SRC" -gravity West -crop 50%x100%+0+0 +repage \) \
        \( "$DARK_SRC" -gravity East -crop 50%x100%+0+0 +repage \) \
        +append -quality 92 -sampling-factor 1x1x1 -strip "$UNIFIED_DIR/fullscreenpreview.jpg"
    "$CONVERT" "$UNIFIED_DIR/fullscreenpreview.jpg" -resize 640x400^ -gravity center -extent 640x400 "$UNIFIED_DIR/preview.png"
fi

step "Unified look-and-feel: $UNIFIED_DIR/fullscreenpreview.jpg + preview.png"
echo ""
info "Done. Reinstall to refresh System Settings:"
echo "  ./install.sh lookfeel"
