#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Exact-path transaction for the reversible NixOS desktop test install."""
import argparse
import errno
import hashlib
import json
import os
from pathlib import Path
import shutil
import shlex
import stat
import subprocess
import sys
import tempfile

CONFIG = Path(os.environ.get("XDG_CONFIG_HOME", Path.home() / ".config")).absolute()
DATA = Path(os.environ.get("XDG_DATA_HOME", Path.home() / ".local/share")).absolute()
APP_STATE = Path(os.environ.get("XDG_STATE_HOME", Path.home() / ".local/state")).absolute()
DOMAINS = ["plasma_applet_org.kde.windowsmodern." + n for n in
           ("startmenu", "systemtray", "digitalclock", "icontasks", "search", "showdesktop", "taskview")]
DOMAINS.extend(("plasma_shell_org.kde.windowsmodern.lockscreen", "plasma_containmentactions_org.kde.windowsmodern.contextmenu"))
LANGUAGES = (
    "zh_CN", "zh_SG", "zh_Hans",
    "zh_TW", "zh_HK", "zh_Hant",
    "ja", "ja_JP",
    "ko", "ko_KR",
    "de", "de_DE",
    "fr", "fr_FR",
    "es", "es_ES",
    "ru", "ru_RU",
    "pt_BR", "pt",
    "it", "it_IT",
)
CONFIG_NAMES = (
    "kdeglobals", "kdedefaults", "kwinrc", "kscreenlockerrc", "plasmarc",
    "plasmashellrc", "plasma-org.kde.plasma.desktop-appletsrc", "kcminputrc",
    "ksplashrc", "kglobalshortcutsrc", "Kvantum/kvantum.kvconfig",
    "kvantum.kvconfig", "gtk-3.0/settings.ini", "gtk-4.0/settings.ini",
    "xsettingsd/xsettingsd.conf", "mimeapps.list", "plasmanotifyrc", "plasma_workspace.notifyrc", "spectaclerc", "dolphinrc", "konsolerc", "konsolestaterc", "dolphinstaterc",
    "kcmicons", "kxkbrc", "environment.d/90-windows-modern-test.conf",
    "systemd/user/plasma-plasmashell.service.d/90-windows-modern-test.conf",
)
APP_IDS = ("org.kde.windowsmodern.startmenu", "org.kde.windowsmodern.showdesktop",
           "org.kde.windowsmodern.digitalclock", "org.kde.windowsmodern.search",
           "org.kde.windowsmodern.taskview")
KONSOLE_LAUNCHER = "windowsmodern-konsole.desktop"
KONSOLE_SYSTEM_LAUNCHER = "org.kde.konsole.desktop"
DOLPHIN_LAUNCHER = "windowsmodern-dolphin.desktop"
DOLPHIN_SYSTEM_LAUNCHER = "org.kde.dolphin.desktop"
KWIN_EFFECTS_REL_DIR = Path("qt-6/plugins/kwin/effects/plugins")
KWIN_CORNERS_PREFIX = "kwin_effect_windowsmodern_corners"
KWIN_CORNERS_REL = KWIN_EFFECTS_REL_DIR / (KWIN_CORNERS_PREFIX + ".so")

def kwin_effects_dir():
    return (DATA.parent / "lib" / KWIN_EFFECTS_REL_DIR).absolute()

def kwin_corners_effect_id(token=None):
    if token:
        clean = str(token).strip().lower()
        if len(clean) >= 16 and all(c in "0123456789abcdef" for c in clean[:16]):
            return f"{KWIN_CORNERS_PREFIX}_{clean[:16]}"
    return KWIN_CORNERS_PREFIX

def kwin_corners_target(token=None):
    return (kwin_effects_dir() / (kwin_corners_effect_id(token) + ".so")).absolute()

def is_kwin_corners_plugin(path):
    path = Path(path).absolute()
    if path.parent != kwin_effects_dir():
        return False
    name = path.name
    if name == KWIN_CORNERS_PREFIX + ".so":
        return True
    if name.startswith(KWIN_CORNERS_PREFIX + "_") and name.endswith(".so"):
        suffix = name[len(KWIN_CORNERS_PREFIX) + 1 : -3]
        return len(suffix) == 16 and all(c in "0123456789abcdef" for c in suffix)
    return False

def existing_kwin_corners_plugins():
    eff_dir = kwin_effects_dir()
    if not eff_dir.is_dir() or eff_dir.is_symlink():
        return []
    return sorted(p.absolute() for p in eff_dir.iterdir() if is_kwin_corners_plugin(p))

def exists(path):
    return path.exists() or path.is_symlink()

