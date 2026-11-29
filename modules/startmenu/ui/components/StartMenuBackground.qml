// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import "../code/theme.js" as Theme
import "../code/startMenuMetrics.js" as Metrics

Kirigami.ShadowedRectangle {
    readonly property bool dark: Theme.isDark(Kirigami.Theme.backgroundColor)
    readonly property bool translucent: {
        const mode = Plasmoid.configuration ? Plasmoid.configuration.menuTranslucency : Theme.menuTranslucencyFollowTheme;
        const panelOpaque = (Plasmoid.containmentDisplayHints
            & PlasmaCore.Types.ContainmentPrefersOpaqueBackground) !== 0;
        return !(mode === Theme.menuTranslucencyOpaque
            || (mode === Theme.menuTranslucencyFollowTheme && panelOpaque));
    }
    radius: Metrics.menuRadius
    color: Theme.menuSurface(Kirigami.Theme.backgroundColor, translucent)
    border.width: Metrics.menuBorderWidth
    border.color: Theme.menuBorder(Kirigami.Theme.backgroundColor, translucent)
    shadow.size: 16
    shadow.yOffset: 4
    shadow.color: Qt.rgba(0, 0, 0, dark ? 0.36 : 0.18)
}
