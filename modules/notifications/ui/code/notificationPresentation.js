// SPDX-License-Identifier: GPL-3.0-or-later
.pragma library

// Verified against 26H2 Build 26300.9974 SystemTray.dll (@0x18012597e..0x1801259db):
// With ShowNotificationIcon=0 (26H2 default), the taskbar bell is hidden when
// Notification Center has 0 notifications and Do Not Disturb is off.
// Whenever notifications exist (count > 0) or DND is active, the bell is shown.
function showBell(configured, horizontal, available, count, inhibited) {
    return !!configured && !!horizontal && !!available
        && (Number(count) > 0 || !!inhibited);
}

// Verified against 26H2 SystemTray.dll .rdata (@0x1b4740..0x1b477c):
// - DND on + count > 0  -> U+F2A8 (wm-notification-snooze-filled-symbolic)
// - DND on + count == 0 -> U+F285 (notifications-disabled-symbolic)
// - DND off + count > 0 -> U+F2A5 (notification-active-symbolic, solid filled bell)
// - DND off + count == 0 -> U+F2A3 (notification-inactive-symbolic, outline bell)
function panelBellIcon(count, inhibited, filledSnoozeAvailable) {
    const hasNotifications = Number(count) > 0;
    if (inhibited) {
        return hasNotifications && filledSnoozeAvailable
            ? "wm-notification-snooze-filled-symbolic"
            : "notifications-disabled-symbolic";
    }
    return hasNotifications ? "notification-active-symbolic" : "notification-inactive-symbolic";
}
