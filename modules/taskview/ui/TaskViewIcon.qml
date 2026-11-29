// SPDX-License-Identifier: GPL-3.0-or-later
// Vector Windows 11 26H2 Task View glyph implementing AnimatedVisuals.TaskViewDark / TaskViewLight:
// exact 24x24 two-pane geometry from shell-assets/task-view/{dark,light}.svg with opposing
// diagonal window-pane parallax on hover, press convergence, and spring separation.
import QtQuick
import org.kde.kirigami as Kirigami

Item {
    id: icon
    objectName: "wmTaskViewIcon"

    property bool hovered: false
    property bool pressed: false
    property bool darkTheme: true
    property real parallax: 0.0
    property real pressScale: 1.0
    property bool pendingRelease: false
    readonly property bool animationsEnabled: Kirigami.Units.shortDuration > 0

    onHoveredChanged: {
        if (pressed)
            return;
        if (!animationsEnabled) {
            parallax = hovered ? 0.85 : 0.0;
            return;
        }
        releaseAnim.stop();
        hoverAnim.to = hovered ? 0.85 : 0.0;
        hoverAnim.restart();
    }

    onPressedChanged: {
        if (!animationsEnabled) {
            pressAnim.stop();
            releaseAnim.stop();
            hoverAnim.stop();
            pendingRelease = false;
            parallax = pressed ? -1.85 : (hovered ? 0.85 : 0.0);
            pressScale = pressed ? 0.92 : 1.0;
            return;
        }
        if (pressed) {
            pendingRelease = false;
            hoverAnim.stop();
            releaseAnim.stop();
            pressAnim.restart();
        } else if (hovered) {
            if (pressAnim.running && parallax > -1.0) {
                pendingRelease = true;
            } else {
                pressAnim.stop();
                releaseAnim.restart();
            }
        } else {
            pendingRelease = false;
            pressAnim.stop();
            releaseAnim.stop();
            cancelAnim.restart();
        }
    }

    function pulseTrigger() {
        if (!animationsEnabled)
            return;
        pressAnim.stop();
        hoverAnim.stop();
        parallax = -1.5;
        pressScale = 0.93;
        releaseAnim.restart();
    }

    NumberAnimation {
        id: hoverAnim
        target: icon
        property: "parallax"
        to: 0.85
        duration: 150
        easing.type: Easing.OutCubic
    }

    ParallelAnimation {
        id: pressAnim
        NumberAnimation {
            target: icon
            property: "parallax"
            to: -1.85
            duration: 85
            easing.type: Easing.BezierSpline
            easing.bezierCurve: [0.16, 0.53, 0.35, 1.0, 1.0, 1.0]
        }
        NumberAnimation {
            target: icon
            property: "pressScale"
            to: 0.92
            duration: 80
            easing.type: Easing.OutCubic
        }
        onFinished: {
            if (icon.pendingRelease) {
                icon.pendingRelease = false;
                releaseAnim.restart();
            }
        }
    }

    SequentialAnimation {
        id: releaseAnim
        ParallelAnimation {
            NumberAnimation {
                target: icon
                property: "parallax"
                to: 1.15
                duration: 145
                easing.type: Easing.BezierSpline
                easing.bezierCurve: [0.24, 0.42, 0.32, 1.0, 1.0, 1.0]
            }
            NumberAnimation {
                target: icon
                property: "pressScale"
                to: 1.02
                duration: 135
                easing.type: Easing.OutCubic
            }
        }
        ParallelAnimation {
            NumberAnimation {
                target: icon
                property: "parallax"
                to: icon.hovered ? 0.85 : 0.0
                duration: 140
                easing.type: Easing.OutQuad
            }
            NumberAnimation {
                target: icon
                property: "pressScale"
                to: 1.0
                duration: 130
                easing.type: Easing.OutQuad
            }
        }
    }

    ParallelAnimation {
        id: cancelAnim
        NumberAnimation {
            target: icon
            property: "parallax"
            to: 0.0
            duration: 130
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: icon
            property: "pressScale"
            to: 1.0
            duration: 120
            easing.type: Easing.OutCubic
        }
    }

    readonly property real u: Math.min(width, height) / 24.0
    readonly property real cornerR: Math.max(1.0, 1.15 * u)
    readonly property real dx: parallax * u
    readonly property real dy: parallax * 0.88 * u

    opacity: pressed ? (darkTheme ? 0.82 : 0.74) : 1.0
    Behavior on opacity {
        enabled: icon.animationsEnabled
        NumberAnimation { duration: 80; easing.type: Easing.OutCubic }
    }

    Item {
        id: stage
        anchors.centerIn: parent
        width: Math.min(parent.width, parent.height)
        height: width
        scale: icon.pressScale

        // Back window pane: rest (0, 7, 18, 16) in 24x24 viewBox
        Rectangle {
            id: backPane
            x: 0.0 * icon.u - icon.dx
            y: 7.0 * icon.u + icon.dy
            width: 18.0 * icon.u
            height: 16.0 * icon.u
            radius: icon.cornerR
            antialiasing: true
            gradient: Gradient {
                GradientStop { position: 0.0; color: icon.darkTheme ? "#727272" : "#484644" }
                GradientStop { position: 1.0; color: icon.darkTheme ? "#575757" : "#201F1F" }
            }
        }

        // Front window pane: rest (6, 1, 18, 16) in 24x24 viewBox
        Rectangle {
            id: frontPane
            x: 6.0 * icon.u + icon.dx
            y: 1.0 * icon.u - icon.dy
            width: 18.0 * icon.u
            height: 16.0 * icon.u
            radius: icon.cornerR
            antialiasing: true
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#FFFFFF" }
                GradientStop { position: 1.0; color: "#D5D8DD" }
            }
        }

        // Frosted intersection region matching task-view/{dark,light}.svg
        Rectangle {
            readonly property real ix1: Math.max(backPane.x, frontPane.x)
            readonly property real iy1: Math.max(backPane.y, frontPane.y)
            readonly property real ix2: Math.min(backPane.x + backPane.width, frontPane.x + frontPane.width)
            readonly property real iy2: Math.min(backPane.y + backPane.height, frontPane.y + frontPane.height)
            x: ix1
            y: iy1
            width: Math.max(0.0, ix2 - ix1)
            height: Math.max(0.0, iy2 - iy1)
            visible: width > 0.5 && height > 0.5
            topRightRadius: icon.cornerR
            bottomLeftRadius: icon.cornerR
            topLeftRadius: 0
            bottomRightRadius: 0
            antialiasing: true
            gradient: Gradient {
                GradientStop { position: 0.0; color: icon.darkTheme ? "#B8B8BA" : "#B8B9BB" }
                GradientStop { position: 1.0; color: icon.darkTheme ? "#BABBBD" : "#BBBCBF" }
            }
        }
    }
}
