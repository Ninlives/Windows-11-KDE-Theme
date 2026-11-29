// SPDX-License-Identifier: GPL-3.0-or-later
// Windows 11 26H2 Win+L Lock Screen Network secondary flyout.
// Respects kscreenlocker PAM/session security boundaries: exposes live connection
// status and hardware radio toggles (Wi-Fi / Airplane mode) without spawning
// external desktop windows or exposing stored network secrets.
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kitemmodels as KItemModels
import org.kde.plasma.networkmanagement as PlasmaNM
import "controlMetrics.js" as ControlMetrics
import "lockMetrics.js" as LockMetrics
import "lockText.js" as LockText

Popup {
    id: flyout
    popupType: Popup.Item
    width: 300
    padding: 12
    focus: true
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

    property bool highContrast: false
    property real textScale: 1.0

    function l10n(key) {
        return LockText.tr(key, i18nd("plasma_shell_org.kde.windowsmodern.lockscreen", key), Qt.uiLanguage, Qt.locale().name);
    }

    PlasmaNM.Handler { id: nmHandler }
    PlasmaNM.EnabledConnections { id: enabledConnections }
    PlasmaNM.AvailableDevices { id: availableDevices }
    PlasmaNM.ConnectionIcon { id: connectionIcon }

    KItemModels.KSortFilterProxyModel {
        id: activeConnectionsModel
        sourceModel: PlasmaNM.NetworkModel {}
        filterRoleName: "ConnectionState"
        filterRowCallback: (row, parentIndex) =>
            sourceModel.data(sourceModel.index(row, 0, parentIndex), filterRole) === PlasmaNM.Enums.Activated
    }

    Instantiator {
        id: activeConnectionsReader
        model: activeConnectionsModel
        delegate: QtObject {
            required property var model
            readonly property string displayName: String(model.Ssid || model.Name || "").replace(/[\r\n\t]/g, " ").trim()
            readonly property bool isWired: model.Type === PlasmaNM.Enums.Wired
        }
        onObjectAdded: flyout.statusRevision++
        onObjectRemoved: flyout.statusRevision++
    }

    property int statusRevision: 0
    readonly property bool airplaneOn: PlasmaNM.Configuration.airplaneModeEnabled
    readonly property bool wifiAvailable: availableDevices.wirelessDeviceAvailable
    readonly property bool wifiAllowed: wifiAvailable && enabledConnections.wirelessHwEnabled && !airplaneOn
    readonly property bool wifiOn: wifiAvailable && enabledConnections.wirelessHwEnabled && enabledConnections.wirelessEnabled
    readonly property bool airplaneAvailable: availableDevices.wirelessDeviceAvailable
        || availableDevices.modemDeviceAvailable || airplaneOn

    readonly property string primaryConnectionName: {
        const rev = statusRevision;
        void rev;
        for (let i = 0; i < activeConnectionsReader.count; ++i) {
            const entry = activeConnectionsReader.objectAt(i);
            if (entry && entry.displayName.length > 0)
                return entry.displayName;
        }
        if (airplaneOn)
            return l10n("Airplane mode");
        return wifiAvailable ? l10n("Wi-Fi") : l10n("Network");
    }

    readonly property string primaryConnectionStatus: {
        const rev = statusRevision;
        void rev;
        if (activeConnectionsReader.count > 0)
            return l10n("Connected");
        if (airplaneOn || (wifiAvailable && !wifiOn))
            return l10n("Turned off");
        return l10n("Disconnected");
    }

    readonly property string currentGlyph: {
        if (airplaneOn)
            return "network-flightmode-on-symbolic";
        const raw = connectionIcon.connectionIcon || "network-unavailable-symbolic";
        return raw.endsWith("-symbolic") ? raw : raw + "-symbolic";
    }

    enter: Transition {
        ParallelAnimation {
            NumberAnimation { property: "opacity"; from: 0.0; to: 1.0; duration: 120; easing.type: Easing.OutCubic }
            NumberAnimation { property: "scale"; from: 0.98; to: 1.0; duration: 120; easing.type: Easing.OutCubic }
        }
    }
    exit: Transition {
        NumberAnimation { property: "opacity"; from: 1.0; to: 0.0; duration: 90; easing.type: Easing.InQuad }
    }

    background: Rectangle {
        color: flyout.highContrast ? "#000000" : "#F2242424"
        border.color: flyout.highContrast ? "#FFFFFF" : "#3F3F3F"
        border.width: flyout.highContrast ? 2 : 1
        radius: LockMetrics.menuRadius
    }

    component QuickRadioTile: AbstractButton {
        id: tileBtn
        property string glyphRole: ""
        property bool activeState: false

        Layout.fillWidth: true
        Layout.preferredWidth: 1
        Layout.preferredHeight: 68
        implicitHeight: 68
        focusPolicy: Qt.TabFocus
        hoverEnabled: true
        Accessible.role: Accessible.CheckBox
        Accessible.name: text
        Accessible.checked: activeState

        background: Rectangle {
            radius: ControlMetrics.controlCornerRadius
            color: {
                if (flyout.highContrast) {
                    if (!tileBtn.enabled) return "#000000";
                    if (tileBtn.activeState) return "#1AEBFF";
                    return tileBtn.hovered || tileBtn.down ? "#26FFFFFF" : "#000000";
                }
                if (!tileBtn.enabled) return "#14FFFFFF";
                if (tileBtn.activeState) return tileBtn.down ? "#3BA8E8" : (tileBtn.hovered ? "#58C8FF" : "#4CC2FF");
                return tileBtn.down ? "#24FFFFFF" : (tileBtn.hovered ? "#1AFFFFFF" : "#12FFFFFF");
            }
            border.width: flyout.highContrast ? 1 : (tileBtn.activeFocus ? 1 : 1)
            border.color: {
                if (flyout.highContrast) return "#FFFFFF";
                if (tileBtn.activeFocus) return "#FFFFFF";
                return tileBtn.activeState ? "transparent" : "#1FFFFFFF";
            }
        }

        contentItem: ColumnLayout {
            spacing: 6
            Item { Layout.fillHeight: true }
            NativeGlyph {
                Layout.alignment: Qt.AlignHCenter
                width: 18
                height: 18
                roleName: tileBtn.glyphRole
                foreground: {
                    if (!tileBtn.enabled) return "#77FFFFFF";
                    if (tileBtn.activeState) return "#000000";
                    return "#FFFFFF";
                }
            }
            Text {
                Layout.fillWidth: true
                Layout.leftMargin: 6
                Layout.rightMargin: 6
                horizontalAlignment: Text.AlignHCenter
                textFormat: Text.PlainText
                elide: Text.ElideRight
                text: tileBtn.text
                font.family: Kirigami.Theme.defaultFont.family
                font.pixelSize: Math.round(12 * flyout.textScale)
                color: {
                    if (!tileBtn.enabled) return "#77FFFFFF";
                    if (tileBtn.activeState) return "#000000";
                    return "#FFFFFF";
                }
            }
            Item { Layout.fillHeight: true }
        }
    }

    contentItem: ColumnLayout {
        spacing: 12

        // Current connection status card
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: statusRow.implicitHeight + 20
            radius: ControlMetrics.controlCornerRadius
            color: flyout.highContrast ? "#000000" : "#14FFFFFF"
            border.width: 1
            border.color: flyout.highContrast ? "#FFFFFF" : "#1FFFFFFF"

            RowLayout {
                id: statusRow
                anchors.fill: parent
                anchors.margins: 10
                spacing: 10

                NativeGlyph {
                    Layout.preferredWidth: 20
                    Layout.preferredHeight: 20
                    Layout.alignment: Qt.AlignVCenter
                    roleName: flyout.currentGlyph
                    foreground: "#FFFFFF"
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        Layout.fillWidth: true
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        text: flyout.primaryConnectionName
                        font.family: Kirigami.Theme.defaultFont.family
                        font.pixelSize: Math.round(13 * flyout.textScale)
                        font.weight: Font.DemiBold
                        color: "#FFFFFF"
                    }

                    Text {
                        Layout.fillWidth: true
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        text: flyout.primaryConnectionStatus
                        font.family: Kirigami.Theme.defaultFont.family
                        font.pixelSize: Math.round(12 * flyout.textScale)
                        color: flyout.highContrast ? "#FFFFFF" : "#C5C5C5"
                    }
                }
            }
        }

        // Windows 11 Lock Screen quick hardware radio tiles: Wi-Fi & Airplane mode
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            QuickRadioTile {
                id: wifiTile
                visible: flyout.wifiAvailable
                enabled: flyout.wifiAllowed
                glyphRole: "network-wireless-symbolic"
                text: flyout.l10n("Wi-Fi")
                activeState: flyout.wifiOn
                onClicked: {
                    if (flyout.wifiAllowed)
                        nmHandler.enableWireless(!flyout.wifiOn);
                }
            }

            QuickRadioTile {
                id: airplaneTile
                enabled: flyout.airplaneAvailable
                glyphRole: "network-flightmode-on-symbolic"
                text: flyout.l10n("Airplane mode")
                activeState: flyout.airplaneOn
                onClicked: {
                    if (!flyout.airplaneAvailable) return;
                    const next = !flyout.airplaneOn;
                    nmHandler.enableAirplaneMode(next);
                    PlasmaNM.Configuration.airplaneModeEnabled = next;
                }
            }
        }
    }
}
