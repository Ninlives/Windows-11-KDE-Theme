# Windows 11 Theme for KDE Plasma

<p align="center">
  <a href="https://github.com/YohakuSama/Windows-11-KDE-Theme/releases"><img src="https://img.shields.io/badge/version-1.2.2-0078D4?style=flat-square" alt="Version 1.2.2" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-blue?style=flat-square" alt="License: GPL-3.0" /></a>
  <a href="https://kde.org/plasma-desktop/"><img src="https://img.shields.io/badge/KDE%20Plasma-6.8-1D99F3?style=flat-square&logo=kde&logoColor=white" alt="KDE Plasma 6.8" /></a>
  <a href="https://github.com/YohakuSama/Windows-11-KDE-Theme/stargazers"><img src="https://img.shields.io/github/stars/YohakuSama/Windows-11-KDE-Theme?style=flat-square&logo=github" alt="GitHub Stars" /></a>
</p>

<p align="center">
  <b>A Windows 11 26H2 desktop experience for KDE Plasma 6 — combining authentic Fluent visuals, GPU-composited materials, and integrated Light &amp; Dark modes with genuine KDE services.</b>
</p>

| Light Desktop | Dark Desktop |
| :---: | :---: |
| ![Light Desktop](docs/screenshots/desktop-light.png) | ![Dark Desktop](docs/screenshots/desktop.png) |

> **Independent Community Project**: `Windows 11 Theme for KDE Plasma` is not affiliated with, endorsed by, or sponsored by Microsoft or KDE e.V. Windows and Microsoft product marks remain the property of their respective owners.

---

## Showcase

| Surface | Light Mode | Dark Mode |
| :--- | :---: | :---: |
| **Start Menu** | ![Start Menu Light](docs/screenshots/start-menu-light.png) | ![Start Menu Dark](docs/screenshots/start-menu.png) |
| **Search (`Win+S`)** | ![Search Light](docs/screenshots/search-light.png) | ![Search Dark](docs/screenshots/search.png) |
| **Quick Settings (`Win+A`)** | ![Quick Settings Light](docs/screenshots/quick-settings-light.png) | ![Quick Settings Dark](docs/screenshots/quick-settings.png) |
| **Notifications & Calendar (`Win+N`)** | ![Notifications & Calendar Light](docs/screenshots/notifications-calendar-light.png) | ![Notifications & Calendar Dark](docs/screenshots/notifications-calendar.png) |

---

## Highlights

- **Windows 11 26H2 Visual & Interactive Fidelity**: Designed against Windows 11 26H2 (Build `26300.9974`) across the taskbar, Start Menu, Search, System Tray, Quick Settings, Notification Center, Calendar, Alt+Tab switcher, Snap Layouts / Snap Assist, Run dialog, desktop context menu, and lock screen.
- **Genuine KDE Backends**: Powered directly by native KDE Plasma, KWin, NetworkManager, BlueZ, PipeWire / PulseAudio, PowerDevil, MPRIS, Klipper, KRunner / Milou, and PAM (`kscreenlocker`) — with no background daemons, telemetry, or web promotions.
- **Native GPU Materials & Rounded Geometry**: Custom KWin 6 compositor effect delivering antialiased rounded corners, subtle surface/accent borders, elevation shadows, `Mica` titlebars, `Acrylic` taskbar and flyouts, and modal `Smoke` dimming on Wayland, with one-command fallback to solid surfaces.
- **Unified Global Theme & Dynamic Accent**: Registers a single **`Windows 11`** Global Theme in KDE System Settings with a Light/Dark split preview, instant Light/Dark mode switching without resetting panel layouts, automatic wallpaper accent extraction, and all 48 Windows 11 accent swatches.
- **Multilingual Localization**: Ships with English (`en`) plus 10 localized catalogs (`zh_CN`, `zh_TW`, `ja`, `ko`, `de`, `fr`, `es`, `ru`, `pt_BR`, `it`) aligned with Microsoft UI terminology.

---

