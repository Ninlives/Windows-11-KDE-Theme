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

| Light | Dark |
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

## 系統相容性

完整體驗以 Plasma 6.8 Wayland 為目標。NixOS 為維護者驗證平台。Arch、Fedora、Ubuntu/Debian、KDE neon 與 openSUSE 在本機編譯外掛，相容性取決於開發套件。

較早的 Plasma 6 或 X11：一般發行版僅提供有限的使用者空間預覽。 (`bash install.sh preview`).

## 安裝

從 Releases 下載並解壓縮安裝包，或複製儲存庫。以桌面使用者身分執行，不使用 sudo。已包含執行資源，無需 Windows ISO。 [Releases](https://github.com/YohakuSama/Windows-11-KDE-Theme/releases/latest)

```bash
git clone https://github.com/YohakuSama/Windows-11-KDE-Theme.git
cd Windows-11-KDE-Theme
bash install.sh
```

| 一般發行版 | NixOS |
| --- | --- |
| `bash install.sh all --dark` | `bash install.sh auto --dark` |
| `bash install.sh all --light` | `bash install.sh auto --light` |

使用 --dark 或 --light 選擇初始外觀。一般發行版由安裝程式安裝相依套件。備份用於還原設定。

## 外觀切換與還原

| 一般發行版 | NixOS |
| --- | --- |
| `bash scripts/theme/switch-mode.sh light` | `bash install.sh auto --light` |
| `bash scripts/theme/switch-mode.sh dark` | `bash install.sh auto --dark` |
| `bash uninstall.sh all` | `bash install.sh uninstall` |

`bash install.sh transparency on` / `bash install.sh transparency off`

## 社群與回饋

[Telegram](https://t.me/PretendWin11) · [GitHub Issues](https://github.com/YohakuSama/Windows-11-KDE-Theme/issues)

Telegram：快速回饋、安裝協助、交流與公告。GitHub Issues：正式錯誤回報與功能建議。

回報時附上發行版、Plasma 與主題版本、工作階段類型、重現步驟及截圖或記錄。

## 文件與授權

[Detailed installation & shortcuts](REFERENCE.md) · [Windows 11 fidelity](../../docs/WINDOWS11_FIDELITY.md) · [Style](../../docs/STYLE.md) · [Application styling](../../docs/APP_WINDOW_CHROME.md) · [Assets](../../docs/NATIVE_ASSETS.md) · [Contributing](../../docs/CONTRIBUTING.md) · [Packaging](../../docs/RELEASE.md) · [Quality ledger](../../docs/PROJECT_QUALITY_LEDGER.md)

由 Yohaku 維護的獨立社群專案，與 Microsoft 或 KDE 無隸屬關係。主題程式碼採 GPL-3.0，上游元件與隨附資源保留各自授權。 [LICENSE](../../LICENSE) · [ATTRIBUTION](../../ATTRIBUTION.md)