def validate(path, *, allow_corners_parent=False):
    path = Path(path).absolute()
    if ".." in path.parts:
        raise ValueError("Invalid backup path: " + str(path))
    # Only these two app-owned state files may be modified outside data/config.
    if path in (APP_STATE / "dolphinstaterc", APP_STATE / "konsolestaterc"):
        if APP_STATE.is_symlink():
            raise RuntimeError("Refusing to write through managed state directory: " + str(APP_STATE))
        return path
    eff_dir = kwin_effects_dir()
    local_root = DATA.parent
    if is_kwin_corners_plugin(path) or (
        allow_corners_parent
        and path.is_relative_to(local_root)
        and path != local_root
        and eff_dir.is_relative_to(path)
    ):
        if local_root.is_symlink():
            raise RuntimeError("Refusing to write through managed directory: " + str(local_root))
        for parent in path.parents:
            if parent == local_root:
                break
            if parent.is_symlink():
                raise RuntimeError("Refusing to write through managed directory: " + str(parent))
        return path
    for root in (CONFIG, DATA):
        if path.is_relative_to(root) and path != root:
            # Do not descend through a Home Manager or other external symlink.
            for parent in path.parents:
                if parent == root:
                    break
                if parent.is_symlink():
                    raise RuntimeError("Refusing to write through managed directory: " + str(parent))
            return path
    raise ValueError("Target outside the desktop user's data/config: " + str(path))

def make_writable(path, *, files=False):
    # Never chmod a symlink (including Nix store links in copied packages).
    if path.is_symlink() or not path.exists():
        return
    mode = path.stat().st_mode
    if stat.S_ISDIR(mode):
        path.chmod(mode | stat.S_IRUSR | stat.S_IWUSR | stat.S_IXUSR)
        for child in path.iterdir():
            if not child.is_symlink() and (files or child.is_dir()):
                make_writable(child, files=files)
    elif files and stat.S_ISREG(mode):
        path.chmod(mode | stat.S_IRUSR | stat.S_IWUSR)


def remove(path):
    if path.is_symlink() or path.is_file():
        path.unlink()
    elif path.is_dir():
        make_writable(path)
        shutil.rmtree(path)


def copy(src, dst):
    if src.is_symlink():
        dst.symlink_to(os.readlink(src))
    elif src.is_dir():
        shutil.copytree(src, dst, symlinks=True)
    else:
        shutil.copy2(src, dst)


def replace(src, dst, *, writable=False):
    dst = validate(dst)
    dst.parent.mkdir(parents=True, exist_ok=True)
    # Reserve unique names; both renames must stay within dst.parent.
    # Cross-parent directory renames require write access to the directory
    # itself on Linux, even when both parents are writable.
    reservation = Path(tempfile.mkdtemp(prefix=".wm-test-", dir=dst.parent))
    new = reservation.with_name(reservation.name + "-new")
    previous = reservation.with_name(reservation.name + "-previous")
    committed = False
    try:
        copy(src, new)
        if writable:
            make_writable(new, files=True)
        if exists(dst):
            dst.rename(previous)
        try:
            new.rename(dst)
        except BaseException:
            if exists(previous):
                previous.rename(dst)
            raise
        committed = True
    finally:
        remove(new)
        # If rollback itself fails, leave the previous directory intact.
        if committed:
            remove(previous)
        reservation.rmdir()


def atomic_json(path, data):
    path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile("w", encoding="utf-8", dir=path.parent, delete=False) as out:
        json.dump(data, out, indent=2, ensure_ascii=False)
        out.write("\n")
        name = out.name
    os.replace(name, path)

def rewrite_desktop_launcher(source, destination, executable_path):
    destination.parent.mkdir(parents=True, exist_ok=True)
    lines = []
    for line in source.read_text(encoding="utf-8").splitlines():
        if line.startswith("Exec="):
            _, command = line.split("=", 1)
            args = shlex.split(command)
            suffix = command[len(args[0]):] if args else ""
            line = f"Exec={executable_path}{suffix}"
        elif line.startswith("TryExec="):
            line = f"TryExec={executable_path}"
        elif line == "DBusActivatable=true":
            line = "DBusActivatable=false"
        lines.append(line)
    destination.write_text("\n".join(lines) + "\n", encoding="utf-8")


