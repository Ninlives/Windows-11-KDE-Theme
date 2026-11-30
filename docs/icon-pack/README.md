# Icon Pack Architecture

`icons/windows-modern/` (Dark/base) and `icons/windows-modern-light/` (Light mode overlay, `Inherits=windows-modern,hicolor`) contain only `index.theme` metadata in Git. All icon SVGs are generated and verified from unpacked Windows 11 26H2 (`Build 26300.9974`) system resources via `core/resources/import/native-assets-map.json` and `scripts/import-windows-assets.py` (see [docs/NATIVE_ASSETS.md](../NATIVE_ASSETS.md)).

## Maintenance Guidelines

- Map icons strictly from verified `26H2/` originals (`SegoeIcons.ttf` v1.56, `.mun` 256×256 PNG groups, `SystemApps`, and `WindowsApps`). Never introduce third-party substitute icon packs or hand-drawn SVGs.
- Follow the [Freedesktop Icon Naming Specification](https://specifications.freedesktop.org/icon-naming-spec/latest/) for semantic names and context directories (`status`, `actions`, `apps`, `devices`, `places`, `mimetypes`, `categories`, `emblems`).
- Preserve distinct optical dimensions and state differences from Windows 11 26H2 across battery, network, volume, Bluetooth, and IME indicators without stretching or artificially equalizing bounds.
- Preserve upstream application brand icons via `Inherits=hicolor` — never override third-party app logos with generic glyphs.
- Validate all mapping edits with `python3 scripts/check-native-icon-import.py --check-light` and `python3 scripts/icon-coverage.py`.
