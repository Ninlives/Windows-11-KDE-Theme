# Windows 11 Theme for KDE Plasma

<p align="center">
  <a href="https://github.com/YohakuSama/Windows-11-KDE-Theme/releases"><img src="https://img.shields.io/badge/version-1.2.2-0078D4?style=flat-square" alt="Version 1.2.2" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-blue?style=flat-square" alt="License: GPL-3.0" /></a>
  <a href="https://kde.org/plasma-desktop/"><img src="https://img.shields.io/badge/KDE%20Plasma-6.8-1D99F3?style=flat-square&logo=kde&logoColor=white" alt="KDE Plasma 6.8" /></a>
  <a href="https://github.com/YohakuSama/Windows-11-KDE-Theme/stargazers"><img src="https://img.shields.io/github/stars/YohakuSama/Windows-11-KDE-Theme?style=flat-square&logo=github" alt="GitHub Stars" /></a>
  <a href="https://t.me/PretendWin11"><img src="https://img.shields.io/badge/Telegram-Community-26A5E4?style=flat-square&logo=telegram&logoColor=white" alt="Telegram Community" /></a>
</p>

<p align="center">
  <b>A Windows 11 26H2 desktop experience for KDE Plasma 6 — combining authentic Fluent visuals, GPU-composited materials, and integrated Light &amp; Dark modes with genuine KDE services.</b>
</p>

| Light Desktop | Dark Desktop |
| :---: | :---: |
| ![Light Desktop](docs/screenshots/desktop-light.png) | ![Dark Desktop](docs/screenshots/desktop.png) |

> **Independent Community Project**: `Windows 11 Theme for KDE Plasma` is maintained by **Yohaku** and is not affiliated with, endorsed by, or sponsored by Microsoft or KDE e.V.

---

## Showcase

| Surface | Light Mode | Dark Mode |
| :--- | :---: | :---: |
| **Start Menu** | ![Start Menu Light](docs/screenshots/start-menu-light.png) | ![Start Menu Dark](docs/screenshots/start-menu.png) |
| **Search (`Win+S`)** | ![Search Light](docs/screenshots/search-light.png) | ![Search Dark](docs/screenshots/search.png) |
| **Quick Settings (`Win+A`)** | ![Quick Settings Light](docs/screenshots/quick-settings-light.png) | ![Quick Settings Dark](docs/screenshots/quick-settings.png) |
| **Notifications & Calendar (`Win+N`)** | ![Notifications & Calendar Light](docs/screenshots/notifications-calendar-light.png) | ![Notifications & Calendar Dark](docs/screenshots/notifications-calendar.png) |

---

## Highlights

- **Windows 11 26H2 Visual & Interactive Fidelity**: Designed against Windows 11 26H2 (Build `26300.9974`) across the taskbar, Start Menu, Search, System Tray, Quick Settings, Notification Center, Calendar, Alt+Tab switcher, Snap Layouts / Snap Assist, Run dialog, desktop context menu, cursors, typography, system sounds, and lock screen.
- **Genuine KDE Backends**: Powered directly by native KDE Plasma, KWin, NetworkManager, BlueZ, PipeWire / PulseAudio, PowerDevil, MPRIS, Klipper, KRunner / Milou, and PAM (`kscreenlocker`) — with zero background daemons, telemetry, or web promotions.
- **Native GPU Materials & Rounded Geometry**: Custom KWin 6 compositor effect delivering antialiased rounded corners, concentric `1 DIP` surface/accent strokes, analytical SDF elevation shadows, `Mica` titlebars, `Acrylic` taskbar and flyouts, and modal `Smoke` dimming on Wayland, with one-command toggle to solid surfaces.
- **Unified `Windows 11` Global Theme & Dynamic Accent**: Registers a single **`Windows 11`** Global Theme in KDE System Settings with a Light/Dark split preview, instant Light/Dark mode switching without resetting panel layouts, automatic wallpaper accent extraction (`CIELAB` / `HSL` + `ICC` replay), and all 48 Windows 11 accent swatches.
- **Multilingual Localization**: Ships with English (`en`) plus 10 localized catalogs (`zh_CN`, `zh_TW`, `ja`, `ko`, `de`, `fr`, `es`, `ru`, `pt_BR`, `it`) aligned with Microsoft UI terminology.

