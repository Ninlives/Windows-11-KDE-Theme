#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Import the owner's Windows 11 26H2 resources locally; never extract the full archive."""
import argparse
import base64
import hashlib
import io
import json
import os
from pathlib import Path, PurePosixPath
import struct
import sys
import tempfile
import wave

from PIL import Image
from fontTools.ttLib import TTFont
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.boundsPen import BoundsPen

sys.path.insert(0, str(Path(__file__).resolve().parent))
from native_assets_input import (
    importer_fingerprint,
    mapped_original_names,
    read_assets,
    source_manifest,
)
from native_pe_resources import pe_resources


def png_svg(content, width, height):
    b64 = base64.b64encode(content).decode('ascii')
    return (f'<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" '
            f'width="{width}" height="{height}" viewBox="0 0 {width} {height}"><image width="{width}" height="{height}" '
            f'xlink:href="data:image/png;base64,{b64}"/></svg>\n').encode()


def raw_png_icon_svg(content, label):
    with Image.open(io.BytesIO(content)) as image:
        if image.format != 'PNG' or not (0 < image.width <= 1024 and 0 < image.height <= 1024):
            raise ValueError(f'Unexpected PNG icon resource: {label}')
        width, height = image.size
        image.verify()
    return png_svg(content, width, height)


def icon_svg(resources, group):
    key = sorted(k for k in resources if k[:2] == (14, group))[0]
    g = resources[key]
    candidates = []
    for i in range(struct.unpack_from('<H', g, 4)[0]):
        w, h, c, r, planes, bpp, size, rid = struct.unpack_from('<BBBBHHIH', g, 6+14*i)
        keys = sorted(k for k in resources if k[:2] == (3, rid))
        if not keys:
            continue
        raw = resources.get((3, rid, key[-1]), resources[keys[0]])
        candidates.append(((w or 256)*(h or 256), bpp, (w,h,c,r,planes,bpp), raw))
    for _, _, fields, raw in sorted(candidates, key=lambda x: x[:2], reverse=True):
        try:
            ico = struct.pack('<HHH',0,1,1) + struct.pack('<BBBBHHII',*fields,len(raw),22) + raw
            image = Image.open(io.BytesIO(ico)).convert('RGBA')
            out = io.BytesIO()
            image.save(out, format='PNG')
            b64 = base64.b64encode(out.getvalue()).decode('ascii')
            w,h = image.size
            return (f'<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" '
                    f'width="{w}" height="{h}" viewBox="0 0 {w} {h}"><image width="{w}" height="{h}" '
                    f'xlink:href="data:image/png;base64,{b64}"/></svg>\n').encode()
        except (OSError, ValueError):
            continue
    raise ValueError(f'No decodable icon in group {group}')


def panel_glyph_transforms(font, groups, center_groups=()):
    """Common scale per family, with optical centers for independent states.

    Wi-Fi levels keep their relative signal-dot position; other status
    variants center their actual outlines rather than the whole family box.
    """
    glyphs = font.getGlyphSet()
    cmap = font.getBestCmap()
    em = font['head'].unitsPerEm
    ascent = font['hhea'].ascent
    result = {}
    for group, codes in groups.items():
        bounds = {}
        for code in codes:
            name = cmap.get(int(code, 16))
            if name is None:
                continue
            pen = BoundsPen(glyphs)
            glyphs[name].draw(pen)
            if pen.bounds is None:
                continue
            left, bottom, right, top = pen.bounds
            offset = (em - font['hmtx'][name][0]) / 2
            bounds[code] = (left + offset, ascent - top, right + offset, ascent - bottom)
        if not bounds:
            continue
        boxes = list(bounds.values())
        x0, y0 = min(b[0] for b in boxes), min(b[1] for b in boxes)
        x1, y1 = max(b[2] for b in boxes), max(b[3] for b in boxes)
        extent = max(x1 - x0, y1 - y0)
        if extent <= 0:
            continue
        scale = (em * 23 / 24) / extent
        for code, box in bounds.items():
            left, top, right, bottom = box if group in center_groups else (x0, y0, x1, y1)
            tx = em / 2 - scale * (left + right) / 2
            ty = em / 2 - scale * (top + bottom) / 2
            result[code] = f'translate({tx:.8f} {ty:.8f}) scale({scale:.8f}) '
    return result


