# Installation guide

## Environment

KDE Plasma 6.8 · Wayland

## Full installation

Run as your desktop user from the extracted release or repository directory on any supported distribution:

```bash
bash install.sh all
```

The full installation includes both light and dark modes. The appearance selected during installation only sets the initial mode.

## Appearance

Switch modes after installation without resetting the taskbar layout:

```bash
bash scripts/theme/switch-mode.sh light
bash scripts/theme/switch-mode.sh dark
```

Toggle transparency:

```bash
bash install.sh transparency on
bash install.sh transparency off
```

## Upgrade and uninstall

### NixOS

```bash
# Upgrade the installed theme
bash install.sh auto

# Uninstall
bash install.sh uninstall
```

### Other supported distributions

```bash
# Uninstall
bash uninstall.sh all

# List and restore configuration backups
bash uninstall.sh --list-backups
bash uninstall.sh --restore
```

Dependency installation is handled by [the installer](../../scripts/install-deps.sh).

## NixOS and Home Manager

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
