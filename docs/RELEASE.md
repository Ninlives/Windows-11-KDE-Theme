# Release and packaging guide

## Private owner test package

Use `bash scripts/package.sh --owner` from a clean current checkout with
the pinned login-manager submodule initialized. This is the complete
private theme ZIP with the mapped original Windows resource inputs.
The resource branch and archive contents are checked before
`dist/.owner-manifest` is written. Do not publish this package through
public Actions, GitHub releases or the KDE Store.

## Public integration artifacts

The existing CI workflow builds and checks native plugins for its target
Fedora ABIs, then calls `scripts/package.sh --integration`. This provides
a commit-specific integration ZIP and checksums, not the complete private
owner resource package. NixOS builds its own ABI-matched plugins.

## Public GitHub releases

A public release requires a clean main checkout, consistent component
metadata versions (edit canonical metadata in modules/ and platform/, not
native generated outputs), the existing repository checks, actual desktop
acceptance and reviewed release notes. A CI pass alone does not establish
visual parity.


The approved `v*` tag pushed by `scripts/release.sh` is the automatic
release CI trigger. It runs the repository checks and Fedora plugin build,
then attaches the plugin archives to the release. Normal branch pushes and
pull-request events do not start CI. For a user-authorized final run, use
Actions > CI > Run workflow after manual desktop acceptance and confirm the
acceptance input.

```bash
bash scripts/release.sh --dry-run
```

This checks and packages the public artifacts without creating a tag or
uploading files. For an explicitly approved public release, authenticate
with the GitHub CLI, verify that the configured origin push destination is
`YohakuSama/Windows-11-KDE-Theme`, and run `bash scripts/release.sh` with the
approved metadata version. The script must not rewrite remotes or create
repositories. It uploads only files listed in `dist/.manifest`, never the
private owner manifest.

Do not publish original Windows binaries, fonts, or the owner resource
payload. Preserve source licenses and attribution.

## KDE Store

The independent project has no verified Store product IDs yet. The global
metadata has no remote Store dependencies, and the publishing tools require
an explicitly configured account in `scripts/store/products.json`. Do not
use another maintainer's account or product IDs. When this project has its
own listings, configure the verified account and IDs, review the dependencies
and previews, and publish only with maintainer authorization. The public
component archive exports one unified global theme.

Review current live desktop captures before regenerating global theme
previews. The ten reviewed Light and Dark README screenshots are tracked in
`docs/screenshots/`; other local captures remain ignored.
