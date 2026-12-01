# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow
the `Version` field shared by every component's metadata.

## [Unreleased]

- Fix taskbar, applet, system-tray, and Qt context/secondary menu icons, Windows 11 26H2 transient Acrylic material, and `MenuFlyoutPresenter` item styling (`A06`/`A07`/`A12`/`C01`/`M01`):
  - **Complete 26H2 Context-Menu Icon Coverage**: Scan all 135 Plasma 6 shell/applet binaries (`libPlasma`, `plasmashell`, `org.kde.panel`, `org.kde.plasma.battery`, `volume`, `networkmanagement`, `bluetooth`, `mediacontroller`, `showdesktop`, `notifications`, `notes`, `pager`, etc.) and map all missing context-menu action icons in `native-assets-map.json` (`1,759` Dark/base + `17` Light verified SVGs) to genuine `26H2` `SegoeIcons.ttf` glyphs — including `view-group*` (`U+ECA5`), `widget-alternatives*` (`U+E8AB`), `documentinfo*`/`dialog-information-symbolic` (`U+E946`), `format-number-percent*` (`U+E94C`), `kmenuedit*`/`applications-all` (`U+E71D`, wired to Start's `"Edit Applications…"` action), `edit-delete-remove-symbolic`/`delete*`/`remove*`/`edit-clear-all*` (`U+E74D`), `object-locked*`/`lock*` (`U+E72E`), `object-unlocked*`/`unlock*` (`U+E785`), `activities*` (`U+E8F9`), `desktop-symbolic` (`U+E7F4`), `window*` (`U+E737`), `view-barcode-qr*` (`U+ED14`), `internet-web-browser-symbolic` (`U+E774`), `media-playlist-repeat*` (`U+E8EE`/`U+E8ED`), `media-playback-stopped*` (`U+E71A`), `audio-volume*` (`U+E995`), `checkmark*` (`U+E73E`), `view-history*` (`U+E81C`), `draw-number*` (`U+F146`), and `format-text-{italic,strikethrough}*` (`U+E8DB`/`U+EDE0`), eliminating invisible dark `#232629` Breeze fallbacks and blank leading icon slots.
  - **Unified Windows 11 26H2 Transient Menu Acrylic**: Diffuse live and closing frameless menus/tooltips through the hardware `GL_LINEAR` pyramid blur pass (`1 -> 1/2 -> 1/4 -> 1/8 -> 1/16 -> 1/8`) in `kwin_effect_windowsmodern_corners` to match DWM `GaussianBlur(sigma = 30 DIP)` smoothness without sharp wallpaper contours or close-transition steps, and unify Kvantum `Windows-modern.svg.in`, `DesktopMenuStyle`, and `cornerseffect.cpp` onto clamping-free base veils (`#242424 @ 0.55` dark / `#FFFFFF @ 0.50` light) paired with top-level transient Desktop Acrylic (`#2C2C2C, tint=0.65, lum=0.96` dark / `#FCFCFC, tint=0.45, lum=0.90` light + `0.020` grain), eliminating royal-blue saturation bleed and `u_acrylicBaseVeil` channel clamping over the Bloom wallpaper.
  - **WinUI `MenuFlyoutPresenter` Kvantum `QMenu` Styling**: Replace legacy Materia/KvAdapta `QMenu` item geometry in `Windows-modern.kvconfig.in` and `Windows-modern.svg.in` with `150%`-integer-aligned (`8×6` DIP) `ControlCornerRadius = 4` borderless subtle hover/press pills (`.065`/`.042` dark, `.04`/`.025` light), add the missing `menuitem-separator` `1px` `MenuFlyoutSeparator` (`menu_separator_height=9`), replace opaque unchecked `menu-checkbox`/`menu-radio` boxes with clean borderless `26H2` `U+E73E` checkmarks and radio dots, and add `26H2` `U+E76C`/`U+E76B` Fluent submenu chevrons (`menuitem-right-*`/`menuitem-left-*`).

- Complete the final 6 pre-release root-cause fixes against Windows 11 26H2 Build `26300.9974`:
  - **Independent Start & Taskbar Search Highlight**: Restrict `MenuRepresentation.menuShown` to `root.visible && root.taskbarSearchAnchor === null` and clear lingering panel button focus in `CompactRepresentation.qml` when taskbar Search opens (`taskbarSearchOpen`), keeping Start and Search active states mutually exclusive while preserving native animations, keyboard focus, and the shared Search backend.
  - **Contacts & Same-Source System Tray Icons**: Map `org.kde.merkuro.contact.applet` (`im-user`, `im-user-symbolic`, `user-identity*`, `user-available*`, `view-pim-contacts*`, `contact-new*` -> `SegoeIcons.ttf` `U+E77B`, plus colorful `contact.scale-400.png` for `apps/org.kde.merkuro.contact` & `apps/kaddressbook`) and audit all 19 Plasma 6 tray applets to cover `camera-{on,ready}-symbolic` (`U+E960`), `camera-off-symbolic` (`U+E678`), `klipper-symbolic` (`U+E77F`), `input-mouse-click-*` (`U+E962`), `input-caps-on*` (`U+E752`), `input-{num,scroll}-on*` (`U+E765`), `input-keyboard-color*` (`U+ED39`), `disk-quota*` (`U+EDA2`), `edit-none*` (`U+F140`), `weather-*` (`U+E706`/`U+E708`/`U+E753`), `kdeconnect*` (`U+EC64`), `plasmavault*` (`U+F540`), and `kate-symbolic` (`U+E70F`), registering them in `PlasmoidItem.qml` `statusGlyphLoader`.
  - **Unified System Tray Optical Sizing**: Unify visible ordinary tray (`StatusNotifierItem`, `BackgroundAppItem`), hidden overflow tray (`inHiddenLayout`), and system status icons (`PlasmoidItem`, `Battery`) onto shared optical metrics (`panelChevronExtent = 15` DIP, `panelStatusGlyphExtent = 17` DIP, `panelProminentGlyphExtent = 18` DIP for IME & Bell, `panelImeFontPixelSize = 16` DIP) with zero double-scaling, zero clipping, and zero size jump across state switches or overflow moves while preserving third-party brand icons.
  - **Context-Menu Ghosting Elimination & Opaque Full-Span Flyout Slide (`kwin_effect_windowsmodern_corners`)**: Clear `KWin::WindowForceBlurRole` in `handleWindowClosed(w)` strictly for `m_windows` and `m_popups` (frameless menus/tooltips) while keeping `WindowForceBlurRole` and live `BlurEffect` `60px` Kawase blur intact across sliding shell flyouts (`Start`, `Search`, `Win+A` Quick Settings, `Win+N` Notification Center & Calendar, `^` Hidden Tray, and `Toast`); override `paintWindow` (chain position `75`, after `SlidingPopupsEffect` at `40` and before `BlurEffect::drawWindow` at `20`) to restore `data.setOpacity(1.0)` and expand `SlidingPopupsEffect`'s `fontHeight * 8` (`~144` DIP) truncated fade-slide into a full-span `100%` opaque Windows 11 26H2 slide across the panel/screen clip plane; upgrade `m_blurFallbackFbo` (for closing menus) to an alias-free `2x` pyramid (`1 -> 1/2 -> 1/4 -> 1/8 -> 1/16 -> 1/8`) with `dstW / blitLogical.width()` UV mapping; suppress superseded `isDeleted()` closing menus in `drawWindow` via `TrackedPopupState::supersededByNewMenu`; and scope algebraic fade compensation strictly to opacity-fading menus/tooltips.
  - **Application Permissions Icon (`preferences-security`)**: Remap `preferences-security*` and `preferences-desktop-application-permissions*` from `U+E83D` (`DefenderApp` solid swirl shield) to `U+EA18` (26H2 Settings 1.5px outline `Shield`) while keeping `xorg` unmapped so X11 applications retain their genuine X.Org brand icon.
  - **Font Weight Hierarchy & Variable-Font Anti-Double-Emboldening**: Export `QT_NO_SYNTHESIZED_BOLD=1` across standard GNU/Linux (`install-fonts.sh`, `uninstall.sh`), NixOS (`install-nixos.sh`, `nixos-test-state.py`), and declarative NixOS/Home Manager modules so Qt 6 `QFontEngineFT::init` never stacks `FT_GlyphSlot_Embolden` onto OpenType Variable Font `Bold`/`SemiBold` instances (`OPPO Sans 4.0`, `Segoe UI Variable`, `Noto Sans CJK VF`); deploy `25-windows-modern-typography.conf` to strip stale `style=Regular`/`Normal` tags when `weight != regular` or `slant != roman` (preventing `90-synthetic.conf` `embolden=true` and restoring true `Medium`/`SemiBold`/`Bold` faces while keeping custom user fonts intact) and order locale-aware CJK fallbacks for `Segoe UI`; align `TimeZoneView.qml` headers from `Font.Bold` to `Font.DemiBold`.

- Complete pre-release global resource, visual architecture, menu corner/shadow, packaging, and brand unification (`01`–`09` against Windows 11 26H2 Build `26300.9974`):
  - **Unified 26H2 Original Assets (`Stage 02`)**: Retire all third-party substitute icon packs (`5,020` SVGs in `icons/windows-modern/*/*.svg`, `112` legacy `Win11OS-kde` atlas SVGs, `fluentui-system-icons` default avatar, Wikimedia `bundled-store-artwork`), `Bibata-Modern-Ice` cursors, `Selawik` fonts, and `Pexels` wallpapers; expand `native-assets-map.json` + `@root/` volume resolution in `import-windows-assets.py` to `382` verified `26H2` sources (`1,555` Dark/base icons, `17` Light-mode overrides including native blue Microsoft Store, `21` `26H2` fonts including `SegUIVar.ttf`, `22` wallpapers, `31` `48 kHz` sound events), `Windows-Modern-26H2` XCursors (`20` roles + `91` aliases, `Inherits=hicolor`), and `83` shell assets (`account/default.png` + `Sysbatt.ttf` + `SearchIcons` + `Taskview`).
  - **Visual Architecture & Menu Corner/Shadow Release Blocker (`Stages 03, 05, 06`)**: Add `menu_blur_radius=8` and `tooltip_blur_radius=6` in `Windows-modern.kvconfig.in`; replace Kvantum's abutting `.9` border + `.78` fill seam with continuous `0.60` Acrylic base veil + concentric `1px` WinUI `SurfaceStrokeColorFlyout` (`#FFFFFF @ .09` / `#000000 @ .094`); align `popup-frame.svg.in` `mask-*` to the full `@R@` contour; walk the `transientFor()` chain in `isClientSidePopupApp(w)` so Wayland `XdgPopupWindow` CSD menus (`Firefox` / `Chromium` / `GTK4`) never receive compositor double borders/shadows; admit non-CSD Wayland menus (`PlasmaExtras.Menu` / `QMenu`) into `m_popups` on Frame 0 (`t = 0..10 ms` before Kvantum `BlurHelper`'s timer) with `setBorderRadius(8.0)`, `PAINT_WINDOW_TRANSFORMED` (defeating `libkwin` `paintSimpleScreen` `Item::boundingRect()` shadow scissor), analytical `ThemeShadow`, and 2-pass downscale backdrop blur; align `wu.borderThicknessPx = 1.0 * scale`, gate CSD `borderBand` by `texNits.a`, probe CSD corner shadow outside straight frame edges, and preserve Firefox's native toolbar separator in `userChrome.css`.
  - **Unified Deployment, Packaging & Brand Cleanup (`Stages 04, 07, 08`)**: Unify `prepare-native-assets.sh`, `install.sh`, `install-nixos.sh`, `nixos-test-state.py`, `nix/{packages,options,nixos-module,hm-module}.nix`, and `package.sh` around one fail-closed `native-assets/{core,cursors,shell-assets}` pipeline and one self-contained archive (`Windows-11-KDE-Theme-<version>.zip`) with stale cache invalidation and zero dead repository or silent fallback paths; refine `README.md`, `ATTRIBUTION.md`, `AUTHORS`, and `docs/` under official project title `Windows 11 Theme for KDE Plasma` (`Windows 11` Global Theme, maintainer `Yohaku`), and record missing `26H2` counterparts and Microsoft proprietary redistribution boundaries in `docs/NATIVE_ASSETS.md` & `docs/RELEASE.md`.

