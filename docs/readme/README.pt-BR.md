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

| Claro | Escuro |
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

## Requisitos do sistema

Recomendamos KDE Plasma 6.8 com Wayland. O instalador é destinado a NixOS, Arch Linux, Fedora, Ubuntu/Debian, KDE neon e openSUSE. NixOS é o ambiente verificado pelo mantenedor; as demais distribuições exigem pacotes de desenvolvimento compatíveis.

Em versões anteriores do Plasma 6 ou X11, fora do NixOS, há uma prévia limitada: `bash install.sh preview`.

## Instalação

Baixe e extraia o [ZIP da versão](https://github.com/YohakuSama/Windows-11-KDE-Theme/releases/latest) ou clone o repositório:

```bash
git clone https://github.com/YohakuSama/Windows-11-KDE-Theme.git
cd Windows-11-KDE-Theme
```

No diretório extraído ou clonado, execute o instalador sem sudo:

```bash
bash install.sh
```

O menu de instalação permite escolher o modo. Os recursos estão incluídos; não é necessária uma ISO do Windows.

| Ação | Distribuições padrão | NixOS |
| --- | --- | --- |
| Instalar ou atualizar (escuro) | `bash install.sh all --dark` | `bash install.sh auto --dark` |
| Instalar ou atualizar (claro) | `bash install.sh all --light` | `bash install.sh auto --light` |
| Desinstalar | `bash uninstall.sh all` | `bash install.sh uninstall` |

## Comunidade e suporte

[Telegram](https://t.me/PretendWin11) para conversas e feedback rápido; [GitHub Issues](https://github.com/YohakuSama/Windows-11-KDE-Theme/issues) para relatos de erros e sugestões.

Inclua distribuição, versões do Plasma e tema, tipo de sessão, passos para reprodução e capturas ou logs.

## Documentação e licença

[Instalação e atalhos (EN)](REFERENCE.md) · [Documentação técnica (EN)](../../docs/README.md)

Mantido por Yohaku. Código do tema: GPL-3.0. Código e recursos de terceiros mantêm suas licenças.

[Licença](../../LICENSE) · [Atribuições](../../ATTRIBUTION.md)
