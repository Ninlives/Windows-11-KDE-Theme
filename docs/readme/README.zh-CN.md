# Windows 11 Theme for KDE Plasma

<p align="center">
  <a href="https://github.com/YohakuSama/Windows-11-KDE-Theme/releases"><img src="https://img.shields.io/github/v/release/YohakuSama/Windows-11-KDE-Theme?color=0078D4&style=flat-square" alt="Latest release" /></a>
  <a href="../../LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-blue?style=flat-square" alt="License: GPL-3.0" /></a>
  <a href="https://kde.org/plasma-desktop/"><img src="https://img.shields.io/badge/KDE%20Plasma-6.8-1D99F3?style=flat-square&logo=kde&logoColor=white" alt="KDE Plasma 6.8" /></a>
  <a href="https://github.com/YohakuSama/Windows-11-KDE-Theme/stargazers"><img src="https://img.shields.io/github/stars/YohakuSama/Windows-11-KDE-Theme?style=flat-square&logo=github" alt="GitHub Stars" /></a>
  <a href="https://t.me/PretendWin11"><img src="https://img.shields.io/badge/Telegram-Community-26A5E4?style=flat-square&logo=telegram&logoColor=white" alt="Telegram Community" /></a>
</p>

[English](../../README.md) · **简体中文** · [繁體中文](README.zh-TW.md) · [Русский](README.ru.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md)

为 KDE Plasma 6 打造的 Windows 11 26H2 主题，内置浅色和深色模式。

## 效果展示

| 浅色 | 深色 |
| :---: | :---: |
| ![Desktop Light](../../docs/screenshots/desktop-light.png) | ![Desktop Dark](../../docs/screenshots/desktop.png) |
| ![Start Light](../../docs/screenshots/start-menu-light.png) | ![Start Dark](../../docs/screenshots/start-menu.png) |
| ![Search Light](../../docs/screenshots/search-light.png) | ![Search Dark](../../docs/screenshots/search.png) |
| ![Quick Settings Light](../../docs/screenshots/quick-settings-light.png) | ![Quick Settings Dark](../../docs/screenshots/quick-settings.png) |
| ![Notifications Light](../../docs/screenshots/notifications-calendar-light.png) | ![Notifications Dark](../../docs/screenshots/notifications-calendar.png) |

## 核心功能

- Windows 11 风格任务栏、开始菜单、搜索、系统托盘、快速设置、通知、日历、窗口切换和锁屏。
- 支持 GPU 渲染的云母（Mica）和亚克力（Acrylic）材质、圆角、壁纸动态取色、图标、光标、字体及提示音。
- 使用 KDE 原生服务，支持 11 种界面语言。

## 系统要求

推荐使用 KDE Plasma 6.8 和 Wayland。安装脚本适用于 NixOS、Arch Linux、Fedora、Ubuntu、Debian、KDE neon 和 openSUSE。目前仅 NixOS 经过维护者实机验证，其他发行版需安装匹配版本的开发依赖。

非 NixOS 的旧版 Plasma 6 或 X11 用户若只想体验部分主题功能，请运行 `bash install.sh preview`。

## 安装

下载并解压[正式版安装包](https://github.com/YohakuSama/Windows-11-KDE-Theme/releases/latest)，或克隆仓库：

```bash
git clone https://github.com/YohakuSama/Windows-11-KDE-Theme.git
cd Windows-11-KDE-Theme
```

在解压后的目录或仓库目录打开终端，以普通用户身份运行安装脚本：

```bash
bash install.sh
```

安装菜单支持选择深浅色模式。主题资源随安装包提供，无需 Windows 镜像。请勿使用 sudo 运行安装脚本。

| 操作 | 常规发行版 | NixOS |
| --- | --- | --- |
| 安装或升级（深色） | `bash install.sh all --dark` | `bash install.sh auto --dark` |
| 安装或升级（浅色） | `bash install.sh all --light` | `bash install.sh auto --light` |
| 卸载 | `bash uninstall.sh all` | `bash install.sh uninstall` |

## 社区与反馈

[Telegram 群组](https://t.me/PretendWin11)用于交流、安装求助与快速反馈，[GitHub Issues](https://github.com/YohakuSama/Windows-11-KDE-Theme/issues)用于提交问题和功能建议。

反馈时附上发行版、Plasma 和主题版本、会话类型、复现步骤及截图或日志。

## 文档与许可证

[详细安装与快捷键（英文）](REFERENCE.md) · [技术文档（英文）](../../docs/README.md)

项目由 Yohaku 维护。主题代码采用 GPL-3.0，第三方代码和资源遵循各自的许可证。

[许可证](../../LICENSE) · [版权归属](../../ATTRIBUTION.md)
