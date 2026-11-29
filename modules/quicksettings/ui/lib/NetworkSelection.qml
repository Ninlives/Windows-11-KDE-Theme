// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick

QtObject {
    // Exactly one card is expanded. An initial active connection may claim
    // it; model updates must not reopen a card the user explicitly closed.
    property string expandedKey: ""
    property string connectedKey: ""
    property bool userSelected: false

    function offerConnected(key) {
        if (!key) return;
        connectedKey = key;
        if (!userSelected && expandedKey === "")
            expandedKey = key;
    }
    function toggle(key) {
        if (!key) return;
        userSelected = true;
        expandedKey = expandedKey === key ? "" : key;
    }
    function forget(key) {
        if (!key) return;
        if (connectedKey === key)
            connectedKey = "";
        if (expandedKey === key)
            expandedKey = "";
    }
    function restoreDefault() {
        userSelected = false;
        expandedKey = connectedKey;
    }
    function reset() {
        expandedKey = "";
        connectedKey = "";
        userSelected = false;
    }
}
