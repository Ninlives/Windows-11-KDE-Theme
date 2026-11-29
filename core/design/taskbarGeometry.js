// SPDX-License-Identifier: GPL-3.0-or-later
.pragma library

// Windows 11 26H2 TaskbarConstants.xbf (@4694, @4520):
// MediumTaskbarButtonExtent = 44 DIP on a 48 DIP taskbar,
// TaskbarButtonHitTestableMargin = [2, 4, 2, 4] -> 40x40 DIP hover/active tile,
// 24..24.5 DIP optical icon ink across Start, Search, Task View, and app icons.
// Padded 48/64px app & Start icons (~0.875 ink ratio) use a 28 DIP canvas
// (28 * 0.875 = 24.5 DIP); full-bleed shell assets (Search, Task View) use 24 DIP.
const panelButtonWidth = 44;
const iconCanvas = 28;
const shellGlyphCanvas = 24;
const tileInset = 2;

// Windows 11 26H2 JumpViewUI/RefreshedStyles.xbf: TaskbarJumpListFrameWidth = 294 (@5862),
// JumpListControlWidth = 294 (@5871), ToolTipMargin = 12 (TaskbarConstants.xbf @5188).
const taskbarJumpListWidth = 294;
const taskbarToolTipMargin = 12;

function panelTileInset() { return tileInset; }

function panelButtonExtent(thickness) {
    if (thickness <= 0)
        return 0;
    return thickness >= 44
        ? Math.round(thickness * panelButtonWidth / 48)
        : Math.floor(thickness);
}

function iconCanvasSize(width, height) {
    return Math.max(0, Math.min(iconCanvas, Math.floor(Math.min(width, height) - 2 * tileInset)));
}

function shellGlyphSize(width, height) {
    return Math.max(0, Math.min(shellGlyphCanvas, Math.floor(Math.min(width, height) - 2 * tileInset)));
}
