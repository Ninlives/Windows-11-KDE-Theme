// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick

// Windows 11 26H2 indeterminate sweeping ProgressRing (segoen_slboot.ttf
// U+E100..U+E176 single-contour circular arc with rounded caps). Runs only
// while visible during session splash or sign-in welcome.
Item {
    id: control
    property bool running: visible
    property color color: "#FFFFFF"
    property real phase: 0
    readonly property bool arcMode: true
    readonly property real extent: Math.min(width, height)
    implicitWidth: 42
    implicitHeight: 42

    NumberAnimation on phase {
        from: 0
        to: 1
        duration: 2000
        loops: Animation.Infinite
        running: control.running && control.visible
    }

    onPhaseChanged: if (arcCanvas.available) arcCanvas.requestPaint()
    onColorChanged: if (arcCanvas.available) arcCanvas.requestPaint()
    onWidthChanged: if (arcCanvas.available) arcCanvas.requestPaint()
    onHeightChanged: if (arcCanvas.available) arcCanvas.requestPaint()

    Canvas {
        id: arcCanvas
        objectName: "wmLoadingArc"
        anchors.fill: parent
        antialiasing: true
        onPaint: {
            const ctx = getContext("2d");
            if (!ctx) return;
            ctx.reset();
            const size = Math.min(width, height);
            if (size <= 2) return;
            const stroke = Math.max(2.5, size * 0.078);
            const radius = Math.max(1.0, (size - stroke) * 0.42);
            const cx = width / 2;
            const cy = height / 2;
            const pulse = 0.5 - 0.5 * Math.cos(2 * Math.PI * control.phase);
            const sweep = (0.10 + 0.62 * pulse) * 2 * Math.PI;
            const start = -Math.PI / 2 + 2 * Math.PI * (2 * control.phase) - sweep * 0.5;
            ctx.beginPath();
            ctx.arc(cx, cy, radius, start, start + sweep, false);
            ctx.lineWidth = stroke;
            ctx.lineCap = "round";
            ctx.strokeStyle = control.color;
            ctx.stroke();
        }
    }
}