- Fix menu rectangular outer boxes, clipped `ThemeShadow` corner triangles, CSD shadow-margin Acrylic halos, and fractional-DPI border seams (`kwin_effect_windowsmodern_corners`, `DesktopMenuStyle`, and optional Firefox `userChrome.css`): mark `PAINT_WINDOW_TRANSFORMED` (paired with `WindowForceBlurRole` and closing-fade ring damage) on shadowless popups and frameless windows so KWin 6.8 `WorkspaceScene::paintSimpleScreen` no longer clips `drawFramelessShadow` at `windowItem->boundingRect()` (`frameGeometry()`); exclude self-drawn CSD popups (`bufferGeometry` shadow margins and Gecko/Firefox, Chromium/Electron, and Wayland CSD popovers without `org_kde_kwin_blur`) from `shouldManageFramelessPopup`, `applyPopupForceBlurRole`, and `extractAcrylicCardsLocal`; snap single-card popup Acrylic quads to `KWin::snapToPixels` and make `DesktopMenuStyle` `PE_PanelMenu` fill (`r = 8.0`) and `1px` border (`r = 7.5`) strictly concentric.
- Replace the pure-dark Global Theme preview in `org.kde.windowsmodern.dark` with a Breeze-Twilight-style left-Light / right-Dark split preview generated from live 26H2-calibrated desktop captures (`scripts/update-previews.sh`), refresh preview mtimes and exact Freedesktop thumbnail hashes on upgrade without deleting unrelated user caches, add the 5 live Light-mode showcase screenshots under `docs/screenshots/`, and refine `README.md` to international open-source release standards (fixing NixOS CLI flags and dead upstream links).
- Cover 16 existing same-name icon paths with their already mapped Windows resource IDs; prefer the selected native source to an older generated cache and honor explicit source paths consistently in the conventional and NixOS installers. This does not establish complete native icon coverage.
- Prepare the independent stable repository: remove inherited KDE Store IDs and account paths, package one unified global theme, use the Windows 11 project name in release artifacts and installer messages, and correct local resource import instructions.
- Replace three historical category icons with no confirmed license with existing theme aliases, document the Commons Store logo provenance and trademark limitations, and record the maintainer's 94-item desktop acceptance separately from unverified distro and packaging checks.

