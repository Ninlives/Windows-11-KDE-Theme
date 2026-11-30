# Cursor Theme (`Windows-Modern-26H2`)

**Windows 11 Theme for KDE Plasma** uses the genuine multi-DPI **`Windows-Modern-26H2`** XCursor theme generated from Windows 11 26H2 (`Build 26300.9974`) via `scripts/import-cursor-assets.py` (`Inherits=hicolor`).

## Source Roles & Multi-DPI Mapping

In Windows 11 26H2 (`Build 26300.9974`):

1. **`Windows/Resources/Themes/aero.theme` & `dark.theme`** (`[Control Panel\Cursors]`):
   Defines 13 core Aero roles (`aero_arrow.cur`, `aero_helpsel.cur`, `aero_working.ani`, `aero_busy.ani`, `aero_pen.cur`, `aero_unavail.cur`, `aero_ns.cur`, `aero_ew.cur`, `aero_nwse.cur`, `aero_nesw.cur`, `aero_move.cur`, `aero_up.cur`, `aero_link.cur`).
2. **`Windows/Cursors/` Supplemental Roles**:
   Supplies `aero_pin.cur`, `aero_person.cur`, `beam_r.cur` (`IBeam` dark stem with white halo for crisp legibility without Win32 XOR inversion), and `cross_r.cur` (`Crosshair` with white halo).
3. **`Windows/System32/ole32.dll` Drag-and-Drop Cursors**:
   32-bit multi-DPI `RT_GROUP_CURSOR` groups `2`, `3`, and `4` provide authentic Windows 11 drag-and-drop cursors (`dnd-move`, `copy`, and `alias`/`link`).

`scripts/import-cursor-assets.py` converts straight-alpha `.cur` and RIFF `ACON` `.ani` frames (`18 steps × 3 jiffies = 50 ms`) into premultiplied ARGB32 `Xcur` binaries, preserves exact per-frame `(xhot, yhot)` hotspots, maps Windows `32/48/64/96/128` pixel canvases to KDE `24/36/48/72/96` nominal sizes (so nominal size `24` at `150%` Wayland fractional scale selects the native `48×48` frame 1:1 without resampling), generates `20` primary XCursor files plus `91` Wayland/Qt/GTK/X11 semantic aliases (including `context-menu` -> `default`), and records SHA-256 provenance in `manifest.json`.

## Missing Counterparts

Windows 11 26H2 `Windows/Cursors` and `ole32.dll` contain no native system `.cur`/`.ani` resources for CSS/X11 `zoom-in`, `zoom-out`, or `vertical-text`. Those roles are intentionally left unmapped rather than filled with third-party substitutes.
