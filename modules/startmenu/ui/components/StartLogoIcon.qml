// SPDX-License-Identifier: GPL-3.0-or-later
// Vector Windows 11 26H2 4-pane Start emblem implementing both genuine taskbar animations
// calibrated frame-by-frame against the 26H2 reference capture:
// 1. Subtle elastic press-and-spring bounce (1.0 -> 0.84 -> 1.018 -> 1.0): mouse pointer clicks ONLY.
// 2. Subtle 360-degree clockwise sky-to-royal blue orbit around all 4 panes: BOTH mouse click and Win key.
import QtQuick
import org.kde.kirigami as Kirigami

Item {
    id: logo
    objectName: "wmStartLogoIcon"

    property bool hovered: false
    property bool menuOpen: false
    property real animScale: 1.0
    property real pressTint: 0.0
    property real reboundGleam: 0.0
    property real orbitAngle: -Math.PI * 0.75
    property real orbitMix: 0.0
    property real activeMix: menuOpen ? 1.0 : 0.0
    property bool pendingRelease: false
    property bool pendingCancel: false
    readonly property bool animationsEnabled: Kirigami.Units.shortDuration > 0

    Behavior on activeMix {
        enabled: logo.animationsEnabled
        NumberAnimation {
            duration: 165
            easing.type: Easing.OutCubic
        }
    }

    function mixColor(a, b, t) {
        const ca = Qt.color(a);
        const cb = Qt.color(b);
        const k = Math.max(0, Math.min(1, t));
        return Qt.rgba(
            ca.r + (cb.r - ca.r) * k,
            ca.g + (cb.g - ca.g) * k,
            ca.b + (cb.b - ca.b) * k,
            1.0
        );
    }

    function paneStopColor(px, py, restHex, pressedHex, gleamHex) {
        const activeRest = logo.mixColor(restHex, gleamHex,
            logo.activeMix * 0.08 + (logo.hovered ? 0.05 : 0.0));
        const withGleam = logo.mixColor(activeRest, gleamHex, logo.reboundGleam * 0.22);
        const withPress = logo.mixColor(withGleam, pressedHex, logo.pressTint * 0.65);
        if (logo.orbitMix <= 0.001)
            return withPress;
        // Localized clockwise blue wave sweeping pane-by-pane around all 4 panes
        // (Top-Left -> Top-Right -> Bottom-Right -> Bottom-Left) calibrated to 26H2 video RGBs.
        const len = Math.max(0.001, Math.hypot(px, py));
        const dot = (px * Math.cos(logo.orbitAngle) + py * Math.sin(logo.orbitAngle)) / len;
        if (dot > 0.0) {
            const deepWeight = Math.pow(dot, 1.7) * logo.orbitMix;
            return logo.mixColor(withPress, "#188CE0", deepWeight * 0.56);
        }
        const shoulder = Math.max(0.0, 1.0 - Math.abs(dot + 0.30) / 0.42) * logo.orbitMix;
        return logo.mixColor(withPress, "#7EE6FF", shoulder * 0.12);
    }

    function stopElastic() {
        pendingRelease = false;
        pendingCancel = false;
        pressAnim.stop();
        releaseAnim.stop();
        cancelAnim.stop();
    }

    function beginPress() {
        stopElastic();
        reboundGleam = 0.0;
        if (!animationsEnabled) {
            animScale = 0.84;
            pressTint = 1.0;
            return;
        }
        pressAnim.restart();
    }

    function releaseWithSpring() {
        if (!animationsEnabled) {
            stopElastic();
            animScale = 1.0;
            pressTint = 0.0;
            reboundGleam = 0.0;
            return;
        }
        if (pressAnim.running && animScale > 0.89) {
            pendingCancel = false;
            pendingRelease = true;
            return;
        }
        stopElastic();
        releaseAnim.restart();
    }

    function cancelPress() {
        if (!animationsEnabled) {
            stopElastic();
            animScale = 1.0;
            pressTint = 0.0;
            reboundGleam = 0.0;
            return;
        }
        if (pressAnim.running && animScale > 0.91) {
            pendingRelease = false;
            pendingCancel = true;
            return;
        }
        stopElastic();
        cancelAnim.restart();
    }

    function triggerOrbit() {
        orbitAnim.stop();
        if (!animationsEnabled) {
            orbitAngle = -Math.PI * 0.75;
            orbitMix = 0.0;
            return;
        }
        orbitAngle = -Math.PI * 0.75;
        orbitMix = 0.0;
        orbitAnim.restart();
    }

    ParallelAnimation {
        id: pressAnim
        NumberAnimation {
            target: logo
            property: "animScale"
            to: 0.84
            duration: 80
            easing.type: Easing.BezierSpline
            easing.bezierCurve: [0.16, 0.53, 0.35, 1.0, 1.0, 1.0]
        }
        NumberAnimation {
            target: logo
            property: "pressTint"
            to: 1.0
            duration: 70
            easing.type: Easing.OutCubic
        }
        onFinished: {
            if (logo.pendingRelease) {
                logo.pendingRelease = false;
                releaseAnim.restart();
            } else if (logo.pendingCancel) {
                logo.pendingCancel = false;
                cancelAnim.restart();
            }
        }
    }

    SequentialAnimation {
        id: releaseAnim
        ParallelAnimation {
            NumberAnimation {
                target: logo
                property: "animScale"
                to: 1.018
                duration: 135
                easing.type: Easing.BezierSpline
                easing.bezierCurve: [0.24, 0.42, 0.32, 1.0, 1.0, 1.0]
            }
            NumberAnimation {
                target: logo
                property: "pressTint"
                to: 0.0
                duration: 90
                easing.type: Easing.OutCubic
            }
            NumberAnimation {
                target: logo
                property: "reboundGleam"
                to: 1.0
                duration: 105
                easing.type: Easing.OutQuad
            }
        }
        ParallelAnimation {
            NumberAnimation {
                target: logo
                property: "animScale"
                to: 1.0
                duration: 130
                easing.type: Easing.BezierSpline
                easing.bezierCurve: [0.35, 0.52, 0.52, 0.99, 1.0, 1.0]
            }
            NumberAnimation {
                target: logo
                property: "reboundGleam"
                to: 0.0
                duration: 155
                easing.type: Easing.OutQuad
            }
        }
    }

    ParallelAnimation {
        id: cancelAnim
        NumberAnimation {
            target: logo
            property: "animScale"
            to: 1.0
            duration: 135
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: logo
            property: "pressTint"
            to: 0.0
            duration: 110
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: logo
            property: "reboundGleam"
            to: 0.0
            duration: 110
            easing.type: Easing.OutCubic
        }
    }

    ParallelAnimation {
        id: orbitAnim
        NumberAnimation {
            target: logo
            property: "orbitAngle"
            from: -Math.PI * 0.75
            to: Math.PI * 1.25
            duration: 420
            easing.type: Easing.BezierSpline
            easing.bezierCurve: [0.22, 0.38, 0.34, 1.0, 1.0, 1.0]
        }
        SequentialAnimation {
            NumberAnimation {
                target: logo
                property: "orbitMix"
                from: 0.0
                to: 1.0
                duration: 50
                easing.type: Easing.OutQuad
            }
            PauseAnimation { duration: 250 }
            NumberAnimation {
                target: logo
                property: "orbitMix"
                to: 0.0
                duration: 120
                easing.type: Easing.InOutQuad
            }
        }
    }

    // Geometry matches start-logo.svg (64x64 viewBox: 4px inset, two 27px panes, 2px center gap, 4px outer radius).
    readonly property real unit: Math.min(width, height) / 64.0
    readonly property real baseInset: Math.round(4.0 * unit * 2.0) / 2.0
    readonly property real baseGap: Math.max(1.0, Math.round(2.0 * unit * 2.0) / 2.0)
    readonly property real paneExtent: Math.max(1.0, (Math.min(width, height) - 2.0 * baseInset - baseGap) / 2.0)
    readonly property real outerRadius: Math.max(1.5, 4.0 * unit)

    Item {
        id: emblemCanvas
        anchors.centerIn: parent
        width: Math.min(parent.width, parent.height)
        height: width
        transform: Scale {
            origin.x: emblemCanvas.width / 2
            origin.y: emblemCanvas.height / 2
            xScale: logo.animScale
            yScale: logo.animScale
        }

        // Top-left pane
        Rectangle {
            x: logo.baseInset
            y: logo.baseInset
            width: logo.paneExtent
            height: width
            topLeftRadius: logo.outerRadius
            topRightRadius: 0
            bottomLeftRadius: 0
            bottomRightRadius: 0
            antialiasing: true
            gradient: Gradient {
                GradientStop { position: 0.0; color: logo.paneStopColor(-0.65, -1.0, "#67CEFC", "#2694EC", "#9CEBFF") }
                GradientStop { position: 1.0; color: logo.paneStopColor(-0.65, -0.15, "#3BAAEB", "#1580DC", "#6ED6FF") }
            }
        }

        // Top-right pane
        Rectangle {
            x: emblemCanvas.width - logo.baseInset - width
            y: logo.baseInset
            width: logo.paneExtent
            height: width
            topLeftRadius: 0
            topRightRadius: logo.outerRadius
            bottomLeftRadius: 0
            bottomRightRadius: 0
            antialiasing: true
            gradient: Gradient {
                GradientStop { position: 0.0; color: logo.paneStopColor(0.65, -1.0, "#36A5EC", "#1B86E2", "#7EE0FF") }
                GradientStop { position: 1.0; color: logo.paneStopColor(0.65, -0.15, "#2496E0", "#1076D2", "#58C6FA") }
            }
        }

        // Bottom-left pane
        Rectangle {
            x: logo.baseInset
            y: emblemCanvas.height - logo.baseInset - height
            width: logo.paneExtent
            height: width
            topLeftRadius: 0
            topRightRadius: 0
            bottomLeftRadius: logo.outerRadius
            bottomRightRadius: 0
            antialiasing: true
            gradient: Gradient {
                GradientStop { position: 0.0; color: logo.paneStopColor(-0.65, 0.15, "#1E91E0", "#1177D2", "#62CBF8") }
                GradientStop { position: 1.0; color: logo.paneStopColor(-0.65, 1.0, "#1588D9", "#0A69C4", "#44B4F0") }
            }
        }

        // Bottom-right pane
        Rectangle {
            x: emblemCanvas.width - logo.baseInset - width
            y: emblemCanvas.height - logo.baseInset - height
            width: logo.paneExtent
            height: width
            topLeftRadius: 0
            topRightRadius: 0
            bottomLeftRadius: 0
            bottomRightRadius: logo.outerRadius
            antialiasing: true
            gradient: Gradient {
                GradientStop { position: 0.0; color: logo.paneStopColor(0.65, 0.15, "#0D83DA", "#0869C4", "#4EBDF5") }
                GradientStop { position: 1.0; color: logo.paneStopColor(0.65, 1.0, "#057BD3", "#035CB6", "#32A2EA") }
            }
        }
    }
}