- Fix `Win+A` Quick Settings and `^` Show Hidden Icons failing to open due to `ReferenceError: syncTrayPopups is not defined` inside an unnamed `MouseArea` -> `Connections` scope under `pragma ComponentBehavior: Bound` in `modules/systemtray/ui/main.qml` (hoisting `syncTrayPopups()` onto `root`, qualifying all nested `Bound` method calls, and adding `tst_trayPopupSync.qml`).
- Optimize KDE Plasma System Tray optical proportions in `controlMetrics.js` and `trayMetrics.js` to preserve genuine Windows 11 26H2's relative visual hierarchy across `100%–200%` DPI and Light/Dark modes: `"中"`/`"英"` IME indicators and the Notification Bell use `panelProminentGlyphExtent` (`18` DIP -> `23–25px` ink at `150%`, `16` DIP `Text.FixedSize` CJK fallback) so they read slightly larger than `Wi-Fi`/`Volume`/`Battery` status pictograms (`panelStatusGlyphExtent = 17` DIP -> `26×18`, `26×22`, `31×21px` at `150%`) and the overflow chevron (`panelChevronExtent = 15` DIP -> `17×10px` at `150%`).
- Restore genuine Windows 11 26H2 `AcrylicInAppFillColorDefaultBrush` (`#202020, tint=0.50, lum=0.96` / `#F3F3F3, tint=0.00, lum=0.90` + `0.02` grain) across `Win+A` Quick Settings, `Win+N` Notification Center & Calendar, Start/Search, and Hidden Tray by unifying `ColorType.cardFill(dark, true)`, `Win11Palette.acrylicPanel`, and `popup-frames.py` to clamping-free base veils (`#141414 @ 0.55` dark / `#F3F3F3 @ 0.50` light) paired with exact `SrcOver` algebraic un-blending (`u_acrylicBaseVeil`) in `kwin_effect_windowsmodern_corners`; eliminate the transparent stationary fade-out bug when switching from `Win+A` Quick Settings to `^` Show Hidden Icons by extracting a dedicated `overflowDialog` `PlasmaCore.Dialog`, pre-staging rounded blur before `visible = true`, and adding `m_popupCardsCache` + a 2-pass hardware `GL_LINEAR` downscale backdrop fallback for closing and pre-commit popups.
- Calibrate System Tray vertical midline alignment and state stability: remove stray `+1` DIP vertical offsets on `ExpanderArrow` and `Battery`, lock `volumeGlyph` `referenceSource` across mute toggles, and add theme-icon fallbacks when local `26H2` assets are absent.
- Expand cross-distro GNU/Linux installer support (`Arch`, `Fedora`, `Ubuntu / Kubuntu / Debian / KDE neon`, `openSUSE`) with `packaging/install-contextmenu.sh`, `zypper` + `kwin-devel`/`libepoxy` build dependency sets, user-session `QT_PLUGIN_PATH` setup, executable script permissions, and graceful non-`26H2` wallpaper fallback; update Global Theme previews from `test1`, add showcase screenshots under `docs/screenshots/`, and rewrite `README.md` for `Windows-11-KDE-Theme`.
- Fix Wayland shell popup screen positioning (`Start`, `Search`, `Win+N` Notification Center & Calendar, `Win+A` Quick Settings, and Toast) by letting `QEvent::PlatformSurface` propagate directly to `PlasmaShellWaylandIntegration::eventFilter` (`org_kde_plasma_surface` creation) and re-dispatching `Show`/`Hide`/`Resize`/`Expose` through `QCoreApplication::sendEvent` across all sibling `QWindow` event filters before synchronously re-asserting KWin slide offsets and Acrylic blur masks; align default Automatic Start (`642×750` outer / `626×734` inner) and Search (`774×750` outer / `758×734` inner) dimensions with retail Windows 11 26H2 (`StartDocked.dll` & `SearchUx.UI.dll` without Velocity-gated `834×890`/`1008×890` auto-expansion), and match `visualParent` anchor width (`horizontalAnchorSpan` + alternating anchor rebind) to defeat `libPlasmaQuick`'s `AppletPopup` center-magnetism snap on Search.
- Fix Wayland compositor (`kwin_wayland`) crash/freeze on popup close & reuse by explicitly disconnecting `SurfaceInterface::blurChanged` and `KWin::Window` signals on `windowClosed`/`windowDeleted` with `QPointer` guards in `kwin_effect_windowsmodern_corners`; restore forced `KWindowEffects::enableBlurBehind` re-assertion after `PlasmaQuick::Dialog` `Expose`/`PlatformSurface` theme updates so `Win+A` Quick Settings and `Win+N` Notification Center retain native Windows 11 Acrylic instead of turning transparent; restore KDE-calibrated `18` DIP optical sizing across taskbar System Tray icons (`Wi-Fi`, `Volume`, `Battery`, `IME`, visible SNI icons, and notification bell).
- Fix Search flyout right-side `132` DIP transparent strip and material seam during open/close animations (`PopupEffects` synchronous `Resize` forwarding, `afterAnimating` / item geometry tracking without stale window-size clipping, and `MenuRepresentation` close-transition `searching` state retention); manage Wayland `XdgPopupWindow` context menus in `kwin_effect_windowsmodern_corners` (`8` DIP `setBorderRadius`, `AcrylicInAppFillColorDefaultBrush`, and analytical SDF shadow); inject an algebraic pre-veil Taskbar Acrylic backdrop node behind `WindowThumbnail` inside KWin 6.8 `OverviewEffect` (`QuickSceneEffect`) so `Win+Tab` enters and exits without taskbar transparency flashes.
- Fix the `60` DIP blank leading placeholder in Notification Center cards and Toast popups by verifying decoded non-zero `paintedWidth > 0 && paintedHeight > 0` via off-layout `Kirigami.Icon` probes and normalizing reverse-DNS / `-symbolic` application icon deduplication (`org.kde.spectacle` <-> `spectacle`).
- Match genuine Windows 11 26H2 `NTUSER.DAT` (`AppEvents\Schemes\Apps`) and `imageres.dll.mun` `WAVE:5080` system sound schemes across `48 kHz` Light (`Media/*.wav`) and Dark (`Media/dm/*.wav`) sound themes (`windows-modern-light` / `windows-modern`), emit `36` Freedesktop `.disabled` markers so 26H2-silent window/menu/file operations stay silent, configure single session-login playback (`[Event/startkde]`), and integrate sound theme switching and reversible backup/restore across CLI and NixOS/Home Manager modules.
- Unify official pre-release branding (`Windows 11 Theme for KDE Plasma` / `Windows-11-KDE-Theme`, unified global theme `Windows 11` by `Yohaku` with integrated Light/Dark modes), clean up legacy project metadata and dead upstream links while preserving internal plugin IDs and third-party attributions, and remove outdated preview screenshots pending final live-verified Light/Dark captures.
- Calibrate taskbar and flyout `AcrylicInAppFillColorBaseBrush` / `AcrylicInAppFillColorDefaultBrush` tokens (`TaskbarResources.xbf` & `21h1_themeresources.xbf`), perceptual-sRGB Direct2D `CompositeEffect` tint blending, clamping-free panel base-veil compensation, and light-mode taskbar top hairline; unify window titlebar and client Mica across normal, maximized, restored, snapped, active, and inactive states via `window-frames.py`.
- Bind `TaskbarThemeLight.xbf`, `TaskbarThemeDark.xbf`, and `TaskListButtonResources.xbf` ARGB button state tokens (`Primary`, `Secondary`, `Tertiary`, `Stroke`, `RequestingAttentionBrush`, `IconPressedOpacity`, and stacked multi-window geometry) across Icon Tasks, Start, Search, Task View, System Tray, and Clock; remove non-native Search icon hover tilt/recolor, reuse original 26H2 Task View SVGs with exact diagonal gradients and overlap intersection during parallax, and harden Start press recovery.
- Synchronize Microsoft Store (`Discover`) and system app icons across light/dark switches (`SETTINGS_ICONS` D-Bus broadcast, `icon-cache.kcache` invalidation, NixOS `store-artwork.py` light overlay, live `Backend::iconThemeRevision` rebinding, and KDE 6 reverse-DNS `.desktop` / Wayland `app_id` aliases including `org.kde.spectacle`).
- Override `PlasmaQuick::Dialog`'s `-1` KWin slide offset synchronously across `Show`, `Hide`, and `Resize` with exact panel-edge (`panelSlideOffset`) and screen-edge (`notificationSlideOffset`) clip planes across Start, Search, Quick Settings, Hidden Tray, Notification Center, Calendar, and Toast popups; align `snaplayouts` metadata version to `1.2.2`.

- Refresh existing manual accent selections from their original saved RGB when palette formulas change. Preserve native ownership and rollback against the previously published ramp. Record a scoped dynamic-accent completion ledger instead of an estimated percentage.

- Share the sampled 16-bit ICC input curve generator with mft2 reference analysis and validate LUT curves using the original profile tables. Forward CLUT normalization remains under investigation.

- Reuse the native shared curve dispatcher for D50 Gray8 v2/v4 monitor profiles and compare partial manual palette capture batches without changing desktop settings. Preserve explicit native verification limits.

- Preserve Gray ICC samples through opaque LA and GrayAlpha8 PNG preprocessing, sharing the existing alpha resampler. Add a guided manual accent reference batch for the remaining preset rows and custom boundaries; gray-alpha native comparison and independent forward LUT generation remain open.

- Share Gray8 and RGB8 fixed-point execution, independently generate the reviewed v2 single-gamma gray grid and enable opaque Gray8 ICC wallpaper conversion. Add family capture comparison; independent forward RGB LUT generation remains open.

- Fix Qt 6 Kvantum 1.1.9 live accent reload for the installed light and dark user themes. Refresh scheduled wallpaper selection when the desktop window changes output, visibility or device pixel ratio.
- Handle forward RGB matrix transforms in input profiles and profiles with reverse-only LUTs. Reject unreadable embedded ICC data during wallpaper sampling. Add a single reference capture for two forward LUTs and two gray tone curves.

- Add a content-addressed local Kvantum reload receipt and version-gated Qt 6 V1.1.9 NixOS style patch. Reload the same verified Windows Modern renderer on the GUI thread after committed accent changes, without style cycling or restarting an application. Preserve custom and stock style paths.

- Initialize the Windows automatic accent path for unconfigured full installations rather than silently opting into KDE wallpaper extraction. Preserve existing selections and retain a distinct pending request when the first wallpaper is not ready.

- Add a private, hash-pinned RGB8 ICC replay for the two measured Windows 26H2 source profiles, convert only the pre-resampling taps, and invalidate automatic accent/material caches when the reference changes. Verify every owned KDE color/WM role and recheck explicit wallpaper selection through publication. Keep arbitrary ICC table generation and same-style live reload open.

- Bound split Acrylic regions to the actual logical popup window, reject empty or invalid cards, and switch back to opaque paint on blur preference changes. Include the saved transparency marker and KWin blur choice in the existing checked renderer transaction; preserve the original preference across repeated off and refresh.

