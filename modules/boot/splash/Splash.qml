/* SPDX-License-Identifier: GPL-3.0-or-later */
// KSplash owns session startup; never delay a ready desktop.
// Matches Windows 11 26H2 boot proportions: 4-pane rounded outer-corner #0078D4
// emblem at 38% height and 42px sweeping ProgressRing at 72% height.
import QtQuick

Rectangle {
    id: root
    color: "#000000"
    property int stage: 0

    readonly property int logoExtent: Math.max(64, Math.min(120, Math.round(Math.min(width, height) * 0.11)))
    readonly property real paneGap: Math.max(2, Math.round(logoExtent * 0.045))
    readonly property real paneExtent: Math.max(1, (logoExtent - paneGap) / 2)
    readonly property real outerCorner: Math.max(3, Math.round(logoExtent * 0.067))

    Item {
        id: bootLogo
        objectName: "wmSessionBootLogo"
        width: root.logoExtent
        height: root.logoExtent
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.round(root.height * 0.38 - height / 2)

        Rectangle {
            x: 0; y: 0
            width: root.paneExtent; height: width
            color: "#0078D4"
            topLeftRadius: root.outerCorner
            topRightRadius: 0; bottomLeftRadius: 0; bottomRightRadius: 0
            antialiasing: true
        }
        Rectangle {
            x: parent.width - width; y: 0
            width: root.paneExtent; height: width
            color: "#0078D4"
            topLeftRadius: 0; topRightRadius: root.outerCorner
            bottomLeftRadius: 0; bottomRightRadius: 0
            antialiasing: true
        }
        Rectangle {
            x: 0; y: parent.height - height
            width: root.paneExtent; height: width
            color: "#0078D4"
            topLeftRadius: 0; topRightRadius: 0
            bottomLeftRadius: root.outerCorner; bottomRightRadius: 0
            antialiasing: true
        }
        Rectangle {
            x: parent.width - width; y: parent.height - height
            width: root.paneExtent; height: width
            color: "#0078D4"
            topLeftRadius: 0; topRightRadius: 0
            bottomLeftRadius: 0; bottomRightRadius: root.outerCorner
            antialiasing: true
        }
    }

    SignInProgress {
        objectName: "wmSessionLoadingRing"
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.round(root.height * 0.72 - height / 2)
        width: 42
        height: 42
        running: root.visible
    }
}
