// SPDX-License-Identifier: GPL-3.0-or-later
pragma ComponentBehavior: Bound

import QtQuick
import QtTest

Item {
    id: root
    width: 320
    height: 48

    property bool mainDialogVisible: false
    property bool overflowDialogVisible: false
    property int mainOpenCalls: 0
    property int overflowOpenCalls: 0

    function syncTrayPopups() {
        const wantOverflow = trayState.overflowOpen;
        const wantMain = trayState.expanded && !wantOverflow;
        if (!wantMain && root.mainDialogVisible)
            root.mainDialogVisible = false;
        if (!wantOverflow && root.overflowDialogVisible)
            root.overflowDialogVisible = false;
        if (wantMain) {
            root.mainDialogVisible = true;
            root.mainOpenCalls++;
        }
        if (wantOverflow) {
            root.overflowDialogVisible = true;
            root.overflowOpenCalls++;
        }
    }

    Item {
        // Mirrors main.qml's unnamed MouseArea wrapper around Connections under Bound mode.
        anchors.fill: parent

        QtObject {
            id: trayState
            property bool expanded: false
            property bool overflowMode: false
            property bool quickSettingsRoute: false
            property Item activeApplet: null
            readonly property bool overflowOpen: expanded && overflowMode && !activeApplet
            readonly property bool quickSettingsOpen: expanded && !overflowMode && !activeApplet

            function toggleHome(overflow, wasOpen) {
                const close = wasOpen === undefined
                    ? (overflow ? overflowOpen : quickSettingsOpen) : wasOpen;
                if (close) {
                    expanded = false;
                    return;
                }
                overflowMode = overflow;
                quickSettingsRoute = !overflow;
                activeApplet = null;
                expanded = true;
            }
        }

        Connections {
            target: trayState
            function onExpandedChanged() { root.syncTrayPopups(); }
            function onOverflowOpenChanged() { root.syncTrayPopups(); }
        }
    }

    Item { id: fakeHiddenApplet }

    TestCase {
        name: "TrayPopupSyncBound"
        when: windowShown

        function test_quickSettingsAndOverflowToggleWithoutReferenceError() {
            compare(root.mainDialogVisible, false);
            compare(root.overflowDialogVisible, false);

            // Open Quick Settings (Win+A)
            trayState.toggleHome(false);
            compare(trayState.quickSettingsOpen, true);
            compare(trayState.overflowOpen, false);
            compare(root.mainDialogVisible, true);
            compare(root.overflowDialogVisible, false);

            // Switch directly to Show Hidden Icons ("^"): independent dialog opens, Quick Settings closes
            trayState.toggleHome(true);
            compare(trayState.quickSettingsOpen, false);
            compare(trayState.overflowOpen, true);
            compare(root.mainDialogVisible, false);
            compare(root.overflowDialogVisible, true);

            // Selecting an applet inside overflow transitions cleanly to main dialog
            trayState.activeApplet = fakeHiddenApplet;
            compare(trayState.overflowOpen, false);
            compare(root.mainDialogVisible, true);
            compare(root.overflowDialogVisible, false);

            // Closing resets both popups
            trayState.expanded = false;
            trayState.activeApplet = null;
            trayState.overflowMode = false;
            compare(root.mainDialogVisible, false);
            compare(root.overflowDialogVisible, false);
        }
    }
}
