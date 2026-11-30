#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Shared by the installer and packager. Verifies genuine Windows 11 26H2
# XCursor artwork imported into Windows-Modern-26H2.
# shellcheck disable=SC2034
NATIVE_CURSOR_THEME="Windows-Modern-26H2"

cursor_assets_valid() {
    [ -f "$1/index.theme" ] &&
        [ -f "$1/cursors/left_ptr" ] &&
        [ -f "$1/cursors/xterm" ] &&
        [ -f "$1/cursors/watch" ] &&
        [ -f "$1/cursors/context-menu" ]
}
