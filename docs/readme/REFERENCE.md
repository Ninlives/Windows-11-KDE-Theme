# Installation guide

## Environment

KDE Plasma 6.8 · Wayland

## Getting started

Run from the extracted release or repository directory as your desktop user:

```bash
bash install.sh
```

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

Dependency installation for standard distributions is handled by [the installer](../../scripts/install-deps.sh).

### NixOS & Home Manager

On NixOS, `./install.sh` automatically launches `install-nixos.sh` — the NixOS installer:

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

## Keyboard Shortcuts

Default shortcuts configured by the full installer:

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
