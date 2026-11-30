// Live volume icon: muted / low / medium / high, as in the tray.
// Loaded through a Loader: if plasma-pa is missing, only this icon goes.
import QtQuick
import org.kde.plasma.private.volume

StatusIconButton {
    // PulseAudio's 100 % (PA_VOLUME_NORM); not exposed to QML here.
    readonly property int normalVolume: 0x10000
    readonly property var sink: PreferredDevice.sink
    readonly property real level: sink ? sink.volume / normalVolume : 0
    readonly property int percent: Math.round(level * 100)
    readonly property bool muted: !sink || sink.muted

    visible: sink !== null
    icon.name: muted ? "audio-volume-muted-symbolic"
             : percent <= 0 ? "audio-volume-off-symbolic"
             : percent <= 33 ? "audio-volume-low-symbolic"
             : percent <= 66 ? "audio-volume-medium-symbolic" : "audio-volume-high-symbolic"
    text: muted ? i18nd("plasma_shell_org.kde.plasma.desktop", "Volume: muted")
                : i18nd("plasma_shell_org.kde.plasma.desktop", "Volume: %1%", percent)
}
