# Attribution & Licenses

**Windows 11 Theme for KDE Plasma** is maintained by **Yohaku** and released under the **GNU General Public License v3.0 (GPL-3.0)** (see [LICENSE](LICENSE)).

This file records the upstream open-source code and theme foundations retained in the repository and their applicable licenses.

## Upstream Code & Theme Foundations

| Component | Author / Upstream | Source | License | Scope in Repository |
| :--- | :--- | :--- | :--- | :--- |
| **KDE Plasma Workspace & Desktop** | KDE e.V. | <https://invent.kde.org/plasma/plasma-workspace> / <https://invent.kde.org/plasma/plasma-desktop> | GPL-2.0+ | C++ System Tray containment, Icon Tasks taskbar backend, Digital Clock, Show Desktop, and `kscreenlocker` base |
| **Plasma Login Manager** | KDE e.V. | <https://invent.kde.org/plasma/plasma-login-manager> | GPL-2.0+ | Optional boot greeter submodule (`third_party/plasma-login-manager`) |
| **KDE-Rounded-Corners** | Matin Lotfaliei | <https://github.com/matinlotfali/KDE-Rounded-Corners> | GPL-3.0+ | KWin 6 `OffscreenEffect` window rounded corners, border stroke, and shadow architecture foundation |
| **Win11OS-kde** | yeyushengfan258 | <https://github.com/yeyushengfan258/Win11OS-kde> | GPL-3.0 | Base Plasma desktop theme SVG structure and Aurorae window decoration foundation |
| **Fluent-kde** | vinceliuice | <https://github.com/vinceliuice/Fluent-kde> | GPL-3.0 | Base Kvantum SVG and configuration template structure |
| **OnzeMenuKDE / menu-11-next** | adhec / Eisteed | <https://github.com/adhec/OnzeMenuKDE> / <https://github.com/Eisteed/menu-11-next> | GPL-3.0 / GPL-2.0+ | Historical Start Menu lineage; retained derivative scope not independently established |
| **Win7 Show Desktop** | Chris Holland (Zren) | <https://github.com/Zren/plasma-applet-win7showdesktop> | GPL-2.0+ | Show Desktop applet QML basis |

Individual source files derived from earlier GPL-3.0 / GPL-2.0+ Plasma 6 components retain their original `SPDX-FileCopyrightText` and `SPDX-License-Identifier` headers in accordance with the GNU General Public License.

The current `modules/startmenu/ui/main.qml` explicitly credits Jeysef (`com.jeysef.windowsmodernstartmenu`, GPL-3.0-or-later). Historical entries above are retained pending a complete source-provenance audit; they do not imply a runtime dependency.

## GPL Distribution Notice

Under the terms of the **GNU General Public License (GPL-2.0+ / GPL-3.0)**, recipients of covered software receive the right to obtain the complete corresponding source code, modify it, and redistribute unmodified or modified copies under the same license terms without additional restrictions.

## Bundled Fonts & Microsoft Windows 11 26H2 Assets (`native-assets/`)

Runtime assets under `native-assets/` are separate artwork/font/audio data files aggregated alongside the GPL theme software:

- **Cascadia Code & Cascadia Mono** (`native-assets/core/fonts/Cascadia*.ttf`): Copyright © Microsoft Corporation, licensed under the **SIL Open Font License, Version 1.1 (OFL-1.1)** (<https://github.com/microsoft/cascadia-code/blob/main/LICENSE>).
- **Microsoft Windows 11 26H2 System Assets** (`Segoe UI`, `Segoe UI Variable`, `Consolas`, `Segoe Fluent Icons` / `Sysbatt` glyph SVGs, `.mun` & `WindowsApps` PNG icons, `Windows-Modern-26H2` cursors, Bloom & lock-screen wallpapers, `48 kHz` `.wav` system sounds, and `user.png` default portrait): Copyright © Microsoft Corporation. All rights reserved. Governed by the **Microsoft Windows Software License Terms (EULA)** rather than GPL-3.0; Microsoft's standard Windows EULA does not grant general public redistribution permission without Microsoft's authorization (see [docs/NATIVE_ASSETS.md](docs/NATIVE_ASSETS.md) and [docs/RELEASE.md](docs/RELEASE.md)).
