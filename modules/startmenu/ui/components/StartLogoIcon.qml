// SPDX-License-Identifier: GPL-3.0-or-later
// Vector Windows 11 26H2 4-pane Start emblem matching Taskbar.View.dll AnimatedVisuals::StartDark
// and live 26H2 frame-by-frame press (deep royal-blue inward shrink) & rebound (sky-cyan gleam overshoot).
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

    function paneColor(restHex, pressedHex, gleamHex) {
        const activeRest = logo.mixColor(restHex, gleamHex, logo.activeMix * 0.18 + (logo.hovered ? 0.12 : 0.0));
        const withGleam = logo.mixColor(activeRest, gleamHex, logo.reboundGleam);
        return logo.mixColor(withGleam, pressedHex, logo.pressTint);
    }

    function stopAll() {
        pendingRelease = false;
        pendingCancel = false;
        pressAnim.stop();
        releaseAnim.stop();
        cancelAnim.stop();
        keyPulseAnim.stop();
    }

    function beginPress() {
        stopAll();
        reboundGleam = 0.0;
        if (!animationsEnabled) {
            animScale = 0.78;
            pressTint = 1.0;
            return;
        }
        pressAnim.restart();
    }

    function releaseWithSpring() {
        if (!animationsEnabled) {
            stopAll();
            animScale = 1.0;
            pressTint = 0.0;
            reboundGleam = 0.0;
            return;
        }
        if (pressAnim.running && animScale > 0.85) {
            pendingCancel = false;
            pendingRelease = true;
            return;
        }
        stopAll();
        releaseAnim.restart();
    }

    function cancelPress() {
        if (!animationsEnabled) {
            stopAll();
            animScale = 1.0;
            pressTint = 0.0;
            reboundGleam = 0.0;
            return;
        }
        if (pressAnim.running && animScale > 0.88) {
            pendingRelease = false;
            pendingCancel = true;
            return;
        }
        stopAll();
        cancelAnim.restart();
    }

    function triggerKeyPulse() {
        stopAll();
        if (!animationsEnabled) {
            animScale = 1.0;
            pressTint = 0.0;
            reboundGleam = 0.0;
            return;
        }
        animScale = 1.0;
        pressTint = 0.0;
        reboundGleam = 0.0;
        keyPulseAnim.restart();
    }

    ParallelAnimation {
        id: pressAnim
        NumberAnimation {
            target: logo
            property: "animScale"
            to: 0.78
            duration: 85
            easing.type: Easing.BezierSpline
            easing.bezierCurve: [0.16, 0.53, 0.35, 1.0, 1.0, 1.0]
        }
        NumberAnimation {
            target: logo
            property: "pressTint"
            to: 1.0
            duration: 75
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
                to: 1.065
                duration: 150
                easing.type: Easing.BezierSpline
                easing.bezierCurve: [0.24, 0.42, 0.32, 1.0, 1.0, 1.0]
            }
            NumberAnimation {
                target: logo
                property: "pressTint"
                to: 0.0
                duration: 95
                easing.type: Easing.OutCubic
            }
            NumberAnimation {
                target: logo
                property: "reboundGleam"
                to: 1.0
                duration: 115
                easing.type: Easing.OutQuad
            }
        }
        ParallelAnimation {
            NumberAnimation {
                target: logo
                property: "animScale"
                to: 1.0
                duration: 155
                easing.type: Easing.BezierSpline
                easing.bezierCurve: [0.35, 0.52, 0.52, 0.99, 1.0, 1.0]
            }
            NumberAnimation {
                target: logo
                property: "reboundGleam"
                to: 0.0
                duration: 185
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

    SequentialAnimation {
        id: keyPulseAnim
        ParallelAnimation {
            NumberAnimation {
                target: logo
                property: "animScale"
                from: 1.0
                to: 0.78
                duration: 85
                easing.type: Easing.BezierSpline
                easing.bezierCurve: [0.16, 0.53, 0.35, 1.0, 1.0, 1.0]
            }
            NumberAnimation {
                target: logo
                property: "pressTint"
                from: 0.0
                to: 1.0
                duration: 75
                easing.type: Easing.OutCubic
            }
        }
        ParallelAnimation {
            NumberAnimation {
                target: logo
                property: "animScale"
                from: 0.78
                to: 1.065
                duration: 150
                easing.type: Easing.BezierSpline
                easing.bezierCurve: [0.24, 0.42, 0.32, 1.0, 1.0, 1.0]
            }
            NumberAnimation {
                target: logo
                property: "pressTint"
                from: 1.0
                to: 0.0
                duration: 95
                easing.type: Easing.OutCubic
            }
            NumberAnimation {
                target: logo
                property: "reboundGleam"
                from: 0.0
                to: 1.0
                duration: 115
                easing.type: Easing.OutQuad
            }
        }
        ParallelAnimation {
            NumberAnimation {
                target: logo
                property: "animScale"
                from: 1.065
                to: 1.0
                duration: 155
                easing.type: Easing.BezierSpline
                easing.bezierCurve: [0.35, 0.52, 0.52, 0.99, 1.0, 1.0]
            }
            NumberAnimation {
                target: logo
                property: "reboundGleam"
                from: 1.0
                to: 0.0
                duration: 185
                easing.type: Easing.OutQuad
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

        // Top-left pane: cyan rest -> deep royal blue on press -> bright sky gleam on rebound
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
                GradientStop { position: 0.0; color: logo.paneColor("#67CEFC", "#2694EC", "#9CEBFF") }
                GradientStop { position: 1.0; color: logo.paneColor("#3BAAEB", "#1580DC", "#6ED6FF") }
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
                GradientStop { position: 0.0; color: logo.paneColor("#36A5EC", "#1B86E2", "#7EE0FF") }
                GradientStop { position: 1.0; color: logo.paneColor("#2496E0", "#1076D2", "#58C6FA") }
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
                GradientStop { position: 0.0; color: logo.paneColor("#1E91E0", "#1177D2", "#62CBF8") }
                GradientStop { position: 1.0; color: logo.paneColor("#1588D9", "#0A69C4", "#44B4F0") }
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
                GradientStop { position: 0.0; color: logo.paneColor("#0D83DA", "#0869C4", "#4EBDF5") }
                GradientStop { position: 1.0; color: logo.paneColor("#057BD3", "#035CB6", "#32A2EA") }
            }
        }
    }
}
