"""Fetch official portable authoring tools and verify published checksums."""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import hashlib
import sys
import urllib.request
import zipfile

ROOT = Path(__file__).resolve().parents[1]
DEST = ROOT / '.tools'
DEST.mkdir(exist_ok=True)

def download(url, target):
    if target.exists():
        return target
    print('Downloading ' + target.name, flush=True)
    req = urllib.request.Request(url, headers={'User-Agent': 'Anatom-build'})
    with urllib.request.urlopen(req, timeout=120) as src, target.with_suffix('.partial').open('wb') as dst:
        while chunk := src.read(1024 * 1024):
            dst.write(chunk)
    target.with_suffix('.partial').replace(target)
    return target

def verified(url, name, checksums_url, algorithm):
    path = download(url, DEST / name)
    sums = urllib.request.urlopen(checksums_url, timeout=60).read().decode()
    line = next(line for line in sums.splitlines() if line.strip().endswith(name))
    expected = line.split()[0]
    actual = hashlib.file_digest(path.open('rb'), algorithm).hexdigest()
    if actual.lower() != expected.lower():
        raise ValueError('Checksum mismatch: ' + name)
    print('Checksum OK: ' + name, flush=True)
    return path

def godot():
    base = 'https://github.com/godotengine/godot-builds/releases/download/3.6.1-stable/'
    name = 'Godot_v3.6.1-stable_win64.exe.zip'
    path = verified(base + name, name, base + 'SHA512-SUMS.txt', 'sha512')
    with zipfile.ZipFile(path) as archive:
        archive.extractall(DEST / 'godot')
    name = 'Godot_v3.6.1-stable_export_templates.tpz'
    path = verified(base + name, name, base + 'SHA512-SUMS.txt', 'sha512')
    with zipfile.ZipFile(path) as archive:
        for member in archive.namelist():
            if Path(member).name in ('windows_64_release.exe', 'windows_32_release.exe', 'version.txt'):
                (DEST / 'godot' / Path(member).name).write_bytes(archive.read(member))
    print('Godot ready', flush=True)

def blender():
    base = 'https://download.blender.org/release/Blender4.5/'
    name = 'blender-4.5.9-windows-x64.zip'
    path = verified(base + name, name, base + 'blender-4.5.9.sha256', 'sha256')
    with zipfile.ZipFile(path) as archive:
        archive.extractall(DEST)
    (DEST / 'blender-4.5.9-windows-x64/portable').mkdir(exist_ok=True)
    print('Blender ready', flush=True)

if __name__ == '__main__':
    jobs = [blender] if '--blender-only' in sys.argv else [godot]
    with ThreadPoolExecutor(max_workers=2) as pool:
        list(pool.map(lambda job: job(), jobs))
