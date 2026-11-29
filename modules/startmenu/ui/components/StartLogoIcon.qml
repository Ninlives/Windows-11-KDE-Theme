// SPDX-License-Identifier: GPL-3.0-or-later
// Vector Windows 11 26H2 4-pane Start emblem matching Taskbar.View.dll AnimatedVisuals::StartDark.
import QtQuick
import org.kde.kirigami as Kirigami

Item {
    id: logo
    objectName: "wmStartLogoIcon"

    property bool hovered: false
    property bool menuOpen: false
    property real animScale: 1.0
    property real innerPull: 0.0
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
        if (!animationsEnabled) {
            animScale = 0.78;
            innerPull = 1.0;
            return;
        }
        pressAnim.restart();
    }

    function releaseWithSpring() {
        if (!animationsEnabled) {
            stopAll();
            animScale = 1.0;
            innerPull = 0.0;
            return;
        }
        if (pressAnim.running && animScale > 0.86) {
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
            innerPull = 0.0;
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
            innerPull = 0.0;
            return;
        }
        animScale = 1.0;
        innerPull = 0.0;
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
            property: "innerPull"
            to: 1.0
            duration: 85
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
                to: 1.075
                duration: 140
                easing.type: Easing.BezierSpline
                easing.bezierCurve: [0.28, 0.27, 0.33, 0.88, 1.0, 1.0]
            }
            NumberAnimation {
                target: logo
                property: "innerPull"
                to: -0.35
                duration: 140
                easing.type: Easing.OutCubic
            }
        }
        ParallelAnimation {
            NumberAnimation {
                target: logo
                property: "animScale"
                to: 1.0
                duration: 145
                easing.type: Easing.BezierSpline
                easing.bezierCurve: [0.35, 0.52, 0.52, 0.99, 1.0, 1.0]
            }
            NumberAnimation {
                target: logo
                property: "innerPull"
                to: 0.0
                duration: 145
                easing.type: Easing.OutCubic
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
            property: "innerPull"
            to: 0.0
            duration: 135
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
                duration: 75
                easing.type: Easing.BezierSpline
                easing.bezierCurve: [0.16, 0.53, 0.35, 1.0, 1.0, 1.0]
            }
            NumberAnimation {
                target: logo
                property: "innerPull"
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
                to: 1.075
                duration: 140
                easing.type: Easing.BezierSpline
                easing.bezierCurve: [0.28, 0.27, 0.33, 0.88, 1.0, 1.0]
            }
            NumberAnimation {
                target: logo
                property: "innerPull"
                from: 1.0
                to: -0.35
                duration: 140
                easing.type: Easing.OutCubic
            }
        }
        ParallelAnimation {
            NumberAnimation {
                target: logo
                property: "animScale"
                from: 1.075
                to: 1.0
                duration: 145
                easing.type: Easing.BezierSpline
                easing.bezierCurve: [0.35, 0.52, 0.52, 0.99, 1.0, 1.0]
            }
            NumberAnimation {
                target: logo
                property: "innerPull"
                from: -0.35
                to: 0.0
                duration: 145
                easing.type: Easing.OutCubic
            }
        }
    }

    // Geometry matches start-logo.svg (64x64 viewBox: 4px inset, two 27px panes, 2px center gap, 4px outer radius).
    readonly property real unit: Math.min(width, height) / 64.0
    readonly property real baseInset: Math.round(4.0 * unit * 2.0) / 2.0
    readonly property real baseGap: Math.max(1.0, Math.round(2.0 * unit * 2.0) / 2.0)
    readonly property real paneExtent: Math.max(1.0, (Math.min(width, height) - 2.0 * baseInset - baseGap) / 2.0)
    readonly property real outerRadius: Math.max(1.5, 4.0 * unit)
    readonly property real pullShift: logo.innerPull * 0.65 * unit
    readonly property real glowMix: Math.min(1.0, logo.activeMix * 0.75 + (logo.hovered ? 0.25 : 0.0))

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

        // Top-left pane (#67CEFC -> #3BAAEB; shifts brighter when active/open)
        Rectangle {
            x: logo.baseInset + logo.pullShift
            y: logo.baseInset + logo.pullShift
            width: logo.paneExtent
            height: width
            topLeftRadius: logo.outerRadius
            topRightRadius: 0
            bottomLeftRadius: 0
            bottomRightRadius: 0
            antialiasing: true
            gradient: Gradient {
                GradientStop { position: 0.0; color: logo.mixColor("#67CEFC", "#8BE0FF", logo.glowMix) }
                GradientStop { position: 1.0; color: logo.mixColor("#3BAAEB", "#55C0FA", logo.glowMix) }
            }
        }

        // Top-right pane (#36A5EC -> #2496E0)
        Rectangle {
            x: emblemCanvas.width - logo.baseInset - width - logo.pullShift
            y: logo.baseInset + logo.pullShift
            width: logo.paneExtent
            height: width
            topLeftRadius: 0
            topRightRadius: logo.outerRadius
            bottomLeftRadius: 0
            bottomRightRadius: 0
            antialiasing: true
            gradient: Gradient {
                GradientStop { position: 0.0; color: logo.mixColor("#36A5EC", "#58BEFA", logo.glowMix) }
                GradientStop { position: 1.0; color: logo.mixColor("#2496E0", "#3CA9F0", logo.glowMix) }
            }
        }

        // Bottom-left pane (#1E91E0 -> #1588D9)
        Rectangle {
            x: logo.baseInset + logo.pullShift
            y: emblemCanvas.height - logo.baseInset - height - logo.pullShift
            width: logo.paneExtent
            height: width
            topLeftRadius: 0
            topRightRadius: 0
            bottomLeftRadius: logo.outerRadius
            bottomRightRadius: 0
            antialiasing: true
            gradient: Gradient {
                GradientStop { position: 0.0; color: logo.mixColor("#1E91E0", "#3BA6F0", logo.glowMix) }
                GradientStop { position: 1.0; color: logo.mixColor("#1588D9", "#289AE8", logo.glowMix) }
            }
        }

        // Bottom-right pane (#0D83DA -> #057BD3)
        Rectangle {
            x: emblemCanvas.width - logo.baseInset - width - logo.pullShift
            y: emblemCanvas.height - logo.baseInset - height - logo.pullShift
            width: logo.paneExtent
            height: width
            topLeftRadius: 0
            topRightRadius: 0
            bottomLeftRadius: 0
            bottomRightRadius: logo.outerRadius
            antialiasing: true
            gradient: Gradient {
                GradientStop { position: 0.0; color: logo.mixColor("#0D83DA", "#2498EC", logo.glowMix) }
                GradientStop { position: 1.0; color: logo.mixColor("#057BD3", "#158CE2", logo.glowMix) }
            }
        }
    }
}