TYPOGRAPHY_FONTCONFIG_NAME = "fontconfig/conf.d/25-windows-modern-typography.conf"
TYPOGRAPHY_FONTCONFIG_XML = """<?xml version="1.0"?>
<!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
<!-- Windows 11 Theme for KDE Plasma: preserve true Variable/Multi-weight font
     instances (Medium / SemiBold / Bold) when kdeglobals carries style=Regular,
     avoid FreeType synthetic double-emboldening, and order Segoe UI CJK fallbacks. -->
<fontconfig>
  <match target="pattern">
    <test name="weight" compare="not_eq">
      <const>regular</const>
    </test>
    <test name="style" compare="eq">
      <string>Regular</string>
    </test>
    <edit name="style" mode="delete"/>
  </match>
  <match target="pattern">
    <test name="weight" compare="not_eq">
      <const>regular</const>
    </test>
    <test name="style" compare="eq">
      <string>Normal</string>
    </test>
    <edit name="style" mode="delete"/>
  </match>
  <match target="pattern">
    <test name="slant" compare="not_eq">
      <const>roman</const>
    </test>
    <test name="style" compare="eq">
      <string>Regular</string>
    </test>
    <edit name="style" mode="delete"/>
  </match>
  <match target="pattern">
    <test name="family"><string>Segoe UI</string></test>
    <test name="lang" compare="contains"><string>ja</string></test>
    <edit name="family" mode="append" binding="same">
      <string>Yu Gothic UI</string>
      <string>Noto Sans CJK JP</string>
    </edit>
  </match>
  <match target="pattern">
    <test name="family"><string>Segoe UI</string></test>
    <test name="lang" compare="contains"><string>ko</string></test>
    <edit name="family" mode="append" binding="same">
      <string>Malgun Gothic</string>
      <string>Noto Sans CJK KR</string>
    </edit>
  </match>
  <match target="pattern">
    <test name="family"><string>Segoe UI</string></test>
    <test name="lang" compare="contains"><string>zh-tw</string></test>
    <edit name="family" mode="append" binding="same">
      <string>Microsoft JhengHei UI</string>
      <string>Noto Sans CJK TC</string>
    </edit>
  </match>
  <match target="pattern">
    <test name="family"><string>Segoe UI</string></test>
    <test name="lang" compare="contains"><string>zh-hk</string></test>
    <edit name="family" mode="append" binding="same">
      <string>Microsoft JhengHei UI</string>
      <string>Noto Sans CJK HK</string>
      <string>Noto Sans CJK TC</string>
    </edit>
  </match>
  <match target="pattern">
    <test name="family"><string>Segoe UI</string></test>
    <edit name="family" mode="append" binding="same">
      <string>Microsoft YaHei UI</string>
      <string>Microsoft YaHei</string>
      <string>Noto Sans CJK SC</string>
      <string>Noto Sans CJK TC</string>
      <string>Noto Sans CJK JP</string>
      <string>Noto Sans CJK KR</string>
    </edit>
  </match>
  <match target="pattern">
    <test name="family"><string>Segoe UI Variable</string></test>
    <edit name="family" mode="append" binding="same">
      <string>Microsoft YaHei UI</string>
      <string>Microsoft YaHei</string>
      <string>Noto Sans CJK SC</string>
      <string>Noto Sans CJK TC</string>
      <string>Noto Sans CJK JP</string>
      <string>Noto Sans CJK KR</string>
    </edit>
  </match>
</fontconfig>
"""


def can_manage_user_fontconfig():
    return not (CONFIG / "fontconfig").is_symlink() and not (CONFIG / "fontconfig/conf.d").is_symlink()


def stage_local_26h2_fonts(state):
    fonts_out = state / "staged-fonts-26h2"
    remove(fonts_out)
    native_fonts = state / "native/fonts"
    if not native_fonts.is_dir():
        raise RuntimeError("Missing verified 26H2 fonts in " + str(native_fonts))
    selected = sorted(p for p in native_fonts.glob("*.ttf") if p.is_file() and not p.is_symlink())
    if not selected:
        raise RuntimeError("No verified 26H2 TrueType fonts found in " + str(native_fonts))
    fonts_out.mkdir(parents=True, exist_ok=True)
    for src in selected:
        shutil.copy2(src, fonts_out / src.name)
    fc_out = state / "staged-fontconfig"
    remove(fc_out)
    fc_out.mkdir(parents=True, exist_ok=True)
    (fc_out / "25-windows-modern-typography.conf").write_text(TYPOGRAPHY_FONTCONFIG_XML, encoding="utf-8")


