# Windows 11 Theme for KDE Plasma

<p align="center">
  <a href="https://github.com/YohakuSama/Windows-11-KDE-Theme/releases"><img src="https://img.shields.io/github/v/release/YohakuSama/Windows-11-KDE-Theme?color=0078D4&style=flat-square" alt="Latest release" /></a>
  <a href="../../LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-blue?style=flat-square" alt="License: GPL-3.0" /></a>
  <a href="https://kde.org/plasma-desktop/"><img src="https://img.shields.io/badge/KDE%20Plasma-6.8-1D99F3?style=flat-square&logo=kde&logoColor=white" alt="KDE Plasma 6.8" /></a>
  <a href="https://github.com/YohakuSama/Windows-11-KDE-Theme/stargazers"><img src="https://img.shields.io/github/stars/YohakuSama/Windows-11-KDE-Theme?style=flat-square&logo=github" alt="GitHub Stars" /></a>
  <a href="https://t.me/PretendWin11"><img src="https://img.shields.io/badge/Telegram-Community-26A5E4?style=flat-square&logo=telegram&logoColor=white" alt="Telegram Community" /></a>
</p>

[English](../../README.md) · [简体中文](README.zh-CN.md) · **繁體中文** · [Русский](README.ru.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md)

適用於 KDE Plasma 6 的 Windows 11 26H2 桌面主題，整合深色與淺色模式。

## 效果展示

| 淺色 | 深色 |
| :---: | :---: |
| ![Desktop Light](../../docs/screenshots/desktop-light.png) | ![Desktop Dark](../../docs/screenshots/desktop.png) |
| ![Start Light](../../docs/screenshots/start-menu-light.png) | ![Start Dark](../../docs/screenshots/start-menu.png) |
| ![Search Light](../../docs/screenshots/search-light.png) | ![Search Dark](../../docs/screenshots/search.png) |
| ![Quick Settings Light](../../docs/screenshots/quick-settings-light.png) | ![Quick Settings Dark](../../docs/screenshots/quick-settings.png) |
| ![Notifications Light](../../docs/screenshots/notifications-calendar-light.png) | ![Notifications Dark](../../docs/screenshots/notifications-calendar.png) |

## 核心功能

- Windows 11 風格工作列、開始功能表、搜尋、系統匣、快速設定、通知、行事曆、視窗切換與鎖定畫面。
- GPU 合成 Mica 與 Acrylic 材質、圓角、桌布動態色彩、圖示、游標、字型及系統音效。
- 採用 KDE 原生服務，支援 11 種介面語言。

## 系統需求

建議使用 KDE Plasma 6.8 和 Wayland。安裝程式適用於 NixOS、Arch Linux、Fedora、Ubuntu、Debian、KDE neon 和 openSUSE。目前僅 NixOS 經維護者實機驗證，其他發行版需安裝相符的開發套件。

非 NixOS 的舊版 Plasma 6 或 X11 使用者可執行 `bash install.sh preview` 體驗部分功能。

## 安裝

下載並解壓縮[正式版安裝包](https://github.com/YohakuSama/Windows-11-KDE-Theme/releases/latest)，或複製儲存庫：

```bash
git clone https://github.com/YohakuSama/Windows-11-KDE-Theme.git
cd Windows-11-KDE-Theme
```

在解壓縮後的目錄或儲存庫目錄中，以一般使用者身分執行：

```bash
bash install.sh
```

安裝選單支援選擇深淺色模式。主題資源已包含，無需 Windows ISO。請勿使用 sudo 執行安裝程式。

| 操作 | 一般發行版 | NixOS |
| --- | --- | --- |
| 安裝或更新（深色） | `bash install.sh all --dark` | `bash install.sh auto --dark` |
| 安裝或更新（淺色） | `bash install.sh all --light` | `bash install.sh auto --light` |
| 解除安裝 | `bash uninstall.sh all` | `bash install.sh uninstall` |

## 社群與回饋

[Telegram 群組](https://t.me/PretendWin11)提供交流、安裝協助與快速回饋，[GitHub Issues](https://github.com/YohakuSama/Windows-11-KDE-Theme/issues)用於回報問題與功能建議。

回報時附上發行版、Plasma 與主題版本、工作階段類型、重現步驟及截圖或記錄。

## 文件與授權

[詳細安裝與快捷鍵（英文）](REFERENCE.md) · [技術文件（英文）](../../docs/README.md)

專案由 Yohaku 維護。主題程式碼採 GPL-3.0，第三方程式碼與資源遵循各自授權。

[授權條款](../../LICENSE) · [著作權歸屬](../../ATTRIBUTION.md)