UNDERLAY_OPACITY = '0.25'
WIFI_ZERO_STEMS = frozenset({
    'network-wireless-0',
    'network-wireless-00',
    'network-wireless-connected-00',
})
WIFI_LOCKED_ZERO_STEMS = frozenset({
    'network-wireless-0-locked',
    'network-wireless-00-locked',
    'network-wireless-connected-00-locked',
})
PARTIAL_UNDERLAY_MAP = {
    'e872': 'e701',
    'e873': 'e701',
    'e874': 'e701',
    'e670': 'e673',
    'e671': 'e673',
    'e672': 'e673',
    'eb60': 'eb63',
    'eb61': 'eb63',
    'eb62': 'eb63',
    'e86c': 'e870',
    'e86d': 'e870',
    'e86e': 'e870',
    'e86f': 'e870',
    'e992': 'ebc5',
    'e993': 'ebc5',
    'e994': 'ebc5',
}


def same_contour_box(first, second, tolerance=8):
    return all(abs(a - b) <= tolerance for a, b in zip(first, second))


def subtract_contours(background, foreground):
    return [(box, path) for box, path in background
            if not any(same_contour_box(box, fg_box) for fg_box, _ in foreground)]


def glyph_contours(font, code):
    cmap = font.getBestCmap()
    name = cmap.get(int(code, 16))
    if name is None:
        return None
    glyphs = font.getGlyphSet()
    pen = SVGPathPen(glyphs)
    glyphs[name].draw(pen)
    parts, current = [], []
    for cmd in pen._commands:
        current.append(cmd)
        if cmd == 'Z':
            parts.append(''.join(current))
            current = []
    if current:
        parts.append(''.join(current))
    glyf_table = font['glyf']
    glyph = glyf_table[name]
    contours = []
    if glyph.numberOfContours != 0:
        coords, end_pts, _ = glyph.getCoordinates(glyf_table)
        start = 0
        for idx, end in enumerate(end_pts):
            pts = coords[start:end + 1]
            xs = [pt[0] for pt in pts]
            ys = [pt[1] for pt in pts]
            box = (min(xs), min(ys), max(xs), max(ys))
            contours.append((box, parts[idx] if idx < len(parts) else ''))
            start = end + 1
    elif parts:
        contours.append(((0, 0, 0, 0), ''.join(parts)))
    em = font['head'].unitsPerEm
    advance = font['hmtx'][name][0]
    ascent = font['hhea'].ascent
    return em, advance, ascent, contours


def glyph_svg(font, code, panel_transform='', target_name=''):
    info = glyph_contours(font, code)
    if info is None:
        raise KeyError(code)
    em, advance, ascent, fg_contours = info
    if not fg_contours:
        raise ValueError('Empty glyph ' + code)
    stem = target_name.rsplit('/', 1)[-1]
    if stem.endswith('-symbolic'):
        stem = stem[:-9]
    bg_contours = []
    if code == 'e872' and stem in WIFI_ZERO_STEMS:
        full = glyph_contours(font, 'e701')
        if full is not None:
            em, advance, ascent, bg_contours = full
            fg_contours = []
    elif code == 'e670' and stem in WIFI_LOCKED_ZERO_STEMS:
        full = glyph_contours(font, 'e673')
        if full is not None:
            em, advance, ascent, all_contours = full
            fg_contours = [c for c in all_contours if c[0][0] >= 1200]
            bg_contours = [c for c in all_contours if c[0][0] < 1200]
    elif code == 'eb5f':
        full = glyph_contours(font, 'eb63')
        if full is not None:
            bg_contours = fg_contours
            fg_contours = subtract_contours(full[3], bg_contours)
    elif code == 'e871':
        cutout = glyph_contours(font, 'f8cb') or glyph_contours(font, 'e870')
        if cutout is not None:
            bg_contours = subtract_contours(cutout[3], fg_contours)
    elif code in PARTIAL_UNDERLAY_MAP:
        full = glyph_contours(font, PARTIAL_UNDERLAY_MAP[code])
        if full is not None:
            bg_contours = subtract_contours(full[3], fg_contours)

    canvas_w = max(em, advance)
    svg_w = round(24 * canvas_w / em)
    tx = (canvas_w - advance) / 2
    xform = f'{panel_transform}translate({tx:g} {ascent}) scale(1 -1)'
    inactive_d = ''.join(path for _, path in bg_contours if path)
    active_d = ''.join(path for _, path in fg_contours if path)
    if not inactive_d and not active_d:
        raise ValueError('Empty glyph ' + code)
    layers = []
    if inactive_d:
        layers.append(f'<path class="ColorScheme-Text" fill="currentColor" opacity="{UNDERLAY_OPACITY}" transform="{xform}" d="{inactive_d}"/>')
    if active_d:
        layers.append(f'<path class="ColorScheme-Text" fill="currentColor" transform="{xform}" d="{active_d}"/>')
    # Preserve the original em box and 26H2 multi-layer status underlays
    # (NetworkIcon.dll / SystemTray.dll). KDE recolors the semantic text class.
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{svg_w}" height="24" viewBox="0 0 {canvas_w} {em}">'
            '<defs><style id="current-color-scheme" type="text/css">.ColorScheme-Text {color:#232629;}</style></defs>'
            + ''.join(layers) + '</svg>\n').encode()


