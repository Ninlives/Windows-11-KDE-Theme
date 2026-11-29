// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import org.kde.plasma.workspace.keyboardlayout as Keyboards
import "lockText.js" as LockText

// Shared greeter/lock-screen action. Keep it behind each host's Loader so a
// missing optional keyboard module cannot prevent the rest of the shell.
StatusIconButton {
    id: button
    readonly property bool available: Keyboards.KWinVirtualKeyboard.available
    readonly property bool keyboardActive: Keyboards.KWinVirtualKeyboard.active
    // The greeter hides an unavailable OSK action; the lock screen always exposes
    // an interactive Windows 11 Accessibility flyout button.
    property bool lockScreenPresentation: false
    signal accessibilityRequested()

    visible: lockScreenPresentation || available
    enabled: lockScreenPresentation || available
    focusPolicy: Qt.TabFocus
    icon.name: "preferences-desktop-accessibility-symbolic"
    text: lockScreenPresentation
        ? LockText.tr("Accessibility",
            i18nd("plasma_shell_org.kde.windowsmodern.lockscreen", "Accessibility"),
            Qt.uiLanguage, Qt.locale().name)
        : i18nd("plasma_shell_org.kde.windowsmodern.lockscreen", "On-screen keyboard")
    onClicked: {
        if (lockScreenPresentation) {
            button.accessibilityRequested();
        } else if (available) {
            Keyboards.KWinVirtualKeyboard.active = !Keyboards.KWinVirtualKeyboard.active;
        }
    }
}
