# Windows 11 Theme for KDE Plasma

<p align="center">
  <a href="https://github.com/YohakuSama/Windows-11-KDE-Theme/releases"><img src="https://img.shields.io/github/v/release/YohakuSama/Windows-11-KDE-Theme?color=0078D4&style=flat-square" alt="Latest release" /></a>
  <a href="../../LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-blue?style=flat-square" alt="License: GPL-3.0" /></a>
  <a href="https://kde.org/plasma-desktop/"><img src="https://img.shields.io/badge/KDE%20Plasma-6.8-1D99F3?style=flat-square&logo=kde&logoColor=white" alt="KDE Plasma 6.8" /></a>
  <a href="https://github.com/YohakuSama/Windows-11-KDE-Theme/stargazers"><img src="https://img.shields.io/github/stars/YohakuSama/Windows-11-KDE-Theme?style=flat-square&logo=github" alt="GitHub Stars" /></a>
  <a href="https://t.me/PretendWin11"><img src="https://img.shields.io/badge/Telegram-Community-26A5E4?style=flat-square&logo=telegram&logoColor=white" alt="Telegram Community" /></a>
</p>

[English](../../README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [Русский](README.ru.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · **Deutsch** · [Français](README.fr.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md)

Windows-11-26H2-Desktopdesign für KDE Plasma 6 mit hellem und dunklem Modus.

## Screenshots

| Light | Dark |
| :---: | :---: |
| ![Desktop Light](../../docs/screenshots/desktop-light.png) | ![Desktop Dark](../../docs/screenshots/desktop.png) |
| ![Start Light](../../docs/screenshots/start-menu-light.png) | ![Start Dark](../../docs/screenshots/start-menu.png) |
| ![Search Light](../../docs/screenshots/search-light.png) | ![Search Dark](../../docs/screenshots/search.png) |
| ![Quick Settings Light](../../docs/screenshots/quick-settings-light.png) | ![Quick Settings Dark](../../docs/screenshots/quick-settings.png) |
| ![Notifications Light](../../docs/screenshots/notifications-calendar-light.png) | ![Notifications Dark](../../docs/screenshots/notifications-calendar.png) |

## Funktionen

- Taskleiste, Startmenü, Suche, Systemabschnitt, Schnelleinstellungen, Benachrichtigungen, Kalender, Fensterwechsel und Sperrbildschirm im Windows-11-Stil.
- GPU-komponierte Mica- und Acrylic-Materialien, Rundungen, dynamische Akzentfarbe, Symbole, Zeiger, Schriften und Klänge.
- Native KDE-Dienste und 11 Oberflächensprachen.

## Kompatibilität

Der volle Funktionsumfang zielt auf Plasma 6.8 Wayland. NixOS ist die Prüfplattform des Maintainers. Arch, Fedora, Ubuntu/Debian, KDE neon und openSUSE bauen Plugins lokal; die Kompatibilität hängt von den Entwicklungspaketen ab.

Älteres Plasma 6 oder X11: eingeschränkte Vorschau im Benutzerbereich auf Standarddistributionen. (`bash install.sh preview`).

## Installation

Installations-ZIP aus Releases entpacken oder Repository klonen. Als Desktopbenutzer ohne sudo ausführen. Laufzeitressourcen sind enthalten; keine Windows-ISO nötig. [Releases](https://github.com/YohakuSama/Windows-11-KDE-Theme/releases/latest)

```bash
git clone https://github.com/YohakuSama/Windows-11-KDE-Theme.git
cd Windows-11-KDE-Theme
bash install.sh
```

| Standarddistributionen | NixOS |
| --- | --- |
| `bash install.sh all --dark` | `bash install.sh auto --dark` |
| `bash install.sh all --light` | `bash install.sh auto --light` |

--dark oder --light wählt das anfängliche Design. Der Installer installiert Abhängigkeiten auf Standarddistributionen. Sicherungen ermöglichen die Wiederherstellung.

## Design und Wiederherstellung

| Standarddistributionen | NixOS |
| --- | --- |
| `bash scripts/theme/switch-mode.sh light` | `bash install.sh auto --light` |
| `bash scripts/theme/switch-mode.sh dark` | `bash install.sh auto --dark` |
| `bash uninstall.sh all` | `bash install.sh uninstall` |

`bash install.sh transparency on` / `bash install.sh transparency off`

## Community und Support

[Telegram](https://t.me/PretendWin11) · [GitHub Issues](https://github.com/YohakuSama/Windows-11-KDE-Theme/issues)

Telegram: schnelle Rückmeldungen, Installationshilfe, Diskussionen und Ankündigungen. GitHub Issues: Fehlerberichte und Funktionswünsche.

Distribution, Plasma- und Designversion, Sitzungstyp, Reproduktionsschritte sowie Screenshots oder Logs angeben.

## Dokumentation und Lizenz

[Detailed installation & shortcuts](REFERENCE.md) · [Windows 11 fidelity](../../docs/WINDOWS11_FIDELITY.md) · [Style](../../docs/STYLE.md) · [Application styling](../../docs/APP_WINDOW_CHROME.md) · [Assets](../../docs/NATIVE_ASSETS.md) · [Contributing](../../docs/CONTRIBUTING.md) · [Packaging](../../docs/RELEASE.md) · [Quality ledger](../../docs/PROJECT_QUALITY_LEDGER.md)

Unabhängiges Projekt von Yohaku ohne Verbindung zu Microsoft oder KDE. Designcode unter GPL-3.0; Komponenten und Ressourcen behalten ihre jeweiligen Lizenzen. [LICENSE](../../LICENSE) · [ATTRIBUTION](../../ATTRIBUTION.md)