def wallpaper_metadata(package, label, mapping):
    meta = {'KPlugin': {'Id':package,'Name':label,'Description':'Local Windows reference image','Authors':[{'Name':'Microsoft'}]}}
    # Calibrate only original Windows Bloom. Other wallpapers continue
    # dynamic extraction; KDE still respects manually selected accents.
    accent = mapping.get('wallpaper_accents', {}).get(package)
    if accent:
        meta['X-KDE-PlasmaImageWallpaper-AccentColor'] = accent
    return meta


def build(stage, data, mapping):
    hashes = {}
    outputs = {}
    def write(relative, content, source):
        p = stage / relative
        if relative in outputs:
            raise ValueError('Conflicting output: ' + relative)
        digest = hashlib.sha256(content).hexdigest()
        p.parent.mkdir(parents=True, exist_ok=True)
        if digest in hashes:
            os.link(hashes[digest], p)
        else:
            p.write_bytes(content)
            hashes[digest] = p
        outputs[relative] = {'source': source, 'sha256': digest}

    modules = sorted(mapping['libraries'].values())
    libs = {name: pe_resources(data['SystemResources/'+name]) for name in modules}
    font = TTFont(io.BytesIO(data['Fonts/SegoeIcons.ttf']))
    cmap = font.getBestCmap()
    catalog = {
        'font_version': font['name'].getDebugName(5),
        'glyph_codepoints': [f'{code:04x}' for code in sorted(cmap)],
        'mun_icon_groups': {
            name: sorted({key[1] for key in libs[name] if len(key) > 1 and key[0] == 14})
            for name in modules
        },
    }
    optional_glyphs = set(mapping.get('optional_glyphs', []))
    missing_optional_glyphs = []

    def emit_icon_table(table, out_prefix):
        for source, names in table.items():
            if source.startswith('png:'):
                png_key = source[4:]
                content = raw_png_icon_svg(data[png_key], png_key)
                for name in names.split():
                    write(f'{out_prefix}/{name}.svg', content, source)
            elif ':' in source:
                lib, group = source.split(':')
                module = mapping['libraries'][lib]
                content = icon_svg(libs[module], int(group))
                for name in names.split():
                    write(f'{out_prefix}/{name}.svg', content, source)
            else:
                if source in optional_glyphs and int(source, 16) not in cmap:
                    if source not in missing_optional_glyphs:
                        missing_optional_glyphs.append(source)
                        print('Optional glyph unavailable: ' + source)
                    continue
                default_content = glyph_svg(font, source)
                for name in names.split():
                    stem = name.rsplit('/', 1)[-1]
                    if stem.endswith('-symbolic'):
                        stem = stem[:-9]
                    if ((source == 'e872' and stem in WIFI_ZERO_STEMS)
                            or (source == 'e670' and stem in WIFI_LOCKED_ZERO_STEMS)):
                        rendered = glyph_svg(font, source, target_name=name)
                    else:
                        rendered = default_content
                    write(f'{out_prefix}/{name}.svg', rendered, source)

    emit_icon_table(mapping['icons'], 'icons')
    if mapping.get('icons_light'):
        emit_icon_table(mapping['icons_light'], 'icons-light')
    font.close()

    for font_src in mapping.get('fonts', ()):
        raw_font = data[font_src]
        with TTFont(io.BytesIO(raw_font)) as check_ttf:
            if 'head' not in check_ttf or 'name' not in check_ttf:
                raise ValueError('Invalid TrueType font resource: ' + font_src)
        basename = PurePosixPath(font_src).name
        if not basename.lower().endswith('.ttf'):
            raise ValueError('Unexpected font extension: ' + font_src)
        write('fonts/' + basename, raw_font, font_src)

    seen_wallpapers = set()
    for package, label, source, dark in mapping['wallpapers']:
        images = [('images',source)] + ([('images_dark',dark)] if dark else [])
        digests = [hashlib.sha256(data[name]).hexdigest() for _,name in images]
        if any(d in seen_wallpapers for d in digests):
            continue
        seen_wallpapers.update(digests)
        for (folder,name),digest in zip(images,digests):
            with Image.open(io.BytesIO(data[name])) as image:
                width,height = image.size
                image.verify()
            write(f'wallpapers/{package}/contents/{folder}/{width}x{height}.jpg',data[name],name)
        meta = wallpaper_metadata(package, label, mapping)
        write(f'wallpapers/{package}/metadata.json',json.dumps(meta,indent=2).encode(),'metadata')

    startup_payload = None
    startup_source_id = None
    startup_events = ()
    startup_spec = mapping.get('sounds_startup_wave')
    if startup_spec and startup_spec[0] in data:
        mod_path, res_type, res_id, raw_events = startup_spec
        named_res = pe_resources(data[mod_path], named=True)
        match_keys = sorted(k for k in named_res if k[:2] == (res_type, int(res_id)))
        if match_keys:
            candidate_wav = named_res[match_keys[0]]
            with wave.open(io.BytesIO(candidate_wav)) as wav:
                if wav.getnframes() == 0:
                    raise ValueError(f'Empty embedded startup audio: {mod_path}:{res_type}:{res_id}')
            startup_payload = candidate_wav
            startup_source_id = f'{mod_path}:{res_type}:{res_id}'
            startup_events = tuple(str(raw_events).split())

    def select_sound_table(key):
        table = mapping.get(key)
        if table and all(('Media/' + src + '.wav') in data for src in table):
            return table
        return mapping['sounds']

    disabled_events = tuple(mapping.get('sounds_disabled', ()))
    sound_variants = (
        ('sounds/windows-modern', 'Windows 11 Dark', 'Windows 11 26H2 system sounds (Dark mode)', select_sound_table('sounds_26h2_dark')),
        ('sounds/windows-modern-light', 'Windows 11 Light', 'Windows 11 26H2 system sounds (Light mode)', select_sound_table('sounds_26h2_light')),
    )
    for sounddir, theme_label, theme_comment, sound_table in sound_variants:
        index_text = (
            f'[Sound Theme]\nName={theme_label}\nComment={theme_comment}\n'
            'Inherits=freedesktop\nDirectories=stereo\n\n[stereo]\nOutputProfile=stereo\n'
        ).encode('utf-8')
        write(sounddir + '/index.theme', index_text, 'metadata')
        active_events = set()
        for source, names in sound_table.items():
            name = 'Media/' + source + '.wav'
            with wave.open(io.BytesIO(data[name])) as wav:
                if wav.getnframes() == 0:
                    raise ValueError('Empty audio: ' + name)
            for event in names.split():
                active_events.add(event)
                write(sounddir + '/stereo/' + event + '.wav', data[name], name)
        if startup_payload is not None:
            for event in startup_events:
                active_events.add(event)
                write(sounddir + '/stereo/' + event + '.wav', startup_payload, startup_source_id)
        for silent_event in disabled_events:
            if silent_event not in active_events:
                write(sounddir + '/stereo/' + silent_event + '.disabled', b'', 'metadata')

    report = {
        'font': 'Segoe Fluent Icons',
        'sources': source_manifest(data),
        'outputs': outputs,
        'icon_names': sum(x.startswith('icons/') for x in outputs),
        'icon_light_names': sum(x.startswith('icons-light/') for x in outputs),
        'font_files': sum(x.startswith('fonts/') for x in outputs),
        'wallpaper_images': len(seen_wallpapers),
        'sound_events': sum(x.startswith('sounds/windows-modern/stereo/') and x.endswith('.wav') for x in outputs),
    }
    report['missing_optional_glyphs'] = missing_optional_glyphs
    report['resource_catalog'] = catalog
    (stage/'manifest.json').write_text(json.dumps(report,indent=2)+'\n')
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('source', type=Path, nargs='?', help='Windows resource ZIP/TAR archive or extracted Windows 11 26H2 directory')
    parser.add_argument('--reuse', action='store_true', help='Reimport from the source remembered by a successful local import')
    parser.add_argument('--no-remember-source', action='store_true',
                        help='Omit local source_path from manifest.json for portable bundles')
    parser.add_argument('--catalog', type=Path, help='Export only resource IDs, source hashes and mapping coverage as JSON')
    parser.add_argument('--output', type=Path, default=Path(os.environ.get('XDG_DATA_HOME',Path.home()/'.local/share'))/'windows-modern/native-assets')
    args = parser.parse_args()
    dest = args.output.expanduser().absolute()
    if (args.source is None) == (not args.reuse):
        parser.error('Provide a source path or --reuse, not both.')
    if args.reuse:
        try:
            previous_manifest = json.loads((dest/'manifest.json').read_text(encoding='utf-8'))
            source = Path(previous_manifest['source_path'])
        except (OSError, ValueError, KeyError, TypeError):
            parser.error('No remembered source. Import once with its local path.')
    else:
        source = args.source
    source = source.expanduser().resolve()
    if not source.exists():
        parser.error(f'Resource source does not exist: {source}; import with its current path.')
    if source == dest or dest in source.parents or (source.is_dir() and source in dest.parents):
        parser.error('Keep the original resource source and the generated output in separate locations.')
    if args.catalog:
        catalog_path = args.catalog.expanduser().resolve()
        if catalog_path == source or catalog_path == dest or dest in catalog_path.parents or catalog_path.exists():
            parser.error('Catalog must be a new file outside the source archive and generated output.')
        if source.is_dir() and source in catalog_path.parents:
            parser.error('Do not write the catalog into the original resource directory.')
    mapping_file = Path(__file__).with_name('native-assets-map.json')
    mapping_bytes = mapping_file.read_bytes()
    mapping = json.loads(mapping_bytes)
    wanted = mapped_original_names(mapping)
    optional = set()
    for key in ('sounds_26h2_light', 'sounds_26h2_dark'):
        optional.update('Media/' + src + '.wav' for src in mapping.get(key, ()))
    startup_spec = mapping.get('sounds_startup_wave')
    if startup_spec:
        optional.add(startup_spec[0])
    data = read_assets(source, wanted, optional=optional)
    dest.parent.mkdir(parents=True,exist_ok=True)
    with tempfile.TemporaryDirectory(prefix='.native-assets-',dir=dest.parent) as temp:
        stage=Path(temp)/'new'
        stage.mkdir()
        report=build(stage,data,mapping)
        if not args.no_remember_source:
            report['source_path'] = str(source)
        report['mapping_sha256'] = hashlib.sha256(mapping_bytes).hexdigest()
        report['importer_sha256'] = importer_fingerprint()
        (stage/'manifest.json').write_text(json.dumps(report,indent=2)+'\n', encoding='utf-8')
        previous=Path(temp)/'previous'
        if dest.exists():
            if not (dest/'manifest.json').is_file():
                raise ValueError('Refusing to replace an unrelated directory: '+str(dest))
            dest.rename(previous)
        try:
            stage.rename(dest)
        except OSError:
            if previous.exists():
                previous.rename(dest)
            raise
    print(f"Imported {report['icon_names']} Dark/base icons, {report['icon_light_names']} Light icons, "
          f"{report['font_files']} fonts, {report['wallpaper_images']} wallpapers, "
          f"{report['sound_events']} sound events into {dest}")
    if args.catalog:
        catalog = {
            **report['resource_catalog'],
            'sources': report['sources'],
            'mapping_sha256': report['mapping_sha256'],
            'mapped_icon_paths': report['icon_names'],
            'mapped_light_icon_paths': report['icon_light_names'],
            'missing_optional_glyphs': report['missing_optional_glyphs'],
        }
        catalog_path.parent.mkdir(parents=True, exist_ok=True)
        with catalog_path.open('x', encoding='utf-8') as file:
            json.dump(catalog, file, indent=2)
            file.write('\n')
        print(f'Exported metadata-only resource catalog to {catalog_path}')


if __name__ == '__main__':
    main()
