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

| Light | Dark |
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

## Совместимость

Полный режим рассчитан на Plasma 6.8 Wayland. NixOS — платформа проверки разработчиком. Arch, Fedora, Ubuntu/Debian, KDE neon и openSUSE собирают плагины локально; совместимость зависит от пакетов разработки.

Ранние Plasma 6 и X11: ограниченный предварительный просмотр в обычных дистрибутивах. (`bash install.sh preview`).

## Установка

Скачайте и распакуйте архив из Releases или клонируйте репозиторий. Запускайте от обычного пользователя без sudo. Ресурсы включены; ISO Windows не нужен. [Releases](https://github.com/YohakuSama/Windows-11-KDE-Theme/releases/latest)

```bash
git clone https://github.com/YohakuSama/Windows-11-KDE-Theme.git
cd Windows-11-KDE-Theme
bash install.sh
```

| Обычные дистрибутивы | NixOS |
| --- | --- |
| `bash install.sh all --dark` | `bash install.sh auto --dark` |
| `bash install.sh all --light` | `bash install.sh auto --light` |

Выберите --dark или --light. В обычных дистрибутивах установщик устанавливает зависимости. Резервные копии позволяют восстановить настройки.

## Оформление и восстановление

| Обычные дистрибутивы | NixOS |
| --- | --- |
| `bash scripts/theme/switch-mode.sh light` | `bash install.sh auto --light` |
| `bash scripts/theme/switch-mode.sh dark` | `bash install.sh auto --dark` |
| `bash uninstall.sh all` | `bash install.sh uninstall` |

`bash install.sh transparency on` / `bash install.sh transparency off`

## Сообщество и поддержка

[Telegram](https://t.me/PretendWin11) · [GitHub Issues](https://github.com/YohakuSama/Windows-11-KDE-Theme/issues)

Telegram: быстрая обратная связь, помощь, обсуждения и объявления. GitHub Issues: отчёты об ошибках и предложения.

Укажите дистрибутив, версии Plasma и темы, тип сеанса, шаги воспроизведения и снимки экрана или журналы.

## Документация и лицензия

[Detailed installation & shortcuts](REFERENCE.md) · [Windows 11 fidelity](../../docs/WINDOWS11_FIDELITY.md) · [Style](../../docs/STYLE.md) · [Application styling](../../docs/APP_WINDOW_CHROME.md) · [Assets](../../docs/NATIVE_ASSETS.md) · [Contributing](../../docs/CONTRIBUTING.md) · [Packaging](../../docs/RELEASE.md) · [Quality ledger](../../docs/PROJECT_QUALITY_LEDGER.md)

Независимый проект Yohaku, не связанный с Microsoft или KDE. Код темы — GPL-3.0; сторонние компоненты и ресурсы сохраняют свои лицензии. [LICENSE](../../LICENSE) · [ATTRIBUTION](../../ATTRIBUTION.md)