- Reconcile the shared native icon resolver across Start, tray and both greeter packages; share the original default account portrait selector and SysBatt renderer without changing account or status-control placement. Keep plugged-in and unknown battery fallback states accurate, and preserve private resource boundaries.

- Share popup extent and stale-output guards across Start, Quick Settings and calendar; mirror the quick tile grid, drag hit targets and keyboard direction together. Give the media card a separate height budget when one full tile row fits and preserve fixed slider/footer space on constrained screens.

- Bound task grid stripes, cell sizes and layout hints during empty-model and constrained-panel transitions; use the same two-axis icon canvas rule for Start, Search, Task View and running tasks. Keep the three shared popup geometry copies in sync and guard unsettled display measurements without changing normal reference sizes.

- Clamp battery display percentages consistently and keep unavailable battery controls from leaving stray separators. Avoid choosing an arbitrary brightness output when multiple matching displays exist; expose the per-display controls instead.
- Suppress repeated keyboard activation of one-shot Quick Settings and calendar controls, navigate calendar arrows from the displayed month after paging, and preserve clipboard image placeholders and deletion targets across model changes.

- Separate the primary-only window material snapshot from multi-display automatic accent; validate all wallpaper inputs before decoding and recheck stale snapshots even on failed decoding or unchanged caches.
- Cancel drag and caption Snap Layouts state on focus, desktop, output and interactive-operation changes, and revalidate open caption pickers when the work area or window constraints change.

- Recognize resized native quick tiles from their relative edges for Win+Up/Down, distinguish the custom tile tree, and reject shortcut interference with active moves/resizes.
- Add the native Dolphin New Tab action to the desktop tab strip in the isolated build, respect tab visibility, and avoid migrating the command-bar hamburger menu to the navigation bar a second time.

- Share size eligibility and work-area revalidation between both Snap Layouts entry points, cancel stale delayed placements, and invalidate Konsole caption anchors when focus or pointer state changes.
- Add a version-matched isolated Dolphin derivation for the upstream status-bar spacing fix and reuse its patch in the explicit Fedora repair script.

- Refresh the static window material on settled native wallpaper and appearance events, independently of the accent mode. Cache the primary image sample with file identities and decoder revision, preserve the transparency-off choice, and re-plan both installed renderers without adding a daemon.

- Route transparency operations through the reversible NixOS installation, preserve the marker in exact-path backups, and stage both window materials, popup selectors and Kvantum transparency settings together before publication.

- Share bounded wallpaper decoding between window material sampling and automatic accent, reuse duplicate samples across appearance modes, validate source identity through publication, and prefer the native loaded wallpaper for explicit transparency refresh.

- Accumulate fractional slider wheel input, handle pixel gestures and coalesced detents without repeated backend updates, suppress repeated detail-key activation, and share PowerDevil's normalized brightness range with the detail page.

- Open the Start menu's More recommendations in a dedicated list page, preserving the home scroll position and shared search/footer. Avoid Qt's automatic initial selection when changing views.
- Use the original open-source Windows Terminal app artwork for terminal aliases; map tab add/close to Windows 11 Fluent glyphs and tune Konsole tab geometry while retaining native window controls.

- Calibrate Quick Settings dark surfaces, footer and slider against the original Windows reference. Honor the active wallpaper package's explicit Light/Dark accent when KDE wallpaper accent mode is enabled; preserve manual/system palette accents otherwise.

- Balance the outer tray-group hover padding using the actual Wi-Fi and battery/percentage content widths, including mirrored and vertical layouts, without changing the inner icon pitch.

- Use the same rounded Quick Settings card and logical geometry for home, Wi-Fi, Bluetooth and other quick detail routes, with the media card independently above the settings card. Register the previously missing native glyph QML resource in the compiled tray module.

- Synchronize the shared session-lock and sign-in controls and their geometry tests; enforce direct original resource lookup for the Start footer and power menu, tray status glyphs, notification button and lock controls. Replace the drawn battery approximation with the verified Windows level and charging glyph family pending the exact newer shell assets.

- Keep a full taskbar Search query and caret in the taskbar while Start-origin Search retains its popup editor; use explicit applet-domain translations and the original local Windows Search/TaskView glyphs without KDE icon or launcher fallback. The newer shell artwork remains an explicit resource gap.

- Persist the Windows desktop right-click plugin in the NixOS shell defaults across layout resets, choose the desktop palette independent of stale application styles, render mapped original menu icons with matching foregrounds and add missing contextual Search/Task View translations.

- Keep installed native core tray applets and the toast presenter loaded independent of theme, saved defaults and D-Bus activation; share the real default audio output, use the imported filled light-mode snooze glyph, and restore the date/time hover text.

- Use a screen-relative account form for session unlock, retain three compact sign-in status buttons, fill the lock wallpaper without white margins, and supply a local Chinese translation fallback for the lock greeter.

- Match the distinct Start and taskbar Search entrypoints, use the owner reference width ratio, remove the duplicate empty taskbar Search header, reuse the existing Microsoft Fluent Person artwork, compact the footer and make optional folder shortcuts off by default.

- Keep the existing Start menu size while making Search 128 logical pixels wider at the same height; resolve Search geometry before opening, keep query results stable, and update the regression and live capture contracts.

- Keep the Quick Settings volume row visible while the audio service or output device is unavailable; disable only its track, and recover the real default output from the native device model when KDE's preferred output is unset.

- Remove the duplicate Claude instruction entry and consolidate product scope and contribution guidance under docs; keep Codex's AGENTS.md, current installer entry points, and license notices.

- Apply a single theme-only exclusion policy to full installable ZIPs, verify installer dependencies and Store artwork, and reconcile outdated geometry/feature documentation with current code.

- Reuse a verified resource cache across packaging and NixOS source installs; verify bundled pins and invalidate generated asset caches when the importer changes.

- Trim the installable theme payload to the exact mapped Windows resources, cache the pinned compact input set and keep the full reference library for future artwork coverage. Verify file membership and hashes instead of a fixed ZIP size.

- Remove historical showcase screenshots and obsolete development plans from the current checkout. Consolidate installation, native resources and packaging documentation, and correct the fork's project links without changing upstream author attribution.

- Match the measured taskbar search pill, keep notification geometry stable when Do Not Disturb changes, and display Latin AM/PM in uppercase without replacing the regional clock format.

- Prepare version 1.2.2 for the full NixOS owner test snapshot (not a published stable release).

- Bind removable-device action delegates to the native ActionsInfo roles and verify the expanded action menu interaction.

- Add a native removable-device flyout that reuses KDE's device model and real action dispatcher.

- Match Windows 11 taskbar context-menu behavior: keep common app actions compact, move advanced window and panel management into Shift+right-click, and apply consistent pin/unpin rules across activities.

- Share Start application, power and view-menu frames, compact glyph geometry and action row sizes. Keep initial mouse-open selection neutral and bound the footer menu to short work areas.

- Share the live accent palette across the tray, clock and Start menu. Preserve calendar delegates during same-day updates, enable all week-start choices and correct notification links and time-zone offsets.

- Add the interactive alphabetical index to Start's list and grid modes, with available-letter navigation, category label hover states and category opening animations.

- Open a shared local Search home from the Start field and taskbar search action. Use real recent/popular application models and settings queries, explicit search-role artwork and hover/press states; omit online promotions. Default the clock to the system region's time and date, migrate previously forced default formats once, preserve other explicit formats, and resolve common browser media-source identities and icons from the live MPRIS session.

- Let the taskbar search box shrink within its allocated cell, keep the icon inside narrow cells, and suppress repeated keyboard activation of Search, Task View and Show Desktop. Orient the Show Desktop sliver for vertical panels and avoid toggling out of desktop mode during a drag. Run the existing OSD and snap-key JavaScript tests in CI.

- Reposition existing on-screen displays when their output or screen geometry changes, and stop tracking closed displays. Use KWin's actual maximize state and explicit side/corner actions for windows placed without a native tile.

- Keep Snap Layouts on the cursor's current output, fit its diagrams to narrow screens, reject drops in unpainted cell gaps, and clear stale targets when a window or screen disappears. Fit Alt+Tab to short screens and relayout on height changes. Make preview titles clickable and show a fallback icon instead of blank or stale media artwork.

- Resolve Start search app actions by desktop-file URL, dismiss row-based menus when their source model changes, prevent launching collapsed or disabled results, wrap search filters on narrow panels, and cancel pin reordering outside the grid.

