# Windows 11 Theme for KDE Plasma

<p align="center">
  <a href="https://github.com/YohakuSama/Windows-11-KDE-Theme/releases"><img src="https://img.shields.io/github/v/release/YohakuSama/Windows-11-KDE-Theme?color=0078D4&style=flat-square" alt="Latest release" /></a>
  <a href="../../LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-blue?style=flat-square" alt="License: GPL-3.0" /></a>
  <a href="https://kde.org/plasma-desktop/"><img src="https://img.shields.io/badge/KDE%20Plasma-6.8-1D99F3?style=flat-square&logo=kde&logoColor=white" alt="KDE Plasma 6.8" /></a>
  <a href="https://github.com/YohakuSama/Windows-11-KDE-Theme/stargazers"><img src="https://img.shields.io/github/stars/YohakuSama/Windows-11-KDE-Theme?style=flat-square&logo=github" alt="GitHub Stars" /></a>
  <a href="https://t.me/PretendWin11"><img src="https://img.shields.io/badge/Telegram-Community-26A5E4?style=flat-square&logo=telegram&logoColor=white" alt="Telegram Community" /></a>
</p>

[English](../../README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [Русский](README.ru.md) · [日本語](README.ja.md) · **한국어** · [Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md)

KDE Plasma 6용 Windows 11 26H2 데스크톱 테마로 밝은 모드와 어두운 모드를 지원합니다.

## 스크린샷

| Light | Dark |
| :---: | :---: |
| ![Desktop Light](../../docs/screenshots/desktop-light.png) | ![Desktop Dark](../../docs/screenshots/desktop.png) |
| ![Start Light](../../docs/screenshots/start-menu-light.png) | ![Start Dark](../../docs/screenshots/start-menu.png) |
| ![Search Light](../../docs/screenshots/search-light.png) | ![Search Dark](../../docs/screenshots/search.png) |
| ![Quick Settings Light](../../docs/screenshots/quick-settings-light.png) | ![Quick Settings Dark](../../docs/screenshots/quick-settings.png) |
| ![Notifications Light](../../docs/screenshots/notifications-calendar-light.png) | ![Notifications Dark](../../docs/screenshots/notifications-calendar.png) |

## 기능

- Windows 11 스타일 작업 표시줄, 시작 메뉴, 검색, 시스템 트레이, 빠른 설정, 알림, 달력, 창 전환 및 잠금 화면.
- GPU 합성 Mica 및 Acrylic, 둥근 모서리, 배경 화면 강조색, 아이콘, 커서, 글꼴 및 시스템 소리.
- KDE 기본 서비스 및 11개 인터페이스 언어.

## 호환성

전체 기능은 Plasma 6.8 Wayland를 대상으로 합니다. NixOS는 유지 관리자의 검증 환경입니다. Arch, Fedora, Ubuntu/Debian, KDE neon 및 openSUSE는 플러그인을 로컬에서 빌드하며 개발 패키지에 따라 호환성이 달라집니다.

이전 Plasma 6 또는 X11: 일반 배포판에서 제한된 사용자 공간 미리 보기. (`bash install.sh preview`).

## 설치

Releases에서 ZIP을 내려받아 압축을 풀거나 저장소를 복제합니다. sudo 없이 데스크톱 사용자로 실행합니다. 리소스가 포함되어 Windows ISO가 필요하지 않습니다. [Releases](https://github.com/YohakuSama/Windows-11-KDE-Theme/releases/latest)

```bash
git clone https://github.com/YohakuSama/Windows-11-KDE-Theme.git
cd Windows-11-KDE-Theme
bash install.sh
```

| 일반 배포판 | NixOS |
| --- | --- |
| `bash install.sh all --dark` | `bash install.sh auto --dark` |
| `bash install.sh all --light` | `bash install.sh auto --light` |

--dark 또는 --light로 초기 모드를 선택합니다. 일반 배포판에서는 설치 프로그램이 의존성을 설치합니다. 백업으로 설정을 복원합니다.

## 외관 및 복원

| 일반 배포판 | NixOS |
| --- | --- |
| `bash scripts/theme/switch-mode.sh light` | `bash install.sh auto --light` |
| `bash scripts/theme/switch-mode.sh dark` | `bash install.sh auto --dark` |
| `bash uninstall.sh all` | `bash install.sh uninstall` |

`bash install.sh transparency on` / `bash install.sh transparency off`

## 커뮤니티 및 지원

[Telegram](https://t.me/PretendWin11) · [GitHub Issues](https://github.com/YohakuSama/Windows-11-KDE-Theme/issues)

Telegram: 빠른 피드백, 설치 지원, 토론 및 공지. GitHub Issues: 버그 보고 및 기능 제안.

배포판, Plasma 및 테마 버전, 세션 유형, 재현 단계, 스크린샷 또는 로그를 첨부하세요.

## 문서 및 라이선스

[Detailed installation & shortcuts](REFERENCE.md) · [Windows 11 fidelity](../../docs/WINDOWS11_FIDELITY.md) · [Style](../../docs/STYLE.md) · [Application styling](../../docs/APP_WINDOW_CHROME.md) · [Assets](../../docs/NATIVE_ASSETS.md) · [Contributing](../../docs/CONTRIBUTING.md) · [Packaging](../../docs/RELEASE.md) · [Quality ledger](../../docs/PROJECT_QUALITY_LEDGER.md)

Yohaku가 관리하는 독립 프로젝트이며 Microsoft 또는 KDE와 관련이 없습니다. 테마 코드는 GPL-3.0이며 각 구성 요소와 리소스는 개별 라이선스를 유지합니다. [LICENSE](../../LICENSE) · [ATTRIBUTION](../../ATTRIBUTION.md)
