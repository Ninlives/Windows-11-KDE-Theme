# Unified Windows 11 26H2 Native Assets

**Windows 11 Theme for KDE Plasma** uses unpacked **Windows 11 26H2 (Build `26300.9974`)** system resources (`./26H2/`) as its sole theme asset reference source across icons, cursors, fonts, wallpapers, system sounds, default account portrait, and shell artwork.

---

## 1. Unified Asset Bundle Architecture (`native-assets/`)

All runtime theme assets are prepared and cryptographically verified via `scripts/prepare-native-assets.sh` into three SHA-256-indexed trees under `./native-assets/` (bundled into the unified installable archive by `scripts/package.sh` and deployed to `~/.local/share/windows-modern/` + standard XDG icon/font/wallpaper/sound directories by `./install.sh` and `./install-nixos.sh`):

| Subtree | Generator / Verifier | Contents (Build `26300.9974`) |
| :--- | :--- | :--- |
| `native-assets/core/` | `scripts/import-windows-assets.py` + `scripts/check-native-icon-import.py --check-light` + `scripts/check-native-wallpaper.py` | `387` verified `26H2` sources mapped in `scripts/native-assets-map.json` -> `1,680` Dark/base icon SVGs (`icons/`), `17` Light-mode override SVGs (`icons-light/`), `21` TrueType fonts (`fonts/`), `22` desktop/lock wallpapers (`wallpapers/Windows-modern` & `Windows-modern-lock`), and `31` `48 kHz` system sound events (`sounds/windows-modern` & `sounds/windows-modern-light`) |
| `native-assets/cursors/` | `scripts/import-cursor-assets.py` (`--verify`) | `Windows-Modern-26H2` multi-DPI XCursor theme (`20` native `.cur`/`.ani`/`ole32.dll` roles + `91` Wayland/Qt/GTK/X11 aliases, `Inherits=hicolor`) |
| `native-assets/shell-assets/` | `scripts/import-shell-assets.py` (`--verify`) | `83` original shell artwork files: `Sysbatt.ttf` battery outlines/fills (`38` SVGs), `StartMenu` Search state icons (`4` PNGs), `SettingsAppThreshold.pri` Task View variants (`2` SVGs), `ProgramData/.../user.png` default account portrait (`account/default.png`), and `FileExplorerExtensions` contrast-standard context-menu icons (`38` SVGs) |

### Preparing & Verifying Locally (Maintainer Workflow)

```bash
# Prepare and verify ./native-assets/{core,cursors,shell-assets} from ./26H2:
bash scripts/prepare-native-assets.sh --bundle ./native-assets

# Run read-only repository icon & shell-asset coverage audit:
python3 scripts/icon-coverage.py
```

Both `./install.sh` (Arch, Fedora, Ubuntu, Debian, openSUSE) and `./install-nixos.sh` (NixOS) fail closed (`exit 1`) if any required asset group is missing or fails SHA-256 verification.

---

## 2. Source Provenance Summary (`native-assets-map.json`)

- **Glyphs**: `Windows/Fonts/SegoeIcons.ttf` (`Segoe Fluent Icons` v1.56) — `currentColor` dynamic `ColorScheme-Text` symbolic SVGs for system tray, Quick Settings, Start, Dolphin, Konsole, KDE System Settings KCMs, and Qt6 actions.
- **Win32 PE `.mun` 256×256 PNG Icon Groups**: `Windows/SystemResources/{imageres,shell32,imagesp1,zipfldr,Taskmgr.exe,DDORes,mstsc.exe,colorui}.dll.mun`.
- **Inbox App & Shell PNGs (`@root/...`)**:
  - `Windows/ImmersiveControlPanel/images/logo.targetsize-256.png` (Settings 3D gear)
  - `Windows/SystemApps/MicrosoftWindows.Client.Core_cw5n1h2txyewy/FileExplorer/Assets/FileExplorerAppList.targetsize-256_altform-{unplated,lightunplated}.png` (File Explorer Dark & Light)
  - `Windows/SystemApps/MicrosoftWindows.Client.Core_cw5n1h2txyewy/StartMenu/Assets/FileIcons/32/*.scale-400.png` (`18` Direct2D `128×128` document/media MIME icons)
  - `Windows/PrintDialog/Images/ Printer Queue ` Dark & Light 256px icons
  - `Program Files/WindowsApps/Microsoft.WindowsStore_*/Assets/AppTiles/StoreAppList.targetsize-256_altform-{unplated,lightunplated}.png` (Microsoft Store Dark white bag & Light blue bag)
  - `Program Files/WindowsApps/Microsoft.WindowsTerminal_*/Images/LargeTile.scale-200.png` (Windows Terminal)
  - `Program Files/WindowsApps/Microsoft.Windows.Photos_*/Assets/PhotosAppList.targetsize-256_altform-{unplated,lightunplated}.png` (Photos Dark & Light)
  - `Program Files/WindowsApps/Microsoft.DesktopAppInstaller_*/Assets/AppPackageAppList.targetsize-256.png` (WinGet package icon)
