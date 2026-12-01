# Windows 11 Theme for KDE Plasma

<p align="center">
  <a href="https://github.com/YohakuSama/Windows-11-KDE-Theme/releases"><img src="https://img.shields.io/github/v/release/YohakuSama/Windows-11-KDE-Theme?color=0078D4&style=flat-square" alt="Latest release" /></a>
  <a href="../../LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-blue?style=flat-square" alt="License: GPL-3.0" /></a>
  <a href="https://kde.org/plasma-desktop/"><img src="https://img.shields.io/badge/KDE%20Plasma-6.8-1D99F3?style=flat-square&logo=kde&logoColor=white" alt="KDE Plasma 6.8" /></a>
  <a href="https://github.com/YohakuSama/Windows-11-KDE-Theme/stargazers"><img src="https://img.shields.io/github/stars/YohakuSama/Windows-11-KDE-Theme?style=flat-square&logo=github" alt="GitHub Stars" /></a>
  <a href="https://t.me/PretendWin11"><img src="https://img.shields.io/badge/Telegram-Community-26A5E4?style=flat-square&logo=telegram&logoColor=white" alt="Telegram Community" /></a>
</p>

[English](../../README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [Русский](README.ru.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · **Português (Brasil)** · [Italiano](README.it.md)

Uma experiência Windows 11 26H2 para KDE Plasma 6 com modos claro e escuro integrados.

## Capturas de tela

| Light | Dark |
| :---: | :---: |
| ![Desktop Light](../../docs/screenshots/desktop-light.png) | ![Desktop Dark](../../docs/screenshots/desktop.png) |
| ![Start Light](../../docs/screenshots/start-menu-light.png) | ![Start Dark](../../docs/screenshots/start-menu.png) |
| ![Search Light](../../docs/screenshots/search-light.png) | ![Search Dark](../../docs/screenshots/search.png) |
| ![Quick Settings Light](../../docs/screenshots/quick-settings-light.png) | ![Quick Settings Dark](../../docs/screenshots/quick-settings.png) |
| ![Notifications Light](../../docs/screenshots/notifications-calendar-light.png) | ![Notifications Dark](../../docs/screenshots/notifications-calendar.png) |

## Recursos

- Barra de tarefas, menu Iniciar, pesquisa, bandeja do sistema, configurações rápidas, notificações, calendário, alternância de janelas e bloqueio no estilo Windows 11.
- Materiais Mica e Acrylic compostos por GPU, cantos arredondados, cor de destaque dinâmica, ícones, cursores, fontes e sons.
- Serviços nativos do KDE e 11 idiomas de interface.

## Compatibilidade

A experiência completa tem como alvo Plasma 6.8 Wayland. NixOS é a plataforma de verificação do mantenedor. Arch, Fedora, Ubuntu/Debian, KDE neon e openSUSE compilam plugins localmente; a compatibilidade depende dos pacotes de desenvolvimento.

Plasma 6 anterior ou X11: prévia limitada no espaço do usuário em distribuições padrão. (`bash install.sh preview`).

## Instalação

Baixe e extraia o ZIP de Releases ou clone o repositório. Execute como usuário da sessão gráfica, sem sudo. Os recursos estão incluídos; não é necessária uma ISO do Windows. [Releases](https://github.com/YohakuSama/Windows-11-KDE-Theme/releases/latest)

```bash
git clone https://github.com/YohakuSama/Windows-11-KDE-Theme.git
cd Windows-11-KDE-Theme
bash install.sh
```

| Distribuições padrão | NixOS |
| --- | --- |
| `bash install.sh all --dark` | `bash install.sh auto --dark` |
| `bash install.sh all --light` | `bash install.sh auto --light` |

Escolha --dark ou --light. O instalador instala dependências nas distribuições padrão. Backups permitem restaurar configurações.

## Aparência e restauração

| Distribuições padrão | NixOS |
| --- | --- |
| `bash scripts/theme/switch-mode.sh light` | `bash install.sh auto --light` |
| `bash scripts/theme/switch-mode.sh dark` | `bash install.sh auto --dark` |
| `bash uninstall.sh all` | `bash install.sh uninstall` |

`bash install.sh transparency on` / `bash install.sh transparency off`

## Comunidade e suporte

[Telegram](https://t.me/PretendWin11) · [GitHub Issues](https://github.com/YohakuSama/Windows-11-KDE-Theme/issues)

Telegram: feedback rápido, ajuda, discussão e anúncios. GitHub Issues: relatos de erros e sugestões.

Inclua distribuição, versões do Plasma e tema, tipo de sessão, passos para reprodução e capturas ou logs.

## Documentação e licença

[Detailed installation & shortcuts](REFERENCE.md) · [Windows 11 fidelity](../../docs/WINDOWS11_FIDELITY.md) · [Style](../../docs/STYLE.md) · [Application styling](../../docs/APP_WINDOW_CHROME.md) · [Assets](../../docs/NATIVE_ASSETS.md) · [Contributing](../../docs/CONTRIBUTING.md) · [Packaging](../../docs/RELEASE.md) · [Quality ledger](../../docs/PROJECT_QUALITY_LEDGER.md)

Projeto independente mantido por Yohaku, sem vínculo com Microsoft ou KDE. Código do tema sob GPL-3.0; componentes e recursos mantêm suas licenças. [LICENSE](../../LICENSE) · [ATTRIBUTION](../../ATTRIBUTION.md)
