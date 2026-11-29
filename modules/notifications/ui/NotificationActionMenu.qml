/*
    SPDX-FileCopyrightText: 2026 Windows Modern contributors
    SPDX-License-Identifier: GPL-2.0-or-later
*/
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Window
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents
import org.kde.kcmutils as KCMUtils
import "code/controlMetrics.js" as ControlMetrics

Item {
    id: menuRoot
    objectName: "wmNotificationActionMenuHost"
    width: 0
    height: 0

    property var settings: null
    property string senderName: ""
    property string desktopEntry: ""
    property string notifyRcName: ""
    property bool canDisableSender: false
    property bool canToggleExpand: false
    property bool isExpanded: false
    readonly property bool menuOpen: popupDialog.visible

    signal toggleExpandRequested()
    signal senderDisabled()

    Win11Palette { id: palette }
    readonly property alias themePalette: palette

    Item {
        id: menuAnchor
        width: 1
        height: 1
    }

    function openFor(anchorItem, localX, localY, options) {
        if (!anchorItem) return;
        senderName = String(options.senderName || "");
        desktopEntry = String(options.desktopEntry || "");
        notifyRcName = String(options.notifyRcName || "");
        canDisableSender = !!options.canDisableSender && (desktopEntry.length > 0 || notifyRcName.length > 0);
        canToggleExpand = !!options.canToggleExpand;
        isExpanded = !!options.isExpanded;

        const mapped = anchorItem.mapToItem(menuRoot, localX, localY);
        menuAnchor.x = Math.round(mapped.x);
        menuAnchor.y = Math.round(mapped.y);
        popupDialog.visible = true;
        menuColumn.forceActiveFocus();
    }

    function close() {
        popupDialog.visible = false;
    }

    function triggerDisableSender() {
        if (settings) {
            if (desktopEntry.length > 0 && typeof settings.setApplicationBehavior === "function") {
                if (typeof settings.registerKnownApplication === "function")
                    settings.registerKnownApplication(desktopEntry);
                settings.setApplicationBehavior(desktopEntry, 0);
            }
            if (notifyRcName.length > 0 && typeof settings.setServiceBehavior === "function") {
                settings.setServiceBehavior(notifyRcName, 0);
            }
            if (typeof settings.save === "function")
                settings.save();
        }
        close();
        menuRoot.senderDisabled();
    }

    function triggerOpenSettings() {
        close();
        KCMUtils.KCMLauncher.openSystemSettings("kcm_notifications");
    }

    function triggerToggleExpand() {
        close();
        menuRoot.toggleExpandRequested();
    }

    PlasmaCore.Dialog {
        id: popupDialog
        objectName: "wmNotificationActionMenu"
        visualParent: menuAnchor
        location: PlasmaCore.Types.Floating
        type: PlasmaCore.Dialog.PopupMenu
        flags: Qt.Popup | Qt.FramelessWindowHint | Qt.NoDropShadowWindowHint
        backgroundHints: PlasmaCore.Types.NoBackground
        hideOnWindowDeactivate: true

        mainItem: FocusScope {
            id: menuFocus
            implicitWidth: Math.min(368, Math.max(244, Math.ceil(menuColumn.implicitWidth + 10)))
            implicitHeight: Math.ceil(menuColumn.implicitHeight + 10)
            Layout.minimumWidth: implicitWidth
            Layout.preferredWidth: implicitWidth
            Layout.maximumWidth: implicitWidth
            Layout.minimumHeight: implicitHeight
            Layout.preferredHeight: implicitHeight
            Layout.maximumHeight: implicitHeight
            Keys.onEscapePressed: event => {
                menuRoot.close();
                event.accepted = true;
            }

            Rectangle {
                anchors.fill: parent
                radius: ControlMetrics.overlayCornerRadius
                color: palette.isDark ? Qt.rgba(0.173, 0.173, 0.173, 0.98) : Qt.rgba(0.976, 0.976, 0.976, 0.98)
                border.width: 1
                border.color: palette.surfaceBorder

                ColumnLayout {
                    id: menuColumn
                    anchors.fill: parent
                    anchors.margins: 5
                    spacing: 2

                    component MenuRow: Rectangle {
                        id: rowItem
                        property string iconGlyph: ""
                        property string labelText: ""
                        signal triggered()

                        Layout.fillWidth: true
                        Layout.minimumHeight: ControlMetrics.menuItemMinimumHeight
                        Layout.preferredHeight: ControlMetrics.menuItemMinimumHeight
                        implicitWidth: rowLayout.implicitWidth + 22
                        implicitHeight: ControlMetrics.menuItemMinimumHeight
                        radius: ControlMetrics.controlCornerRadius
                        color: rowTap.pressed ? menuRoot.themePalette.pressed
                            : (rowHover.hovered || activeFocus ? menuRoot.themePalette.hover : "transparent")
                        activeFocusOnTab: visible
                        Accessible.role: Accessible.MenuItem
                        Accessible.name: labelText
                        Accessible.onPressAction: rowItem.triggered()
                        Keys.onReturnPressed: rowItem.triggered()
                        Keys.onEnterPressed: rowItem.triggered()
                        Keys.onSpacePressed: rowItem.triggered()

                        HoverHandler { id: rowHover }
                        TapHandler {
                            id: rowTap
                            acceptedButtons: Qt.LeftButton
                            onTapped: rowItem.triggered()
                        }

                        RowLayout {
                            id: rowLayout
                            anchors.fill: parent
                            anchors.leftMargin: 11
                            anchors.rightMargin: 11
                            spacing: 10

                            NotificationFluentIcon {
                                Layout.preferredWidth: 15
                                Layout.preferredHeight: 15
                                glyph: rowItem.iconGlyph
                                color: menuRoot.themePalette.text
                            }

                            PlasmaComponents.Label {
                                Layout.fillWidth: true
                                text: rowItem.labelText
                                textFormat: Text.PlainText
                                font.pixelSize: 13
                                color: menuRoot.themePalette.text
                                elide: Text.ElideRight
                                verticalAlignment: Text.AlignVCenter
                            }
                        }
                    }

                    MenuRow {
                        objectName: "wmMenuToggleExpand"
                        visible: menuRoot.canToggleExpand
                        iconGlyph: menuRoot.isExpanded ? "chevron-up" : "chevron-down"
                        labelText: menuRoot.isExpanded ? i18n("Collapse notification") : i18n("Expand notification")
                        onTriggered: menuRoot.triggerToggleExpand()
                    }

                    MenuRow {
                        objectName: "wmMenuDisableSender"
                        visible: menuRoot.canDisableSender
                        iconGlyph: "prohibit"
                        labelText: i18n("Turn off all notifications for %1", menuRoot.senderName)
                        onTriggered: menuRoot.triggerDisableSender()
                    }

                    MenuRow {
                        objectName: "wmMenuNotificationSettings"
                        iconGlyph: "settings"
                        labelText: i18n("Go to notification settings")
                        onTriggered: menuRoot.triggerOpenSettings()
                    }
                }
            }
        }
    }
}