def plan(root, state, profile):
    native = state / "native"
    result = {}
    def packages(source, destination):
        for path in sorted(source.iterdir()):
            if path.is_dir() or path.suffix == ".colors":
                result[destination / path.name] = path
    appearance = state / "staged-appearance"
    packages(appearance / "color-schemes", DATA / "color-schemes")
    packages(appearance / "Kvantum", CONFIG / "Kvantum")
    packages(appearance / "aurorae", DATA / "aurorae/themes")
    packages(appearance / "desktoptheme", DATA / "plasma/desktoptheme")
    packages(appearance / "look-and-feel", DATA / "plasma/look-and-feel")
    for kind, dest in (("layout-templates", "plasma/layout-templates"),
                       ("windowswitcher", "kwin/tabbox"),
                       ("kwinscripts", "kwin/scripts")):
        packages(root / "plasma" / kind, DATA / dest)
    for name in APP_IDS:
        result[DATA / "plasma/plasmoids" / name] = root / "plasma/applets" / name
    packages(native / "wallpapers", DATA / "wallpapers")
    result[DATA / "windows-modern/native-assets"] = native
    result[DATA / "sounds/windows-modern"] = native / "sounds/windows-modern"
    result[DATA / "sounds/windows-modern-light"] = native / "sounds/windows-modern-light"
    result[DATA / "icons/windows-modern"] = state / "staged-icons"
    result[DATA / "icons/windows-modern-light"] = state / "staged-icons-light"
    result[DATA / "icons/Windows-Modern-26H2"] = state / "cursors/Windows-Modern-26H2"
    result[DATA / "windows-modern/shell-assets"] = state / "shell-assets"
    result[DATA / "fonts/windows-modern-26h2"] = state / "staged-fonts-26h2"
    if can_manage_user_fontconfig():
        result[CONFIG / TYPOGRAPHY_FONTCONFIG_NAME] = state / "staged-fontconfig/25-windows-modern-typography.conf"
    result[DATA / "plasma/shells/org.kde.plasma.desktop"] = state / "staged-shell"
    result[DATA / "applications/windowsmodern-screenshot.desktop"] = root / "config/applications/windowsmodern-screenshot.desktop"
    qt_prefix = "lib/qt-6/plugins"
    if (profile / "wm-qt-plugin-prefix").is_file():
        qt_prefix = (profile / "wm-qt-plugin-prefix").read_text(encoding="utf-8").strip() or qt_prefix
    corners_token = ""
    if (profile / "wm-token-roundedcorners").is_file():
        corners_token = (profile / "wm-token-roundedcorners").read_text(encoding="utf-8").strip()
    corners_so = profile / qt_prefix / "kwin/effects/plugins/kwin_effect_windowsmodern_corners.so"
    if corners_so.is_file():
        # Stage under a content-addressed filename so kwin_wayland's Qt QLibraryStore
        # (which caches loaded plugins by file path for the entire Wayland session)
        # always dlopens the exact current build without requiring session logout.
        result[kwin_corners_target(corners_token)] = corners_so.resolve()
    for name in ("org.kde.haruna.desktop", "org.kde.kwrite.desktop", "org.kde.kate.desktop",
                 "kvantummanager.desktop"):
        desktop = profile / "share/applications" / name
        if not desktop.is_file():
            if name in ("org.kde.kate.desktop", "kvantummanager.desktop"):
                continue
            raise RuntimeError("Built application launcher missing: " + name)
        # The profile is deliberately not a global system package. Bind the
        # copied launchers to its actual binaries rather than session PATH.
        launcher = state / "staged-launchers" / name
        launcher.parent.mkdir(parents=True, exist_ok=True)
        lines = []
        has_nodisplay = False
        for line in desktop.read_text(encoding="utf-8").splitlines():
            if line.startswith(("Exec=", "TryExec=")):
                key, command = line.split("=", 1)
                args = shlex.split(command)
                if args and not args[0].startswith("/"):
                    binary = profile / "bin" / args[0]
                    if binary.is_file():
                        token = args[0]
                        command = str(binary.resolve()) + command[len(token):]
                line = key + "=" + command
            elif line == "DBusActivatable=true":
                line = "DBusActivatable=false"
            elif name == "kvantummanager.desktop" and line.startswith("NoDisplay="):
                line = "NoDisplay=true"
                has_nodisplay = True
            lines.append(line)
        if name == "kvantummanager.desktop" and not has_nodisplay:
            lines.append("NoDisplay=true")
        launcher.write_text("\n".join(lines) + "\n", encoding="utf-8")
        result[DATA / "applications" / name] = launcher
    if (profile / "wm-konsole-package").is_file():
        binary = profile / "bin/windows-modern-konsole"
        if not binary.is_file() or not os.access(binary, os.X_OK):
            raise RuntimeError("Built Windows Modern terminal launcher missing")
        launcher = state / "staged-launchers" / KONSOLE_LAUNCHER
        launcher.parent.mkdir(parents=True, exist_ok=True)
        command = str(binary.resolve())
        launcher.write_text(
            "[Desktop Entry]\n"
            "Type=Application\n"
            "Name=Windows 11 Terminal\n"
            "Name[zh_CN]=Windows 11 终端\n"
            "Name[zh_TW]=Windows 11 終端機\n"
            "Icon=utilities-terminal\n"
            f"Exec={command}\n"
            f"TryExec={command}\n"
            "Terminal=false\n"
            "DBusActivatable=false\n"
            "Categories=System;TerminalEmulator;\n",
            encoding="utf-8",
        )
        # The regular snapshot/restore transaction owns this exact new entry.
        result[DATA / "applications" / KONSOLE_LAUNCHER] = launcher
        konsole_pkg = Path((profile / "wm-konsole-package").read_text(encoding="utf-8").strip())
        stock_konsole_desktop = konsole_pkg / "share/applications" / KONSOLE_SYSTEM_LAUNCHER
        if stock_konsole_desktop.is_file():
            sys_launcher = state / "staged-launchers" / KONSOLE_SYSTEM_LAUNCHER
            rewrite_desktop_launcher(stock_konsole_desktop, sys_launcher, command)
            result[DATA / "applications" / KONSOLE_SYSTEM_LAUNCHER] = sys_launcher
    if (profile / "wm-dolphin-package").is_file():
        binary = profile / "bin/windows-modern-dolphin"
        if not binary.is_file() or not os.access(binary, os.X_OK):
            raise RuntimeError("Built Windows Modern Explorer launcher missing")
        launcher = state / "staged-launchers" / DOLPHIN_LAUNCHER
        launcher.parent.mkdir(parents=True, exist_ok=True)
        command = str(binary.resolve())
        launcher.write_text(
            "[Desktop Entry]\n"
            "Type=Application\n"
            "Name=Windows 11 Explorer\n"
            "Name[zh_CN]=Windows 11 文件资源管理器\n"
            "Name[zh_TW]=Windows 11 檔案總管\n"
            "Icon=system-file-manager\n"
            f"Exec={command} %u\n"
            f"TryExec={command}\n"
            "Terminal=false\n"
            "DBusActivatable=false\n"
            "MimeType=inode/directory;\n"
            "Categories=Qt;KDE;System;FileTools;FileManager;\n",
            encoding="utf-8",
        )
        result[DATA / "applications" / DOLPHIN_LAUNCHER] = launcher
        dolphin_pkg = Path((profile / "wm-dolphin-package").read_text(encoding="utf-8").strip())
        stock_dolphin_desktop = dolphin_pkg / "share/applications" / DOLPHIN_SYSTEM_LAUNCHER
        if stock_dolphin_desktop.is_file():
            sys_launcher = state / "staged-launchers" / DOLPHIN_SYSTEM_LAUNCHER
            rewrite_desktop_launcher(stock_dolphin_desktop, sys_launcher, command)
            result[DATA / "applications" / DOLPHIN_SYSTEM_LAUNCHER] = sys_launcher
        dolphin_daemon = dolphin_pkg / "bin/dolphin"
        if dolphin_daemon.is_file():
            fm_service = state / "staged-launchers/org.freedesktop.FileManager1.service"
            fm_service.parent.mkdir(parents=True, exist_ok=True)
            fm_service.write_text(
                "[D-BUS Service]\n"
                "Name=org.freedesktop.FileManager1\n"
                f"Exec={dolphin_daemon.resolve()} --daemon\n",
                encoding="utf-8",
            )
            result[DATA / "dbus-1/services/org.freedesktop.FileManager1.service"] = fm_service
    return result

