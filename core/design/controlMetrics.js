// SPDX-License-Identifier: GPL-3.0-or-later
.pragma library

// Shared WinUI geometry and cross-module surface metrics.
// Resource-backed values and project-specific targets are identified below.
// Keep host-specific layout, spacing and state geometry in owner metrics.
// WinUI 21h1_themeresources.xbf: ControlCornerRadius.
const controlCornerRadius = 4;
// Windows.UI.Logon CommonStyles.xbf: OverlayCornerRadius.
const overlayCornerRadius = 8;
// Existing Start/Search/Alt+Tab card-surface target, shared without changing its value.
// It is a project surface metric, not the equal-valued popup overlay token.
const cardSurfaceRadius = 8;
// WinUI 21h1_themeresources.xbf: MenuFlyoutThemeMinHeight.
const menuItemMinimumHeight = 32;
// TaskbarResources.xbf: SearchBoxRoundCornerRadius.
const searchBoxCornerRadius = 16;
// WinUI 21h1_themeresources.xbf: ScrollBarVerticalThumbMinHeight / ScrollBarHorizontalThumbMinWidth.
const scrollBarThumbMinimumExtent = 30;
// WinUI 21h1_themeresources.xbf: ComboBoxItemPillWidth, ComboBoxItemPillHeight and ComboBoxItemPillMinScale (16 * 0.625 = 10).
const listSelectionPillWidth = 3;
const listSelectionPillHeight = 16;
const listSelectionPillPressedHeight = 10;
// WinUI 21h1_themeresources.xbf: ControlFasterAnimationDuration / ScrollBarOpacityChangeDuration (83ms),
// ControlFastAnimationDuration / ScrollBarExpandDuration / ComboBoxItemScaleAnimationDuration (167ms),
// and ControlNormalAnimationDuration (250ms).
const controlFasterDuration = 83;
const controlFastDuration = 167;
const controlNormalDuration = 250;
// Existing Start/Search hover, focus and drag micro-interaction target.
// Project-owned timing, not claimed as a native XAML resource value.
const microInteractionDuration = 90;

// Windows 11 26H2 Build 26300.9974 TaskbarThemeLight.xbf, TaskbarThemeDark.xbf & TaskListButtonResources.xbf:
// Light ARGB: Primary=#B3FFFFFF, Secondary=#80FFFFFF, Tertiary=#4CFFFFFF, Stroke=#17000000,
//             Quinary=#05000000, IconPressedOpacity=0.7.
// Dark ARGB:  Primary=#15FFFFFF, Secondary=#0FFFFFFF, Tertiary=#0AFFFFFF, Stroke=#20FFFFFF,
//             Quinary=#0AFFFFFF, IconPressedOpacity=0.8.
function taskbarIconPressedOpacity(dark) {
    return dark ? 0.8 : 0.7;
}

function taskbarTileFill(dark, active, hovered, pressed, attention) {
    if (attention) {
        if (pressed)
            return dark ? "#FF8A5259" : "#FFFEEEF0";
        if (hovered)
            return dark ? "#FF7F434A" : "#FFF8E7E5";
        return dark ? "#FF4C302F" : "#FFE9AFAA";
    }
    if (!active && !hovered && !pressed)
        return "#00FFFFFF";
    if (pressed)
        return dark ? "#0AFFFFFF" : "#4CFFFFFF";
    if (active && hovered)
        return dark ? "#15FFFFFF" : "#B3FFFFFF";
    return dark ? "#0FFFFFFF" : "#80FFFFFF";
}

function taskbarTileStroke(dark, active, hovered, pressed, attention) {
    if (!active && !hovered && !pressed && !attention)
        return "#00000000";
    if (pressed && !attention)
        return dark ? "#0AFFFFFF" : "#05000000";
    return dark ? "#20FFFFFF" : "#17000000";
}

function taskbarRunningIndicatorColor(dark, active, attention, accentColor) {
    if (attention)
        return dark ? "#FFFF99A4" : "#FFC42B1C";
    if (active)
        return accentColor;
    return dark ? "#8BFFFFFF" : "#72000000";
}
