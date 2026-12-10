"""Download pinned upstream anatomy assets, checking size and Git blob SHA-1."""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import hashlib
import json
import urllib.parse
import urllib.request

ROOT = Path(__file__).resolve().parents[1]
DEST = ROOT / 'assets/source/z-anatomy'
tree = json.loads((DEST / 'upstream-tree.json').read_text(encoding='utf-8-sig'))
revision = tree['sha']
paths = {'LICENSE', 'README.md', 'Resources/Models/License.txt', 'Resources/Models/Readme.txt',
         'Resources/Translations0.txt', 'Z-Anatomy PC/Assets/Resources/Translations0.txt'}
entries = [e for e in tree['tree'] if e['type'] == 'blob' and
           (e['path'] in paths or e['path'].startswith('Resources/Models/FBX/'))]

def fetch(entry):
    relative = entry['path']
    url = 'https://raw.githubusercontent.com/LluisV/Z-Anatomy/' + revision + '/' + urllib.parse.quote(relative)
    local_relative = {'Resources/Translations0.txt': 'Translations0.txt',
                      'Z-Anatomy PC/Assets/Resources/Translations0.txt': 'Translations-PC.txt'}.get(relative, relative)
    target = DEST / local_relative
    target.parent.mkdir(parents=True, exist_ok=True)
    if not target.exists():
        request = urllib.request.Request(url, headers={'User-Agent': 'Anatom-research'})
        with urllib.request.urlopen(request, timeout=120) as response:
            payload = response.read()
    else:
        payload = target.read_bytes()
    blob = hashlib.sha1(b'blob ' + str(len(payload)).encode() + b'\0' + payload).hexdigest()
    if len(payload) != entry['size'] or blob != entry['sha']:
        raise ValueError('Upstream size/hash mismatch: ' + relative)
    target.write_bytes(payload)
    print(f"Verified {relative}: {len(payload):,} bytes", flush=True)
    return dict(path=str(target.relative_to(ROOT)).replace('\\', '/'), source_url=url,
                bytes=len(payload), git_blob_sha1=blob, sha256=hashlib.sha256(payload).hexdigest())

if __name__ == '__main__':
    with ThreadPoolExecutor(max_workers=4) as pool:
        files = list(pool.map(fetch, entries))
    manifest = {'repository': 'https://github.com/LluisV/Z-Anatomy', 'revision': revision,
                'retrieved_on': '2026-10-22', 'files': files}
    (DEST / 'download-manifest.json').write_text(json.dumps(manifest, indent=2), encoding='utf-8')
    print(f"DONE: {len(files)} files, {sum(f['bytes'] for f in files):,} bytes", flush=True)
