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

| 밝게 | 어둡게 |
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

## 시스템 요구 사항

KDE Plasma 6.8과 Wayland를 권장합니다. 설치 프로그램은 NixOS, Arch Linux, Fedora, Ubuntu/Debian, KDE neon, openSUSE를 대상으로 합니다. 관리자가 실기기에서 검증한 환경은 NixOS이며, 다른 배포판에는 호환되는 개발 패키지가 필요합니다.

NixOS 이외의 이전 Plasma 6 또는 X11 환경에서는 `bash install.sh preview`로 일부 기능을 사용해 볼 수 있습니다.

## 설치

[릴리스 ZIP](https://github.com/YohakuSama/Windows-11-KDE-Theme/releases/latest)을 내려받아 압축을 풀거나 저장소를 복제합니다.

```bash
git clone https://github.com/YohakuSama/Windows-11-KDE-Theme.git
cd Windows-11-KDE-Theme
```

압축을 푼 디렉터리 또는 저장소에서 sudo 없이 일반 사용자로 실행합니다.

```bash
bash install.sh
```

설치 메뉴에서 모드를 선택합니다. 테마 리소스가 포함되어 Windows ISO가 필요하지 않습니다.

| 작업 | 일반 배포판 | NixOS |
| --- | --- | --- |
| 설치 또는 업데이트 (어둡게) | `bash install.sh all --dark` | `bash install.sh auto --dark` |
| 설치 또는 업데이트 (밝게) | `bash install.sh all --light` | `bash install.sh auto --light` |
| 제거 | `bash uninstall.sh all` | `bash install.sh uninstall` |

## 커뮤니티 및 지원

[Telegram](https://t.me/PretendWin11)에서 질문과 피드백을, [GitHub Issues](https://github.com/YohakuSama/Windows-11-KDE-Theme/issues)에서 버그 보고와 기능 제안을 받습니다.

배포판, Plasma 및 테마 버전, 세션 유형, 재현 단계, 스크린샷 또는 로그를 첨부하세요.

## 문서 및 라이선스

[설치 및 단축키 (영어)](REFERENCE.md) · [기술 문서 (영어)](../../docs/README.md)

관리자: Yohaku. 테마 코드는 GPL-3.0이며 외부 코드와 리소스는 각 라이선스를 따릅니다.

[라이선스](../../LICENSE) · [저작권 표시](../../ATTRIBUTION.md)
