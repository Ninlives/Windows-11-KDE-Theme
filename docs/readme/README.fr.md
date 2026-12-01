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

| Light | Dark |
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

## Compatibilité

L’expérience complète cible Plasma 6.8 Wayland. NixOS est la plateforme de vérification du mainteneur. Arch, Fedora, Ubuntu/Debian, KDE neon et openSUSE compilent les modules localement selon les paquets de développement disponibles.

Anciennes versions de Plasma 6 ou X11 : aperçu limité en espace utilisateur sur les distributions standard. (`bash install.sh preview`).

## Installation

Téléchargez et extrayez le ZIP depuis Releases ou clonez le dépôt. Exécutez sans sudo avec votre utilisateur de bureau. Les ressources sont incluses, sans ISO Windows. [Releases](https://github.com/YohakuSama/Windows-11-KDE-Theme/releases/latest)

```bash
git clone https://github.com/YohakuSama/Windows-11-KDE-Theme.git
cd Windows-11-KDE-Theme
bash install.sh
```

| Distributions standard | NixOS |
| --- | --- |
| `bash install.sh all --dark` | `bash install.sh auto --dark` |
| `bash install.sh all --light` | `bash install.sh auto --light` |

Choisissez --dark ou --light. L’installateur installe les dépendances sur les distributions standard. Les sauvegardes permettent de restaurer les réglages.

## Apparence et restauration

| Distributions standard | NixOS |
| --- | --- |
| `bash scripts/theme/switch-mode.sh light` | `bash install.sh auto --light` |
| `bash scripts/theme/switch-mode.sh dark` | `bash install.sh auto --dark` |
| `bash uninstall.sh all` | `bash install.sh uninstall` |

`bash install.sh transparency on` / `bash install.sh transparency off`

## Communauté et assistance

[Telegram](https://t.me/PretendWin11) · [GitHub Issues](https://github.com/YohakuSama/Windows-11-KDE-Theme/issues)

Telegram : retours rapides, aide, discussions et annonces. GitHub Issues : rapports de bugs et suggestions.

Indiquez la distribution, les versions de Plasma et du thème, le type de session, les étapes de reproduction et les captures ou journaux.

## Documentation et licence

[Detailed installation & shortcuts](REFERENCE.md) · [Windows 11 fidelity](../../docs/WINDOWS11_FIDELITY.md) · [Style](../../docs/STYLE.md) · [Application styling](../../docs/APP_WINDOW_CHROME.md) · [Assets](../../docs/NATIVE_ASSETS.md) · [Contributing](../../docs/CONTRIBUTING.md) · [Packaging](../../docs/RELEASE.md) · [Quality ledger](../../docs/PROJECT_QUALITY_LEDGER.md)

Projet indépendant maintenu par Yohaku, sans affiliation à Microsoft ou KDE. Code du thème sous GPL-3.0 ; les composants et ressources conservent leurs licences respectives. [LICENSE](../../LICENSE) · [ATTRIBUTION](../../ATTRIBUTION.md)