def snapshot(backup, targets):
    manifest_path = backup / "manifest.json"
    manifest = json.loads(manifest_path.read_text()) if manifest_path.is_file() else {
        "entries": {}, "absent_parents": []}
    entries = manifest["entries"]
    for path in sorted(set(targets), key=str):
        path = validate(path)
        key = str(path)
        if key in entries:
            continue
        for parent in path.parents:
            if parent in (CONFIG, DATA, APP_STATE, DATA.parent):
                break
            if not exists(parent) and str(parent) not in manifest["absent_parents"]:
                manifest["absent_parents"].append(str(parent))
        if exists(path):
            label = str(len(entries))
            dst = backup / "files" / label
            dst.parent.mkdir(parents=True, exist_ok=True)
            if exists(dst):
                remove(dst)
            copy(path, dst)
            entries[key] = label
        else:
            entries[key] = None
    atomic_json(manifest_path, manifest)

def restore(backup):
    manifest = json.loads((backup / "manifest.json").read_text())
    # Validate the entire snapshot before removing or replacing any live path.
    entries = []
    for key, label in manifest["entries"].items():
        path = validate(key)
        if label is not None and (not isinstance(label, str) or not label.isascii()
                                  or not label.isdigit() or not exists(backup / "files" / label)):
            raise ValueError("Missing or invalid backup for " + key)
        entries.append((path, backup / "files" / label if label is not None else None))
    parents = sorted((validate(key, allow_corners_parent=True) for key in manifest["absent_parents"]),
                     key=lambda path: len(path.parts), reverse=True)
    for path, source in reversed(entries):
        if source is None:
            remove(path)
            if exists(path):
                raise RuntimeError("Installed path still present after restore: " + str(path))
        else:
            replace(source, path)
            if not same_payload(source, path):
                raise RuntimeError("Restored path differs from backup: " + str(path))
    for path in parents:
        if path.is_dir() and not path.is_symlink():
            try:
                path.rmdir()
            except OSError as error:
                if error.errno not in (errno.ENOTEMPTY, errno.EEXIST):
                    raise