## Compatibility & Verification Status

| Environment | Scope & Status |
| :--- | :--- |
| **KDE Plasma `6.8` (Wayland) on NixOS** | Primary development and maintainer verification target (`150%` fractional scaling on Wayland; see [docs/PROJECT_QUALITY_LEDGER.md](docs/PROJECT_QUALITY_LEDGER.md)). |
| **Arch Linux, Fedora, Ubuntu / Kubuntu / Debian / KDE neon, openSUSE** | Supported via `./install.sh` and automatic dependency installation (`pacman`, `dnf`, `apt-get`, `zypper`). Native C++ plugins compile locally against your installed Qt 6, KF6, Plasma 6, and KWin 6 headers; individual distributions are not claimed as independently desktop-certified. |
| **Earlier Plasma 6 Releases & X11** | `./install.sh preview` installs user-space themes, icons, and QML applets while keeping stock panel C++ plugins. Native C++ plugin builds require matching Plasma 6.8 / KWin 6.8 ABIs, and full compositor materials require Wayland. |

**Build prerequisites (conventional distributions)**: `git`, `python3` (`3.10+`), `cmake`, `extra-cmake-modules`, a C++20/23 compiler (`g++` or `clang++`), **Kvantum (Qt 6)**, and matching **Qt 6 / KF6 / Plasma 6 / KWin 6 / `libepoxy`** development packages.

---

## Installation — Standard Linux Distributions

Run the installer as your regular desktop user (**do not** run `./install.sh` itself with `sudo`; it prompts via `pkexec`/`sudo` only when installing missing system packages or plugin binaries):

```bash
git clone --recurse-submodules https://github.com/YohakuSama/Windows-11-KDE-Theme.git
cd Windows-11-KDE-Theme
./install.sh
```

Before modifying your desktop, `./install.sh` automatically snapshots your existing Plasma, KWin, shortcut, and appearance configuration so you can restore it later.

### Common CLI Commands (Arch, Fedora, Ubuntu / Debian, openSUSE)

```bash
# Non-interactive full installation (Dark or Light mode):
./install.sh all --dark
./install.sh all --light

# User-space visual preview (preserves your existing panel layout and stock C++ applets):
./install.sh preview --dark
./install.sh preview --light

# Switch between Light and Dark modes anytime without resetting panel pins:
./scripts/theme/switch-mode.sh dark
./scripts/theme/switch-mode.sh light

# Toggle Windows 11 Transparency effects (GPU Acrylic & Mica vs. solid surfaces):
./install.sh transparency on
./install.sh transparency off

# Upgrade after pulling updates:
git pull --recurse-submodules
./install.sh all --dark          # or --light, or update a single component: ./install.sh themes

# Inspect all individual component targets:
./install.sh --help
```

<details>
<summary><b>Manual Dependency Commands (Arch, Fedora, Ubuntu / Debian, openSUSE)</b></summary>

`./install.sh` installs these automatically on supported package managers. If you use a derivative distribution, install the corresponding packages manually first:

- **Arch Linux / EndeavourOS / Manjaro**
  ```bash
  sudo pacman -S --needed kvantum gcc cmake extra-cmake-modules qt6-base qt6-declarative \
    kpackage kconfig ki18n kcoreaddons kwindowsystem kio kiconthemes kitemmodels \
    kservice kxmlgui kglobalaccel kjobwidgets kcmutils knotifications \
    plasma-activities plasma-activities-stats libplasma plasma-workspace \
    libksysguard kwin libepoxy dbusmenu-qt6
  ```
- **Fedora KDE**
  ```bash
  sudo dnf install kvantum gcc-c++ cmake extra-cmake-modules \
    qt6-qtbase-devel qt6-qtbase-private-devel qt6-qtdeclarative-devel \
    kf6-kpackage-devel kf6-kconfig-devel kf6-ki18n-devel kf6-kcoreaddons-devel \
    kf6-kwindowsystem-devel kf6-kio-devel kf6-kiconthemes-devel kf6-kitemmodels-devel \
    kf6-kservice-devel kf6-kxmlgui-devel kf6-kglobalaccel-devel kf6-kjobwidgets-devel \
    kf6-kcmutils-devel kf6-knotifications-devel libplasma-devel plasma-workspace-devel \
    plasma-activities-devel plasma-activities-stats-devel libksysguard-devel \
    kwin-devel libepoxy-devel
  ```
