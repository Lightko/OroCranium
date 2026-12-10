"""Export portable Windows builds using pinned local Godot release templates."""
from pathlib import Path
import hashlib
import json
import re
import shutil
import subprocess
import sys
import time
import zipfile
from brand_windows import brand_template

ROOT = Path(__file__).resolve().parents[1]
GODOT = ROOT / '.tools/godot/Godot_v3.6.1-stable_win64.exe'
APP = ROOT / 'app'
BUILD = ROOT / 'build'
BUILD.mkdir(exist_ok=True)

def imports_current():
    for source in (APP / 'assets').rglob('*.glb'):
        descriptor = source.with_suffix('.glb.import')
        try:
            descriptor_text = descriptor.read_text(encoding='utf-8')
        except OSError:
            return False
        match = re.search(r'^path="res://([^"\n]+)"', descriptor_text, re.M)
        if not match:
            return False
        cached = APP / match[1]
        md5_file = cached.with_suffix('.md5')
        if not cached.is_file():
            return False
        try:
            imported_digest = md5_file.read_text(encoding='utf-8')
        except OSError:
            return False
        with source.open('rb') as stream:
            digest = hashlib.file_digest(stream, 'md5').hexdigest()
        if f'source_md5="{digest}"' not in imported_digest:
            return False
    return True

def import_assets():
    if imports_current():
        return
    print('Importing regional GLBs into Godot', flush=True)
    with (BUILD / 'asset-import.log').open('wb') as log:
        process = subprocess.Popen([str(GODOT), '--path', str(APP), '--editor', '--no-window'],
            stdout=log, stderr=subprocess.STDOUT, creationflags=subprocess.CREATE_NO_WINDOW)
        try:
            deadline = time.monotonic() + 150
            while not imports_current():
                if time.monotonic() > deadline:
                    raise TimeoutError('Asset import timed out; see build/asset-import.log')
                time.sleep(.5)
            time.sleep(1)
        finally:
            if process.poll() is None:
                process.terminate()
            process.wait(timeout=15)

def presets(branded_template):
    text = ''
    for index, bits in enumerate([64, 32]):
        template = branded_template.as_posix() if bits == 64 else (ROOT / f'.tools/godot/windows_{bits}_release.exe').as_posix()
        text += f'''
[preset.{index}]
name="Windows {bits}"
platform="Windows Desktop"
runnable=true
custom_features=""
export_filter="all_resources"
include_filter="*.json,*.txt"
exclude_filter="labels_ru.json,labels_extra_ru.json"
export_path="../build/OroCranium/OroCranium.exe"
script_export_mode=1
script_encryption_key=""

[preset.{index}.options]
custom_template/debug=""
custom_template/release="{template}"
binary_format/64_bits={'true' if bits == 64 else 'false'}
binary_format/embed_pck=false
texture_format/bptc=false
texture_format/s3tc=true
texture_format/etc=false
texture_format/etc2=false
codesign/enable=false
application/modify_resources=false
'''
    (APP / 'export_presets.cfg').write_text(text, encoding='utf-8')

def build():
    import_assets()
    presets(brand_template())
    results = []
    for bits in ([64, 32] if '--include-32' in sys.argv else [64]):
        dest = BUILD / ('OroCranium' if bits == 64 else 'OroCranium-32-experimental')
        # Start from an empty folder so files from older builds never reach the archive.
        if dest.exists():
            if dest.resolve().parent != BUILD.resolve() or dest.is_symlink():
                raise RuntimeError(f'Unexpected export directory: {dest}')
            shutil.rmtree(dest)
        dest.mkdir()
        output = dest / 'OroCranium.exe'
        cmd = [str(GODOT), '--path', str(APP), '--no-window', '--export', f'Windows {bits}', str(output)]
        result = subprocess.run(cmd, cwd=ROOT, timeout=180, capture_output=True)
        (BUILD / f'export-{bits}.log').write_bytes(result.stdout + result.stderr)
        if result.returncode or not output.exists() or output.stat().st_size < 30_000_000 or not output.with_suffix('.pck').exists():
            raise RuntimeError(f'Export failed ({bits}): inspect build/export-{bits}.log')
        shutil.copytree(ROOT / 'LICENSES', dest / 'LICENSES')
        shutil.copy2(ROOT / 'docs/USER_GUIDE_RU.txt', dest / 'ПРОЧИТАЙ.txt')
        shutil.copy2(ROOT / 'docs/README_DISTRIBUTION.md', dest / 'README.md')
        archive_path = BUILD / f'OroCranium-0.3-windows-x{bits}.zip'
        with zipfile.ZipFile(archive_path, 'w', zipfile.ZIP_DEFLATED, compresslevel=6) as archive:
            for path in dest.rglob('*'):
                if path.is_file():
                    archive.write(path, Path('OroCranium') / path.relative_to(dest))
        results.append(dict(architecture=f'x{bits}', exe_bytes=output.stat().st_size,
            exe_sha256=hashlib.file_digest(output.open('rb'), 'sha256').hexdigest(),
            application='OroCranium', version='0.3.0', creator='Lightko',
            data_file=output.with_suffix('.pck').name,
            data_bytes=output.with_suffix('.pck').stat().st_size,
            data_sha256=hashlib.file_digest(output.with_suffix('.pck').open('rb'),'sha256').hexdigest(),
            zip=archive_path.name, zip_bytes=archive_path.stat().st_size))
        print('EXPORTED', bits, output.stat().st_size, flush=True)
    (BUILD / 'build-manifest.json').write_text(json.dumps(results, indent=2), encoding='utf-8')

if __name__ == '__main__':
    build()
