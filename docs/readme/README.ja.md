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

## 動作環境

KDE Plasma 6.8 と Wayland を推奨します。インストーラーは NixOS、Arch Linux、Fedora、Ubuntu/Debian、KDE neon、openSUSE 向けです。メンテナーによる実機確認は NixOS で行っており、その他の環境では対応する開発パッケージが必要です。

NixOS 以外の旧版 Plasma 6 や X11 では `bash install.sh preview` で一部の機能を試せます。

## インストール

[リリース ZIP](https://github.com/YohakuSama/Windows-11-KDE-Theme/releases/latest) をダウンロードして展開するか、リポジトリをクローンします。

```bash
git clone https://github.com/YohakuSama/Windows-11-KDE-Theme.git
cd Windows-11-KDE-Theme
```

展開先またはリポジトリのディレクトリで、sudo を使わずに実行します。

```bash
bash install.sh
```

インストールメニューで外観を選べます。テーマ素材は同梱されており、Windows ISO は不要です。

| 操作 | 一般的なディストリビューション | NixOS |
| --- | --- | --- |
| インストール・更新（ダーク） | `bash install.sh all --dark` | `bash install.sh auto --dark` |
| インストール・更新（ライト） | `bash install.sh all --light` | `bash install.sh auto --light` |
| アンインストール | `bash uninstall.sh all` | `bash install.sh uninstall` |

## コミュニティとサポート

[Telegram](https://t.me/PretendWin11) で交流・質問・フィードバックを受け付けます。不具合報告や機能提案は [GitHub Issues](https://github.com/YohakuSama/Windows-11-KDE-Theme/issues) へ。

ディストリビューション、Plasma とテーマのバージョン、セッション種別、再現手順、画像またはログを添えてください。

## ドキュメントとライセンス

[インストールとショートカット（英語）](REFERENCE.md) · [技術文書（英語）](../../docs/README.md)

メンテナー：Yohaku。テーマコードは GPL-3.0、第三者のコードと素材は各自のライセンスに従います。

[ライセンス](../../LICENSE) · [著作権表示](../../ATTRIBUTION.md)