- Reuse the tray's native rounded-region blur for the notification and calendar flyout, keeping an opaque fallback when disabled or unavailable. Share calendar day colors and avoid rebuilding the month grid on each clock tick. Only request second-level clock updates when needed, display agenda times in the configured clock format, and translate weekday settings while keeping the system region default.

- Keep week numbers aligned with local calendar dates through daylight-saving transitions, align weekday columns, and allow keyboard activation of calendar navigation and zoom tiles.
- Keep the calendar footer visible in short work areas by fitting the grid before optional sections; use consistent notification actions, progress colors and scrolling feedback.

- Use live KDE battery time and health data, remove the UPower polling subprocess, and open the native power settings module directly.
- Correct audio device selection states and microphone icons; keep input switching from playing feedback on a sink index. Reuse the same slider for brightness details and app volume, preserve two-line captions and reduce visible tile rows on small work areas.

### Fixed tray reference baseline

- Restore the 16px tray canvas, chevron and bell while retaining original optical-normalized assets, normal hit targets and the separate wider battery cell. Avoid the previous double enlargement of imported glyphs. Guard standard sizes at 100–200% output scales.

### Original battery assets only

- Remove the project-drawn colored battery. Render the imported Microsoft Segoe Fluent Icons battery, charge and energy-saver glyphs without inventing geometry. The newer SysBatt artwork is still missing from the verified inputs.
- Keep the taskbar percentage independently configurable, off by default for new installs; expose the same preference in battery details and preserve the Quick Settings battery percentage.

### Tray optical correction and notification build fix

- Increase normal tray glyph canvases to 20px without enlarging the default cell pitch; normalize the native removable-device status glyph, use its direct renderer and widen the centered battery artwork.
- Disable SNI icon rounding, enlarge the bell and chevron, and avoid overriding the final Qt Button highlighted property in the notification center.

### Notification center and calendar polish

- Frame history and calendar separately, reduce typography and spacing, default the optional large clock off, and distinguish app headings from message cards and timestamps.
- Add a functional focus countdown and duration controls, preserving independent notification inhibition settings. Add regression tests for layout separation and focus state.

### 26H2 shell polish and integration fixes

- Synchronize the login date formatter with the shared clock/lock-screen version to fix the repository health gate.
- Add Start size and independent section settings, persistent pin expansion, identity privacy, and collapse empty home sections. Use the current Recent terminology, compact pin spacing and the existing scroll surface.
- Refine the sound-output affordance and keyboard-accessible detail controls; retain the native audio backend.

### Windows 11 26H2 Start and Quick Settings

- Use responsive category preview cards and list/grid/category selection in the inline Start home, compact the search field and pinned preview, and remove the redundant All apps shortcut.
- Restore conditional Quick Settings page dots and a single direction arrow; refine tile spacing, split controls and Fluent slider proportions without replacing the KDE backends.

### Calendar and panel optical balance

- Accumulate calendar wheel deltas, ignore horizontal and zero input, and limit touchpad swipes to one page until idle.
- Increase task and tray glyph canvases without changing the default panel height or tray cell pitch; center the project-drawn battery outline and terminal. Live Windows 11 comparison remains pending.

### Native status and power controls

- Reuse PowerDevil's manual inhibition state in both existing controls; remove shell polling and process-name termination.
- Align battery levels, unknown-state and lock-screen symbolic icons, and add five native device aliases.

### Materials and status glyphs

- Keep application bases opaque; reuse the existing wallpaper/frame generator for a bounded local active tint and KWin for popup blur/noise.
- Add 22 native icon mappings for account switching, limited networks, VPN and unknown charging.

### Combined pre-release integration

- Add native app category navigation, application-grouped notifications,
  and Quick Settings keyboard/device-state refinements.
- Constrain taskbar group previews to their panel monitor.
- Generate matching light/dark Aurorae titlebar corners and native shadows,
  including separate maximized frames; keep client-area corners safe.
- Follow locale time formatting in lock/login, and document the native
  Plasma Login Manager wallpaper import route.

### Start menu

- Separate account and power actions using the existing in-dialog popup and
  native KDE session capabilities. Restore focus after dismissal and support
  arrow, Tab and Enter navigation through enabled rows.
- Fix stale search-field references in filter and keyboard handlers, move
  focus into the selected results view, and use the All list if pins are empty.

### Lock and login

- Replace square unlock/login text field frames with matching 4 px corners,
  36 px height and a bottom focus accent. Keep the native authentication path.
- Standalone session-lock installation selects the native lock wallpaper when
  installed; it leaves the desktop and missing-resource fallback unchanged.

### Integration refinements

- Do Not Disturb toggles now change the user's manual preference only; they
  do not revoke application inhibition or overwrite screen-mirroring state.
- Notification history uses an explicit clock binding and supports inline
  replies when the native notification advertises a reply action. Add a
  collapsible calendar while retaining the existing agenda.
- Extend the native icon map to 389 paths, covering verified power,
  bell, snooze, offline network and cellular roles.

### Materials

- Generate matching dark/light popup frames with consistent geometry, border,
  blur masks, shadow margins and opaque fallback. Use 8 px dialog and 4 px
  tooltip corner radii. Preserve native KWin blur; no new compositor plugin.
- Add a deterministic frame-generation check to the repository health gate.

### Native Windows resources

- Expand the local icon map to 407 paths, including microphone mute, touchpad,
  keyboard illumination, night light and menu/lock states. Use the power-saving
  icon for the Quick Settings battery saver tile instead of a low-battery icon.

- Accept ZIP and TAR archives or extracted resource directories; reject duplicate,
  oversized and unsafe selected members consistently. Record SHA-256 and size
  for each original input in the local manifest. Add synthetic regression tests.

- Add a local, repeatable importer for the supplied Windows resource libraries,
  Segoe Fluent Icons glyphs, original wallpapers and selected system sounds.
- Initial mapping covers 358 icon paths, 22 unique wallpaper images and 20
  sound events (verified on the reference archive). Map numeric battery,
  charging and energy-saver symbolic variants and live network names used
  by KDE, plus the common window and file action icons. Preserve source IDs and
  hashes; identical content is hard-linked and output collisions are rejected.
- Install imported icons over the existing windows-modern theme, replace the
  installed wallpaper package with the original Bloom light/dark pair, use
  the original lock-screen image separately, and provide the sound theme.
  Preserve the current system text fonts and retain open fallback assets.

### Quick Settings and taskbar refinements

- Give Quick Settings a two-row scrolling tile viewport and keep the sliders
  and footer stationary. Respect hardware availability and existing visibility
  settings; use the system UI font for tile labels.
- Correct the thumbnail popup height limit on short displays, avoid audio/count
  badge overlap in the fork and cap badge labels at 99+.
- Follow up on Start footer command scoping, grid drag cancellation and
  keyboard focus in the power menu.

### Start menu

- Replace the inherited two-column layout with top search, a responsive pinned
  grid, local Recent items and a scrollable All list. Keep Kicker favorites,
  search, sorting, drag and context actions.
- Move account, configured system shortcuts and a menu-only power button to
  the footer. Preserve system typography and existing user preferences.

### Notification center

- Combine shared KDE notification history and calendar in the clock flyout.
  Add notification cards, dismiss/clear, action buttons and manual DND.
- Route Win+N to the custom clock when present, releasing the old tray binding
  and backing up user settings. Keep the native notification applet for jobs
  and advanced interactions.
- Fit the clock flyout to the screen and scroll when space is limited.

### Icons

- Fill 11 missing application/arrow icon names with existing canonical SVGs in
  the single Windows Modern theme; remove the Start avatar's hard-coded Breeze
  file path in favor of the active icon theme.

### Tray and taskbar

- Move the overflow chevron before the tray icons; separate the compact
  icon-only overflow from Quick Settings. Network, audio and battery cells
  share the Quick Settings action while retaining live KDE status glyphs.
- Keep eligible unpinned applets reachable in overflow. Honor user-pinned
  and disabled states. Preserve right-click and wheel interactions.
- Use logical Qt font metrics for the panel clock and right-align its labels.

### Changed

- Preserve the user's existing KDE fonts when installing the full theme.
  Windows-style fonts remain an explicit optional installation. Lock/login
  text uses the session font rather than a hard-coded Segoe UI family.
- Document the fork's native Windows 11 visual fidelity target and acceptance
  criteria.

### Fixed

- Start menu: follow the Start button by default; use its actual screen position
  and clamp the flyout to the selected display, including floating and vertical
  panels. Existing explicit menu positions are preserved.
- New panels default to translucent opacity for consistent acrylic-style
  Start, Quick Settings and calendar flyouts. Start follows panel opacity in
  its default mode; explicit Start opacity overrides and solid mode remain.
