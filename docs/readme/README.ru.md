# Windows 11 Theme for KDE Plasma

<p align="center">
  <a href="https://github.com/YohakuSama/Windows-11-KDE-Theme/releases"><img src="https://img.shields.io/github/v/release/YohakuSama/Windows-11-KDE-Theme?color=0078D4&style=flat-square" alt="Latest release" /></a>
  <a href="../../LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-blue?style=flat-square" alt="License: GPL-3.0" /></a>
  <a href="https://kde.org/plasma-desktop/"><img src="https://img.shields.io/badge/KDE%20Plasma-6.8-1D99F3?style=flat-square&logo=kde&logoColor=white" alt="KDE Plasma 6.8" /></a>
  <a href="https://github.com/YohakuSama/Windows-11-KDE-Theme/stargazers"><img src="https://img.shields.io/github/stars/YohakuSama/Windows-11-KDE-Theme?style=flat-square&logo=github" alt="GitHub Stars" /></a>
  <a href="https://t.me/PretendWin11"><img src="https://img.shields.io/badge/Telegram-Community-26A5E4?style=flat-square&logo=telegram&logoColor=white" alt="Telegram Community" /></a>
</p>

[English](../../README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · **Русский** · [日本語](README.ja.md) · [한국어](README.ko.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md)

Оформление Windows 11 26H2 для KDE Plasma 6 со светлым и тёмным режимами.

## Скриншоты

| Светлая | Тёмная |
| :---: | :---: |
| ![Desktop Light](../../docs/screenshots/desktop-light.png) | ![Desktop Dark](../../docs/screenshots/desktop.png) |
| ![Start Light](../../docs/screenshots/start-menu-light.png) | ![Start Dark](../../docs/screenshots/start-menu.png) |
| ![Search Light](../../docs/screenshots/search-light.png) | ![Search Dark](../../docs/screenshots/search.png) |
| ![Quick Settings Light](../../docs/screenshots/quick-settings-light.png) | ![Quick Settings Dark](../../docs/screenshots/quick-settings.png) |
| ![Notifications Light](../../docs/screenshots/notifications-calendar-light.png) | ![Notifications Dark](../../docs/screenshots/notifications-calendar.png) |

## Возможности

- Панель задач, меню «Пуск», поиск, системный лоток, быстрые настройки, уведомления, календарь, переключение окон и экран блокировки в стиле Windows 11.
- Материалы Mica и Acrylic с GPU-композицией, скругления, акцентный цвет обоев, значки, курсоры, шрифты и звуки.
- Службы KDE и 11 языков интерфейса.

## Системные требования

Рекомендуется KDE Plasma 6.8 с Wayland. Установщик рассчитан на NixOS, Arch Linux, Fedora, Ubuntu/Debian, KDE neon и openSUSE. Проверено сопровождающим на NixOS; для остальных дистрибутивов нужны совместимые пакеты разработки.

Для старых версий Plasma 6 и X11 на других дистрибутивах доступен ограниченный режим: `bash install.sh preview`.

## Установка

Скачайте и распакуйте [архив релиза](https://github.com/YohakuSama/Windows-11-KDE-Theme/releases/latest) или клонируйте репозиторий:

```bash
git clone https://github.com/YohakuSama/Windows-11-KDE-Theme.git
cd Windows-11-KDE-Theme
```

Из каталога распакованного архива или репозитория запустите установщик от обычного пользователя, без sudo:

```bash
bash install.sh
```

В меню установки можно выбрать оформление. Ресурсы включены, ISO Windows не нужен.

| Действие | Обычные дистрибутивы | NixOS |
| --- | --- | --- |
| Установка или обновление (тёмная) | `bash install.sh all --dark` | `bash install.sh auto --dark` |
| Установка или обновление (светлая) | `bash install.sh all --light` | `bash install.sh auto --light` |
| Удаление | `bash uninstall.sh all` | `bash install.sh uninstall` |

## Сообщество и поддержка

[Telegram](https://t.me/PretendWin11) — обсуждения и быстрая обратная связь; [GitHub Issues](https://github.com/YohakuSama/Windows-11-KDE-Theme/issues) — отчёты об ошибках и предложения.

Укажите дистрибутив, версии Plasma и темы, тип сеанса, шаги воспроизведения и снимки экрана или журналы.

## Документация и лицензия

[Установка и сочетания клавиш (EN)](REFERENCE.md) · [Техническая документация (EN)](../../docs/README.md)

Сопровождающий: Yohaku. Код темы — GPL-3.0. Сторонний код и ресурсы сохраняют свои лицензии.

[Лицензия](../../LICENSE) · [Авторство](../../ATTRIBUTION.md)