def make_staging(root, state):
    appearance = state / "staged-appearance"
    remove(appearance)
    subprocess.run([sys.executable, str(root / "scripts/theme/appearance-packages.py"),
                    str(appearance)], check=True)
    native = state / "native"
    icons = state / "staged-icons"
    remove(icons)
    shutil.copytree(root / "icons/windows-modern", icons, symlinks=True)
    make_writable(icons, files=True)
    for asset in (native / "icons").rglob("*.svg"):
        relative = asset.relative_to(native / "icons")
        dst = icons / relative
        for suffix in (".png", ".svgz", ".xpm", ".svg"):
            remove(dst.with_suffix(suffix))
        dst.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(asset, dst)
    light_icons = state / "staged-icons-light"
    remove(light_icons)
    shutil.copytree(root / "icons/windows-modern-light", light_icons, symlinks=True)
    make_writable(light_icons, files=True)
    for asset in (native / "icons-light").rglob("*.svg"):
        relative = asset.relative_to(native / "icons-light")
        dst = light_icons / relative
        for suffix in (".png", ".svgz", ".xpm", ".svg"):
            remove(dst.with_suffix(suffix))
        dst.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(asset, dst)

    shell = state / "staged-shell"
    remove(shell)
    shell.mkdir()
    # Use the running system profile's actual stock shell as the base.
    candidates = [Path("/run/current-system/sw/share")] + [
        Path(p) for p in os.environ.get("XDG_DATA_DIRS", "/usr/share").split(":") if p
    ]
    stock = next((p / "plasma/shells/org.kde.plasma.desktop" for p in candidates
                  if (p / "plasma/shells/org.kde.plasma.desktop/metadata.json").is_file()
                  and (p / "plasma/shells/org.kde.plasma.desktop/contents/lockscreen").is_dir()), None)
    if stock is None:
        raise RuntimeError("Active Plasma shell package not found")
    # Resolve the profile symlink so an updated system profile cannot change
    # the lockscreen package while a test is running.
    stock = stock.resolve()
    shutil.copy2(stock / "metadata.json", shell / "metadata.json")
    (shell / "contents").mkdir()
    for src in (stock / "contents").iterdir():
        if src.name == "lockscreen":
            continue
        dst = shell / "contents" / src.name
        if src.name == "defaults":
            # A layout reset discards ActionPlugins entries. Make the custom
            # desktop menu the shell's default as well as the active binding.
            subprocess.run([sys.executable, str(root / "scripts/desktop-contextmenu.py"),
                            "--patch-defaults", str(src), str(dst)], check=True)
        elif src.name == "logout":
            # KPackage refuses symlinks outside the logout package.
            shutil.copytree(src, dst, symlinks=False)
            make_writable(dst, files=True)
        else:
            dst.symlink_to(src.resolve())
    lock = shell / "contents/lockscreen"
    shutil.copytree(root / "plasma/shells/org.kde.windowsmodern.lockscreen/contents/lockscreen", lock)
    make_writable(lock, files=True)
    stage_local_26h2_fonts(state)
    # Keep the shipped sign-in portrait, not the unrelated account-control icon.

COMPILED_IDS = ("org.kde.windowsmodern.systemtray", "org.kde.windowsmodern.icontasks")


def compiled_overrides():
    # Local KPackage directories can shadow the new embedded QML in the
    # compiled applets. Back up and remove these exact two paths only.
    return [DATA / "plasma/plasmoids" / name for name in COMPILED_IDS]


def retired_global_themes():
    # Retire legacy split light package and legacy Bibata cursor install;
    # keep pre-test baseline contents in the NixOS backup/rollback transaction.
    return [
        DATA / "plasma/look-and-feel/org.kde.windowsmodern.light",
        DATA / "icons/Bibata-Modern-Ice",
    ]


def retired_standalone_packages():
    # These formerly separate packages now live in the tray and stock shell
    # overlay. Only claim real directories carrying the matching project ID.
    retired = []
    for kind, name in (("plasmoids", "org.kde.windowsmodern.quicksettings"),
                       ("shells", "org.kde.windowsmodern.lockscreen")):
        path = validate(DATA / "plasma" / kind / name)
        metadata = path / "metadata.json"
        if path.is_symlink() or metadata.is_symlink() or not metadata.is_file():
            continue
        try:
            plugin = json.loads(metadata.read_bytes())["KPlugin"]["Id"]
        except (ValueError, TypeError, KeyError):
            continue
        if plugin == name:
            retired.append(path)
    return retired


