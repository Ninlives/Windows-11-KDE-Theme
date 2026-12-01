<h1 align="center">Windows 11 Theme for KDE Plasma</h1>

<p align="center">KDE Plasma で Windows 11 26H2 のデスクトップ体験を再現。</p>

<p align="center">
  <a href="https://github.com/YohakuSama/Windows-11-KDE-Theme/releases"><img src="https://img.shields.io/github/v/release/YohakuSama/Windows-11-KDE-Theme?color=0078D4&style=flat-square" alt="Latest release" /></a>
  <a href="../../LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-blue?style=flat-square" alt="License: GPL-3.0" /></a>
  <a href="https://kde.org/plasma-desktop/"><img src="https://img.shields.io/badge/KDE%20Plasma-6.8-1D99F3?style=flat-square&logo=kde&logoColor=white" alt="KDE Plasma 6.8" /></a>
  <a href="https://github.com/YohakuSama/Windows-11-KDE-Theme/stargazers"><img src="https://img.shields.io/github/stars/YohakuSama/Windows-11-KDE-Theme?style=flat-square&logo=github" alt="GitHub Stars" /></a>
  <a href="https://t.me/PretendWin11"><img src="https://img.shields.io/badge/Telegram-Community-26A5E4?style=flat-square&logo=telegram&logoColor=white" alt="Telegram Community" /></a>
</p>

[English](../../README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [Русский](README.ru.md) · **日本語** · [한국어](README.ko.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md)

## スクリーンショット

| ライト | ダーク |
| :---: | :---: |
| ![デスクトップ · ライト](../../docs/screenshots/desktop-light.png) | ![デスクトップ · ダーク](../../docs/screenshots/desktop.png) |

<details>
<summary>その他のスクリーンショット</summary>

| ライト | ダーク |
| :---: | :---: |
| ![スタートメニュー · ライト](../../docs/screenshots/start-menu-light.png) | ![スタートメニュー · ダーク](../../docs/screenshots/start-menu.png) |
| ![検索 · ライト](../../docs/screenshots/search-light.png) | ![検索 · ダーク](../../docs/screenshots/search.png) |
| ![クイック設定 · ライト](../../docs/screenshots/quick-settings-light.png) | ![クイック設定 · ダーク](../../docs/screenshots/quick-settings.png) |
| ![通知 · ライト](../../docs/screenshots/notifications-calendar-light.png) | ![通知 · ダーク](../../docs/screenshots/notifications-calendar.png) |

</details>

## 機能

- スタートメニュー、検索、タスクバー、システムトレイ
- クイック設定、通知センター、カレンダー
- タスクビュー、ウィンドウ切り替え、ロック画面、デスクトップのコンテキストメニュー
- Mica と Acrylic、角丸、動的アクセントカラー
- ライト・ダークテーマ、アイコン、カーソル、フォント、システムサウンド
- 11 言語のインターフェース

## インストール

**動作環境:** KDE Plasma 6.8 · Wayland

NixOS · Arch Linux · Fedora · Ubuntu · Debian · KDE neon · openSUSE

[最新版](https://github.com/YohakuSama/Windows-11-KDE-Theme/releases/latest)をダウンロードして展開するか、リポジトリをクローンします。

```bash
git clone https://github.com/YohakuSama/Windows-11-KDE-Theme.git
cd Windows-11-KDE-Theme
```

プロジェクトディレクトリで一般ユーザーとして以下のコマンドを実行します。

| 操作 | NixOS | その他のディストリビューション |
| :--- | :--- | :--- |
| ライト | `bash install.sh auto --light` | `bash install.sh all --light` |
| ダーク | `bash install.sh auto --dark` | `bash install.sh all --dark` |
| アンインストール | `bash install.sh uninstall` | `bash uninstall.sh all` |

[利用ガイドとショートカット（英語）](REFERENCE.md)

## コミュニティ

[Telegram](https://t.me/PretendWin11) · [GitHub Issues](https://github.com/YohakuSama/Windows-11-KDE-Theme/issues)

## ドキュメント

[開発ドキュメント（英語）](../../docs/README.md)

テーマコードのライセンス： [GPL-3.0](../../LICENSE) · [第三者の著作権表示](../../ATTRIBUTION.md)
