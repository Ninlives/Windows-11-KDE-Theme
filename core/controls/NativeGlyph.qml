// SPDX-License-Identifier: GPL-3.0-or-later
// System controls may use only semantically mapped original Windows artwork.
// No icon-theme lookup: missing resources must not produce Breeze/unknown.
import QtQuick
import QtCore
import org.kde.kirigami as Kirigami

Kirigami.Icon {
    id: glyph
    property string roleName: ""
    // Only use a fallback when it describes the same real device category.
    property string fallbackRoleName: ""
    property color foreground: Kirigami.Theme.textColor
    readonly property string nativeSource: resolveRole(roleName) || resolveRole(fallbackRoleName)

    function optionalFallbackRole(role) {
        switch (role) {
        case "audio-volume-disabled":
        case "audio-volume-disabled-symbolic":
            return "audio-volume-muted-symbolic";
        case "battery-profile-balanced":
        case "battery-profile-balanced-symbolic":
            return "speedometer-symbolic";
        case "wm-cast-symbolic":
            return "video-display-symbolic";
        case "system-suspend-inhibited":
        case "system-suspend-inhibited-symbolic":
            return "system-suspend-uninhibited-symbolic";
        default:
            return "";
        }
    }

    function resolveDirectRole(role) {
        role = String(role || "");
        if (!role || !/^[A-Za-z0-9_.+-]+$/.test(role)) return "";
        const names = role.endsWith("-symbolic") ? [role, role.slice(0, -9)]
            : [role + "-symbolic", role];
        for (const name of names) {
            for (const context of ["status", "actions", "devices", "apps", "emblems", "categories", "places"]) {
                const file = StandardPaths.locate(StandardPaths.GenericDataLocation,
                    "windows-modern/native-assets/icons/" + context + "/" + name + ".svg",
                    StandardPaths.LocateFile);
                if (String(file).length > 0) return String(file);
            }
        }
        return "";
    }

    function resolveRole(role) {
        const resolved = resolveDirectRole(role);
        if (resolved.length > 0) return resolved;
        const alt = optionalFallbackRole(String(role || ""));
        return alt.length > 0 ? resolveDirectRole(alt) : "";
    }
    source: nativeSource
    fallback: ""
    visible: nativeSource.length > 0
    isMask: true
    color: foreground
    animated: false
    roundToIconSize: false
}
