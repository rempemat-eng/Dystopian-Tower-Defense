"""Supply reviewed media bytes, split for transfer. Do not create or modify refs."""
import base64
from hashlib import sha1, sha256
import json
import os
from pathlib import Path
import time
from urllib.request import Request, urlopen
from urllib.error import HTTPError, URLError

REPO = 'rempemat-eng/Dystopian-Tower-Defense'
LIMIT = 4_000_000
FILES = {'Opening.png': 6, 'Midpoint.png': 6, 'Final.png': 6, 'Play.mp4': 40,
         'Proof.json': 1, 'Focus.mp4': 10}


def object_id(chunk):
    return sha1(f'blob {len(chunk)}\x00'.encode() + chunk).hexdigest()


def submit(chunk):
    request = Request(f'https://api.github.com/repos/{REPO}/git/blobs',
        data=json.dumps({'encoding': 'base64', 'content': base64.b64encode(chunk).decode()}).encode(),
        headers={'Content-Type': 'application/json', 'Authorization': 'Bearer ' + os.environ['GH_TOKEN']})
    for turn in range(4):
        try:
            with urlopen(request, timeout=80) as response:
                oid = json.load(response)['sha']
            if oid != object_id(chunk):
                raise ValueError('Object hash mismatch')
            return oid
        except (HTTPError, TimeoutError, URLError):
            if turn >= 3:
                raise
            time.sleep(3 * (turn + 1))


def store():
    if (os.environ.get('GITHUB_REPOSITORY') != REPO or os.environ.get('GITHUB_REF') != 'refs/heads/main'
            or os.environ.get('GITHUB_EVENT_NAME') != 'workflow_dispatch'):
        raise SystemExit('Run manually on main.')
    path = Path(os.environ['RUNNER_TEMP']) / 'film' / 'proof'
    if path.is_symlink() or path.parent.is_symlink():
        raise ValueError('Invalid proof folder')
    for name, size in FILES.items():
        if name == 'Focus.mp4' and os.environ['STOP'] == 'salt':
            continue
        source = path / name
        if source.is_symlink() or not source.is_file() or not 0 < source.stat().st_size < size * 1_000_000:
            raise ValueError(name)
        data = source.read_bytes()
        batch = [submit(data[i:i + LIMIT]) for i in range(0, len(data), LIMIT)]
        print('::notice::WATCH201 ' + json.dumps([name, sha256(data).hexdigest(), batch]), flush=True)


if __name__ == '__main__':
    store()
