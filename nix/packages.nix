# SPDX-License-Identifier: GPL-3.0-or-later
# Declarative package builders reusing the single-source materializer,
# appearance-packages.py, translations compiler, and native C++/KWin6 plugin recipes.
{ pkgs, repoRoot ? ../. }:
let
  lib = pkgs.lib;
  k = pkgs.kdePackages;
  qtPluginPrefix = k.qtbase.qtPluginPrefix;

  pythonEnv = pkgs.python3.withPackages (ps: [
    ps.pillow
    ps.fonttools
    ps.pygobject3
  ]);

  cleanRepo = lib.cleanSourceWith {
    src = repoRoot;
    filter = path: type:
      let
        n = baseNameOf path;
        rel = lib.removePrefix (toString repoRoot + "/") (toString path);
      in
      !(n == ".git"
        || n == "__pycache__"
        || n == "wm-build"
        || n == "build"
        || n == "dist"
        || lib.hasPrefix "build-" n
        || rel == "26H2"
        || lib.hasPrefix "26H2/" rel
        || rel == "native-assets"
        || lib.hasPrefix "native-assets/" rel);
  };

  # Materialize untracked native packages from canonical core/modules/platform/packaging
  # sources when building from a Git checkout; no-op on already-materialized archives.
  materializedSrc = pkgs.runCommand "windows-modern-materialized-src" {
    nativeBuildInputs = [ pythonEnv ];
  } ''
    cp -r ${cleanRepo} "$out"
    chmod -R u+w "$out"
    if [ -f "$out/core/source-map.json" ]; then
      python3 -I "$out/scripts/materialize-modules.py" --write
    fi
  '';

  plasmaBuildInputs = with k; [
    qtbase qtdeclarative kconfig ki18n kio kservice kwindowsystem kxmlgui
    kglobalaccel knotifications kpackage kiconthemes kjobwidgets kitemmodels
    libplasma plasma-workspace plasma-activities plasma-activities-stats libksysguard
  ];

  buildPlasmaPlugin = { pname, subPath, pluginId, renameIconTasks ? false, namespace ? "applets" }:
    pkgs.stdenv.mkDerivation {
      pname = "windows-modern-${pname}";
      version = k.plasma-workspace.version;
      src = "${materializedSrc}/${subPath}";
      nativeBuildInputs = [ pkgs.cmake pkgs.ninja k.extra-cmake-modules k.qttools pythonEnv ];
      buildInputs = plasmaBuildInputs;
      dontUseCmakeConfigure = true;
      dontUseNinjaBuild = true;
      dontUseNinjaInstall = true;
      dontWrapQtApps = true;
      postPatch = lib.optionalString renameIconTasks ''
        python3 - <<'PY'
        from pathlib import Path
        old = "org.kde.plasma.icontasks"
        new = "org.kde.windowsmodern.icontasks"
        for path in Path(".").rglob("*"):
            if path.is_file() and path.suffix in (".qml", ".js", ".txt", ".cpp", ".h", ".json", ".xml", ".cmake"):
                text = path.read_text(encoding="utf-8")
                if old in text:
                    path.write_text(text.replace(old, new), encoding="utf-8")
        PY
      '';
      configurePhase = ''
        runHook preConfigure
        cmake -S . -B wm-build -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$out"
        runHook postConfigure
      '';
      buildPhase = ''
        runHook preBuild
        cmake --build wm-build --parallel "$NIX_BUILD_CORES"
        runHook postBuild
      '';
      installPhase = ''
        runHook preInstall
        cmake --install wm-build
        if [ ! -e "$out/${qtPluginPrefix}/plasma/${namespace}/${pluginId}.so" ] && [ -f "wm-build/lib/plasma/${namespace}/${pluginId}.so" ]; then
          install -Dm755 "wm-build/lib/plasma/${namespace}/${pluginId}.so" "$out/${qtPluginPrefix}/plasma/${namespace}/${pluginId}.so"
        fi
        runHook postInstall
      '';
    };

  icontasks = buildPlasmaPlugin {
    pname = "icontasks";
    subPath = "plasma/applets/org.kde.windowsmodern.icontasks";
    pluginId = "org.kde.windowsmodern.icontasks";
    renameIconTasks = true;
  };

  systemtray = buildPlasmaPlugin {
    pname = "systemtray";
    subPath = "plasma/applets/org.kde.windowsmodern.systemtray";
    pluginId = "org.kde.windowsmodern.systemtray";
  };

  contextmenu = buildPlasmaPlugin {
    pname = "contextmenu";
    subPath = "plasma/containmentactions/org.kde.windowsmodern.contextmenu";
    pluginId = "org.kde.windowsmodern.contextmenu";
    namespace = "containmentactions";
  };

  roundedcorners = pkgs.stdenv.mkDerivation {
    pname = "windows-modern-roundedcorners";
    version = k.kwin.version;
    src = "${materializedSrc}/plasma/kwineffects/org.kde.windowsmodern.roundedcorners";
    nativeBuildInputs = [ pkgs.cmake pkgs.ninja pkgs.pkg-config k.extra-cmake-modules k.qttools ];
    buildInputs = plasmaBuildInputs ++ [
      k.kwin k.kdecoration
      pkgs.wayland pkgs.libepoxy pkgs.libdrm
      pkgs.vulkan-headers pkgs.vulkan-loader
      (pkgs.libxcb or pkgs.xorg.libxcb)
    ];
    dontUseCmakeConfigure = true;
    dontUseNinjaBuild = true;
    dontUseNinjaInstall = true;
    dontWrapQtApps = true;
    configurePhase = ''
      runHook preConfigure
      cmake -S . -B wm-build -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$out"
      runHook postConfigure
    '';
    buildPhase = ''
      runHook preBuild
      cmake --build wm-build --parallel "$NIX_BUILD_CORES"
      runHook postBuild
    '';
    installPhase = ''
      runHook preInstall
      so_path="$(find wm-build -name 'kwin_effect_windowsmodern_corners.so' -print -quit)"
      [ -n "$so_path" ] || { echo "Missing built kwin_effect_windowsmodern_corners.so" >&2; exit 1; }
      install -Dm755 "$so_path" "$out/${qtPluginPrefix}/kwin/effects/plugins/kwin_effect_windowsmodern_corners.so"
      runHook postInstall
    '';
  };

  stockKvantum = pkgs.qt6Packages.qtstyleplugin-kvantum;
  kvantum = if stockKvantum.version == "1.1.9" then
    stockKvantum.overrideAttrs (old: {
      patches = (old.patches or [ ]) ++ [ "${materializedSrc}/app-decorations/kvantum/live-reload-1.1.9.patch" ];
    })
  else
    stockKvantum;

  translations = pkgs.runCommand "windows-modern-translations" {
    nativeBuildInputs = [ pythonEnv pkgs.gettext ];
  } ''
    mkdir -p "$out/share/locale"
    python3 "${materializedSrc}/scripts/install-translations.py" --locale-dir "$out/share/locale"
  '';

  # Pure declarative appearance package (Plasma desktoptheme dark/light, unified look-and-feel,
  # Aurorae decorations, color schemes, Kvantum themes, QML applets, KWin scripts/switcher,
  # icons, and wallpapers) reusing appearance-packages.py as single source of truth.
  theme = pkgs.stdenvNoCC.mkDerivation {
    pname = "windows-modern-theme";
    version = "26H2";
    src = materializedSrc;
    nativeBuildInputs = [ pythonEnv ];
    dontBuild = true;
    installPhase = ''
      runHook preInstall
      stage="$(mktemp -d)"
      python3 scripts/theme/appearance-packages.py "$stage" --component runtime

      mkdir -p "$out/share/plasma/plasmoids" \
               "$out/share/kwin/scripts" \
               "$out/share/kwin/tabbox" \
               "$out/share/aurorae" \
               "$out/share/icons" \
               "$out/share/wallpapers" \
               "$out/share/windows-modern"

      cp -r "$stage/desktoptheme" "$out/share/plasma/desktoptheme"
      cp -r "$stage/look-and-feel" "$out/share/plasma/look-and-feel"
      cp -r "$stage/aurorae" "$out/share/aurorae/themes"
      cp -r "$stage/color-schemes" "$out/share/color-schemes"
      cp -r "$stage/Kvantum" "$out/share/Kvantum"
      rm -rf "$stage"

      for applet in plasma/applets/*; do
        [ -d "$applet" ] || continue
        cp -r "$applet" "$out/share/plasma/plasmoids/$(basename "$applet")"
      done
      for kscript in plasma/kwinscripts/*; do
        [ -d "$kscript" ] || continue
        cp -r "$kscript" "$out/share/kwin/scripts/$(basename "$kscript")"
      done
      if [ -d plasma/kwinswitcher/org.kde.windowsmodern.alttab ]; then
        cp -r plasma/kwinswitcher/org.kde.windowsmodern.alttab "$out/share/kwin/tabbox/"
      fi

      cp -r icons/windows-modern "$out/share/icons/windows-modern"
      cp -r icons/windows-modern-light "$out/share/icons/windows-modern-light"

      cp -rL scripts "$out/share/windows-modern/scripts"
      cp -r color-schemes "$out/share/windows-modern/color-schemes"
      runHook postInstall
    '';
  };

  plymouth = pkgs.stdenvNoCC.mkDerivation {
    pname = "windows-modern-plymouth";
    version = "26H2";
    src = materializedSrc;
    nativeBuildInputs = [ pythonEnv ];
    dontBuild = true;
    installPhase = ''
      runHook preInstall
      python3 scripts/theme/boot-frames.py "$out/share/plymouth/themes/windows-modern"
      runHook postInstall
    '';
  };

  buildPrivateAssets = { source, installFonts ? true, installCursors ? true, installSounds ? true }:
    assert lib.assertMsg (source != null)
      "windowsModern.privateAssets.source must point to ./native-assets or a local Windows 11 26H2 directory when privateAssets.enable = true.";
    pkgs.stdenvNoCC.mkDerivation {
      pname = "windows-modern-26h2-private-assets";
      version = "26300.9974";
      src = materializedSrc;
      nativeBuildInputs = [ pythonEnv pkgs.icoutils pkgs.librsvg ];
      dontBuild = true;
      installPhase = ''
        runHook preInstall
        mkdir -p "$out/share/windows-modern" \
                 "$out/share/icons" \
                 "$out/share/wallpapers" \
                 "$out/share/fonts/truetype/windows-modern-26h2" \
                 "$out/share/sounds"

        if [ -f "${source}/core/manifest.json" ]; then
          cp -r "${source}/core" "$out/share/windows-modern/native-assets"
          chmod -R u+w "$out/share/windows-modern/native-assets"
          cp -r "${source}/shell-assets" "$out/share/windows-modern/shell-assets"
          chmod -R u+w "$out/share/windows-modern/shell-assets"
          python3 -I scripts/check-native-icon-import.py --check-light \
            "$out/share/windows-modern/native-assets" scripts/native-assets-map.json
          python3 -I scripts/check-native-wallpaper.py \
            "$out/share/windows-modern/native-assets" "$out/share/windows-modern/native-assets/wallpapers/Windows-modern" Windows-modern
          python3 -I scripts/check-native-wallpaper.py \
            "$out/share/windows-modern/native-assets" "$out/share/windows-modern/native-assets/wallpapers/Windows-modern-lock" Windows-modern-lock
          python3 -I scripts/import-shell-assets.py --verify "$out/share/windows-modern/shell-assets"
          ${lib.optionalString installCursors ''
            cp -r "${source}/cursors" "$TMPDIR/wm-cursors"
            chmod -R u+w "$TMPDIR/wm-cursors"
            python3 -I scripts/import-cursor-assets.py --repair-symlinks "$TMPDIR/wm-cursors"
            cp -r "$TMPDIR/wm-cursors/Windows-Modern-26H2" "$out/share/icons/Windows-Modern-26H2"
          ''}
        else
          python3 -I scripts/import-windows-assets.py "${source}" \
            --output "$out/share/windows-modern/native-assets"
          python3 -I scripts/check-native-icon-import.py --check-light \
            "$out/share/windows-modern/native-assets" scripts/native-assets-map.json
          python3 -I scripts/import-shell-assets.py "${source}" \
            --output "$out/share/windows-modern/shell-assets"
          ${lib.optionalString installCursors ''
            python3 -I scripts/import-cursor-assets.py "${source}" \
              --output "$TMPDIR/wm-cursors"
            cp -r "$TMPDIR/wm-cursors/Windows-Modern-26H2" "$out/share/icons/Windows-Modern-26H2"
          ''}
        fi

        cp -r icons/windows-modern "$out/share/icons/windows-modern"
        chmod -R u+w "$out/share/icons/windows-modern"
        cp -r "$out/share/windows-modern/native-assets/icons/." "$out/share/icons/windows-modern/"

        cp -r icons/windows-modern-light "$out/share/icons/windows-modern-light"
        chmod -R u+w "$out/share/icons/windows-modern-light"
        cp -r "$out/share/windows-modern/native-assets/icons-light/." "$out/share/icons/windows-modern-light/"

        cp -r "$out/share/windows-modern/native-assets/wallpapers/Windows-modern" "$out/share/wallpapers/Windows-modern"
        cp -r "$out/share/windows-modern/native-assets/wallpapers/Windows-modern-lock" "$out/share/wallpapers/Windows-modern-lock"

        ${lib.optionalString installFonts ''
          for f in "$out/share/windows-modern/native-assets/fonts/"*.ttf; do
            [ -f "$f" ] && cp -f "$f" "$out/share/fonts/truetype/windows-modern-26h2/"
          done
        ''}

        ${lib.optionalString installSounds ''
          for st in windows-modern windows-modern-light; do
            if [ -d "$out/share/windows-modern/native-assets/sounds/$st" ]; then
              cp -r "$out/share/windows-modern/native-assets/sounds/$st" "$out/share/sounds/$st"
            fi
          done
        ''}
        runHook postInstall
      '';
    };

  bundledAssets = repoRoot + "/native-assets";
  hasBundledAssets = builtins.pathExists (bundledAssets + "/core/manifest.json");

  applets = pkgs.symlinkJoin {
    name = "windows-modern-applets-${k.plasma-workspace.version}";
    paths = [ icontasks systemtray contextmenu ]
      ++ [ roundedcorners ];
  };

  suite = pkgs.symlinkJoin {
    name = "windows-modern-suite-26H2";
    paths = (lib.optional hasBundledAssets (buildPrivateAssets { source = bundledAssets; })) ++ [
      theme
      icontasks
      systemtray
      contextmenu
      roundedcorners
      kvantum
      translations
    ];
  };
in
{
  inherit
    pythonEnv
    materializedSrc
    theme
    icontasks
    systemtray
    contextmenu
    roundedcorners
    applets
    kvantum
    translations
    plymouth
    suite
    buildPrivateAssets;
  default = suite;
}
