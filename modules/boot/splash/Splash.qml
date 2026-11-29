/* SPDX-License-Identifier: GPL-3.0-or-later */
// KSplash runs AFTER login authentication while Plasma starts the desktop session.
// Present the genuine Windows 11 26H2 LogonUI -> Desktop Sign-In Welcome transition
// (blurred & dimmed lockscreen wallpaper + circular avatar + account name + spinning
// ring + "Welcome" / "欢迎") rather than the cold-boot black BIOS emblem, and never
// delay a ready desktop.
import QtQuick
import QtQuick.Layouts
import QtCore
import Qt5Compat.GraphicalEffects
import org.kde.coreaddons as KCoreAddons
import "lockMetrics.js" as LockMetrics
import "lockText.js" as LockText

Rectangle {
    id: root
    objectName: "wmSessionSplash"
    color: "#0F1C32"
    property int stage: 0

    KCoreAddons.KUser {
        id: currentUser
    }

    readonly property string wallpaperPath: {
        const candidates = [
            "wallpapers/Windows-modern-lock/contents/images/3840x2160.jpg",
            "wallpapers/Windows-modern/contents/images/3840x2400.jpg",
            "wallpapers/Windows-modern/contents/images/2560x1440.png"
        ];
        for (const rel of candidates) {
            const found = String(StandardPaths.locate(
                StandardPaths.GenericDataLocation, rel, StandardPaths.LocateFile));
            if (found.length > 0)
                return found;
        }
        return "";
    }

    readonly property string displayAccountName: {
        const full = String(currentUser.fullName || "").trim();
        if (full.length > 0)
            return full;
        const login = String(currentUser.loginName || "").trim();
        return login.length > 0 ? login : "User";
    }

    readonly property string welcomeLabel: LockText.tr(
        "Welcome",
        typeof i18nd === "function" ? i18nd("plasma_lookandfeel_org.kde.lookandfeel", "Welcome") : "Welcome",
        Qt.uiLanguage,
        Qt.locale().name
    )

    readonly property int avatarExtent: LockMetrics.avatarSize(width, height)
    readonly property real verticalGap: Math.min(18, Math.max(6, Math.round(height / 36)))

    // Rich dark Bloom fallback gradient so session entry never flashes pure black #000000.
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#152847" }
            GradientStop { position: 0.55; color: "#0E1C33" }
            GradientStop { position: 1.0; color: "#091221" }
        }
    }

    Image {
        id: wallpaperImage
        objectName: "wmSessionBackdropImage"
        anchors.fill: parent
        source: root.wallpaperPath.length > 0
            ? (root.wallpaperPath.startsWith("file:") ? root.wallpaperPath : ("file://" + root.wallpaperPath))
            : ""
        // Pre-downsample before FastBlur(radius: 64) to avoid decoding a full 4K/8K texture into VRAM.
        sourceSize: Qt.size(Math.min(960, Math.max(1, Math.ceil(root.width * 0.5))),
                            Math.min(600, Math.max(1, Math.ceil(root.height * 0.5))))
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: false
        visible: false
    }

    FastBlur {
        id: blurredWallpaper
        objectName: "wmSessionBackdropBlur"
        anchors.fill: parent
        source: wallpaperImage
        radius: 64
        transparentBorder: false
        visible: wallpaperImage.status === Image.Ready
    }

    Rectangle {
        objectName: "wmSessionDimOverlay"
        anchors.fill: parent
        color: "#000000"
        opacity: LockMetrics.credentialDimOpacity
    }

    ColumnLayout {
        id: welcomeForm
        objectName: "wmWelcomeForm"
        width: Math.min(Math.max(1, root.width - 32), 420)
        height: implicitHeight
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.max(12, Math.round((root.height - height) / 2 - Math.min(root.height * 0.06, 48)))
        spacing: root.verticalGap

        WinAvatar {
            id: welcomeAvatar
            objectName: "wmWelcomeAvatar"
            size: root.avatarExtent
            source: currentUser.faceIconUrl
            Layout.alignment: Qt.AlignHCenter
        }

        Text {
            id: welcomeName
            objectName: "wmWelcomeName"
            Layout.fillWidth: true
            text: root.displayAccountName
            textFormat: Text.PlainText
            elide: Text.ElideRight
            horizontalAlignment: Text.AlignHCenter
            color: "#FFFFFF"
            font.family: Application.font.family
            font.pixelSize: Math.min(28, Math.max(16, Math.round(root.height / 14)))
            font.weight: Font.DemiBold
        }

        SignInProgress {
            id: welcomeRing
            objectName: "wmSessionLoadingRing"
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: Math.min(36, Math.max(20, Math.round(root.height / 11)))
            Layout.preferredHeight: Layout.preferredWidth
            running: root.visible
        }

        Text {
            id: welcomeMessage
            objectName: "wmWelcomeText"
            Layout.fillWidth: true
            text: root.welcomeLabel
            textFormat: Text.PlainText
            elide: Text.ElideRight
            horizontalAlignment: Text.AlignHCenter
            color: "#FFFFFF"
            font.family: Application.font.family
            font.pixelSize: Math.min(20, Math.max(14, Math.round(root.height / 18)))
        }
    }
}
