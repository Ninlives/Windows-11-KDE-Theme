# Windows 11 Theme for KDE Plasma

<p align="center">
  <a href="https://github.com/YohakuSama/Windows-11-KDE-Theme/releases"><img src="https://img.shields.io/github/v/release/YohakuSama/Windows-11-KDE-Theme?color=0078D4&style=flat-square" alt="Latest release" /></a>
  <a href="../../LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-blue?style=flat-square" alt="License: GPL-3.0" /></a>
  <a href="https://kde.org/plasma-desktop/"><img src="https://img.shields.io/badge/KDE%20Plasma-6.8-1D99F3?style=flat-square&logo=kde&logoColor=white" alt="KDE Plasma 6.8" /></a>
  <a href="https://github.com/YohakuSama/Windows-11-KDE-Theme/stargazers"><img src="https://img.shields.io/github/stars/YohakuSama/Windows-11-KDE-Theme?style=flat-square&logo=github" alt="GitHub Stars" /></a>
  <a href="https://t.me/PretendWin11"><img src="https://img.shields.io/badge/Telegram-Community-26A5E4?style=flat-square&logo=telegram&logoColor=white" alt="Telegram Community" /></a>
</p>

[English](../../README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [Русский](README.ru.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Deutsch](README.de.md) · **Français** · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md)

Une expérience Windows 11 26H2 pour KDE Plasma 6, avec modes clair et sombre intégrés.

## Captures d’écran

| Clair | Sombre |
| :---: | :---: |
| ![Desktop Light](../../docs/screenshots/desktop-light.png) | ![Desktop Dark](../../docs/screenshots/desktop.png) |
| ![Start Light](../../docs/screenshots/start-menu-light.png) | ![Start Dark](../../docs/screenshots/start-menu.png) |
| ![Search Light](../../docs/screenshots/search-light.png) | ![Search Dark](../../docs/screenshots/search.png) |
| ![Quick Settings Light](../../docs/screenshots/quick-settings-light.png) | ![Quick Settings Dark](../../docs/screenshots/quick-settings.png) |
| ![Notifications Light](../../docs/screenshots/notifications-calendar-light.png) | ![Notifications Dark](../../docs/screenshots/notifications-calendar.png) |

## Fonctionnalités

- Barre des tâches, menu Démarrer, recherche, zone de notification, réglages rapides, notifications, calendrier, changement de fenêtre et écran de verrouillage façon Windows 11.
- Matériaux Mica et Acrylic composés par GPU, coins arrondis, accent dynamique, icônes, curseurs, polices et sons.
- Services KDE natifs et 11 langues d’interface.

## Configuration requise

KDE Plasma 6.8 avec Wayland est recommandé. L’installateur vise NixOS, Arch Linux, Fedora, Ubuntu/Debian, KDE neon et openSUSE. Le mainteneur a vérifié NixOS ; les autres distributions nécessitent des paquets de développement compatibles.

Sur les anciennes versions de Plasma 6 ou X11, hors NixOS, un aperçu limité est disponible avec `bash install.sh preview`.

## Installation

Téléchargez et extrayez le [ZIP de la version](https://github.com/YohakuSama/Windows-11-KDE-Theme/releases/latest) ou clonez le dépôt :

```bash
git clone https://github.com/YohakuSama/Windows-11-KDE-Theme.git
cd Windows-11-KDE-Theme
```

Depuis le répertoire extrait ou cloné, lancez l’installateur sans sudo :

```bash
bash install.sh
```

Le menu d’installation permet de choisir le mode. Les ressources sont incluses ; aucune ISO Windows n’est requise.

| Action | Distributions standard | NixOS |
| --- | --- | --- |
| Installer ou mettre à jour (sombre) | `bash install.sh all --dark` | `bash install.sh auto --dark` |
| Installer ou mettre à jour (clair) | `bash install.sh all --light` | `bash install.sh auto --light` |
| Désinstaller | `bash uninstall.sh all` | `bash install.sh uninstall` |

## Communauté et assistance

[Telegram](https://t.me/PretendWin11) pour les échanges et retours rapides ; [GitHub Issues](https://github.com/YohakuSama/Windows-11-KDE-Theme/issues) pour les bugs et suggestions.

Indiquez la distribution, les versions de Plasma et du thème, le type de session, les étapes de reproduction et les captures ou journaux.

## Documentation et licence

[Installation et raccourcis (EN)](REFERENCE.md) · [Documentation technique (EN)](../../docs/README.md)

Maintenu par Yohaku. Code du thème : GPL-3.0. Les codes et ressources tiers conservent leurs licences.

[Licence](../../LICENSE) · [Attributions](../../ATTRIBUTION.md)
