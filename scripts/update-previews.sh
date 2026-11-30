#!/usr/bin/env bash
# ───────────────────────────────────────────────────────────────────
#  update-previews.sh — regenerate Global Theme previews from live captures
#
#  Generates:
#  1. Unified "Windows 11" Global Theme (org.kde.windowsmodern.dark)
#     Breeze-Twilight-style split preview: left half Light (desktop-light.png)
#     + right half Dark (desktop.png).
#  2. Store Light preview archive assets (scripts/store/lookfeel-light-previews)
#     from the genuine Light desktop screenshot.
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
LIGHT_DIR="$SCRIPT_DIR/store/lookfeel-light-previews"

for src in "$DARK_SRC" "$LIGHT_SRC"; do
    [[ -s "$src" ]] || { err "Missing $src — capture both Light and Dark live desktop screenshots first."; exit 1; }
done

mkdir -p "$UNIFIED_DIR" "$LIGHT_DIR"

if command -v python3 &>/dev/null && python3 -c "import PIL.Image" &>/dev/null; then
    info "Generating Light/Dark split Global Theme previews (left Light + right Dark)..."
    python3 - "$LIGHT_SRC" "$DARK_SRC" "$UNIFIED_DIR" "$LIGHT_DIR" <<'PY'
import sys
from pathlib import Path
from PIL import Image

light_path, dark_path, unified_dir, light_dir = (Path(p) for p in sys.argv[1:5])

light_im = Image.open(light_path).convert("RGB")
dark_im = Image.open(dark_path).convert("RGB")
if light_im.size != dark_im.size:
    dark_im = dark_im.resize(light_im.size, Image.Resampling.LANCZOS)

w, h = light_im.size
mid = w // 2

split_im = Image.new("RGB", (w, h))
split_im.paste(light_im.crop((0, 0, mid, h)), (0, 0))
split_im.paste(dark_im.crop((mid, 0, w, h)), (mid, 0))

# Subtle 2px anti-aliased blend right along the center seam so JPEG/downsampling
# never introduces ringing while preserving a crisp Breeze-Twilight vertical split.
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

light_im.save(light_dir / "fullscreenpreview.jpg", format="JPEG", quality=92, subsampling=0, optimize=True)
light_im.resize((thumb_w, thumb_h), Image.Resampling.LANCZOS).save(light_dir / "preview.png", format="PNG", optimize=True)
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
    "$CONVERT" "$LIGHT_SRC" -quality 92 -sampling-factor 1x1x1 -strip "$LIGHT_DIR/fullscreenpreview.jpg"
    "$CONVERT" "$LIGHT_SRC" -resize 640x400^ -gravity center -extent 640x400 "$LIGHT_DIR/preview.png"
fi

step "Unified look-and-feel: $UNIFIED_DIR/fullscreenpreview.jpg + preview.png"
step "Light Store export:    $LIGHT_DIR/fullscreenpreview.jpg + preview.png"
echo ""
info "Done. Reinstall to refresh System Settings:"
echo "  ./install.sh lookfeel"