def all_targets(mapping):
    return list(mapping) + compiled_overrides() + retired_global_themes() + [CONFIG / name for name in CONFIG_NAMES] + [
        DATA / "kxmlgui5/dolphin/dolphinui.rc",
        DATA / "kxmlgui5/konsole/konsoleui.rc",
        DATA / "kxmlgui5/konsole/sessionui.rc",
        APP_STATE / "konsolestaterc",
        APP_STATE / "dolphinstaterc",
        DATA / "konsole/WindowsModern.profile",
        DATA / "konsole/WindowsModern-tabs.css",
        DATA / "sounds/windows-modern-light",
        DATA / "icons/Windows-Modern-26H2",
        DATA / "fonts/windows-modern-26h2",
        DATA / "applications" / KONSOLE_LAUNCHER,
        DATA / "applications" / DOLPHIN_LAUNCHER,
        DATA / "applications" / KONSOLE_SYSTEM_LAUNCHER,
        DATA / "applications" / DOLPHIN_SYSTEM_LAUNCHER,
        DATA / "applications/io.missioncenter.MissionCenter.desktop",
        DATA / "applications/org.kde.kate.desktop",
        DATA / "applications/kvantummanager.desktop",
        DATA / "applications/org.kde.plasma-systemmonitor.desktop",
        DATA / "dbus-1/services/org.freedesktop.FileManager1.service",
        DATA / "windows-modern/shell-assets",
        DATA / "windows-modern/backup/app-appearance.json",
        DATA / "windows-modern/transparency-off",
        kwin_corners_target(),
    ] + existing_kwin_corners_plugins() + [DATA / "locale" / lang / "LC_MESSAGES" / (domain + ".mo")
         for lang in LANGUAGES for domain in DOMAINS]

def package_entries(path):
    if not path.is_dir() or path.is_symlink():
        raise RuntimeError("Expected real package directory: " + str(path))
    for item in sorted(path.rglob("*")):
        relative = os.fsencode(item.relative_to(path))
        if item.is_symlink():
            entry = b"L\0" + relative + b"\0" + os.fsencode(os.readlink(item)) + b"\0"
        elif item.is_file():
            entry = b"F\0" + relative + b"\0" + hashlib.sha256(item.read_bytes()).digest()
        elif item.is_dir():
            entry = b"D\0" + relative + b"\0"
        else:
            raise RuntimeError("Unsupported package entry: " + str(item))
        yield relative, entry


def package_digest(path):
    h = hashlib.sha256()
    for _, entry in package_entries(path):
        h.update(entry)
    return h.hexdigest()


def verify_package(source, installed):
    expected = dict(package_entries(source))
    actual = dict(package_entries(installed))
    for name in sorted(expected.keys() | actual.keys()):
        if expected.get(name) != actual.get(name):
            change = "changed"
            if name not in actual:
                change = "missing"
            elif name not in expected:
                change = "unexpected"
            raise RuntimeError(f"Installed appearance package differs ({change}): {installed / os.fsdecode(name)}")


def same_payload(src, dst):
    if src.is_symlink():
        return dst.is_symlink() and os.readlink(src) == os.readlink(dst)
    if dst.is_symlink():
        return False
    if src.is_dir():
        return dst.is_dir() and package_digest(src) == package_digest(dst)
    return (src.is_file() and dst.is_file()
            and hashlib.sha256(src.read_bytes()).digest() == hashlib.sha256(dst.read_bytes()).digest())


