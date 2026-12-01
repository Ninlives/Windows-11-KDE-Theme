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

| Claro | Oscuro |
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

## Requisitos del sistema

Se recomienda KDE Plasma 6.8 con Wayland. El instalador está destinado a NixOS, Arch Linux, Fedora, Ubuntu/Debian, KDE neon y openSUSE. NixOS es el entorno verificado por el mantenedor; las demás distribuciones requieren paquetes de desarrollo compatibles.

En versiones anteriores de Plasma 6 o X11, fuera de NixOS, hay una vista previa limitada: `bash install.sh preview`.

## Instalación

Descarga y extrae el [ZIP de la versión](https://github.com/YohakuSama/Windows-11-KDE-Theme/releases/latest) o clona el repositorio:

```bash
git clone https://github.com/YohakuSama/Windows-11-KDE-Theme.git
cd Windows-11-KDE-Theme
```

Desde el directorio extraído o clonado, ejecuta el instalador sin sudo:

```bash
bash install.sh
```

El menú permite elegir el modo. Los recursos están incluidos; no se requiere una ISO de Windows.

| Acción | Distribuciones estándar | NixOS |
| --- | --- | --- |
| Instalar o actualizar (oscuro) | `bash install.sh all --dark` | `bash install.sh auto --dark` |
| Instalar o actualizar (claro) | `bash install.sh all --light` | `bash install.sh auto --light` |
| Desinstalar | `bash uninstall.sh all` | `bash install.sh uninstall` |

## Comunidad y soporte

[Telegram](https://t.me/PretendWin11) para conversar y enviar comentarios rápidos; [GitHub Issues](https://github.com/YohakuSama/Windows-11-KDE-Theme/issues) para errores y sugerencias.

Incluye distribución, versiones de Plasma y tema, tipo de sesión, pasos de reproducción y capturas o registros.

## Documentación y licencia

[Instalación y atajos (EN)](REFERENCE.md) · [Documentación técnica (EN)](../../docs/README.md)

Mantenido por Yohaku. Código del tema: GPL-3.0. El código y los recursos de terceros conservan sus licencias.

[Licencia](../../LICENSE) · [Atribuciones](../../ATTRIBUTION.md)
