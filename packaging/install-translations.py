#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Install project-owned KDE message domains across mainstream system locales. No gettext tools required."""
import argparse
import gettext
import io
import json
import os
from pathlib import Path
import struct
import tempfile

ROOT = Path(__file__).resolve().parents[1]
DOMAINS = tuple("plasma_applet_org.kde.windowsmodern." + name for name in (
    "startmenu", "systemtray", "digitalclock", "icontasks", "search", "showdesktop", "taskview"
)) + ("plasma_shell_org.kde.windowsmodern.lockscreen", "plasma_containmentactions_org.kde.windowsmodern.contextmenu")

# (json_stem, plural_forms_header, target_locale_dirs)
CATALOG_SPECS = (
    ("zh_CN", "nplurals=1; plural=0;", ("zh_CN", "zh_SG", "zh_Hans")),
    ("zh_TW", "nplurals=1; plural=0;", ("zh_TW", "zh_HK", "zh_Hant")),
    ("ja", "nplurals=1; plural=0;", ("ja", "ja_JP")),
    ("ko", "nplurals=1; plural=0;", ("ko", "ko_KR")),
    ("de", "nplurals=2; plural=(n != 1);", ("de", "de_DE")),
    ("fr", "nplurals=2; plural=(n > 1);", ("fr", "fr_FR")),
    ("es", "nplurals=2; plural=(n != 1);", ("es", "es_ES")),
    ("ru", "nplurals=2; plural=(n != 1);", ("ru", "ru_RU")),
    ("pt_BR", "nplurals=2; plural=(n > 1);", ("pt_BR", "pt")),
    ("it", "nplurals=2; plural=(n != 1);", ("it", "it_IT")),
)


def compile_mo(messages, language="zh_CN", plural_forms="nplurals=1; plural=0;"):
    catalog = dict(messages)
    catalog[""] = (
        "Project-Id-Version: Windows-11-KDE-Theme\n"
        f"Language: {language}\n"
        "Content-Type: text/plain; charset=UTF-8\n"
        f"Plural-Forms: {plural_forms}\n"
    )
    pairs = sorted((k.encode("utf-8"), v.encode("utf-8")) for k, v in catalog.items())
    count = len(pairs)
    start = 28 + 16 * count
    originals = bytearray()
    translations = bytearray()
    offsets = []
    for key, _ in pairs:
        offsets.append((len(key), start + len(originals)))
        originals.extend(key + b"\0")
    values = []
    for _, value in pairs:
        values.append((len(value), start + len(originals) + len(translations)))
        translations.extend(value + b"\0")
    result = (struct.pack("<7I", 0x950412de, 0, count, 28, 28 + 8 * count, 0, 0)
              + b"".join(struct.pack("<2I", *pair) for pair in offsets + values)
              + originals + translations)
    # Parse using the real stdlib gettext reader before replacing any files.
    tr = gettext.GNUTranslations(io.BytesIO(result))
    for key, value in messages.items():
        context, sep, msg = key.partition("\x04")
        if not sep:
            msg, context = context, None
        singular, sep, plural = msg.partition("\0")
        if sep:
            expected_parts = value.split("\0")
            expected_one = expected_parts[0]
            expected_many = expected_parts[1] if len(expected_parts) > 1 else expected_parts[0]
            actual_one = tr.npgettext(context, singular, plural, 1) if context else tr.ngettext(singular, plural, 1)
            actual_many = tr.npgettext(context, singular, plural, 2) if context else tr.ngettext(singular, plural, 2)
            if actual_one != expected_one or actual_many != expected_many:
                raise ValueError(f"Invalid compiled plural translation ({language}): {key!r}")
        else:
            actual = tr.pgettext(context, msg) if context else tr.gettext(msg)
            if actual != value:
                raise ValueError(f"Invalid compiled translation ({language}): {key!r}")
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--locale-dir", type=Path)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()

    compiled = []
    total_messages = 0
    for stem, plural_forms, target_dirs in CATALOG_SPECS:
        src = ROOT / "translations" / f"{stem}.json"
        if not src.is_file():
            if stem == "zh_CN":
                raise FileNotFoundError(str(src))
            continue
        messages = json.loads(src.read_text(encoding="utf-8"))
        content = compile_mo(messages, language=stem, plural_forms=plural_forms)
        compiled.append((stem, target_dirs, content, len(messages)))
        total_messages += len(messages)

    if args.check:
        print(f"Verified {len(compiled)} locale catalogs ({total_messages} total translated messages)")
        return

    destination = args.locale_dir or (Path("/usr/share/locale") if os.geteuid() == 0 else
        Path(os.environ.get("XDG_DATA_HOME", Path.home() / ".local/share")) / "locale")

    for _, target_dirs, content, _ in compiled:
        for language in target_dirs:
            directory = destination / language / "LC_MESSAGES"
            directory.mkdir(parents=True, exist_ok=True)
            for domain in DOMAINS:
                path = directory / (domain + ".mo")
                if path.is_file() and not path.is_symlink() and path.read_bytes() == content:
                    continue
                with tempfile.NamedTemporaryFile(dir=directory, delete=False) as tmp:
                    tmp.write(content)
                os.chmod(tmp.name, 0o644)
                os.replace(tmp.name, path)
    print(f"Installed {len(compiled)} locale catalogs ({total_messages} messages) for Windows Modern")


if __name__ == "__main__":
    main()
