# Windows 11 Theme for KDE Plasma

<p align="center">
  <img src="docs/screenshots/desktop.png" alt="Windows 11 Theme for KDE Plasma — Desktop Overview" width="100%" />
</p>

A complete, high-fidelity **Windows 11 26H2** desktop experience for **KDE Plasma 6**, integrating **Light** and **Dark** appearance modes into a single `Windows 11` Global Theme while preserving genuine KDE services, KWin Wayland compositing, and native system backends.

- **Global Theme Name**: `Windows 11` (integrated Light & Dark modes)
- **Target Platform**: KDE Plasma 6.8 on GNU/Linux (Wayland for the complete native desktop). Earlier Plasma 6 releases and X11 have component-specific limitations.
- **Design Baseline**: Windows 11 26H2 (Build `26300.9974`)
- **Installer Targets**: Arch Linux, Fedora, Ubuntu / Kubuntu / Debian / KDE neon, openSUSE, NixOS, and other compatible Plasma 6 distributions. Native plugins require matching Qt, KF6, Plasma and KWin packages.
- **License**: GPL-3.0 (see [Credits & License](#credits--license))

This is an independent community theme, not an official Microsoft or KDE product. Windows and Microsoft product marks remain the property of their respective owners.

**Desktop acceptance:** the maintainer reported all 94 project acceptance items passing on the November 30, 2026 baseline. Other distributions use the same installer architecture, but are not claimed as independently desktop-tested; see [the quality ledger](docs/PROJECT_QUALITY_LEDGER.md).

---

## Showcase

| Start Menu | Search (`Win+S`) |
| :---: | :---: |
| ![Start Menu](docs/screenshots/start-menu.png) | ![Search](docs/screenshots/search.png) |
| **Quick Settings (`Win+A`)** | **Notification Center & Calendar (`Win+N`)** |
| ![Quick Settings](docs/screenshots/quick-settings.png) | ![Notification Center & Calendar](docs/screenshots/notifications-calendar.png) |

---

## Features

- **Taskbar & Shell Applets**
  - Left-aligned `48` DIP Windows 11 26H2 taskbar with `TaskbarThemeLight` / `TaskbarThemeDark` button tokens, multi-window stacked backdrops, animated running indicators, window hover previews, and `294` DIP Jump Lists.
  - Authentic `Start` button press/rebound and four-pane clockwise wave animation, `642×750` Start Menu (Pinned grid, Recommended items, All Apps category folders & A–Z letter index, separated Account & Power menus), `774×750` integrated Search flyout, dual-tone Task View (`Win+Tab`), and Show Desktop corner sliver.
- **System Tray & Quick Settings (`Win+A`)**
  - DPI-calibrated system tray icons (`Wi-Fi`, `Volume`, `Battery`, `IME`, `Notification Bell`, and `Show Hidden Icons` overflow grid) optically balanced for KDE Kirigami/Qt rendering across `100%–200%` display scaling.
  - Native Windows 11 Quick Settings (`376` DIP paged tile grid, Wi-Fi & Bluetooth detail subpages, per-app Volume Mixer, Power Mode & Battery details, MPRIS media card, Dark Mode & Transparency toggles), Clipboard History & Emoji Picker (`Win+V`), and Run dialog (`Win+R`).
- **Notification Center, Live Toasts & Calendar (`Win+N`)**
  - Windows 11 26H2 Notification Center with per-application group headers, independent group & per-card `···` / `×` hover actions, high-priority sender sorting, Do Not Disturb, and custom `8` DIP rounded Acrylic desktop Toasts.
  - Collapsible Calendar flyout with month/year/decade views, regional Lunar Calendar / 24 Solar Terms support (`zh_CN` / `zh_TW`), and Focus Session controls.
- **Native GPU Materials, Rounded Corners & Window Management**
  - Custom KWin 6 compositor `OffscreenEffect` (`kwin_effect_windowsmodern_corners`) delivering antialiased `8` DIP / `4` DIP SDF rounded corners, `1` DIP surface/accent borders, and analytical elevation shadows across SSD, CSD, frameless windows, and context menus (automatically squaring on maximize/fullscreen/tile with zero scanout penalty).
  - DirectComposition-matched perceptual-sRGB `LuminosityBlend` + `TintOpacity` + `2%` monochrome grain `Acrylic` on taskbar, flyouts, menus, and Toasts, wallpaper-derived titlebar `Mica`, modal `Smoke` dimming, Windows 11 `Alt+Tab` switcher, `Snap Layouts` & `Snap Assist`, and native C++ Desktop Right-Click Context Menu.
- **Single Global Theme with Dynamic Accent & Dual Modes**
  - Registers one unified **`Windows 11`** global theme supporting one-click **Light / Dark** switching without resetting panel pins or layouts.
  - Automatic wallpaper accent extraction (`uxtheme.dll` CIELAB / rational HSL + ICC forward CLUT transforms) and all 48 official Windows 11 color swatches.
- **Multilingual & Optional Local 26H2 Asset Import**
  - Ships clean open-source Fluent icons, `Bibata-Modern-Ice` cursors, and translations for 11 languages (`en`, `zh_CN`, `zh_TW`, `ja`, `ko`, `de`, `fr`, `es`, `ru`, `pt_BR`, `it`) out of the box.
  - Optional local importer extracts `SegoeIcons.ttf`, `Sysbatt.ttf`, multi-DPI `Windows-Modern-26H2` cursors, `Segoe UI` / `Cascadia Mono`, and `48 kHz` Light/Dark system sound schemes from a user-supplied Windows 11 26H2 image (original Windows binaries, fonts and sounds are imported locally, not bundled as a native resource payload).

---

## Requirements

- **KDE Plasma `6.8`** for the full native desktop, with matching development headers. Older Plasma 6 releases may use the visual preview; native plugin compatibility varies by ABI. Wayland is required for the full compositor material behavior.
- **Git**, **Python `3.10+`**, **CMake**, **Extra CMake Modules (`ECM`)**, a **C++20/23 compiler (`g++` / `clang++`)**, **Kvantum (`qt6`)**, and **Qt 6 / KF6 / Plasma 6 / KWin 6 development headers** (installed automatically by `./install.sh` on major distributions)

---

## Installation (GNU/Linux — Arch, Fedora, Ubuntu / Debian, openSUSE)

Clone the repository with submodules and run the unified installer as your regular desktop user (**do not** run `./install.sh` itself with `sudo`; the installer uses the desktop authorization prompt to install missing system dependencies):

```bash
git clone --recurse-submodules https://github.com/YohakuSama/Windows-11-KDE-Theme.git
cd Windows-11-KDE-Theme
./install.sh
```

`./install.sh` automatically:
1. Snapshots your current Plasma, KWin, shortcut, and appearance settings so you can restore them anytime via `./uninstall.sh --restore`.
2. Installs Kvantum and C++ build headers on **Fedora (`dnf`)**, **Arch Linux / EndeavourOS / Manjaro (`pacman`)**, **Ubuntu / Kubuntu / Debian / KDE neon (`apt-get`)**, and **openSUSE (`zypper`)**.
3. Builds the ABI-matched C++ plugins (`System Tray`, `Icon Tasks`, `Desktop Context Menu`, and `KWin Rounded Corners & Materials`) against your system's exact Plasma/KWin headers and installs all themes, icons, applets, panel layout, shortcuts, and lock screen.

### Non-Interactive CLI & Common Operations

```bash
# Install everything non-interactively (Dark or Light mode):
./install.sh all --dark
./install.sh all --light

# User-space visual preview (keeps your existing panel layout and stock C++ applets):
./install.sh preview --dark

# Switch between Light and Dark modes anytime without resetting your panel:
./scripts/theme/switch-mode.sh dark
./scripts/theme/switch-mode.sh light

# Toggle Windows 11 Transparency effects (GPU Acrylic & Mica vs solid surfaces):
./install.sh transparency on
./install.sh transparency off

# Install or rebuild a single component:
./install.sh themes
./install.sh icons
./install.sh systray
./install.sh icontasks
./install.sh contextmenu
./install.sh --help
```

<details>
<summary><b>Manual Dependency Installation (Custom / Derivative Distributions)</b></summary>

If your distribution uses a different package manager, install **Kvantum (Qt 6)** plus the **Qt 6, KF6, Plasma 6, and KWin 6** build packages before running `./install.sh`:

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

### Uninstallation & Restoring Previous Settings

```bash
# Remove all installed Windows 11 components and offer to restore your pre-install Plasma settings:
./uninstall.sh all

# List saved configuration snapshots or restore a specific snapshot directly:
./uninstall.sh --list-backups
./uninstall.sh --restore
```

---

## NixOS & Home Manager Installation

On NixOS, `./install.sh` automatically delegates to the dedicated, zero-`sudo`, reversible NixOS workflow (`install-nixos.sh`), or you can deploy declaratively via `flake.nix`.

> **Why NixOS builds C++ plugins locally instead of shipping precompiled `.so` binaries**: KWin 6 (`KWin::OffscreenEffect`) and Plasma 6 (`libPlasmaQuick`) C++ plugins link against exact private ABI symbols and `/nix/store/<hash>` library paths that vary across `nixos-unstable`, `nixos-25.11`, and user overlays. Both `./install.sh` (`nix/test-runtime.nix`) and `flake.nix` compile the 4 lightweight C++ plugins cleanly inside an isolated Nix derivation matched 1:1 to your active system's `pkgs.kdePackages` and cache the output in `/nix/store` — requiring no manual compiler setup and avoiding reuse of binaries built for a different ABI.

### Option A: Reversible Interactive Installer (No `sudo`, No `/etc/nixos` Edits)

Run inside an active Plasma 6 desktop session:

```bash
git clone --recurse-submodules https://github.com/YohakuSama/Windows-11-KDE-Theme.git
cd Windows-11-KDE-Theme
./install.sh
```

| Menu Choice | Action |
| :---: | --- |
| `1` | **Backup, clean & install**: Snapshots current Plasma/KWin settings, builds ABI-matched plugins in `/nix/store`, deploys the `Windows 11` Global Theme, and configures the taskbar |
| `2` | **Upgrade & install**: Incrementally rebuilds and hot-reloads updated components while preserving your pinned apps, wallpaper, and Light/Dark mode |
| `3` | **Clean uninstall**: Removes all staged user-space files and restores your exact pre-install Plasma configuration |

Non-interactive commands:

```bash
./install.sh auto              # Install or incrementally upgrade (auto-imports ./26H2 if present)
./install.sh install --dark    # Clean install in Dark mode
./install.sh install --light   # Clean install in Light mode
./install.sh upgrade           # Incremental upgrade
./install.sh uninstall         # Clean uninstall & restore original desktop state
```

### Option B: Declarative Flake (`nixosModules` & `homeModules`)

`flake.nix` provides `catppuccin/nix`-style **NixOS** and **Home Manager** modules sharing the exact same source materializer, KWin/Plasma C++ derivations, and dynamic accent pipeline:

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
            transparency.enable = true;   # GPU Mica / Acrylic LuminosityBlend / Smoke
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

## Windows 11 Keyboard Shortcuts

When the `shortcuts` component is installed (included in `Everything` / NixOS install), standard Windows 11 shortcuts are configured and previous KDE bindings are backed up for clean restoration:

| Shortcut | Action |
| :--- | :--- |
| `Win` (`Meta`) | Open / close Start Menu |
| `Win + S` | Open / close Search flyout |
| `Win + A` | Open / close Quick Settings |
| `Win + N` | Open / close Notification Center & Calendar |
| `Win + V` | Open Clipboard History & Emoji Picker |
| `Win + R` | Open Run dialog |
| `Win + L` | Lock session (`kscreenlocker` with Network, Accessibility & Power flyouts) |
| `Win + Tab` | Open Task View (`KWin Overview`) |
| `Alt + Tab` | Windows 11 window switcher |
| `Win + Up / Down` | Snap / maximize / restore / minimize active window |
| `Win + D` / `Win + M` | Show Desktop / Minimize all windows |
| `Ctrl + Shift + Esc` | Open Task Manager (`KDE System Monitor`) |
| `PrtSc` / `Win + Shift + S` | Region screenshot (`Spectacle` Snipping Tool mode) |

---

## Optional: Local Windows 11 26H2 Native Asset Import

The default installer uses bundled compatibility icons, `Bibata-Modern-Ice` cursors and fallback wallpapers without a Windows image. Exact native glyphs, fonts, cursors and system sounds require local imports. The Store logo variants and their separate provenance are documented in [ATTRIBUTION.md](ATTRIBUTION.md).

If you have authorized local access to **Windows 11 26H2 (Build 26300.9974)**, place or symlink its extracted resource directory at `./26H2/` (containing `Windows/`) before running the installer. To use another directory, run:

```bash
# Conventional distributions
WM_26H2_SOURCE=/path/to/26H2 ./install.sh all
# NixOS
WM_26H2_SOURCE=/path/to/26H2 ./install.sh auto
```

On conventional distributions, individual components can be refreshed with separate commands, for example `./install.sh icons`, `./install.sh themes`, `./install.sh sounds` and, optionally, `WM_26H2_SOURCE=/path/to/26H2 ./install.sh fonts`. The NixOS installer handles the full import and refresh in one operation.

Available local resources:

- **Glyph & Battery Fonts**: `SegoeIcons.ttf` & `Sysbatt.ttf` → exact 26H2 dual-layer tray glyphs, CJK IME boxed indicators, and battery artwork
- **Cursors**: `Windows/Cursors/*.cur/*.ani` → multi-DPI `Windows-Modern-26H2` XCursor theme
- **Wallpapers**: `img0.jpg` (Light), `img19.jpg` (Dark), and `img100.jpg` (Lock Screen)
- **System Sounds**: `Windows/Media/*.wav`, `Media/dm/*.wav`, and `imageres.dll.mun` (`WAVE:5080` startup sound) → `48 kHz` **Windows 11 Light** & **Windows 11 Dark** sound themes
- **Typography**: `Segoe UI`, `Segoe UI Variable`, and `Cascadia Mono` (via `./install.sh fonts`)

See [docs/NATIVE_ASSETS.md](docs/NATIVE_ASSETS.md) and [docs/CURSORS.md](docs/CURSORS.md) for full details.

---

## Optional Chrome, Boot Splash & Packaging

- **Optional Konsole & Dolphin Chrome**: Stock Dolphin and Konsole layouts are preserved by default; opt-in isolated chrome customizations are documented in [docs/APP_WINDOW_CHROME.md](docs/APP_WINDOW_CHROME.md).
- **Optional Boot Greeter & Plymouth Splash**: `nix/plymouth-theme.nix` / `scripts/theme/boot-frames.py` for early boot, and [plasma/look-and-feel/org.kde.windowsmodern.dark/BUILD.md](plasma/look-and-feel/org.kde.windowsmodern.dark/BUILD.md) for Plasma Login Manager (`./install.sh greeter`).
- **Release & Store Archives**: Run `./scripts/package.sh` to build redistributable GitHub release bundles (`dist/Windows-11-KDE-Theme-<version>.zip`) and individual component archives (the global theme is a single unified package). See [docs/RELEASE.md](docs/RELEASE.md).

---

## Credits & License

Maintained by **Yohaku** under **GPL-3.0** (with individual KDE Plasma / Kirigami derived components under **GPL-2.0-or-later** and open-source Fluent icon assets under **MIT**, as marked in file SPDX headers).

Special thanks and upstream attribution to:
- [`KDE-Windows-Modern`](https://github.com/Jeysef/KDE-Windows-Modern) (Jeysef)
- [`Win11OS-kde`](https://github.com/yeyushengfan258/Win11OS-kde) (yeyushengfan258)
- [`KDE-Rounded-Corners`](https://github.com/matinlotfali/KDE-Rounded-Corners) (Matin Lotfaliei)
- [`Eleven-icon-theme`](https://github.com/mjkim0727/Eleven-icon-theme) (mjkim0727)
- [`Fluent-icon-theme`](https://github.com/vinceliuice/Fluent-icon-theme) & [`Fluent-kde`](https://github.com/vinceliuice/Fluent-kde) (vinceliuice)
- [`menu-11-next`](https://github.com/Eisteed/menu-11-next) (Eisteed)
- [`Win7 Show Desktop`](https://store.kde.org/p/1012297) (Chris Holland / Zren)
- [`KDE Plasma`](https://kde.org/plasma-desktop/) (KDE e.V.)

See [AUTHORS](AUTHORS), [ATTRIBUTION.md](ATTRIBUTION.md), [docs/UPSTREAM.md](docs/UPSTREAM.md), and [LICENSE](LICENSE) for complete provenance and license notices.
