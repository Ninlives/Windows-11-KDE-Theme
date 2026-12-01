# Unified Windows 11 26H2 Native Assets

**Windows 11 Theme for KDE Plasma** uses unpacked **Windows 11 26H2 (Build `26300.9974`)** system resources (`./26H2/`) as the reference source for imported icons, cursors, fonts, wallpapers, system sounds, default account portrait and shell artwork. Plasma and Kvantum control templates are separate KDE theme resources; their provenance is documented in [ATTRIBUTION.md](../ATTRIBUTION.md).

---

The import manifests record the source paths and output hashes. A resource shared with another theme does not make that theme its author or a runtime dependency. See [resource provenance](UPSTREAM.md#resource-provenance) for the distinction between imported assets, shared KDE controls and inherited templates.

## 1. Unified Asset Bundle Architecture (`native-assets/`)

All runtime theme assets are prepared and cryptographically verified via `scripts/prepare-native-assets.sh` into three SHA-256-indexed trees under `./native-assets/` (`2,084` verified outputs + `91` cursor aliases + `3` manifests = `2,178` entries), tracked directly in the repository (`.gitattributes` `-text -diff`) and bundled once into the unified installable archive by `scripts/package.sh`. Users who either `git clone` the repository or extract `Windows-11-KDE-Theme-<version>.zip` deploy the exact same verified runtime assets via `./install.sh` / `./install-nixos.sh` without needing a Windows ISO or `./26H2/` directory:

| Subtree | Generator / Verifier | Contents (Build `26300.9974`) |
| :--- | :--- | :--- |
| `native-assets/core/` | `scripts/import-windows-assets.py --no-remember-source` + `scripts/check-native-icon-import.py --check-light` + `scripts/check-native-wallpaper.py` | `400` mapped icon source keys (`115` raw `26H2` files) in `scripts/native-assets-map.json` -> `1,759` Dark/base icon SVGs (`icons/`), `17` Light-mode override SVGs (`icons-light/`), `21` TrueType fonts (`fonts/`), `22` desktop/lock wallpapers (`wallpapers/Windows-modern*`), and `31` `48 kHz` system sound events (`sounds/windows-modern` & `sounds/windows-modern-light`, plus `36` `.disabled` silent markers per theme) = `1,980` verified outputs |
| `native-assets/cursors/` | `scripts/import-cursor-assets.py` (`--verify`) | `Windows-Modern-26H2` multi-DPI XCursor theme (`20` native `.cur`/`.ani`/`ole32.dll` roles + `index.theme` = `21` verified outputs, plus `91` Wayland/Qt/GTK/X11 relative symlink aliases; `Inherits=hicolor`) |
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
| **KDE Window Stacking & Private View Actions** | `preferences-activities`, `window-keep-above-symbolic`, `window-keep-below-symbolic`, `view-private` | KDE/KWin-specific always-on-top/bottom titlebar pins and private-activity toggles have no semantic equivalent in Windows 11 26H2 shell UI or `SegoeIcons.ttf` v1.56. |
| **Snipping Tool (`ScreenSketch`) App Icon** | `org.kde.spectacle` (kept upstream) | `Microsoft.ScreenSketch` is not unpacked as a standalone app tile in the local `./26H2/` tree (`Program Files/WindowsApps` contains `WindowsStore`, `WindowsTerminal`, `Photos`, `DesktopAppInstaller`, etc., but not `ScreenSketch`); KDE `Spectacle` retains its native application icon. |

---

## 4. Asset Copyright & Redistribution Licensing Notice

- **Open-Source Fonts (`SIL OFL 1.1`)**: `CascadiaMono*.ttf` and `CascadiaCode*.ttf` (`4` files in `native-assets/core/fonts/`) are Copyright © Microsoft Corporation and licensed under the **SIL Open Font License 1.1**, permitting redistribution with copyright and license notices retained (see [ATTRIBUTION.md](../ATTRIBUTION.md)).
- **Proprietary Windows 11 26H2 System Assets**: The remaining Microsoft Windows 11 26H2 resources extracted into `native-assets/` — including `SegoeIcons.ttf` and `Sysbatt.ttf` glyph SVGs, `Segoe UI` / `SegUIVar.ttf` / `Consolas` fonts, `.mun` and `WindowsApps` PNG icon groups, `Windows-Modern-26H2` cursors, Bloom & lock-screen `.jpg` wallpapers, `Windows/Media/*.wav` system sounds, and `user.png` — are proprietary copyrighted works of Microsoft Corporation governed by the Microsoft Windows Software License Terms (EULA), which do **not** grant general public redistribution permission without Microsoft's authorization.
- **Repository Hygiene**: Only the minimal verified runtime outputs in `native-assets/{core,cursors,shell-assets}` are tracked in Git (`native-assets/** -text -diff`); the raw `/26H2/` reference tree, `/Windows*` archives, `/dist/` build artifacts, and temporary staging directories remain strictly excluded via `.gitignore`. Public distribution of repositories or release archives containing proprietary Microsoft assets requires valid licensing or authorization from Microsoft Corporation.
