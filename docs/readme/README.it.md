# Windows 11 Theme for KDE Plasma

<p align="center">
  <a href="https://github.com/YohakuSama/Windows-11-KDE-Theme/releases"><img src="https://img.shields.io/github/v/release/YohakuSama/Windows-11-KDE-Theme?color=0078D4&style=flat-square" alt="Latest release" /></a>
  <a href="../../LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-blue?style=flat-square" alt="License: GPL-3.0" /></a>
  <a href="https://kde.org/plasma-desktop/"><img src="https://img.shields.io/badge/KDE%20Plasma-6.8-1D99F3?style=flat-square&logo=kde&logoColor=white" alt="KDE Plasma 6.8" /></a>
  <a href="https://github.com/YohakuSama/Windows-11-KDE-Theme/stargazers"><img src="https://img.shields.io/github/stars/YohakuSama/Windows-11-KDE-Theme?style=flat-square&logo=github" alt="GitHub Stars" /></a>
  <a href="https://t.me/PretendWin11"><img src="https://img.shields.io/badge/Telegram-Community-26A5E4?style=flat-square&logo=telegram&logoColor=white" alt="Telegram Community" /></a>
</p>

[English](../../README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [Русский](README.ru.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md) · **Italiano**

Un’esperienza Windows 11 26H2 per KDE Plasma 6 con modalità chiara e scura integrate.

## Schermate

| Light | Dark |
| :---: | :---: |
| ![Desktop Light](../../docs/screenshots/desktop-light.png) | ![Desktop Dark](../../docs/screenshots/desktop.png) |
| ![Start Light](../../docs/screenshots/start-menu-light.png) | ![Start Dark](../../docs/screenshots/start-menu.png) |
| ![Search Light](../../docs/screenshots/search-light.png) | ![Search Dark](../../docs/screenshots/search.png) |
| ![Quick Settings Light](../../docs/screenshots/quick-settings-light.png) | ![Quick Settings Dark](../../docs/screenshots/quick-settings.png) |
| ![Notifications Light](../../docs/screenshots/notifications-calendar-light.png) | ![Notifications Dark](../../docs/screenshots/notifications-calendar.png) |

## Funzionalità

- Barra delle applicazioni, Start, ricerca, area di notifica, impostazioni rapide, notifiche, calendario, cambio finestra e blocco in stile Windows 11.
- Materiali Mica e Acrylic composti dalla GPU, angoli arrotondati, accento dinamico, icone, cursori, caratteri e suoni.
- Servizi KDE nativi e 11 lingue dell’interfaccia.

## Compatibilità

L’esperienza completa è destinata a Plasma 6.8 Wayland. NixOS è la piattaforma di verifica del manutentore. Arch, Fedora, Ubuntu/Debian, KDE neon e openSUSE compilano i plugin localmente; la compatibilità dipende dai pacchetti di sviluppo.

Plasma 6 precedente o X11: anteprima limitata nello spazio utente sulle distribuzioni standard. (`bash install.sh preview`).

## Installazione

Scarica ed estrai lo ZIP da Releases oppure clona il repository. Esegui come utente desktop senza sudo. Le risorse sono incluse; non serve una ISO Windows. [Releases](https://github.com/YohakuSama/Windows-11-KDE-Theme/releases/latest)

```bash
git clone https://github.com/YohakuSama/Windows-11-KDE-Theme.git
cd Windows-11-KDE-Theme
bash install.sh
```

| Distribuzioni standard | NixOS |
| --- | --- |
| `bash install.sh all --dark` | `bash install.sh auto --dark` |
| `bash install.sh all --light` | `bash install.sh auto --light` |

Scegli --dark o --light. Il programma installa le dipendenze sulle distribuzioni standard. I backup consentono il ripristino delle impostazioni.

## Aspetto e ripristino

| Distribuzioni standard | NixOS |
| --- | --- |
| `bash scripts/theme/switch-mode.sh light` | `bash install.sh auto --light` |
| `bash scripts/theme/switch-mode.sh dark` | `bash install.sh auto --dark` |
| `bash uninstall.sh all` | `bash install.sh uninstall` |

`bash install.sh transparency on` / `bash install.sh transparency off`

## Comunità e supporto

[Telegram](https://t.me/PretendWin11) · [GitHub Issues](https://github.com/YohakuSama/Windows-11-KDE-Theme/issues)

Telegram: feedback rapido, aiuto, discussioni e annunci. GitHub Issues: segnalazioni di bug e proposte.

Includi distribuzione, versioni di Plasma e tema, tipo di sessione, passaggi per riprodurre il problema e schermate o log.

## Documentazione e licenza

[Detailed installation & shortcuts](REFERENCE.md) · [Windows 11 fidelity](../../docs/WINDOWS11_FIDELITY.md) · [Style](../../docs/STYLE.md) · [Application styling](../../docs/APP_WINDOW_CHROME.md) · [Assets](../../docs/NATIVE_ASSETS.md) · [Contributing](../../docs/CONTRIBUTING.md) · [Packaging](../../docs/RELEASE.md) · [Quality ledger](../../docs/PROJECT_QUALITY_LEDGER.md)

Progetto indipendente di Yohaku, non affiliato a Microsoft o KDE. Codice del tema GPL-3.0; componenti e risorse mantengono le rispettive licenze. [LICENSE](../../LICENSE) · [ATTRIBUTION](../../ATTRIBUTION.md)