---

## Compatibility

| Environment | Scope & Status |
| :--- | :--- |
| **KDE Plasma `6.8` (Wayland) on NixOS** | Primary development and maintainer verification target (`150%` fractional scaling on Wayland; see [docs/PROJECT_QUALITY_LEDGER.md](docs/PROJECT_QUALITY_LEDGER.md)). |
| **Arch Linux, Fedora, Ubuntu / Debian / KDE neon, openSUSE** | Unified one-command deployment via `./install.sh` (`pacman`, `dnf`, `apt-get`, `zypper`). Native C++ plugins compile locally against installed Qt 6, KF6, Plasma 6, and KWin 6 headers. |
| **Earlier Plasma 6 Releases & X11** | `./install.sh preview` installs user-space themes, icons, fonts, sounds, and QML applets while keeping stock panel C++ plugins. Full compositor materials require Wayland on Plasma 6.8 / KWin 6.8. |

**Prerequisites (standard distributions)**: `python3` (`3.10+` with `Pillow`, `fonttools`, and `PyGObject`), `cmake`, `extra-cmake-modules`, a C++20/23 compiler (`g++` or `clang++`), **Kvantum (Qt 6)**, and matching **Qt 6 / KF6 / Plasma 6 / KWin 6 / `libepoxy`** development packages (installed automatically by `./install.sh`).

---

## Installation

All required runtime assets (`native-assets/`: icons, fonts, wallpapers, cursors, system sounds, and shell artwork) are pre-verified and bundled directly in both the Git repository and the release archive — **no Windows ISO, `26H2/` directory, or extra downloads are needed**.

Run `./install.sh` as your regular desktop user (**do not** run `./install.sh` itself with `sudo`):

```bash
# Option A — Clone from GitHub:
git clone https://github.com/YohakuSama/Windows-11-KDE-Theme.git
cd Windows-11-KDE-Theme
./install.sh

# Option B — Install from the self-contained Release ZIP:
unzip Windows-11-KDE-Theme-1.2.2.zip
cd Windows-11-KDE-Theme-1.2.2
./install.sh
```

Before modifying your desktop, the installer automatically snapshots your existing Plasma, KWin, shortcut, font, sound, and appearance settings for one-step recovery, verifies all bundled assets by SHA-256, and deploys the unified **`Windows 11`** Global Theme.

### Standard Linux Distributions (Arch, Fedora, Ubuntu / Debian, openSUSE)

```bash
# Non-interactive full installation (Dark or Light mode):
./install.sh all --dark
./install.sh all --light

# Switch between Light and Dark modes anytime without resetting panel pins:
./scripts/theme/switch-mode.sh dark
./scripts/theme/switch-mode.sh light

# Toggle Windows 11 Transparency effects (GPU Acrylic & Mica vs. solid surfaces):
./install.sh transparency on
./install.sh transparency off

# Uninstall everything and restore your pre-install Plasma settings:
./uninstall.sh all
./uninstall.sh --list-backups
./uninstall.sh --restore
```

<details>
<summary><b>Manual Dependency Commands (Arch, Fedora, Ubuntu / Debian, openSUSE)</b></summary>

`./install.sh` installs missing dependencies automatically on supported package managers. For derivative distributions, install the matching packages manually first:

- **Arch Linux / EndeavourOS / Manjaro**
  ```bash
  sudo pacman -S --needed kvantum python-pillow python-fonttools python-gobject \
    gcc cmake extra-cmake-modules qt6-base qt6-declarative \
    kpackage kconfig ki18n kcoreaddons kwindowsystem kio kiconthemes kitemmodels \
    kservice kxmlgui kglobalaccel kjobwidgets kcmutils knotifications \
    plasma-activities plasma-activities-stats libplasma plasma-workspace \
    libksysguard kwin libepoxy dbusmenu-qt6
  ```
