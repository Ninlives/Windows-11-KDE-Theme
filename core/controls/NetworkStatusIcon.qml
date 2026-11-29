// Live network icon (the same icon the tray's network applet shows).
// Loaded through a Loader: if plasma-nm is missing, only this icon goes.
import QtQuick
import org.kde.plasma.networkmanagement as PlasmaNM
import "lockText.js" as LockText

StatusIconButton {
    id: netButton
    property bool lockScreenPresentation: false
    signal networkRequested()

    PlasmaNM.ConnectionIcon {
        id: connection
    }
    focusPolicy: lockScreenPresentation ? Qt.TabFocus : Qt.NoFocus
    icon.name: {
        if (PlasmaNM.Configuration.airplaneModeEnabled)
            return "network-flightmode-on-symbolic";
        const name = connection.connectionIcon || "network-unavailable";
        return name.endsWith("-symbolic") ? name : name + "-symbolic";
    }
    text: LockText.tr("Network", i18nd("plasma_shell_org.kde.windowsmodern.lockscreen", "Network"), Qt.uiLanguage, Qt.locale().name)
    onClicked: {
        if (lockScreenPresentation)
            netButton.networkRequested();
    }
}