- **Fonts**: `SegUIVar.ttf`, `segoeui*.ttf`, `segu*.ttf`, `consola*.ttf` (`Windows/Fonts/`), and `CascadiaMono*.ttf` / `CascadiaCode*.ttf` (`Program Files/WindowsApps/Microsoft.WindowsTerminal_*/`).
- **Taskbar Start Button**: Rendered directly by `modules/startmenu/ui/components/StartLogoIcon.qml` from the verified `Taskbar.View.dll` (`AnimatedVisuals.StartLight` / `StartDark`) 4-pane geometry and 85-frame press/spring-overshoot wave timeline (not a static SVG file).
- **Upstream Brand Preservation**: Third-party and platform-identity icons (`firefox`, `chromium`, `vlc`, `gimp`, `libreoffice-*`, `nvidia`, `steam`, `kwin`, `wayland`, `xorg`, `kde`, etc.) are intentionally excluded from `native-assets-map.json` so applications retain their authentic brand marks via `Inherits=hicolor`.

---

## 3. Confirmed Missing Native 26H2 Counterparts

In strict compliance with the no-fabrication rule, the following KDE/X11 roles have **no genuine counterpart** in unpacked `./26H2/` and are intentionally left unmapped rather than filled with third-party or hand-drawn substitutes:

| Feature / Role | Unmapped Names | Reason in Windows 11 26H2 (`Build 26300.9974`) |
| :--- | :--- | :--- |
| **Auxiliary X11/CSS Cursors** | `zoom-in`, `zoom-out`, `vertical-text` | `Windows/Cursors/*.cur/*.ani` and `System32/ole32.dll` define 20 system/OLE cursor roles and include no native magnifier-cursor or vertical I-beam `.cur` resource (`Windows-Modern-26H2` sets `Inherits=hicolor`). |
| **KDE Activities & Window Stacking Actions** | `activities`, `preferences-activities`, `window-keep-above-symbolic`, `window-keep-below-symbolic`, `view-group`, `view-private`, `kmenuedit` | KDE Plasma / KWin-specific workspace concepts ("Activities", always-on-top/bottom titlebar pins, KMenuEdit) have no semantic equivalent in Windows 11 26H2 shell UI or `SegoeIcons.ttf` v1.56. |
| **Snipping Tool (`ScreenSketch`) App Icon** | `org.kde.spectacle` (kept upstream) | `Microsoft.ScreenSketch` is not unpacked as a standalone app tile in the local `./26H2/` tree (`Program Files/WindowsApps` contains `WindowsStore`, `WindowsTerminal`, `Photos`, `DesktopAppInstaller`, etc., but not `ScreenSketch`); KDE `Spectacle` retains its native application icon. |

---

## 4. Proprietary Asset Licensing & Public Redistribution Blocker

All original Microsoft Windows 11 26H2 resources extracted from `./26H2/` — including `SegoeIcons.ttf`, `Sysbatt.ttf`, `Segoe UI` / `SegUIVar.ttf`, `Consolas`, `.mun` PNG icon groups, inbox `WindowsApps` PNGs, `.cur`/`.ani` cursors, Bloom & lock-screen `.jpg` wallpapers, `Windows/Media/*.wav` system sounds, and `ProgramData/Microsoft/User Account Pictures/user.png` — are proprietary copyrighted works of Microsoft Corporation governed by the Windows 11 Software License Terms (EULA), which do **not** grant permission for public redistribution.

- **Repository Policy**: Both `/26H2/` and `/native-assets/` are excluded via `.gitignore` and must **never** be committed to public Git branches (`testing` / `main`).
- **Release Blocker**: `scripts/package.sh` builds a complete, self-contained one-click archive (`dist/Windows-11-KDE-Theme-<version>.zip` bundling `native-assets/{core,cursors,shell-assets}`) for authorized local/private deployment. Publishing a release archive that embeds `native-assets/` to a public hosting platform (such as public GitHub Releases) remains **blocked** unless Microsoft grants redistribution authorization (note: `Cascadia Mono` / `Cascadia Code` alone are OFL-1.1, whereas `Segoe UI`, `Segoe Fluent Icons`, `Sysbatt`, `.mun` icons, cursors, Bloom wallpapers, and `Media/*.wav` are proprietary).
