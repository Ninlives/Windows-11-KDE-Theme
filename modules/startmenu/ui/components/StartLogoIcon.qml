// SPDX-License-Identifier: GPL-3.0-or-later
// Vector Windows 11 26H2 4-pane Start emblem matching Taskbar.View.dll AnimatedVisuals::StartDark.
import QtQuick
import org.kde.kirigami as Kirigami

Item {
    id: logo
    objectName: "wmStartLogoIcon"

    property bool hovered: false
    property bool menuOpen: false
    property bool pendingRelease: false
    property bool pendingCancel: false
    readonly property bool animationsEnabled: Kirigami.Units.shortDuration > 0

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
            emblemCanvas.scale = 0.84;
            return;
        }
        emblemCanvas.scale = 1.0;
        pressAnim.restart();
    }

    function releaseWithSpring() {
        if (!animationsEnabled) {
            stopAll();
            emblemCanvas.scale = 1.0;
            return;
        }
        if (pressAnim.running) {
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
            emblemCanvas.scale = 1.0;
            return;
        }
        if (pressAnim.running) {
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
            emblemCanvas.scale = 1.0;
            return;
        }
        emblemCanvas.scale = 1.0;
        keyPulseAnim.restart();
    }

    // ScaleAnimator runs directly on the Qt Quick render thread so Wayland
    // popup surface mapping never stalls or skips frames during Meta-key open.
    ScaleAnimator {
        id: pressAnim
        target: emblemCanvas
        from: 1.0
        to: 0.84
        duration: 85
        easing.type: Easing.BezierSpline
        easing.bezierCurve: [0.33, 0.0, 0.67, 1.0, 1.0, 1.0]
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
        ScaleAnimator {
            target: emblemCanvas
            from: 0.84
            to: 1.032
            duration: 135
            easing.type: Easing.BezierSpline
            easing.bezierCurve: [0.27, 0.33, 0.34, 0.95, 1.0, 1.0]
        }
        ScaleAnimator {
            target: emblemCanvas
            from: 1.032
            to: 1.0
            duration: 145
            easing.type: Easing.BezierSpline
            easing.bezierCurve: [0.22, 0.26, 0.31, 0.99, 1.0, 1.0]
        }
    }

    ScaleAnimator {
        id: cancelAnim
        target: emblemCanvas
        from: 0.84
        to: 1.0
        duration: 130
        easing.type: Easing.OutCubic
    }

    SequentialAnimation {
        id: keyPulseAnim
        ScaleAnimator {
            target: emblemCanvas
            from: 1.0
            to: 0.84
            duration: 75
            easing.type: Easing.BezierSpline
            easing.bezierCurve: [0.33, 0.0, 0.67, 1.0, 1.0, 1.0]
        }
        ScaleAnimator {
            target: emblemCanvas
            from: 0.84
            to: 1.032
            duration: 135
            easing.type: Easing.BezierSpline
            easing.bezierCurve: [0.27, 0.33, 0.34, 0.95, 1.0, 1.0]
        }
        ScaleAnimator {
            target: emblemCanvas
            from: 1.032
            to: 1.0
            duration: 145
            easing.type: Easing.BezierSpline
            easing.bezierCurve: [0.22, 0.26, 0.31, 0.99, 1.0, 1.0]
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
        transformOrigin: Item.Center

        // Top-left pane (#67CEFC -> #3BAAEB)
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
                GradientStop { position: 0.0; color: "#67CEFC" }
                GradientStop { position: 1.0; color: "#3BAAEB" }
            }
        }

        // Top-right pane (#36A5EC -> #2496E0)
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
                GradientStop { position: 0.0; color: "#36A5EC" }
                GradientStop { position: 1.0; color: "#2496E0" }
            }
        }

        // Bottom-left pane (#1E91E0 -> #1588D9)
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
                GradientStop { position: 0.0; color: "#1E91E0" }
                GradientStop { position: 1.0; color: "#1588D9" }
            }
        }

        // Bottom-right pane (#0D83DA -> #057BD3)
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
                GradientStop { position: 0.0; color: "#0D83DA" }
                GradientStop { position: 1.0; color: "#057BD3" }
            }
        }
    }
}