- Align Start section headings and power button text with the normal UI font;
  reduce the calendar clock header from bold to semibold.

## [1.2.1] - 2026-11-23

### Fixed

- Debian and Ubuntu: the System Tray and taskbar plugins were installed
  to `/usr/lib64/qt6/plugins`, a folder Plasma does not read there, so
  they did not load (#26). The installer, uninstaller and health checks
  now ask Qt for its plugin folder (`/usr/lib/<arch>-linux-gnu/qt6/plugins`
  on Debian), with Plasma's own applet folder as the fallback.

## [1.2.0] - 2026-11-18

### Added

- Settings backups (#7): `./install.sh` saves the Plasma settings it may
  change before every run; `./uninstall.sh --list-backups` and
  `--restore [ID]` put them back, and `./uninstall.sh all` offers the
  settings from before Windows Modern. A restore saves the current state
  first, so it can be undone.
- README: which Plasma version each part needs (developed on 6.8; most
  parts run on 6.6 or 6.7), and `docs/UPSTREAM.md`: where each forked
  component comes from, what we changed, how to sync with upstream (#9).
- README screenshots retaken on Plasma 6.8 after a fresh install (dark
  and light), with new ones of the window previews and the calendar.
- Clock flyout: clicking the calendar's "Month Year" title zooms out to
  the months of the year, and again to a decade of years, as on
  Windows 11; picking one zooms back in. The arrows and the mouse wheel
  page by month, year or decade. Like Windows, the flyout always opens
  on today's month.
- Clock flyout: clicking a date picks it (an accent ring, as on Windows 11)
  and lists that day's events under the calendar: public holidays out of
  the box (your locale's region; the Holidays plugin is now on by
  default) and your KDE calendars if you enable them in the clock's
  settings, like Windows 10's agenda. Day cells are circles in every
  state (hover, press, picked, today), as are the month and year tiles,
  and picking a day with up to one event does not move the calendar.
- Optional Windows 11 taskbar Search box and Task View button
  (`org.kde.windowsmodern.search`, `org.kde.windowsmodern.taskview`).
  The search box opens the Start menu ready to type, like the Windows
  key (a "Search icon only" setting turns it into an icon, as on
  Windows); Task View opens KWin's Overview, like Win+Tab. They are installed with
  the other applets (`./install.sh taskbarbuttons`) but not put on the panel:
  add them from Add Widgets.
- `./install.sh transparency off|on`, Windows' "Transparency effects"
  switch: off makes Dolphin and other Kvantum apps solid and turns off
  KWin's blur, so Plasma's popups use the theme's solid variant (#10).
  The choice survives reinstalling the theme; "on" restores your previous
  blur setting.

### Changed

- New installs pin the file manager, the browser and Discover to the
  taskbar, like Windows 11's File Explorer, Edge and Store; the taskbar
  used to start with no pinned apps at all.
- Clock flyout: today's circle uses your accent colour (System Settings →
  Colors) with black or white text, whichever reads better (black on
  Windows' light blue in dark mode, as on Windows).
- Taskbar: a hovered app's icon is no longer lightened; the hover tile
  alone shows it, as on Windows 11.
- Taskbar window preview: the preview under the pointer lights up as a
  whole card, title included, as on Windows 11, instead of a box around
  the thumbnail only. Each card takes its window's shape (one height, up
  to 16:9 wide), so a narrow window's preview is no longer letterboxed in
  a wide card, and the highlight has the same padding on all four sides
  (the title and thumbnail used to touch its edges).
- Start button: hovering it (and while the Start menu is open) shows the
  taskbar's hover tile, and the logo is no longer lightened, as on
  Windows 11.

### Fixed

- `./install.sh systray` now also replaces the stock system tray in
  panels you already have (made while the build failed, or before Windows
  Modern); before, a later successful install changed nothing on screen.
  The tray keeps its place and settings (#4).
- Uninstall no longer reports the tray or taskbar as removed when a step
  that needs root failed (for example a cancelled password dialog).
- Start menu: the first pinned app no longer looks selected every time
  the menu opens; nothing is highlighted until you hover or use the arrow
  keys, as on Windows.
- Screen readers: the Start menu's "All apps" and "Back" are buttons
  (they were plain labels and could not be pressed), and calendar days
  can be picked through accessibility, like the month and year tiles.
- Panel layout: on a new install the Show desktop sliver sat between the
  tray and the clock instead of at the screen's right edge.
- The lock screen now uses the theme's wallpaper on a new install; it
  kept the distribution's default picture (only the desktop wallpaper was
  set). Uninstalling the themes resets it.
- Firefox window buttons (`app-decorations/firefox`): invisible with a
  light Firefox theme (white glyphs on a light title bar). Light themes get
  black glyphs; the close button keeps a white cross on red, and the
  restore icon no longer has a filled square (PR #3).
- Plasma style: with an adaptive or translucent panel (Plasma's default),
  the taskbar had no background of its own, only the wallpaper with a
  slight tint: both panel-background files had been invalid XML since
  June (a duplicated attribute on the shadow pieces). They load again; in
  light mode the translucent panel was hard-coded dark grey and now uses
  the light colour scheme. Opaque panels were not affected.
- Clock flyout: the large clock's seconds did not tick (it showed :00 and
  changed once a minute); a picked date was invisible in dark mode; event
  dots appeared only if events were already loaded, and their tooltip was
  empty.
- Taskbar: hovering an open but inactive app showed the blue "active"
  bar, so it looked active; hovering a pinned app showed no tile. Each
  state now has its own hover (tile plus its own bar), as on Windows 11,
  and the bars sit inside the tile with a small gap.
- Taskbar on a top, left or right panel: bars sat on the wrong edge or on
  the tile's border, and the active app had no bar on a top panel. Those
  frames are now generated from the bottom ones
  (`scripts/theme/tasks-frames.py`); `verify-all.sh` checks they match.
- Text in Plasma had blue and orange fringes, most visible on dim text
  such as a search field's "Search..." placeholder. Fedora's KDE edition
  turns on RGB sub-pixel smoothing, and Qt Quick's text renderer does its
  own regardless of fontconfig. `./install.sh fonts` now sets greyscale
  smoothing, as Windows 11's UI uses (fontconfig, and
  `QSG_DISTANCEFIELD_ANTIALIASING=gray` for the Plasma session), unless you
  chose a sub-pixel layout; `./uninstall.sh fonts` removes both.
- Plasma style, dark: list hover and selection, text fields, scrollbar
  handles, frames, separators and keyboard-focus highlights were invisible
  (#24). 191 shapes in 10 files painted the dark background's own colour
  (#2C2C2C) where the light variant follows the colour scheme; they follow
  it in dark too now.
- Plasma style: hovering a text field drew a light-blue line along its
  bottom and darkened it. Like Windows 11, hover now only tints the field
  slightly; the accent line belongs to the focused field.
- Lock screen: Enter sometimes did nothing, leaving the typed password in
  the field. The field was shown whenever something was typed, but Enter
  was only accepted after the mouse had woken the screen and while the
  pointer stayed on it, and for 3 s after a wrong password. Enter now works
  whenever the field is shown; typing wakes the screen like the mouse; a
  wrong password is cleared and PAM asked again at once; and the password
  check is retried every second, since kscreenlocker drops the first
  requests while its PAM worker starts ("Worker not ready yet"), as stock
  Plasma does. "Unlocking failed" is announced to screen readers.
- A panel created without the custom applets (e.g. a KDE Store install,
  which cannot ship the C++ tray) got no system tray at all: the layout's
  "fall back to the stock widget" checks never fired, because
  `addWidget()` returns an error placeholder instead of nothing. The
  fallback is now chosen up front from the installed widgets (PR #22).
- Taskbar: hovering an app took keyboard focus from the window you were
  typing in (#14). Its window preview was a plain Wayland window, so KWin
  activated it; it now tells KWin it is a tooltip that takes no focus, as
  Plasma's own tooltips do. Hovering also no longer moves QML focus unless
  you navigate the taskbar with the keyboard. Tested live
  (`tests/icontasks/e2e.py focus`: KWin's active window and typed text).
- Win+1…9 (open the Nth taskbar app), Ctrl+Win+PgUp/PgDn and
  Ctrl+Shift+Win+PgUp/PgDn did nothing on Plasma 6.8, which moved them
  from plasmashell into the task manager; the fork now registers them as
  stock 6.8 does. Needs `kglobalaccel` development files to build.
- Taskbar tooltips: Chrome/Chromium's logo covered every window preview
  once a tab had played audio (an idle media player with an empty title
  matched every window). From the lofcz fork.
- Start button: the logo follows the taskbar icons' size, so it no longer
  looks too small on panels between 36 and 47 px (PR #20 raised it).
- The applets' root install step gets its paths as arguments, so a
  quote, `$` or backtick in the checkout path cannot change what runs as
  root (from PR #1).
- `./install.sh` said "Done." when the System Tray or Icon Tasks build
  failed; it now lists the failed components and exits non-zero.
- Debian/Ubuntu build dependencies named packages that do not exist
  (`plasma-activities-dev`, `libdbusmenu-qt6-dev`); they are
  `libplasmaactivities-dev` and `libplasmaactivitiesstats-dev` (from the
  michael-ruta fork). The unused `systemtray/install.sh` is gone.
- Taskbar on a top or side panel: hovered, focused and attention task
  buttons had no background fill. `tasks.svg` named the xlink namespace
  `ns3`, which Qt's SVG renderer ignores (found through PR #23).
- Boot greeter: `./install.sh greeter` failed with a CMake error after a
  clone without `--recursive` or GitHub's "Download ZIP" (#15): the login
  manager submodule was empty. A git checkout now fetches it, anything else
  explains what to download; a stale submodule is reported. The release
  bundle now includes the login manager source, so it can build the
  greeter.
- After a restart, Alt+Tab could fall back to Breeze: an interrupted
  `tests/windowswitcher/e2e.py` left a test copy of the switcher selected,
  and its cleanup removed the copy. The test now restores the real
  switcher in that case, and `verify-all.sh --installed` warns when the
  installed Windows Modern switcher is not the one KWin uses.

## [1.1.2] - 2026-11-12

### Changed

- Tray flyout: the hidden tray icons above Quick Settings are drawn as
  plain launchers (centered icon over its name, a background only on
  hover), so they no longer look like the Quick Settings toggles below.

### Fixed

- No splash screen at login, as the global themes intend: they set the
  splash theme to "none", which Plasma does not know; it is "None".
- Tray flyout: two-line names (e.g. "Display Configuration") spilled
  below the card's hover background; icon size and margins now fit two
  lines. The pages' Back button has an accessible name.
- Log out (Start menu, or anywhere else) did nothing: the lock screen's
  shell overlay symlinked Plasma's logout screen, which Plasma now refuses
  to load from outside the package. The overlay copies it instead, and
  `verify-all.sh --installed` checks the copy is current.
- Login screen: showed Breeze icons, as the greeter's user cannot read the
  icon pack in your home. `install-greeter-live.sh` now installs the pack
  to `/usr/share/icons` and sets it as the greeter's icon theme; the
  greeter uninstall removes both. It also gives the greeter the Windows
  Modern Dark colors (it had Plasma's light default, so the wallpaper
  showed its light picture under a dark desktop); uninstall puts the
  greeter's original settings back. Neither script stops `plasmalogin` any
  more (that would end the running session).

## [1.1.1] - 2026-11-12

### Added

- KDE Store: the color schemes, icons, window decorations and Plasma styles
  (dark and light), the clock, Show desktop and Alt+Tab are now their own
  store items, and the global themes depend on them. Installing a global
  theme from Discover now also installs its look, the Win10OS cursors and
  the Start menu, clock, Show desktop and Alt+Tab widgets (the tray,
  taskbar and the rest still come from `./install.sh`).
- `scripts/store/`: publishing to the KDE Store from the command line
  (`store-publish.py`, driving a Firefox with its own profile, since the
  store has no upload API), clean listing screenshots taken on a temporary
  virtual desktop (`capture.py`), and the global themes' dependencies
  written from the product list (`set-dependencies.py`).

### Fixed

- The color schemes zip unpacked into `color-schemes/color-schemes/` when
  installed from the store, where Plasma does not look: its `.colors` files
  now sit at the top of the zip.

## [1.1.0] - 2026-11-11

### Added

- Quick Settings footer, as in Windows 11: battery level on the left
  (laptops; opens the battery page) and a Settings gear on the right
  (right-click for display, sound, network, power and notification
  settings).
- Prebuilt System Tray and Icon Tasks plugins: CI builds them for each
  supported Fedora and attaches them to releases, keyed by distro, Plasma
  and Qt version. Installing from a release checkout downloads the
  matching build (checksum-verified) and skips the compiler and -devel
  packages; any other checkout, or a system without a match, builds from
  source as before.
- Snap Layouts, as in Windows 11: drag a window towards the top edge, and
  a bar with six layouts (50/50, 66/33, thirds, half + quarters, four
  quarters, 25/50/25) appears at the top centre; hovering a cell outlines
  the target area, dropping snaps the window there (KWin script, with
  `./install.sh shortcuts`).
- `./install.sh shortcuts`: Windows keyboard shortcuts. Win+Up/Down
  maximize, restore, minimize and snap to quarters as on Windows 11 (new
  KWin script), Win+Tab opens Task View, Win+R Run, Win+A Quick Settings,
  Win+N notifications, Win+M / Win+Home minimize all / others, Win+PrtSc
  saves a full screenshot silently, Alt+PrtSc captures the active window.
  Previous keys are backed up; `./uninstall.sh shortcuts` restores them.
- `./install.sh apps`: Haruna (default video player), KWrite, Mission
  Center (Flathub, per user) on Ctrl+Shift+Esc, and Snipping Tool
  behaviour for Spectacle (capture on release, copy, save), and an Up
  button in Dolphin's toolbar as in File Explorer.
- `./install.sh fonts`: Cascadia Mono (Windows 11's monospace font) as the
  fixed-width font, and, when Segoe UI is not installed, Microsoft's open
  Selawik standing in for it (downloaded, checksum-pinned, aliased so
  "Segoe UI" resolves to it). Fonts change only if still distro defaults.
- `./install.sh deps`: Kvantum, Flatpak and the C++ applets' build
  dependencies, so "Everything" works on a fresh machine.
- "Everything" now also installs dependencies, shortcuts and apps.
- `tests/shortcuts/e2e.py` presses every new shortcut in the live session
  and checks the result.
- **Windows 11-style Alt+Tab switcher** (`./install.sh alttab`, included in
  `all`): aspect-correct previews in centered rows, icon + title headers,
  close on hover, rounded focus ring, keyboard navigation across rows. Both
  global themes select it. Comes with a mock-KWin preview tool, QML tests,
  and an end-to-end test that drives a real Alt+Tab in the running KWin.
- `PRODUCT.md`: the product brief — vision, scope, and what is deliberately
  left out.
- CI (GitHub Actions): the repository health check plus a build-and-link check
  of both C++ applets against Fedora's Plasma.
- `scripts/ci-build.sh`, `CONTRIBUTING.md`, `.editorconfig`, `.shellcheckrc`.

### Changed

- Tray flyout: Bluetooth and Brightness & Color (already in Quick
  Settings below), Weather, Vaults and the X11 video bridge no longer sit
  behind the chevron. Pin one, set it to "Always hidden", or let it need
  attention and it shows again. The card grid fits without scrolling.
- Taskbar: no speaker badge on the icons of apps playing audio, as on
  Windows (mute from the tray's volume page). The option stays in the
  taskbar's settings.
- Cursor: the Win10OS cursors (GPL-3.0, Windows 10 style), fetched from
  upstream at a pinned commit by `./install.sh themes` / `lookfeel` when
  not already installed, replace Breeze Light in both global themes.
- "Everything" turns off KWin's Show Desktop effect that slides all windows
  to the screen corners (Windows doesn't), unless you set it yourself.
- Volume, brightness and keyboard-layout pop-ups appear bottom-centre just
  above the taskbar, as on Windows 11, instead of two-thirds down the
  screen (KWin script, installed with `./install.sh shortcuts`).
- Tooltips wait half a second before appearing, like Windows, instead of
  flashing up under every button the pointer crosses.
- Dark theme: selected items in file lists and sidebars (Dolphin, System
  Settings, file dialogs) are a light accent tint with white text, as in
  Windows 11 Explorer, instead of a solid light-blue bar whose white text
  was hard to read.
- Keyboard layouts are labelled by language in the tray, as on Windows
  (`ENG`, `CES`, `DEU` instead of `us`, `cz`, `de`), from XKB's own data so
  every language works. `./install.sh layout` sets it; your own labels are
  kept, and two layouts of one language keep their codes.
  The label uses the clock's text size (the stock widget scaled it to
  the icon cell, larger than the clock on a 48 px panel).
- System tray: the last icons before the clock are always input language,
  network, volume, battery, in that order, as on Windows 11. Other icons
  (apps, Bluetooth, clipboard...) come before them.
- System tray: like Windows 11, only input language, network, volume,
  battery, notifications and the camera-in-use indicator show by default.
  Everything else (apps, Bluetooth, clipboard, brightness...) waits behind
  the chevron until it needs attention or you pin it ("Always shown" in
  the tray settings).
- The Icon Tasks applet is no longer packaged for the KDE Store; like the
  System Tray it is a compiled plugin and ships only in the GitHub bundle.
- The global themes no longer reference Plasma 5's Breeze window and desktop
  switchers, which Plasma 6 no longer ships.
- `verify-all.sh` checks both theme variants, all five applets, layout drift,
  metadata, and shell scripts. `--installed` adds checks of the installed C++
  plugins; Icon Tasks has a new `verify.sh`.
- The System Tray `metadata.json` now declares its `KPlugin.Id`.

### Fixed

- Start menu search: results appearing under a resting pointer took the
  selection, so Enter ran whatever was under the mouse instead of the best
  match. The pointer now selects a result only once it actually moves.
  Result rows are also exposed to screen readers (name, selected).
- Quick Settings flyout: scrolling over the overflow cards (e.g. with a
  touchpad over "Brightness & Color") changed the brightness or volume.
  The wheel now scrolls the card grid and never reaches the applet's icon.
- "Recent Files" in Dolphin's Places panel drew a dark-gray line-art
  document that clashed with the yellow folder icons around it. The pack's
  `document-open-recent` is now a full-colour white document with a blue
  clock badge, in the style of the rest of the Places icons (the actions
  and places variants are identical, since Qt resolves the name to
  `actions/` first).
- Dolphin's status bar: the capacity bar and the "228 GiB free" text were
  squashed to a sliver with our Kvantum style (upstream bug 483172 —
  negative margins in `StatusBarSpaceInfo`). Fedora's dolphin is now
  locally rebuilt with the upstream fix (`scripts/fix-dolphin-statusbar.sh`,
  release tag `.wm1`); the next `dnf upgrade` replaces it — from Dolphin
  26.12 the stock package contains the fix, so nothing needs re-running.
- Installer conditions written as `cmd | grep -q` could come out false
  under `pipefail` when `cmd` printed a lot (`commit-icons.sh` skipped
  re-enabling tracking of the icon pack); all now read the output first.
- System tray: network, volume and (on laptops) battery always show, as on
  Windows. The battery disappeared behind the chevron when the laptop was
  full and on the charger, because Plasma marks it passive then.
- Login screen: builds and runs again on Plasma 6.8. Plasma Login Manager
  is pinned to 6.8.2 (the 6.6 build needed a libPlasmaQuick that Plasma
  6.8 no longer ships), the patch is rebased, and the theme follows 6.8's
  greeter interface (event filter, session selection, security-key
  messages). `--test` now loads your own copy of the theme.
- Login screen: live network and battery icons (the network icon was
  fixed), the date in your language, and the inert accessibility button
  is now an on-screen keyboard toggle, shown when one is available.
- Greeter uninstall could put back an outdated login greeter: it restored
  the `.orig` backup even when a package update had already replaced the
  patched greeter, and even when the backup needed libraries a Plasma
  update had removed (it would no longer start). It now does nothing when
  the greeter is the distro's own file, never restores a backup that
  doesn't link, and the installer refreshes the backup after updates.
- Lock screen: the network, volume and battery icons show the real state
  (signal strength, mute and level, charge and charging) instead of fixed
  "full" icons; the battery icon hides on machines without one.
- Lock screen: the date follows your language ("středa 11. listopadu"),
  the time is centred over it, and media controls appear again (a wrong
  config name had switched them off for good).
- Dark theme: the mouse cursor theme it set did not exist, so the cursor
  fell back (for GTK apps too). Both themes now use an installed cursor
  theme (now Win10OS, see Changed).
- `./install.sh themes` run on its own now applies the dark Plasma theme;
  it asked for a theme named `Windows-modern`, which does not exist.
- Clock: time and date now share the normal UI font size, as on Windows
  (the time used to grow with the panel and the date was shrunk to 65 %),
  and the date shows the full year (`11.11.2026`). The clock cell now
  sizes to its text; a longer date used to overflow a square cell. The
  "Compact padding" setting is gone with the old sizing.
- Switches: no more white (dark theme) or black (light theme) rim on the
  left of a switched-on switch. The off state now looks like Windows 11
  (grey outline, grey knob). Both SVGs are generated by
  `scripts/gen-switch-svg.py` and checked by `tests/theme/check-switch.py`.
- Show Desktop: the second click restores the windows again. It now uses
  KWin's show-desktop mode (the same state as Win+D) instead of minimizing
  windows one by one, which lost track of them mid-way.
- Start menu: each keystroke in the search field ran the search twice (a
  duplicate change signal) and logged a warning.
- Start menu: the Start button is exposed to screen readers and other
  accessibility tools (it was missing from the accessibility tree).
- Installing a C++ applet no longer stops Plasma Shell before asking for
  the password; cancelling the prompt used to leave the desktop without a
  shell. The plugin is installed as a new file, so the running shell is not
  disturbed, and any later failure restarts the shell.
- The C++ applets no longer set `KPlugin.Id` in their embedded metadata
  (KF6 derives it from the file name and warns about an explicit one).
- Icon Tasks: the task right-click handler matches upstream Plasma 6.8
  (no exclusive-grab gesture policy).
- Installing several applets at once (`./install.sh applets` or `all`) no
  longer leaves the desktop without Plasma Shell: the C++ applet installers
  stop it, and the final restart now also starts a stopped shell.
- System tray: the Quick Settings flyout fits its content instead of
  showing an empty band above the toggles, and the hidden-icon tiles line
  up with the toggles.
- Digital Clock: the flyout's date line uses the locale's own long date
  without the year ("středa 11. listopadu", not "středa, listopadu 11").
- Icon Tasks: the window-preview tooltip no longer logs layout warnings
  every time it opens.
- KWin settings applied by the installer (Alt+Tab switcher, border size,
  per-monitor Alt+Tab) now take effect immediately. The reload request was
  sent as a D-Bus signal, which KWin ignores, so they only applied after
  logging out.
- **Icon Tasks builds and loads on Plasma 6.8.** libplasma 6.8 dropped
  `PlasmaQuick::SharedQmlEngine` and bumped its sonames; the tooltip now loads
  its default content with a plain `QQmlComponent`.
- Uninstalling Icon Tasks no longer deletes the distro's stock icons-only task
  manager. Installing moves it aside to `/var/lib/windows-modern/backup/` and
  uninstalling restores it.
- System Tray: no crash when a plugin is unregistered twice, no duplicate or
  leaked tray entries when a status-notifier service registers twice, no
  dangling pointer when a tray icon disappears while its menu is being fetched,
  and themed tray icons no longer revert after an icon-theme-path change.
- Icon Tasks: no crash while the tooltip is still loading, and hovering no
  longer creates a tooltip window just to hide it.
- Digital Clock: time-zone offsets such as −7:30 now read "7:30 earlier"
  instead of "8:-30 earlier".
- Start Menu: right-clicking a search result always resolves the right app,
  even after the app list is re-sorted or apps are installed/removed, and app
  actions are triggered on the correct row.
- The session lock screen is built in a staging directory and swapped in
  atomically; a failed install can no longer leave a broken shell overlay.
  Old overlay backups are capped at two.
- The release bundle now contains `scripts/` (installing from a downloaded
  release previously failed immediately) and is built from the committed tree,
  so local build output is never shipped.
- Stale artifacts in `dist/` are no longer uploaded with a new release, and
  `package.sh` fails if component versions disagree with the release version.
- The panel layout scripts no longer contain a dead "fallback" that re-added
  the same task-manager ID.
- `verify-all.sh` now exits non-zero when a check fails (it previously always
  passed, so the release gate never fired).

### Security

- The boot greeter is no longer built as root: `install-greeter-live.sh`
  builds as the invoking user and only copies the finished binary into `/usr`.
  It refuses to overwrite a greeter binary that carries file capabilities and
  keeps its SELinux label.
- `install-greeter.sh` stashes local changes in the PLM submodule instead of
  running `git reset --hard`.
- `update-plm.sh` only accepts upstream release branches and tags, refuses to
  run on a dirty submodule, prints the resolved commit, and always reverts its
  patches.
- The System Tray installer no longer runs root scripts from `/tmp`.

## [1.0.0]

Initial release.
