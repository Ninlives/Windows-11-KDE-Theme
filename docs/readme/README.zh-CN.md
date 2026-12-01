# Windows 11 Theme for KDE Plasma

<p align="center">
  <a href="https://github.com/YohakuSama/Windows-11-KDE-Theme/releases"><img src="https://img.shields.io/github/v/release/YohakuSama/Windows-11-KDE-Theme?color=0078D4&style=flat-square" alt="Latest release" /></a>
  <a href="../../LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-blue?style=flat-square" alt="License: GPL-3.0" /></a>
  <a href="https://kde.org/plasma-desktop/"><img src="https://img.shields.io/badge/KDE%20Plasma-6.8-1D99F3?style=flat-square&logo=kde&logoColor=white" alt="KDE Plasma 6.8" /></a>
  <a href="https://github.com/YohakuSama/Windows-11-KDE-Theme/stargazers"><img src="https://img.shields.io/github/stars/YohakuSama/Windows-11-KDE-Theme?style=flat-square&logo=github" alt="GitHub Stars" /></a>
  <a href="https://t.me/PretendWin11"><img src="https://img.shields.io/badge/Telegram-Community-26A5E4?style=flat-square&logo=telegram&logoColor=white" alt="Telegram Community" /></a>
</p>

[English](../../README.md) · **简体中文** · [繁體中文](README.zh-TW.md) · [Русский](README.ru.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md)

面向 KDE Plasma 6 的 Windows 11 26H2 桌面主题，统一支持深色与浅色模式。

## 效果展示

| Light | Dark |
| :---: | :---: |
| ![Desktop Light](../../docs/screenshots/desktop-light.png) | ![Desktop Dark](../../docs/screenshots/desktop.png) |
| ![Start Light](../../docs/screenshots/start-menu-light.png) | ![Start Dark](../../docs/screenshots/start-menu.png) |
| ![Search Light](../../docs/screenshots/search-light.png) | ![Search Dark](../../docs/screenshots/search.png) |
| ![Quick Settings Light](../../docs/screenshots/quick-settings-light.png) | ![Quick Settings Dark](../../docs/screenshots/quick-settings.png) |
| ![Notifications Light](../../docs/screenshots/notifications-calendar-light.png) | ![Notifications Dark](../../docs/screenshots/notifications-calendar.png) |

## 核心功能

- Windows 11 风格任务栏、开始菜单、搜索、系统托盘、快速设置、通知、日历、窗口切换和锁屏。
- GPU 合成的 Mica 云母与 Acrylic 亚克力材质、圆角、壁纸动态取色、图标、光标、字体及提示音。
- 使用 KDE 原生服务，支持 11 种界面语言。

## 系统兼容性

推荐使用 KDE Plasma 6.8 和 Wayland。支持 NixOS、Arch Linux、Fedora、Ubuntu、Debian、KDE neon 和 openSUSE。目前主要在 NixOS 上进行实机验证。

旧版 Plasma 6 和 X11 环境在常规发行版上仅提供部分主题功能。 (`bash install.sh preview`).

## 安装

从 [GitHub Releases](https://github.com/YohakuSama/Windows-11-KDE-Theme/releases/latest) 下载完整安装包，解压后运行安装脚本。也支持按下方命令克隆仓库安装。安装包已包含所需主题资源，无需准备 Windows 镜像。请勿使用 sudo 运行安装脚本。

```bash
git clone https://github.com/YohakuSama/Windows-11-KDE-Theme.git
cd Windows-11-KDE-Theme
bash install.sh
```

| 常规发行版 | NixOS |
| --- | --- |
| `bash install.sh all --dark` | `bash install.sh auto --dark` |
| `bash install.sh all --light` | `bash install.sh auto --light` |

使用 --dark 或 --light 选择初始外观。常规发行版由安装器安装依赖。备份用于恢复原有设置。

## 外观切换与恢复

| 常规发行版 | NixOS |
| --- | --- |
| `bash scripts/theme/switch-mode.sh light` | `bash install.sh auto --light` |
| `bash scripts/theme/switch-mode.sh dark` | `bash install.sh auto --dark` |
| `bash uninstall.sh all` | `bash install.sh uninstall` |

`bash install.sh transparency on` / `bash install.sh transparency off`

## 社区与反馈

[Telegram](https://t.me/PretendWin11) · [GitHub Issues](https://github.com/YohakuSama/Windows-11-KDE-Theme/issues)

Telegram：快速反馈、安装求助、交流和公告。GitHub Issues：正式 Bug 报告和功能建议。

反馈时附上发行版、Plasma 和主题版本、会话类型、复现步骤及截图或日志。

## 文档与许可证

[Detailed installation & shortcuts](REFERENCE.md) · [Windows 11 fidelity](../../docs/WINDOWS11_FIDELITY.md) · [Style](../../docs/STYLE.md) · [Application styling](../../docs/APP_WINDOW_CHROME.md) · [Assets](../../docs/NATIVE_ASSETS.md) · [Contributing](../../docs/CONTRIBUTING.md) · [Packaging](../../docs/RELEASE.md) · [Quality ledger](../../docs/PROJECT_QUALITY_LEDGER.md)

由 Yohaku 维护的独立社区项目，与 Microsoft 或 KDE 无隶属关系。主题代码采用 GPL-3.0，上游组件与随附资源保留各自许可证。 [LICENSE](../../LICENSE) · [ATTRIBUTION](../../ATTRIBUTION.md)
