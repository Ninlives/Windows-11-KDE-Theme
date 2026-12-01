# Windows 11 Theme for KDE Plasma

<p align="center">
  <a href="https://github.com/YohakuSama/Windows-11-KDE-Theme/releases"><img src="https://img.shields.io/github/v/release/YohakuSama/Windows-11-KDE-Theme?color=0078D4&style=flat-square" alt="Latest release" /></a>
  <a href="../../LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-blue?style=flat-square" alt="License: GPL-3.0" /></a>
  <a href="https://kde.org/plasma-desktop/"><img src="https://img.shields.io/badge/KDE%20Plasma-6.8-1D99F3?style=flat-square&logo=kde&logoColor=white" alt="KDE Plasma 6.8" /></a>
  <a href="https://github.com/YohakuSama/Windows-11-KDE-Theme/stargazers"><img src="https://img.shields.io/github/stars/YohakuSama/Windows-11-KDE-Theme?style=flat-square&logo=github" alt="GitHub Stars" /></a>
  <a href="https://t.me/PretendWin11"><img src="https://img.shields.io/badge/Telegram-Community-26A5E4?style=flat-square&logo=telegram&logoColor=white" alt="Telegram Community" /></a>
</p>

[English](../../README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [Русский](README.ru.md) · **日本語** · [한국어](README.ko.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md)

KDE Plasma 6 向けの Windows 11 26H2 デスクトップテーマ。ライト・ダークモードに対応。

## スクリーンショット

| ライト | ダーク |
| :---: | :---: |
| ![Desktop Light](../../docs/screenshots/desktop-light.png) | ![Desktop Dark](../../docs/screenshots/desktop.png) |
| ![Start Light](../../docs/screenshots/start-menu-light.png) | ![Start Dark](../../docs/screenshots/start-menu.png) |
| ![Search Light](../../docs/screenshots/search-light.png) | ![Search Dark](../../docs/screenshots/search.png) |
| ![Quick Settings Light](../../docs/screenshots/quick-settings-light.png) | ![Quick Settings Dark](../../docs/screenshots/quick-settings.png) |
| ![Notifications Light](../../docs/screenshots/notifications-calendar-light.png) | ![Notifications Dark](../../docs/screenshots/notifications-calendar.png) |

## 機能

- Windows 11 風のタスクバー、スタート、検索、システムトレイ、クイック設定、通知、カレンダー、ウィンドウ切替、ロック画面。
- GPU 合成の Mica と Acrylic、角丸、壁紙のアクセントカラー、アイコン、カーソル、フォント、サウンド。
- KDE 標準サービスと 11 言語の UI。

## 互換性

KDE Plasma 6.8 と Wayland を推奨します。NixOS、Arch Linux、Fedora、Ubuntu、Debian、KDE neon、openSUSE に対応します。主な検証環境は NixOS です。

旧バージョンの Plasma 6 や X11 では、一般的なディストリビューションで一部の機能のみ利用できます（`bash install.sh preview`）。

## インストール

[インストール用 ZIP](https://github.com/YohakuSama/Windows-11-KDE-Theme/releases/latest) をダウンロードして展開するか、以下のコマンドでリポジトリをクローンしてください。sudo や Windows ISO は不要です。

```bash
git clone https://github.com/YohakuSama/Windows-11-KDE-Theme.git
cd Windows-11-KDE-Theme
bash install.sh
```

| 一般的なディストリビューション | NixOS |
| --- | --- |
| `bash install.sh all --dark` | `bash install.sh auto --dark` |
| `bash install.sh all --light` | `bash install.sh auto --light` |

--dark または --light で初期外観を選択します。一般的なディストリビューションでは依存関係を自動導入します。バックアップから設定を復元できます。

## 外観と復元

| 一般的なディストリビューション | NixOS |
| --- | --- |
| `bash scripts/theme/switch-mode.sh light` | `bash install.sh auto --light` |
| `bash scripts/theme/switch-mode.sh dark` | `bash install.sh auto --dark` |
| `bash uninstall.sh all` | `bash install.sh uninstall` |

`bash install.sh transparency on` / `bash install.sh transparency off`

## コミュニティとサポート

[Telegram](https://t.me/PretendWin11) · [GitHub Issues](https://github.com/YohakuSama/Windows-11-KDE-Theme/issues)

Telegram：迅速なフィードバック、導入支援、交流、告知。GitHub Issues：バグ報告と機能提案。

ディストリビューション、Plasma とテーマのバージョン、セッション種別、再現手順、画像またはログを添えてください。

## ドキュメントとライセンス

[インストールとショートカット（英語）](REFERENCE.md) · [技術文書（英語）](../../docs/README.md)

メンテナー：Yohaku。テーマコードは GPL-3.0、第三者のコードと素材は各自のライセンスに従います。

[ライセンス](../../LICENSE) · [著作権表示](../../ATTRIBUTION.md)
