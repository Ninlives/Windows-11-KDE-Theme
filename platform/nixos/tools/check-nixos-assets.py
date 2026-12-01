#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Check that generated native assets match this source and mapping."""
import hashlib
import json
from pathlib import Path, PurePosixPath
import sys

sys.path.insert(0, str(Path(__file__).absolute().parent))
from native_assets_input import importer_fingerprint


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def verify(root, source, mapping):
    root = root.resolve(strict=True)
    manifest = json.loads((root / "manifest.json").read_text(encoding="utf-8"))
    if manifest["mapping_sha256"] != digest(mapping):
        raise ValueError("mapping changed")
    if manifest.get("importer_sha256") != importer_fingerprint():
        raise ValueError("native resource importer changed")
    source_resolved = source.resolve(strict=True)
    if source_resolved != root:
        if "source_path" in manifest and manifest.get("source_path") != str(source_resolved):
            raise ValueError("Windows resource source path changed")
        has_win = (source_resolved / "Windows").is_dir()
        win_root = (source_resolved / "Windows" if has_win else source_resolved).resolve()
        vol_root = source_resolved if has_win else win_root.parent.resolve()
        sources = manifest.get("sources")
        if not isinstance(sources, dict) or not sources:
            raise ValueError("missing original source manifest")
        for rel, meta in sources.items():
            if rel.startswith("@root/"):
                sub = rel[6:]
                base = vol_root
            else:
                sub = rel
                base = win_root
            if ".." in PurePosixPath(sub).parts or PurePosixPath(sub).is_absolute():
                raise ValueError("unsafe original source path: " + rel)
            src_file = base / sub
            if src_file.is_symlink() or not src_file.resolve().is_relative_to(base) or not src_file.is_file():
                raise ValueError("missing original source file: " + rel)
            if src_file.stat().st_size != meta["bytes"] or digest(src_file) != meta["sha256"]:
                raise ValueError("original source file changed: " + rel)
    outputs = manifest["outputs"]
    if not outputs or not (root / "wallpapers/Windows-modern/metadata.json").is_file():
        raise ValueError("incomplete generated assets")
    actual = {p.relative_to(root).as_posix() for p in root.rglob("*")
              if p.is_file() or p.is_symlink()}
    if actual != set(outputs) | {"manifest.json"}:
        raise ValueError("generated asset list changed")
    for name, info in outputs.items():
        p = root / name
        if p.is_symlink() or not p.resolve().is_relative_to(root) or not p.is_file():
            raise ValueError("invalid generated asset: " + name)
        if digest(p) != info["sha256"]:
            raise ValueError("generated asset changed: " + name)


if __name__ == "__main__":
    try:
        verify(*(Path(x) for x in sys.argv[1:]))
    except (OSError, ValueError, KeyError, TypeError) as exc:
        print(f"Native assets require import: {exc}")
        raise SystemExit(1)
    print("Native assets: verified, unchanged")
