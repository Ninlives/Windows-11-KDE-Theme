// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import "js/trayMetrics.js" as TrayMetrics

// The parent is the optical slot; the child may have a larger transparent
// canvas. Its painted center, not the source's outer canvas, is aligned.
Item {
    id: glyph
    property var source
    // For related states with the same canvas (e.g. volume waves), use
    // the full-state bounds to avoid changing size as the value changes.
    property var referenceSource: source
    // Genuine Segoe Fluent Icons imports already sit inside Microsoft's
    // 2048x2048 em-box; normalize only padded legacy fallback SVGs.
    readonly property bool isNativeAsset: String(source || "").indexOf("windows-modern/native-assets/") !== -1
    readonly property rect bounds: !isNativeAsset && typeof Plasmoid.panelGlyphBounds === "function"
        ? Plasmoid.panelGlyphBounds(String(referenceSource || "")) : Qt.rect(0, 0, 1, 1)
    readonly property var placement: isNativeAsset
        ? ({x: 0, y: 0, width: width, height: height, factor: 1})
        : TrayMetrics.opticalPlacement(bounds, width, height)

    Kirigami.Icon {
        x: glyph.placement.x
        y: glyph.placement.y
        width: glyph.placement.width
        height: glyph.placement.height
        source: glyph.source
        fallback: ""
        visible: String(glyph.source || "").length > 0
        roundToIconSize: false
        isMask: true
        color: Kirigami.Theme.textColor
    }
}
