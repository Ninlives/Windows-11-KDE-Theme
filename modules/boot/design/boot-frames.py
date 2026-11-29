#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Build optional Plymouth artwork at packaging time, not in the initrd.

Matches Windows 11 26H2 boot visuals (segoen_slboot.ttf U+E100..U+E176):
- Flat #0078D4 four-pane Windows 11 emblem with rounded outer corners (120x120 @ 1080p)
- Smooth single-contour indeterminate sweeping circular arc with rounded caps (48x48)
"""
import argparse
import math
from pathlib import Path
import shutil
from PIL import Image, ImageDraw

ROOT = Path(__file__).absolute().parents[3] if (Path(__file__).absolute().parents[3] / "core/source-map.json").is_file() else Path(__file__).absolute().parents[2]
FRAMES = 80
RING_SIZE = 48
LOGO_SIZE = 120
SUPERSAMPLE = 4


def ring_frame(index):
    size = RING_SIZE * SUPERSAMPLE
    image = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)
    phase = index / FRAMES
    stroke = max(4, round(size * 0.078))
    radius = (size - stroke) * 0.42
    center = size / 2.0
    pulse = 0.5 - 0.5 * math.cos(2.0 * math.pi * phase)
    sweep_deg = (0.16 + 0.58 * pulse) * 360.0
    start_deg = -90.0 + 720.0 * phase - sweep_deg * 0.5
    bbox = (center - radius, center - radius, center + radius, center + radius)
    draw.arc(bbox, start=start_deg, end=start_deg + sweep_deg, fill=(255, 255, 255, 255), width=stroke)
    cap_r = stroke / 2.0
    for deg in (start_deg, start_deg + sweep_deg):
        rad = math.radians(deg)
        cx = center + radius * math.cos(rad)
        cy = center + radius * math.sin(rad)
        draw.ellipse((cx - cap_r, cy - cap_r, cx + cap_r, cy + cap_r), fill=(255, 255, 255, 255))
    return image.resize((RING_SIZE, RING_SIZE), Image.Resampling.LANCZOS)


def logo_frame():
    size = LOGO_SIZE * SUPERSAMPLE
    image = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)
    gap = round(6 * SUPERSAMPLE)
    pane = (size - gap) // 2
    outer_r = round(8 * SUPERSAMPLE)
    color = (0, 120, 212, 255)
    corners_list = [
        (0, 0, (True, False, False, False)),
        (size - pane, 0, (False, True, False, False)),
        (0, size - pane, (False, False, False, True)),
        (size - pane, size - pane, (False, False, True, False)),
    ]
    for x0, y0, corners in corners_list:
        draw.rounded_rectangle((x0, y0, x0 + pane - 1, y0 + pane - 1), radius=outer_r, fill=color, corners=corners)
    return image.resize((LOGO_SIZE, LOGO_SIZE), Image.Resampling.LANCZOS)


def build(destination, image_dir=None):
    destination = Path(destination)
    destination.mkdir(parents=True, exist_ok=True)
    runtime_dir = str(image_dir or destination.resolve())
    if "\n" in runtime_dir or "\r" in runtime_dir:
        raise ValueError("Invalid Plymouth path")
    logo_frame().save(destination / "logo.png")
    for index in range(FRAMES):
        ring_frame(index).save(destination / f"ring-{index}.png")
    script = (ROOT / "modules/boot/plymouth/windows-modern.script"
              if (ROOT / "core/source-map.json").is_file()
              else ROOT / "boot/plymouth/windows-modern.script")
    shutil.copyfile(script, destination / "windows-modern.script")
    (destination / "windows-modern.plymouth").write_text(
        "[Plymouth Theme]\nName=Windows Modern\n"
        "Description=Windows-style logo and loading ring\nModuleName=script\n\n"
        f"[script]\nImageDir={runtime_dir}\n"
        f"ScriptFile={runtime_dir}/windows-modern.script\n", encoding="utf-8")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("destination", type=Path)
    parser.add_argument("--image-dir", help="Final installed theme path, for a staging build")
    args = parser.parse_args()
    build(args.destination, args.image_dir)
