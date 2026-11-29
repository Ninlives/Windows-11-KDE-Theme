/***************************************************************************
 *   License: GPL-3.0-or-later
 *   Author: Jeysef
 *
 *   Start button that creates and manages a PlasmaCore.Dialog popup.
 *   Pattern matches working plasmoids (Start.Next.Menu, menu.11.next).
 ***************************************************************************/

import QtQuick
import "components"
import "taskbarGeometry.js" as TaskbarGeometry

import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.ksvg as KSvg

Item {
    id: root

    readonly property var screenGeometry: Plasmoid.screenGeometry
    readonly property bool inPanel: (Plasmoid.location == PlasmaCore.Types.TopEdge
                                     || Plasmoid.location == PlasmaCore.Types.RightEdge
                                     || Plasmoid.location == PlasmaCore.Types.BottomEdge
                                     || Plasmoid.location == PlasmaCore.Types.LeftEdge)
    readonly property bool vertical: (Plasmoid.formFactor == PlasmaCore.Types.Vertical)
    readonly property bool useCustomButtonImage: (Plasmoid.configuration.useCustomButtonImage
                                                  && Plasmoid.configuration.customButtonImage.length != 0)
    property var launcherApplet: null
    property var launcherRootModel: null
    property var launcherFavorites: null
    property MenuRepresentation dashWindow: null
    property real logoScale: 1
    property bool metaHoldActive: false
    property bool metaKeyPressing: false

    // Pointer release already owns its rebound. For Meta-key / keyboard
    // activation when Start is closed, render the full 95ms deep-blue press
    // compression on the taskbar BEFORE mapping the Wayland popup surface,
    // then start the 305ms sky-cyan spring rebound AFTER toggleMenu() returns
    // so main-thread popup setup never eats animation frames.
    Timer {
        id: keyOpenTimer
        interval: 95
        repeat: false
        onTriggered: {
            if (root.dashWindow)
                root.dashWindow.toggleMenu();
            reboundAfterToggleTimer.restart();
        }
    }

    Timer {
        id: reboundAfterToggleTimer
        interval: 16
        repeat: false
        onTriggered: {
            root.metaKeyPressing = false;
            root.metaHoldActive = false;
            if (root.useDefaultLogo)
                startLogo.releaseWithSpring();
            else
                releaseMotion.restart();
        }
    }

    Timer {
        id: metaHoldWatchdog
        interval: 1200
        repeat: false
        onTriggered: root.cancelMetaHold()
    }

    function beginMetaHold() {
        if (metaHoldActive || keyOpenTimer.running || Kirigami.Units.shortDuration <= 0)
            return;
        metaHoldActive = true;
        metaKeyPressing = true;
        metaHoldWatchdog.restart();
        if (root.useDefaultLogo) {
            startLogo.beginPress();
        } else {
            pressMotion.stop();
            releaseMotion.stop();
            settleMotion.stop();
            pressMotion.restart();
        }
    }

    function cancelMetaHold() {
        if (!metaHoldActive)
            return;
        metaHoldActive = false;
        metaKeyPressing = false;
        metaHoldWatchdog.stop();
        if (root.useDefaultLogo) {
            startLogo.cancelPress();
        } else {
            pressMotion.stop();
            releaseMotion.stop();
            settleMotion.restart();
        }
    }

    function activateStart(pointerActivation = false) {
        if (!dashWindow) return;
        metaHoldWatchdog.stop();
        if (pointerActivation || Kirigami.Units.shortDuration <= 0) {
            metaHoldActive = false;
            metaKeyPressing = false;
            if (keyOpenTimer.running) {
                keyOpenTimer.stop();
                reboundAfterToggleTimer.stop();
            }
            dashWindow.toggleMenu();
            return;
        }
        // If the open Start popup already compressed the logo on physical
        // Super_L/Super_R key-down, dismiss immediately on key-up and spring.
        if (metaHoldActive) {
            metaHoldActive = false;
            dashWindow.toggleMenu();
            reboundAfterToggleTimer.restart();
            return;
        }
        if (keyOpenTimer.running) {
            keyOpenTimer.stop();
            dashWindow.toggleMenu();
        }
        metaKeyPressing = true;
        if (root.useDefaultLogo) {
            startLogo.beginPress();
        } else {
            pressMotion.stop();
            releaseMotion.stop();
            settleMotion.stop();
            pressMotion.restart();
        }
        keyOpenTimer.restart();
    }
    NumberAnimation {
        id: pressMotion
        target: root
        property: "logoScale"
        to: 0.84
        duration: Math.min(83, Kirigami.Units.shortDuration)
        easing.type: Easing.OutCubic
    }
    SequentialAnimation {
        id: keyboardMotion
        NumberAnimation {
            target: root
            property: "logoScale"
            to: 0.84
            duration: Math.min(83, Kirigami.Units.shortDuration)
            easing.type: Easing.OutCubic
        }
        ScriptAction { script: releaseMotion.restart() }
    }
    NumberAnimation {
        id: settleMotion
        target: root
        property: "logoScale"
        to: 1
        duration: Math.min(167, Kirigami.Units.shortDuration)
        easing.type: Easing.OutCubic
    }
    SequentialAnimation {
        id: releaseMotion
        NumberAnimation {
            target: root
            property: "logoScale"
            to: 1.035
            duration: Math.min(167, Kirigami.Units.shortDuration)
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: root
            property: "logoScale"
            to: 1
            duration: Math.min(83, Kirigami.Units.shortDuration)
            easing.type: Easing.OutQuad
        }
    }

    Plasmoid.status: dashWindow && dashWindow.visible ? PlasmaCore.Types.RequiresAttentionStatus : PlasmaCore.Types.PassiveStatus

    // Expose the button to screen readers and accessibility tools: without
    // these the Start button is absent from the accessibility tree.
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: i18nc("@action:button the Start menu button", "Start")
    Accessible.description: i18nc("@info:tooltip", "Open the Start menu")
    Accessible.onPressAction: root.activateStart()

    Keys.onPressed: event => {
        switch (event.key) {
        case Qt.Key_Space:
        case Qt.Key_Enter:
        case Qt.Key_Return:
        case Qt.Key_Select:
            if (!event.isAutoRepeat) root.activateStart();
            event.accepted = true;
            break;
        }
    }

    // Use the same 30px icon canvas as task icons. The default logo keeps
    // its original 4px optical inset on the 64px artwork canvas.
    readonly property bool useDefaultLogo: !useCustomButtonImage && Plasmoid.configuration.icon === "start-here"
    readonly property int cellThickness: vertical ? width : height
    // Match the task icon canvas at 30 logical pixels, including the
    // original optical inset. Qt applies fractional output scaling.
    readonly property int startIconSize: inPanel
        ? TaskbarGeometry.iconCanvasSize(width, height)
        : Math.max(0, Math.floor(Math.min(width, height)))

    // Hover (and open menu) tile: the taskbar's own tile without a bar
    // (tasks.svg "launcher-hover", as for a pinned app), for the panel edge.
    readonly property string edgePrefix: {
        switch (Plasmoid.location) {
        case PlasmaCore.Types.TopEdge: return "north-";
        case PlasmaCore.Types.LeftEdge: return "west-";
        case PlasmaCore.Types.RightEdge: return "east-";
        default: return "";
        }
    }

    KSvg.FrameSvgItem {
        id: hoverTile
        anchors.fill: parent
        imagePath: "widgets/tasks"
        prefix: [root.edgePrefix + "launcher-hover", "launcher-hover", root.edgePrefix + "hover", "hover"]
        visible: root.inPanel && (mouseArea.containsMouse || root.activeFocus || root.metaKeyPressing || (root.dashWindow?.menuShown ?? false))
    }

    StartLogoIcon {
        id: startLogo
        anchors.centerIn: parent
        width: root.startIconSize
        height: root.startIconSize
        visible: root.useDefaultLogo
        hovered: mouseArea.containsMouse
        menuOpen: root.dashWindow?.menuShown ?? false
    }

    Kirigami.Icon {
        id: buttonIcon

        anchors.centerIn: parent
        width: root.startIconSize
        height: root.startIconSize
        visible: !root.useDefaultLogo
        roundToIconSize: false
        source: useCustomButtonImage ? Plasmoid.configuration.customButtonImage : Plasmoid.configuration.icon
        active: false
        scale: root.logoScale
        smooth: true
    }

    MouseArea {
        id: mouseArea

        anchors.fill: parent
        hoverEnabled: true

        onPressed: {
            if (root.useDefaultLogo) {
                startLogo.beginPress();
            } else {
                keyboardMotion.stop();
                settleMotion.stop();
                releaseMotion.stop();
                pressMotion.restart();
            }
        }
        onCanceled: {
            if (root.useDefaultLogo) {
                startLogo.cancelPress();
            } else {
                pressMotion.stop();
                releaseMotion.stop();
                settleMotion.restart();
            }
        }
        onReleased: {
            if (root.useDefaultLogo) {
                if (containsMouse) startLogo.releaseWithSpring();
                else startLogo.cancelPress();
            } else {
                pressMotion.stop();
                if (containsMouse) releaseMotion.restart();
                else settleMotion.restart();
            }
        }
        onClicked: root.activateStart(true)

        PlasmaCore.ToolTipArea {
            anchors.fill: parent
            active: !(root.dashWindow?.visible ?? false)
            mainText: i18nc("@action:button the Start menu button", "Start")
            textFormat: Text.PlainText
        }
    }

    Component.onCompleted: {
        dashWindow = menuRepComponent.createObject(root, {
            anchorButton: root,
            launcherApplet: Qt.binding(() => root.launcherApplet),
            launcherRootModel: Qt.binding(() => root.launcherRootModel),
            launcherFavorites: Qt.binding(() => root.launcherFavorites),
        });
    }

    Component {
        id: menuRepComponent
        MenuRepresentation {}
    }
}
