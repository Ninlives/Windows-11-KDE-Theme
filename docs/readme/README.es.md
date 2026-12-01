# Windows 11 Theme for KDE Plasma

<p align="center">
  <a href="https://github.com/YohakuSama/Windows-11-KDE-Theme/releases"><img src="https://img.shields.io/github/v/release/YohakuSama/Windows-11-KDE-Theme?color=0078D4&style=flat-square" alt="Latest release" /></a>
  <a href="../../LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-blue?style=flat-square" alt="License: GPL-3.0" /></a>
  <a href="https://kde.org/plasma-desktop/"><img src="https://img.shields.io/badge/KDE%20Plasma-6.8-1D99F3?style=flat-square&logo=kde&logoColor=white" alt="KDE Plasma 6.8" /></a>
  <a href="https://github.com/YohakuSama/Windows-11-KDE-Theme/stargazers"><img src="https://img.shields.io/github/stars/YohakuSama/Windows-11-KDE-Theme?style=flat-square&logo=github" alt="GitHub Stars" /></a>
  <a href="https://t.me/PretendWin11"><img src="https://img.shields.io/badge/Telegram-Community-26A5E4?style=flat-square&logo=telegram&logoColor=white" alt="Telegram Community" /></a>
</p>

[English](../../README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [Русский](README.ru.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · **Español** · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md)

Una experiencia Windows 11 26H2 para KDE Plasma 6 con modos claro y oscuro integrados.

## Capturas

| Light | Dark |
| :---: | :---: |
| ![Desktop Light](../../docs/screenshots/desktop-light.png) | ![Desktop Dark](../../docs/screenshots/desktop.png) |
| ![Start Light](../../docs/screenshots/start-menu-light.png) | ![Start Dark](../../docs/screenshots/start-menu.png) |
| ![Search Light](../../docs/screenshots/search-light.png) | ![Search Dark](../../docs/screenshots/search.png) |
| ![Quick Settings Light](../../docs/screenshots/quick-settings-light.png) | ![Quick Settings Dark](../../docs/screenshots/quick-settings.png) |
| ![Notifications Light](../../docs/screenshots/notifications-calendar-light.png) | ![Notifications Dark](../../docs/screenshots/notifications-calendar.png) |

## Funciones

- Barra de tareas, Inicio, búsqueda, bandeja del sistema, ajustes rápidos, notificaciones, calendario, cambio de ventanas y bloqueo al estilo Windows 11.
- Materiales Mica y Acrylic compuestos por GPU, esquinas redondeadas, acento dinámico, iconos, cursores, fuentes y sonidos.
- Servicios nativos de KDE y 11 idiomas de interfaz.

## Compatibilidad

La experiencia completa se orienta a Plasma 6.8 Wayland. NixOS es la plataforma de verificación del mantenedor. Arch, Fedora, Ubuntu/Debian, KDE neon y openSUSE compilan complementos localmente; la compatibilidad depende de los paquetes de desarrollo.

Plasma 6 anterior o X11: vista previa limitada en espacio de usuario en distribuciones estándar. (`bash install.sh preview`).

## Instalación

Descarga y extrae el ZIP de Releases o clona el repositorio. Ejecuta como usuario de escritorio sin sudo. Los recursos están incluidos; no se requiere ISO de Windows. [Releases](https://github.com/YohakuSama/Windows-11-KDE-Theme/releases/latest)

```bash
git clone https://github.com/YohakuSama/Windows-11-KDE-Theme.git
cd Windows-11-KDE-Theme
bash install.sh
```

| Distribuciones estándar | NixOS |
| --- | --- |
| `bash install.sh all --dark` | `bash install.sh auto --dark` |
| `bash install.sh all --light` | `bash install.sh auto --light` |

Selecciona --dark o --light. El instalador instala dependencias en distribuciones estándar. Las copias de seguridad permiten restaurar ajustes.

## Apariencia y restauración

| Distribuciones estándar | NixOS |
| --- | --- |
| `bash scripts/theme/switch-mode.sh light` | `bash install.sh auto --light` |
| `bash scripts/theme/switch-mode.sh dark` | `bash install.sh auto --dark` |
| `bash uninstall.sh all` | `bash install.sh uninstall` |

`bash install.sh transparency on` / `bash install.sh transparency off`

## Comunidad y soporte

[Telegram](https://t.me/PretendWin11) · [GitHub Issues](https://github.com/YohakuSama/Windows-11-KDE-Theme/issues)

Telegram: comentarios rápidos, ayuda, conversación y anuncios. GitHub Issues: informes de errores y propuestas.

Incluye distribución, versiones de Plasma y tema, tipo de sesión, pasos de reproducción y capturas o registros.

## Documentación y licencia

[Detailed installation & shortcuts](REFERENCE.md) · [Windows 11 fidelity](../../docs/WINDOWS11_FIDELITY.md) · [Style](../../docs/STYLE.md) · [Application styling](../../docs/APP_WINDOW_CHROME.md) · [Assets](../../docs/NATIVE_ASSETS.md) · [Contributing](../../docs/CONTRIBUTING.md) · [Packaging](../../docs/RELEASE.md) · [Quality ledger](../../docs/PROJECT_QUALITY_LEDGER.md)

Proyecto independiente de Yohaku, sin afiliación con Microsoft ni KDE. Código del tema bajo GPL-3.0; componentes y recursos conservan sus licencias. [LICENSE](../../LICENSE) · [ATTRIBUTION](../../ATTRIBUTION.md)