- **Fedora KDE**
  ```bash
  sudo dnf install kvantum python3-pillow python3-fonttools python3-gobject \
    gcc-c++ cmake extra-cmake-modules \
    qt6-qtbase-devel qt6-qtbase-private-devel qt6-qtdeclarative-devel \
    kf6-kpackage-devel kf6-kconfig-devel kf6-ki18n-devel kf6-kcoreaddons-devel \
    kf6-kwindowsystem-devel kf6-kio-devel kf6-kiconthemes-devel kf6-kitemmodels-devel \
    kf6-kservice-devel kf6-kxmlgui-devel kf6-kglobalaccel-devel kf6-kjobwidgets-devel \
    kf6-kcmutils-devel kf6-knotifications-devel libplasma-devel plasma-workspace-devel \
    plasma-activities-devel plasma-activities-stats-devel libksysguard-devel \
    kwin-devel libepoxy-devel
  ```
- **Ubuntu / Kubuntu / Debian / KDE neon**
  ```bash
  sudo apt-get update && sudo apt-get install qt6-style-kvantum python3-pil python3-fonttools python3-gi \
    g++ cmake extra-cmake-modules qt6-base-dev qt6-base-private-dev qt6-declarative-dev \
    libkf6package-dev libkf6config-dev libkf6i18n-dev libkf6coreaddons-dev \
    libkf6windowsystem-dev libkf6kio-dev libkf6iconthemes-dev libkf6itemmodels-dev \
    libkf6service-dev libkf6xmlgui-dev libkf6globalaccel-dev libkf6jobwidgets-dev \
    libkf6kcmutils-dev libkf6notifications-dev libplasma-dev plasma-workspace-dev \
    libplasmaactivities-dev libplasmaactivitiesstats-dev libksysguard-dev \
    kwin-dev libepoxy-dev
  ```
- **openSUSE Tumbleweed / Slowroll**
  ```bash
  sudo zypper install kvantum-manager libqt6-kvantum python3-Pillow python3-fonttools python3-gobject \
    gcc-c++ cmake extra-cmake-modules qt6-base-devel qt6-base-private-devel qt6-declarative-devel \
    kf6-kpackage-devel kf6-kconfig-devel kf6-ki18n-devel kf6-kcoreaddons-devel \
    kf6-kwindowsystem-devel kf6-kio-devel kf6-kiconthemes-devel kf6-kitemmodels-devel \
    kf6-kservice-devel kf6-kxmlgui-devel kf6-kglobalaccel-devel kf6-kjobwidgets-devel \
    kf6-kcmutils-devel kf6-knotifications-devel libplasma6-devel plasma6-workspace-devel \
    plasma6-activities-devel plasma6-activities-stats-devel libksysguard6-devel \
    kwin6-devel libepoxy-devel
  ```
</details>

### NixOS & Home Manager

On NixOS, `./install.sh` automatically launches `install-nixos.sh` — a zero-`sudo`, reversible user-session installer that builds ABI-matched C++ plugins in `/nix/store` against your running `pkgs.kdePackages` without modifying `/etc/nixos`:

```bash
./install.sh                           # Interactive menu: 1) Clean install, 2) Upgrade, 3) Uninstall
./install.sh auto --dark               # Install or incrementally upgrade in Dark mode
./install.sh auto --light              # Install or incrementally upgrade in Light mode
./install.sh auto --clean --dark       # Clean install & rebuild default taskbar (Dark)
./install.sh transparency on           # Toggle GPU Acrylic & Mica materials ('on' | 'off' | 'refresh')
./install.sh uninstall                 # Clean uninstall & restore original Plasma settings
```

Declarative NixOS and Home Manager modules are also exposed in `flake.nix` (`nixosModules.windows-modern` and `homeModules.windows-modern`; internal `windowsModern` / `org.kde.windowsmodern.*` identifiers are preserved for upgrade compatibility while presenting **`Windows 11`** in the UI):

