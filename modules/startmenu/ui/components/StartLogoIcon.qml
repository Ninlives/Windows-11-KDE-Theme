// SPDX-License-Identifier: GPL-3.0-or-later
// Vector Windows 11 4-pane Start button emblem with press/rebound and diagonal sheen motion.
import QtQuick
import org.kde.kirigami as Kirigami

Item {
    id: logo
    objectName: "wmStartLogoIcon"

    property bool hovered: false
    property bool menuOpen: false
    readonly property bool animationsEnabled: Kirigami.Units.shortDuration > 0

    // Normalized animation channels:
    // pressProgress: 0 (rest) -> 1 (compressed inward)
    // scaleFactor: overall spring scale (1.0 rest, 0.78 pressed, 1.09 rebound peak)
    // sheenSweep: 0 -> 1 diagonal highlight wave across TL -> TR/BL -> BR panes
    property real pressProgress: 0
    property real scaleFactor: 1
    property real sheenSweep: 0

    function stopAll() {
        pressAnim.stop();
        releaseAnim.stop();
        cancelAnim.stop();
        keyPulseAnim.stop();
    }

    function beginPress() {
        stopAll();
        if (!animationsEnabled) {
            pressProgress = 1;
            scaleFactor = 0.84;
            return;
        }
        pressAnim.restart();
    }

    function releaseWithSpring() {
        stopAll();
        if (!animationsEnabled) {
            pressProgress = 0;
            scaleFactor = 1;
            sheenSweep = 0;
            return;
        }
        releaseAnim.restart();
    }

    function cancelPress() {
        stopAll();
        if (!animationsEnabled) {
            pressProgress = 0;
            scaleFactor = 1;
            sheenSweep = 0;
            return;
        }
        cancelAnim.restart();
    }

    function triggerKeyPulse() {
        stopAll();
        if (!animationsEnabled) {
            pressProgress = 0;
            scaleFactor = 1;
            sheenSweep = 0;
            return;
        }
        sheenSweep = 0;
        keyPulseAnim.restart();
    }

    ParallelAnimation {
        id: pressAnim
        NumberAnimation {
            target: logo
            property: "pressProgress"
            to: 1
            duration: 95
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: logo
            property: "scaleFactor"
            to: 0.78
            duration: 95
            easing.type: Easing.OutCubic
        }
    }

    ParallelAnimation {
        id: releaseAnim
        NumberAnimation {
            target: logo
            property: "pressProgress"
            to: 0
            duration: 240
            easing.type: Easing.OutCubic
        }
        SequentialAnimation {
            NumberAnimation {
                target: logo
                property: "scaleFactor"
                to: 1.09
                duration: 150
                easing.type: Easing.OutCubic
            }
            NumberAnimation {
                target: logo
                property: "scaleFactor"
                to: 0.985
                duration: 85
                easing.type: Easing.InOutSine
            }
            NumberAnimation {
                target: logo
                property: "scaleFactor"
                to: 1.0
                duration: 75
                easing.type: Easing.OutQuad
            }
        }
        SequentialAnimation {
            PropertyAction { target: logo; property: "sheenSweep"; value: 0.15 }
            NumberAnimation {
                target: logo
                property: "sheenSweep"
                to: 1.0
                duration: 280
                easing.type: Easing.OutCubic
            }
            NumberAnimation {
                target: logo
                property: "sheenSweep"
                to: 0.0
                duration: 90
                easing.type: Easing.OutQuad
            }
        }
    }

    ParallelAnimation {
        id: cancelAnim
        NumberAnimation {
            target: logo
            property: "pressProgress"
            to: 0
            duration: 140
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: logo
            property: "scaleFactor"
            to: 1.0
            duration: 140
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: logo
            property: "sheenSweep"
            to: 0
            duration: 140
            easing.type: Easing.OutQuad
        }
    }

    SequentialAnimation {
        id: keyPulseAnim
        ParallelAnimation {
            NumberAnimation {
                target: logo
                property: "pressProgress"
                from: 0
                to: 1
                duration: 90
                easing.type: Easing.OutQuad
            }
            NumberAnimation {
                target: logo
                property: "scaleFactor"
                from: 1.0
                to: 0.78
                duration: 90
                easing.type: Easing.OutQuad
            }
            NumberAnimation {
                target: logo
                property: "sheenSweep"
                from: 0.0
                to: 0.35
                duration: 90
                easing.type: Easing.OutQuad
            }
        }
        ParallelAnimation {
            NumberAnimation {
                target: logo
                property: "pressProgress"
                to: 0
                duration: 240
                easing.type: Easing.OutCubic
            }
            SequentialAnimation {
                NumberAnimation {
                    target: logo
                    property: "scaleFactor"
                    to: 1.09
                    duration: 155
                    easing.type: Easing.OutCubic
                }
                NumberAnimation {
                    target: logo
                    property: "scaleFactor"
                    to: 0.985
                    duration: 85
                    easing.type: Easing.InOutSine
                }
                NumberAnimation {
                    target: logo
                    property: "scaleFactor"
                    to: 1.0
                    duration: 75
                    easing.type: Easing.OutQuad
                }
            }
            SequentialAnimation {
                NumberAnimation {
                    target: logo
                    property: "sheenSweep"
                    to: 1.0
                    duration: 200
                    easing.type: Easing.OutCubic
                }
                NumberAnimation {
                    target: logo
                    property: "sheenSweep"
                    to: 0.0
                    duration: 115
                    easing.type: Easing.OutQuad
                }
            }
        }
    }

    // Geometry matches start-logo.svg (64x64 viewBox: 4px inset, two 27px panes, 2px center gap, 4px outer radius).
    readonly property real unit: Math.min(width, height) / 64.0
    readonly property real baseInset: 4.0 * unit
    readonly property real baseGap: Math.max(1.0, Math.round(2.0 * unit))
    readonly property real paneExtent: Math.max(1.0, (Math.min(width, height) - 2.0 * baseInset - baseGap) / 2.0)
    readonly property real outerRadius: Math.max(1.5, 4.0 * unit)
    readonly property real innerPull: pressProgress * 0.65 * unit

    function tintSheen(baseHex, diagonalOrder) {
        const base = Qt.color(baseHex);
        // Diagonal wave peaks successively at order 0 (TL), 0.5 (TR/BL), 1.0 (BR).
        const wave = Math.max(0, 1.0 - Math.abs(sheenSweep * 1.35 - diagonalOrder * 0.7 - 0.25) * 2.4);
        const lift = Math.min(0.32, pressProgress * 0.10 + wave * 0.22 + (hovered && !menuOpen ? 0.04 : 0));
        return Qt.rgba(
            base.r + (0.58 - base.r) * lift,
            base.g + (0.90 - base.g) * lift,
            base.b + (1.00 - base.b) * lift,
            1.0
        );
    }

    function paneBounce(diagonalOrder) {
        if (sheenSweep <= 0.001) return 1.0;
        const wave = Math.max(0, 1.0 - Math.abs(sheenSweep * 1.3 - diagonalOrder * 0.65 - 0.3) * 2.8);
        return 1.0 + wave * 0.035;
    }

    Item {
        id: emblemCanvas
        anchors.centerIn: parent
        width: Math.min(parent.width, parent.height)
        height: width
        scale: logo.scaleFactor

        // Top-left pane (#67CEFC -> #3BAAEB)
        Rectangle {
            x: logo.baseInset + logo.innerPull
            y: logo.baseInset + logo.innerPull
            width: logo.paneExtent - logo.innerPull * 0.5
            height: width
            topLeftRadius: logo.outerRadius
            topRightRadius: 0
            bottomLeftRadius: 0
            bottomRightRadius: 0
            scale: logo.paneBounce(0.0)
            transformOrigin: Item.BottomRight
            antialiasing: true
            gradient: Gradient {
                GradientStop { position: 0.0; color: logo.tintSheen("#67CEFC", 0.0) }
                GradientStop { position: 1.0; color: logo.tintSheen("#3BAAEB", 0.2) }
            }
        }

        // Top-right pane (#2F9EE5 -> #2A9CE4)
        Rectangle {
            x: emblemCanvas.width - logo.baseInset - width - logo.innerPull
            y: logo.baseInset + logo.innerPull
            width: logo.paneExtent - logo.innerPull * 0.5
            height: width
            topLeftRadius: 0
            topRightRadius: logo.outerRadius
            bottomLeftRadius: 0
            bottomRightRadius: 0
            scale: logo.paneBounce(0.5)
            transformOrigin: Item.BottomLeft
            antialiasing: true
            gradient: Gradient {
                GradientStop { position: 0.0; color: logo.tintSheen("#36A5EC", 0.45) }
                GradientStop { position: 1.0; color: logo.tintSheen("#2496E0", 0.55) }
            }
        }

        // Bottom-left pane (#188CDD -> #178BDC)
        Rectangle {
            x: logo.baseInset + logo.innerPull
            y: emblemCanvas.height - logo.baseInset - height - logo.innerPull
            width: logo.paneExtent - logo.innerPull * 0.5
            height: width
            topLeftRadius: 0
            topRightRadius: 0
            bottomLeftRadius: logo.outerRadius
            bottomRightRadius: 0
            scale: logo.paneBounce(0.5)
            transformOrigin: Item.TopRight
            antialiasing: true
            gradient: Gradient {
                GradientStop { position: 0.0; color: logo.tintSheen("#1E91E0", 0.45) }
                GradientStop { position: 1.0; color: logo.tintSheen("#1588D9", 0.55) }
            }
        }

        // Bottom-right pane (#0D83DA -> #057BD3)
        Rectangle {
            x: emblemCanvas.width - logo.baseInset - width - logo.innerPull
            y: emblemCanvas.height - logo.baseInset - height - logo.innerPull
            width: logo.paneExtent - logo.innerPull * 0.5
            height: width
            topLeftRadius: 0
            topRightRadius: 0
            bottomLeftRadius: 0
            bottomRightRadius: logo.outerRadius
            scale: logo.paneBounce(1.0)
            transformOrigin: Item.TopLeft
            antialiasing: true
            gradient: Gradient {
                GradientStop { position: 0.0; color: logo.tintSheen("#0D83DA", 0.85) }
                GradientStop { position: 1.0; color: logo.tintSheen("#057BD3", 1.0) }
            }
        }
    }
}
