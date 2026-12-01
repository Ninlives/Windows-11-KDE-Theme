# Installation reference

## System requirements

| Environment | Scope & Status |
| :--- | :--- |
| **KDE Plasma `6.8` (Wayland) on NixOS** | Primary development and maintainer verification target (`150%` fractional scaling on Wayland; see [docs/PROJECT_QUALITY_LEDGER.md](../../docs/PROJECT_QUALITY_LEDGER.md)). |
| **Arch Linux, Fedora, Ubuntu / Debian / KDE neon, openSUSE** | Unified one-command deployment via `./install.sh` (`pacman`, `dnf`, `apt-get`, `zypper`). Native C++ plugins compile locally against installed Qt 6, KF6, Plasma 6, and KWin 6 headers. |
| **Earlier Plasma 6 Releases & X11** | `./install.sh preview` installs user-space themes, icons, fonts, sounds, and QML applets while keeping stock panel C++ plugins. Full compositor materials require Wayland on Plasma 6.8 / KWin 6.8. |

**Prerequisites (standard distributions)**: `python3` (`3.10+` with `Pillow`, `fonttools`, and `PyGObject`), `cmake`, `extra-cmake-modules`, a C++20/23 compiler (`g++` or `clang++`), **Kvantum (Qt 6)**, and matching **Qt 6 / KF6 / Plasma 6 / KWin 6 / `libepoxy`** development packages (installed automatically by `./install.sh`).

---

## Installation

All required runtime assets (`native-assets/`: icons, fonts, wallpapers, cursors, system sounds, and shell artwork) are pre-verified and bundled directly in both the Git repository and the release archive — **no Windows ISO or `26H2/` directory is needed; dependencies may require downloads**.

Run the installer as your regular desktop user. Do not use sudo for the installer itself; standard distributions may request elevated privileges to install dependencies.

```bash
# Option A — Clone from GitHub:
git clone https://github.com/YohakuSama/Windows-11-KDE-Theme.git
cd Windows-11-KDE-Theme
./install.sh

# Option B — Install from the self-contained Release ZIP:
# Extract the downloaded release ZIP and enter its directory
./install.sh
```

Before modifying your desktop, the installer automatically snapshots your existing Plasma, KWin, shortcut, font, sound, and appearance settings for one-step recovery, verifies all bundled assets by SHA-256, and deploys the unified **`Windows 11`** Global Theme.

### Standard Linux Distributions (Arch, Fedora, Ubuntu / Debian, openSUSE)

```bash
# Non-interactive full installation (Dark or Light mode):
./install.sh all --dark
./install.sh all --light

# Switch between Light and Dark modes anytime without resetting panel pins:
./scripts/theme/switch-mode.sh dark
./scripts/theme/switch-mode.sh light

# Toggle Windows 11 Transparency effects (GPU Acrylic & Mica vs. solid surfaces):
./install.sh transparency on
./install.sh transparency off

# Uninstall everything and restore your pre-install Plasma settings:
./uninstall.sh all
./uninstall.sh --list-backups
./uninstall.sh --restore
```

<details>
<summary><b>Manual Dependency Commands (Arch, Fedora, Ubuntu / Debian, openSUSE)</b></summary>

`./install.sh` installs missing dependencies automatically on supported package managers. For derivative distributions, install the matching packages manually first:

- **Arch Linux / EndeavourOS / Manjaro**
  ```bash
  sudo pacman -S --needed kvantum python-pillow python-fonttools python-gobject \
    gcc cmake extra-cmake-modules qt6-base qt6-declarative \
    kpackage kconfig ki18n kcoreaddons kwindowsystem kio kiconthemes kitemmodels \
    kservice kxmlgui kglobalaccel kjobwidgets kcmutils knotifications \
    plasma-activities plasma-activities-stats libplasma plasma-workspace \
    libksysguard kwin libepoxy dbusmenu-qt6
  ```
- **Fedora KDE**
  ```bash
  sudo dnf install kvantum python3-pillow python3-fonttools python3-gobject \
    gcc-c++ cmake extra-cmake-modules \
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
  sudo apt-get update && sudo apt-get install qt6-style-kvantum python3-pil python3-fonttools python3-gi \
    g++ cmake extra-cmake-modules qt6-base-dev qt6-base-private-dev qt6-declarative-dev \
    libkf6package-dev libkf6config-dev libkf6i18n-dev libkf6coreaddons-dev \
    libkf6windowsystem-dev libkf6kio-dev libkf6iconthemes-dev libkf6itemmodels-dev \
    libkf6service-dev libkf6xmlgui-dev libkf6globalaccel-dev libkf6jobwidgets-dev \
    libkf6kcmutils-dev libkf6notifications-dev libplasma-dev plasma-workspace-dev \
    libplasmaactivities-dev libplasmaactivitiesstats-dev libksysguard-dev \
    kwin-dev libepoxy-dev
  ```
- **openSUSE Tumbleweed / Slowroll**
  ```bash
  sudo zypper install kvantum-manager libqt6-kvantum python3-Pillow python3-fonttools python3-gobject \
    gcc-c++ cmake extra-cmake-modules qt6-base-devel qt6-base-private-devel qt6-declarative-devel \
    kf6-kpackage-devel kf6-kconfig-devel kf6-ki18n-devel kf6-kcoreaddons-devel \
    kf6-kwindowsystem-devel kf6-kio-devel kf6-kiconthemes-devel kf6-kitemmodels-devel \
    kf6-kservice-devel kf6-kxmlgui-devel kf6-kglobalaccel-devel kf6-kjobwidgets-devel \
    kf6-kcmutils-devel kf6-knotifications-devel libplasma6-devel plasma6-workspace-devel \
    plasma6-activities-devel plasma6-activities-stats-devel libksysguard6-devel \
    kwin6-devel libepoxy-devel
  ```
</details>

### NixOS & Home Manager

On NixOS, `./install.sh` automatically launches `install-nixos.sh` — a zero-`sudo`, reversible user-session installer that builds ABI-matched C++ plugins in `/nix/store` against your running `pkgs.kdePackages` without modifying `/etc/nixos`:

```bash
./install.sh                           # Interactive menu: 1) Clean install, 2) Upgrade, 3) Uninstall
./install.sh auto --dark               # Install or incrementally upgrade in Dark mode
./install.sh auto --light              # Install or incrementally upgrade in Light mode
./install.sh auto --clean --dark       # Clean install & rebuild default taskbar (Dark)
./install.sh transparency on           # Toggle GPU Acrylic & Mica materials ('on' | 'off' | 'refresh')
./install.sh uninstall                 # Clean uninstall & restore original Plasma settings
```

Declarative NixOS and Home Manager modules are also exposed in `flake.nix` (`nixosModules.windows-modern` and `homeModules.windows-modern`; internal `windowsModern` / `org.kde.windowsmodern.*` identifiers are preserved for upgrade compatibility while presenting **`Windows 11`** in the UI):

```nix
{
  windowsModern = {
    enable = true;
    flavor = "dark";              # "dark" | "light"
    accent = "auto";              # "auto" (wallpaper) or "#RRGGBB"
    transparency.enable = true;
    roundedCorners.enable = true;
  };
}
```

---

## Keyboard Shortcuts

Configured automatically during full installation (`./install.sh shortcuts`), with backup and restoration of previous KDE bindings:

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
