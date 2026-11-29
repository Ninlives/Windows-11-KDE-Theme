#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Reject stale or mixed Plasma plugin mappings, even with identical filenames."""
import argparse
from pathlib import Path
import re
import subprocess
import sys


def verify_plugin(path, token, maps=None):
    expected = Path(path).resolve(strict=True)
    if token.encode() not in expected.read_bytes():
        raise RuntimeError(f"ELF is missing this build's token: {expected}")
    if maps is None:
        return expected
    matched = False
    seen = []
    for line in maps.splitlines():
        fields = line.split(maxsplit=5)
        if len(fields) != 6:
            continue
        _, _, _, _, _, mapped = fields
        clean = mapped.removesuffix(" (deleted)")
        if Path(clean).name != expected.name:
            continue
        seen.append(mapped)
        if mapped != clean or not clean.startswith("/"):
            raise RuntimeError(f"Deleted or invalid loaded plugin: {mapped}")
        # The expected path is an immutable, versioned Nix store object.
        # Linux maps and stat may expose different filesystem device/inode
        # identifiers. Never reject an exact non-deleted store path on that
        # basis. Still reject every other mapping, including mixed versions.
        if clean != str(expected):
            raise RuntimeError(f"Wrong plugin loaded: {mapped}; expected {expected}")
        matched = True
    if not matched:
        raise RuntimeError(f"New plugin not loaded: {expected}; found {seen}")
    return expected


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--tray-token", required=True)
    p.add_argument("--tasks-token", required=True)
    p.add_argument("--tray", required=True, type=Path)
    p.add_argument("--tasks", required=True, type=Path)
    p.add_argument("--menu", type=Path)
    p.add_argument("--menu-token")
    p.add_argument("--corners", type=Path)
    p.add_argument("--corners-token")
    p.add_argument("--corners-effect-id")
    p.add_argument("--pid", type=int)
    p.add_argument("--quiet", action="store_true")
    args = p.parse_args()
    try:
        if args.pid is not None and args.pid <= 0:
            raise RuntimeError("Plasma has no valid PID")
        maps = Path(f"/proc/{args.pid}/maps").read_text() if args.pid is not None else None
        if args.pid is not None:
            env = Path(f"/proc/{args.pid}/environ").read_bytes().split(b"\0")
            if b"QML_DISABLE_DISK_CACHE=1" not in env:
                raise RuntimeError("Plasma is not running with the test QML disk cache disabled")
        plugins = [("systemtray", args.tray, args.tray_token),
                   ("icontasks", args.tasks, args.tasks_token)]
        if bool(args.menu) != bool(args.menu_token):
            raise RuntimeError("Incomplete context menu build identity")
        if args.menu:
            plugins.append(("contextmenu", args.menu, args.menu_token))
        if bool(args.corners) != bool(args.corners_token):
            raise RuntimeError("Incomplete rounded corners build identity")
        for label, path, token in plugins:
            resolved = verify_plugin(path, token, maps)
            if not args.quiet:
                print(f"{label} {'LOADED' if maps is not None else 'BUILT'}: {resolved}")
        if args.corners:
            # KWin effect plugins load inside kwin_wayland, not plasmashell (--pid).
            resolved_corners = verify_plugin(args.corners, args.corners_token, None)
            if maps is not None and args.corners_effect_id:
                loaded_out = subprocess.check_output(
                    ["busctl", "--user", "get-property", "org.kde.KWin", "/Effects",
                     "org.kde.kwin.Effects", "loadedEffects"],
                    text=True,
                )
                active_corners = re.findall(r'"(kwin_effect_windowsmodern_corners[_0-9a-f]*)"', loaded_out)
                stale = [c for c in active_corners if c != args.corners_effect_id]
                if stale:
                    raise RuntimeError(f"Stale KWin corners effect still loaded: {stale}")
                supp_out = subprocess.check_output(
                    ["busctl", "--user", "call", "org.kde.KWin", "/Effects",
                     "org.kde.kwin.Effects", "isEffectSupported", "s", args.corners_effect_id],
                    text=True,
                ).strip()
                if supp_out == "b true" and args.corners_effect_id not in active_corners:
                    raise RuntimeError(f"New KWin corners effect not loaded: {args.corners_effect_id}")
                if not args.quiet:
                    state_lbl = "LOADED" if args.corners_effect_id in active_corners else "UNSUPPORTED-FALLBACK"
                    print(f"roundedcorners {state_lbl} ({args.corners_effect_id}): {resolved_corners}")
            elif not args.quiet:
                print(f"roundedcorners BUILT: {resolved_corners}")
    except (OSError, ValueError, RuntimeError) as exc:
        print(str(exc), file=sys.stderr)
        return 1
    return 0

if __name__ == "__main__":
    sys.exit(main())