- **Ubuntu / Kubuntu / Debian / KDE neon**
  ```bash
  sudo apt-get update && sudo apt-get install qt6-style-kvantum g++ cmake extra-cmake-modules \
    qt6-base-dev qt6-base-private-dev qt6-declarative-dev \
    libkf6package-dev libkf6config-dev libkf6i18n-dev libkf6coreaddons-dev \
    libkf6windowsystem-dev libkf6kio-dev libkf6iconthemes-dev libkf6itemmodels-dev \
    libkf6service-dev libkf6xmlgui-dev libkf6globalaccel-dev libkf6jobwidgets-dev \
    libkf6kcmutils-dev libkf6notifications-dev libplasma-dev plasma-workspace-dev \
    libplasmaactivities-dev libplasmaactivitiesstats-dev libksysguard-dev \
    kwin-dev libepoxy-dev
  ```
- **openSUSE Tumbleweed / Slowroll**
  ```bash
  sudo zypper install kvantum-manager libqt6-kvantum gcc-c++ cmake extra-cmake-modules \
    qt6-base-devel qt6-base-private-devel qt6-declarative-devel \
    kf6-kpackage-devel kf6-kconfig-devel kf6-ki18n-devel kf6-kcoreaddons-devel \
    kf6-kwindowsystem-devel kf6-kio-devel kf6-kiconthemes-devel kf6-kitemmodels-devel \
    kf6-kservice-devel kf6-kxmlgui-devel kf6-kglobalaccel-devel kf6-kjobwidgets-devel \
    kf6-kcmutils-devel kf6-knotifications-devel libplasma6-devel plasma6-workspace-devel \
    plasma6-activities-devel plasma6-activities-stats-devel libksysguard6-devel \
    kwin6-devel libepoxy-devel
  ```
</details>

### Uninstallation & Configuration Recovery (Standard Linux Distributions)

```bash
# Remove all installed components and prompt to restore your pre-install Plasma settings:
./uninstall.sh all

# List saved configuration snapshots or restore a snapshot directly:
./uninstall.sh --list-backups
./uninstall.sh --restore
./uninstall.sh --restore <BACKUP_ID>

# Show all single-component removal options:
./uninstall.sh --help
```

---

## Installation — NixOS & Home Manager

On NixOS, `./install.sh` automatically delegates to `install-nixos.sh` — a zero-`sudo`, reversible user-session workflow that compiles ABI-matched C++ plugins inside `/nix/store` against your active `pkgs.kdePackages` without modifying `/etc/nixos`. Declarative NixOS and Home Manager modules are also provided via `flake.nix`.

### Option A: Reversible User-Session Installer (No `sudo`)

Run inside an active Plasma 6 desktop session:

```bash
git clone --recurse-submodules https://github.com/YohakuSama/Windows-11-KDE-Theme.git
cd Windows-11-KDE-Theme
./install.sh
```

| Menu Choice | Action |
| :---: | :--- |
| `1` | **Backup & clean install**: Snapshots current Plasma/KWin settings, builds plugins in `/nix/store`, stages the `Windows 11` Global Theme, and configures the default taskbar |
| `2` | **Upgrade & install**: Incrementally rebuilds and hot-reloads updated components while preserving taskbar pins, wallpaper, and appearance mode |
| `3` | **Clean uninstall**: Removes all staged user-session files and restores your exact pre-install desktop state |

Non-interactive NixOS CLI commands:

```bash
./install.sh auto                      # Install if new, or incrementally upgrade existing setup
./install.sh auto --dark               # Install or upgrade in Dark mode
./install.sh auto --light              # Install or upgrade in Light mode
./install.sh auto --clean --dark       # Clean install & rebuild default taskbar (Dark)
./install.sh auto --clean --light      # Clean install & rebuild default taskbar (Light)
./install.sh upgrade                   # Incremental upgrade of an existing installation
./install.sh transparency on           # Enable GPU Acrylic & Mica materials (or 'off' / 'refresh')
./install.sh uninstall                 # Clean uninstall & restore original Plasma settings (same as ./uninstall.sh)
```

### Option B: Declarative Flake (`nixosModules` & `homeModules`)

> **Note on technical identifiers**: For backward compatibility across upgrades, declarative options and KPackage plugin IDs retain the internal `windowsModern` / `org.kde.windowsmodern.*` namespace while presenting **`Windows 11`** in the UI.

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    windows11-kde-theme = {
      url = "github:YohakuSama/Windows-11-KDE-Theme";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, home-manager, windows11-kde-theme, ... }: {
    nixosConfigurations.my-host = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        windows11-kde-theme.nixosModules.windows-modern
        {
          windowsModern = {
            enable = true;
            flavor = "dark";              # "dark" | "light"
            roundedCorners.enable = true;
            boot.plymouth.enable = false; # optional early-boot splash
            privateAssets = {
              enable = false;             # set true with a local unpacked 26H2 directory
              source = null;              # e.g. /etc/nixos/secrets/windows11-26h2
            };
          };
        }
        home-manager.nixosModules.home-manager
        {
          home-manager.sharedModules = [ windows11-kde-theme.homeModules.windows-modern ];
          home-manager.users.your-user.windowsModern = {
            enable = true;
            flavor = "dark";
            accent = "auto";              # "auto" (wallpaper) or hex e.g. "#0078D4"
            transparency.enable = true;
            roundedCorners.enable = true;
            showAccentOnTitleBarsAndBorders = false;
            showAccentOnStartAndTaskbar = false;
          };
        }
      ];
    };
  };
}
```

---

## Default Assets vs. Optional Local Windows 11 26H2 Import

This repository distributes **zero** proprietary Microsoft binaries, fonts, cursors, wallpapers, or audio files. Everything works out of the box with open-source assets, while users who own an authorized local **Windows 11 26H2 (Build `26300.9974`)** image can optionally import native assets on their own machine:

| Asset Category | Default Out-of-the-Box Install | With Local `26H2` Import (`./26H2` or `WM_26H2_SOURCE`) |
| :--- | :--- | :--- |
| **System & App Icons** | Bundled open-source Fluent SVG icon pack + public-domain Store marks (see [ATTRIBUTION.md](ATTRIBUTION.md)) | Adds exact `SegoeIcons.ttf` & `Sysbatt.ttf` dual-layer status glyphs, boxed CJK IME indicators, and battery artwork |
| **Cursors** | `Bibata-Modern-Ice` (GPL-3.0) | Multi-DPI `Windows-Modern-26H2` XCursor theme converted from `Windows/Cursors/*.cur/*.ani` |
| **Wallpapers** | Open fallback Light & Dark wallpapers | Official `img0.jpg` (Light), `img19.jpg` (Dark), and `img100.jpg` (Lock Screen) |
| **System Sounds** | Existing KDE sound scheme retained | `48 kHz` **Windows 11 Light** & **Windows 11 Dark** event sound themes + startup sound |
| **Typography** | Existing KDE system fonts retained (or open `Selawik` via `./install.sh fonts`) | `Segoe UI`, `Segoe UI Variable`, `Cascadia Mono`, and `Consolas` (on NixOS automatically; on standard distros via `./install.sh fonts`) |

To enable local import, place or symlink the extracted directory at `./26H2/` (containing `Windows/`), or pass `WM_26H2_SOURCE`:

```bash
# Standard Linux distributions:
WM_26H2_SOURCE=/path/to/26H2 ./install.sh all --dark
WM_26H2_SOURCE=/path/to/26H2 ./install.sh fonts   # optional UI & terminal font import

# NixOS:
WM_26H2_SOURCE=/path/to/26H2 ./install.sh auto
```

---

## Keyboard Shortcuts

Installed by `all` / NixOS setup (`./install.sh shortcuts`), with automatic backup and restoration of previous KDE bindings:

| Shortcut | Action |
| :--- | :--- |
| `Win` (`Meta`) | Open / close Start Menu |
| `Win + S` | Open / close Search |
| `Win + A` | Open / close Quick Settings |
| `Win + N` | Open / close Notification Center & Calendar |
| `Win + V` | Open Clipboard History & Emoji Picker |
| `Win + R` | Open Run dialog |
| `Win + L` | Lock session (`kscreenlocker` with Network, Accessibility & Power flyouts) |
| `Win + Tab` / `Alt + Tab` | Task View (`KWin Overview`) / Windows 11 window switcher |
| `Win + Up / Down` | Snap / maximize / restore / minimize active window |
| `Win + D` / `Win + M` | Show Desktop / Minimize all windows |
| `Ctrl + Shift + Esc` | Open Task Manager (`KDE System Monitor`) |
| `PrtSc` / `Win + Shift + S` | Region screenshot (`Spectacle`) |

---

## Technical Documentation

Detailed design parameters, compositor shader architecture, asset provenance, and engineering records are maintained in `docs/`:

- [docs/WINDOWS11_FIDELITY.md](docs/WINDOWS11_FIDELITY.md) — Windows 11 26H2 layout metrics, material specifications, and host boundaries
- [docs/STYLE.md](docs/STYLE.md) — Visual tokens, palette roles, and component styling conventions
- [docs/APP_WINDOW_CHROME.md](docs/APP_WINDOW_CHROME.md) — Qt/Kvantum application styling, optional Dolphin/Konsole/Firefox chrome, and CSD/SSD boundaries
- [docs/NATIVE_ASSETS.md](docs/NATIVE_ASSETS.md) & [docs/CURSORS.md](docs/CURSORS.md) — Local Windows 11 26H2 resource and cursor import pipelines
- [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md) & [docs/RELEASE.md](docs/RELEASE.md) — Modular source layout, static verification, and release packaging (`./scripts/package.sh`)
- [docs/PROJECT_QUALITY_LEDGER.md](docs/PROJECT_QUALITY_LEDGER.md) — Task ledger and verification tracking

---

## Credits & License

Maintained by **Yohaku** and released under the **GNU General Public License v3.0 (GPL-3.0)**, with individual KDE Plasma / Kirigami-derived components under **GPL-2.0-or-later** and open-source Fluent icon assets under **MIT** as indicated by file-level SPDX headers.

Upstream projects and artwork contributors:
- `KDE-Windows-Modern` (Jeysef — historical ancestor foundation)
- [`Win11OS-kde`](https://github.com/yeyushengfan258/Win11OS-kde) (yeyushengfan258)
- [`KDE-Rounded-Corners`](https://github.com/matinlotfali/KDE-Rounded-Corners) (Matin Lotfaliei)
- [`Eleven-icon-theme`](https://github.com/mjkim0727/Eleven-icon-theme) (mjkim0727)
- [`Fluent-icon-theme`](https://github.com/vinceliuice/Fluent-icon-theme) & [`Fluent-kde`](https://github.com/vinceliuice/Fluent-kde) (vinceliuice)
- [`menu-11-next`](https://github.com/Eisteed/menu-11-next) (Eisteed)
- [`Win7 Show Desktop`](https://store.kde.org/p/1012297) (Chris Holland / Zren)
- [`KDE Plasma`](https://kde.org/plasma-desktop/) (KDE e.V.)

See [AUTHORS](AUTHORS), [ATTRIBUTION.md](ATTRIBUTION.md), [docs/UPSTREAM.md](docs/UPSTREAM.md), and [LICENSE](LICENSE) for complete provenance and license texts.
