# SPDX-License-Identifier: GPL-3.0-or-later
"""Read selected Windows resources without extracting archive members."""
import hashlib
from pathlib import Path, PurePosixPath
import stat
import tarfile
import zipfile

MAX_RESOURCE_BYTES = 64 * 1024 * 1024


def mapped_original_names(mapping):
    wanted = {'Fonts/SegoeIcons.ttf'}
    wanted.update(name for _, _, light, dark in mapping['wallpapers']
                  for name in (light, dark) if name)
    wanted.update('Media/' + name + '.wav' for name in mapping['sounds'])
    wanted.update('SystemResources/' + name for name in mapping['libraries'].values())
    for table_key in ('icons', 'icons_light'):
        for source in mapping.get(table_key, ()):
            if source.startswith('png:'):
                wanted.add(source[4:])
    wanted.update(mapping.get('fonts', ()))
    return wanted


def resource_name(path, wanted):
    parts = PurePosixPath(path).parts
    if '..' in parts or PurePosixPath(path).is_absolute():
        matches = []
        if 'Windows' in parts:
            matches.append('/'.join(parts[parts.index('Windows') + 1:]))
        if 'Program Files' in parts:
            matches.append('@root/' + '/'.join(parts[parts.index('Program Files'):]))
        if 'ProgramData' in parts:
            matches.append('@root/' + '/'.join(parts[parts.index('ProgramData'):]))
        matches.append('/'.join(parts))
        if any(m in wanted for m in matches):
            raise ValueError('Unsafe member path: ' + path)
        return None
    candidates = []
    if 'Windows' in parts:
        candidates.append('/'.join(parts[parts.index('Windows') + 1:]))
    if 'Program Files' in parts:
        candidates.append('@root/' + '/'.join(parts[parts.index('Program Files'):]))
    if 'ProgramData' in parts:
        candidates.append('@root/' + '/'.join(parts[parts.index('ProgramData'):]))
    candidates.append('/'.join(parts))
    for name in candidates:
        if name in wanted:
            return name
    return None


def read_resource(stream, size, name):
    if size < 0 or size > MAX_RESOURCE_BYTES:
        raise ValueError('Oversized resource: ' + name)
    content = stream.read(size + 1)
    if len(content) != size:
        raise ValueError('Incorrect resource size: ' + name)
    return content


def read_assets(source, wanted, optional=frozenset()):
    data = {}
    selected = set(wanted) | set(optional)

    def add(name, size, stream):
        if name in data:
            raise ValueError('Duplicate resource: ' + name)
        data[name] = read_resource(stream, size, name)

    if source.is_dir():
        has_win = (source / 'Windows').is_dir()
        win_root = (source / 'Windows' if has_win else source).resolve()
        vol_root = source.resolve() if has_win else win_root.parent.resolve()
        for name in sorted(selected):
            if name.startswith('@root/'):
                rel = name[6:]
                base = vol_root
            else:
                rel = name
                base = win_root
            if '..' in PurePosixPath(rel).parts or PurePosixPath(rel).is_absolute():
                raise ValueError('Unsafe member path: ' + name)
            path = base / rel
            if not path.resolve().is_relative_to(base):
                raise ValueError('Resource outside input directory: ' + name)
            if path.is_file() and not path.is_symlink():
                with path.open('rb') as stream:
                    add(name, path.stat().st_size, stream)
    elif zipfile.is_zipfile(source):
        with zipfile.ZipFile(source) as archive:
            for member in archive.infolist():
                name = resource_name(member.filename, selected)
                if name is None:
                    continue
                mode = member.external_attr >> 16
                if member.is_dir() or stat.S_IFMT(mode) not in (0, stat.S_IFREG):
                    raise ValueError('Non-regular resource: ' + name)
                with archive.open(member) as stream:
                    add(name, member.file_size, stream)
    else:
        with tarfile.open(source, 'r|*') as archive:
            for member in archive:
                name = resource_name(member.name, selected)
                if name is None:
                    continue
                if not member.isfile():
                    raise ValueError('Non-regular resource: ' + name)
                with archive.extractfile(member) as stream:
                    add(name, member.size, stream)
    missing = set(wanted) - data.keys()
    if missing:
        raise ValueError('Missing resources: ' + ', '.join(sorted(missing)))
    return data


def source_manifest(data):
    return {name: {'sha256': hashlib.sha256(content).hexdigest(), 'bytes': len(content)}
            for name, content in sorted(data.items())}


def importer_fingerprint():
    """Invalidate generated assets when the actual importer changes."""
    h = hashlib.sha256()
    root = Path(__file__).resolve().parent
    for name in ('import-windows-assets.py', 'native_assets_input.py',
                 'native_pe_resources.py'):
        h.update(name.encode() + b'\0')
        h.update(hashlib.sha256((root / name).read_bytes()).digest())
    return h.hexdigest()