def verify_sources(root):
    for name in APP_IDS:
        expected = package_digest(root / "plasma/applets" / name)
        installed = package_digest(DATA / "plasma/plasmoids" / name)
        if expected != installed:
            raise RuntimeError("Installed applet differs from test source: " + name)
        print(f"Verified QML {name}: {installed}")
    for path in compiled_overrides():
        if exists(path):
            raise RuntimeError("Local package shadows compiled applet: " + str(path))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=["install", "restore", "snapshot-current", "restore-upgrade", "verify-sources", "prepare-transparency"])
    parser.add_argument("--root", type=Path, required=True)
    parser.add_argument("--state", type=Path, required=True)
    parser.add_argument("--profile", type=Path, required=True)
    parser.add_argument("--upgrade-backup", type=Path)
    parser.add_argument("--before-materials", action="store_true",
                        help="verify complete staged desktop themes before local material overrides")
    args = parser.parse_args()
    if args.action == "verify-sources":
        verify_sources(args.root)
        appearance = args.state / "staged-appearance"
        # Desktop and Aurorae SVGs may be overridden by local material
        # settings. Verify their full staged contents before that step.
        destinations = {"look-and-feel": DATA / "plasma/look-and-feel"}
        if args.before_materials:
            destinations.update({"desktoptheme": DATA / "plasma/desktoptheme",
                                 "aurorae": DATA / "aurorae/themes"})
        for kind, destination in destinations.items():
            for source in (appearance / kind).iterdir():
                verify_package(source, destination / source.name)
        if any(exists(path) for path in retired_global_themes()):
            raise RuntimeError("Legacy global theme was not retired")
        if (args.profile / "wm-konsole-package").is_file():
            if not same_payload(args.state / "staged-launchers" / KONSOLE_LAUNCHER,
                                DATA / "applications" / KONSOLE_LAUNCHER):
                raise RuntimeError("Installed Windows Modern terminal launcher differs from test runtime")
            print("Verified Windows Modern Terminal launcher")
        if (args.profile / "wm-dolphin-package").is_file():
            if not same_payload(args.state / "staged-launchers" / DOLPHIN_LAUNCHER,
                                DATA / "applications" / DOLPHIN_LAUNCHER):
                raise RuntimeError("Installed Windows Modern Explorer launcher differs from test runtime")
            print("Verified Windows Modern Explorer launcher")
        qt_prefix = "lib/qt-6/plugins"
        if (args.profile / "wm-qt-plugin-prefix").is_file():
            qt_prefix = (args.profile / "wm-qt-plugin-prefix").read_text(encoding="utf-8").strip() or qt_prefix
        corners_so = args.profile / qt_prefix / "kwin/effects/plugins/kwin_effect_windowsmodern_corners.so"
        if corners_so.is_file() and (args.profile / "wm-token-roundedcorners").is_file():
            corners_token = (args.profile / "wm-token-roundedcorners").read_text(encoding="utf-8").strip()
            expected_dst = kwin_corners_target(corners_token)
            if not same_payload(corners_so.resolve(), expected_dst):
                raise RuntimeError("Installed KWin corners plugin differs from test runtime: " + str(expected_dst))
            extra_corners = [p for p in existing_kwin_corners_plugins() if p != expected_dst]
            if extra_corners:
                raise RuntimeError("Stale KWin corners plugin files remain: " + ", ".join(map(str, extra_corners)))
            print(f"Verified KWin corners plugin: {expected_dst.name}")
        return
    if args.action == "restore-upgrade":
        if args.upgrade_backup is None:
            raise ValueError("Missing upgrade backup")
        restore(args.upgrade_backup)
        return
    backup = args.state / "original"
    if args.action == "prepare-transparency":
        if not (backup / "manifest.json").is_file():
            raise RuntimeError("No original NixOS desktop backup")
        snapshot(backup, [DATA / "windows-modern/transparency-off"])
        return
    if args.action == "restore":
        restore(backup)
        return
    if args.action == "snapshot-current":
        manifest = json.loads((backup / "manifest.json").read_text())
        snapshot(args.state / "before-uninstall",
                 [Path(key) for key in manifest["entries"]
                  if Path(key).is_relative_to(CONFIG) or key.endswith(("/dolphinui.rc", "/konsoleui.rc", "/sessionui.rc",
                      "/WindowsModern.profile", "/WindowsModern-tabs.css", "/app-appearance.json",
                       "/windows-modern/transparency-off"))])
        return
    make_staging(args.root, args.state)
    mapping = plan(args.root, args.state, args.profile)
    for dst, src in mapping.items():
        validate(dst)
        if not exists(src):
            raise RuntimeError("Missing installation input: " + str(src))
    obsolete = retired_standalone_packages() if args.upgrade_backup is None else []
    targets = all_targets(mapping) + obsolete
    # Back up the currently active version before overwriting anything.
    # Preserve the original pre-test baseline independently for uninstall.
    if args.upgrade_backup is not None:
        previous = json.loads((backup / "manifest.json").read_text())
        snapshot(args.upgrade_backup, targets + [Path(key) for key in previous["entries"]])
    snapshot(backup, targets)
    for path in compiled_overrides() + retired_global_themes() + obsolete:
        remove(validate(path))
    for stale_corners in existing_kwin_corners_plugins():
        if stale_corners not in mapping:
            remove(validate(stale_corners))
    if args.upgrade_backup is not None:
        original_entries = json.loads((backup / "manifest.json").read_text()).get("entries", {})
        for retired_launcher in (
            DATA / "applications/io.missioncenter.MissionCenter.desktop",
            DATA / "applications/org.kde.plasma-systemmonitor.desktop",
            DATA / "applications" / KONSOLE_LAUNCHER,
            DATA / "applications" / DOLPHIN_LAUNCHER,
            DATA / "applications" / KONSOLE_SYSTEM_LAUNCHER,
            DATA / "applications" / DOLPHIN_SYSTEM_LAUNCHER,
            DATA / "dbus-1/services/org.freedesktop.FileManager1.service",
        ):
            if retired_launcher in mapping or not exists(retired_launcher):
                continue
            orig_label = original_entries.get(str(validate(retired_launcher)))
            if orig_label is None:
                remove(validate(retired_launcher))
            elif (backup / "files" / orig_label).exists():
                replace(backup / "files" / orig_label, retired_launcher)
    # Make writable local copies of file-level configuration symlinks. The
    # original link is restored on uninstall; no Nix configuration is edited.
    for name in CONFIG_NAMES:
        path = CONFIG / name
        if path.is_symlink() and path.exists():
            replace(path.resolve(), path, writable=True)
    changed = unchanged = 0
    for dst, src in mapping.items():
        if args.upgrade_backup is not None and same_payload(src, dst):
            unchanged += 1
            continue
        replace(src, dst, writable=True)
        changed += 1
    print(f"Payload update: {changed} replaced, {unchanged} unchanged")
    # Both lock/login packages already contain their appropriate portrait assets.
    # Install the exact translated domains from the repository.
    subprocess.run([str(args.profile / "bin/python3"), str(args.root / "scripts/install-translations.py"),
                    "--locale-dir", str(DATA / "locale")], check=True)

if __name__ == "__main__":
    main()
