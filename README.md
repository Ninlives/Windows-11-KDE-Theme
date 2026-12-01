# Windows 11 Theme for KDE Plasma

<p align="center">
  <a href="https://github.com/YohakuSama/Windows-11-KDE-Theme/releases"><img src="https://img.shields.io/github/v/release/YohakuSama/Windows-11-KDE-Theme?color=0078D4&style=flat-square" alt="Latest release" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-blue?style=flat-square" alt="License: GPL-3.0" /></a>
  <a href="https://kde.org/plasma-desktop/"><img src="https://img.shields.io/badge/KDE%20Plasma-6.8-1D99F3?style=flat-square&logo=kde&logoColor=white" alt="KDE Plasma 6.8" /></a>
  <a href="https://github.com/YohakuSama/Windows-11-KDE-Theme/stargazers"><img src="https://img.shields.io/github/stars/YohakuSama/Windows-11-KDE-Theme?style=flat-square&logo=github" alt="GitHub Stars" /></a>
  <a href="https://t.me/PretendWin11"><img src="https://img.shields.io/badge/Telegram-Community-26A5E4?style=flat-square&logo=telegram&logoColor=white" alt="Telegram Community" /></a>
</p>

**English** · [简体中文](docs/readme/README.zh-CN.md) · [繁體中文](docs/readme/README.zh-TW.md) · [Русский](docs/readme/README.ru.md) · [日本語](docs/readme/README.ja.md) · [한국어](docs/readme/README.ko.md) · [Deutsch](docs/readme/README.de.md) · [Français](docs/readme/README.fr.md) · [Español](docs/readme/README.es.md) · [Português (Brasil)](docs/readme/README.pt-BR.md) · [Italiano](docs/readme/README.it.md)

A Windows 11 26H2 desktop experience for KDE Plasma 6, with integrated light and dark modes.

## Showcase

| Light | Dark |
| :---: | :---: |
| ![Desktop Light](docs/screenshots/desktop-light.png) | ![Desktop Dark](docs/screenshots/desktop.png) |
| ![Start Light](docs/screenshots/start-menu-light.png) | ![Start Dark](docs/screenshots/start-menu.png) |
| ![Search Light](docs/screenshots/search-light.png) | ![Search Dark](docs/screenshots/search.png) |
| ![Quick Settings Light](docs/screenshots/quick-settings-light.png) | ![Quick Settings Dark](docs/screenshots/quick-settings.png) |
| ![Notifications Light](docs/screenshots/notifications-calendar-light.png) | ![Notifications Dark](docs/screenshots/notifications-calendar.png) |

## Features

- Windows 11-style taskbar, Start, Search, system tray, Quick Settings, notifications, calendar, window switching and lock screen.
- GPU-composited Mica and Acrylic, rounded corners, dynamic wallpaper accent, icons, cursors, fonts and sounds.
- Native KDE services and 11 interface languages.

## Compatibility

Plasma 6.8 on Wayland is the full-experience target. NixOS is the maintainer's verification platform. Arch, Fedora, Ubuntu/Debian, KDE neon and openSUSE use local plugin builds; compatibility depends on installed development packages.

Earlier Plasma 6 or X11: limited user-space preview on standard distributions. (`bash install.sh preview`).

## Installation

Download and extract the installable ZIP from Releases, or clone the repository. Run as your desktop user, without sudo. Runtime assets are bundled; no Windows ISO is required. [Releases](https://github.com/YohakuSama/Windows-11-KDE-Theme/releases/latest)

```bash
git clone https://github.com/YohakuSama/Windows-11-KDE-Theme.git
cd Windows-11-KDE-Theme
bash install.sh
```

| Standard distributions | NixOS |
| --- | --- |
| `bash install.sh all --dark` | `bash install.sh auto --dark` |
| `bash install.sh all --light` | `bash install.sh auto --light` |

Choose the initial appearance with --dark or --light. On standard distributions, dependencies are installed by the installer. Backups allow restoration of previous settings.

## Appearance and recovery

| Standard distributions | NixOS |
| --- | --- |
| `bash scripts/theme/switch-mode.sh light` | `bash install.sh auto --light` |
| `bash scripts/theme/switch-mode.sh dark` | `bash install.sh auto --dark` |
| `bash uninstall.sh all` | `bash install.sh uninstall` |

`bash install.sh transparency on` / `bash install.sh transparency off`

## Community & support

[Telegram](https://t.me/PretendWin11) · [GitHub Issues](https://github.com/YohakuSama/Windows-11-KDE-Theme/issues)

Telegram: quick feedback, installation help, discussion and announcements. GitHub Issues: structured bug reports and feature requests.

Include distribution, Plasma and theme versions, session type, reproduction steps and screenshots or logs.

## Documentation & license

[Detailed installation & shortcuts](docs/readme/REFERENCE.md) · [Windows 11 fidelity](docs/WINDOWS11_FIDELITY.md) · [Style](docs/STYLE.md) · [Application styling](docs/APP_WINDOW_CHROME.md) · [Assets](docs/NATIVE_ASSETS.md) · [Contributing](docs/CONTRIBUTING.md) · [Packaging](docs/RELEASE.md) · [Quality ledger](docs/PROJECT_QUALITY_LEDGER.md)

Independent community project maintained by Yohaku; not affiliated with Microsoft or KDE. Theme code is GPL-3.0; individual upstream components and bundled assets retain their respective licenses. [LICENSE](LICENSE) · [ATTRIBUTION](ATTRIBUTION.md)