```nix
{
  windowsModern = {
    enable = true;
    flavor = "dark";              # "dark" | "light"
    accent = "auto";              # "auto" (wallpaper) or "#RRGGBB"
    transparency.enable = true;
    roundedCorners.enable = true;
  };
}
```

---

## Keyboard Shortcuts

Configured automatically during full installation (`./install.sh shortcuts`), with backup and restoration of previous KDE bindings:

| Shortcut | Action |
| :--- | :--- |
| `Win` (`Meta`) | Open / close Start Menu |
| `Win + S` | Open / close Search |
| `Win + A` | Open / close Quick Settings |
| `Win + N` | Open / close Notification Center & Calendar |
| `Win + V` | Open Clipboard History & Emoji Picker |
| `Win + R` | Open Run dialog |
| `Win + L` | Lock session (`kscreenlocker` with Network, Accessibility & Power flyouts) |
| `Win + Tab` / `Alt + Tab` | Task View (`KWin Overview`) / Windows 11 window switcher |
| `Win + Up / Down` | Snap / maximize / restore / minimize active window |
| `Win + D` / `Win + M` | Show Desktop / Minimize all windows |
| `Ctrl + Shift + Esc` | Open Task Manager (`KDE System Monitor`) |
| `PrtSc` / `Win + Shift + S` | Region screenshot (`Spectacle`) |

---

## Community & Support

- [Telegram Community](https://t.me/PretendWin11): quick feedback, installation help, community discussion, and project announcements.
- [GitHub Issues](https://github.com/YohakuSama/Windows-11-KDE-Theme/issues): structured bug reports, feature requests, and issue tracking.

When reporting a bug, include your distribution, Plasma version, theme version, session type (Wayland or X11), reproduction steps, and relevant screenshots or logs.

---

## Documentation

- [docs/WINDOWS11_FIDELITY.md](docs/WINDOWS11_FIDELITY.md) — Windows 11 26H2 layout metrics, material specifications, and host boundaries
- [docs/STYLE.md](docs/STYLE.md) — Visual tokens, palette roles, and component styling conventions
- [docs/APP_WINDOW_CHROME.md](docs/APP_WINDOW_CHROME.md) — Qt/Kvantum application styling, optional Dolphin/Konsole/Firefox chrome, and CSD/SSD boundaries
- [docs/NATIVE_ASSETS.md](docs/NATIVE_ASSETS.md) & [docs/CURSORS.md](docs/CURSORS.md) — Unified Windows 11 26H2 resource mapping, XCursor pipeline, and coverage boundaries
- [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md) & [docs/RELEASE.md](docs/RELEASE.md) — Modular source architecture, static verification, and unified packaging (`./scripts/package.sh`)
- [docs/PROJECT_QUALITY_LEDGER.md](docs/PROJECT_QUALITY_LEDGER.md) — Task ledger and verification tracking

---

## Maintainer & License

Maintained by **Yohaku**. Source code, QML/C++ plugins, KWin compositor shaders, and original theme templates are released under the **GNU General Public License v3.0 (GPL-3.0)**, with individual KDE Plasma-derived components under **GPL-2.0-or-later** as indicated by file-level SPDX headers.

Bundled `Cascadia Code` / `Cascadia Mono` fonts are Copyright © Microsoft Corporation under the **SIL Open Font License 1.1 (OFL-1.1)**; bundled Windows 11 26H2 visual, cursor, audio, and `Segoe` / `Consolas` font assets in `native-assets/` remain proprietary works of Microsoft Corporation governed by the Microsoft Windows Software License Terms (not covered by GPL-3.0). See [AUTHORS](AUTHORS), [ATTRIBUTION.md](ATTRIBUTION.md), [docs/UPSTREAM.md](docs/UPSTREAM.md), [docs/NATIVE_ASSETS.md](docs/NATIVE_ASSETS.md), and [LICENSE](LICENSE) for full copyright and license notices.
