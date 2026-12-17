"""Recover and verify manually requested footage locally, without publishing it."""
from concurrent.futures import ThreadPoolExecutor
import hashlib
import json
from pathlib import Path
import re
from subprocess import check_output, CalledProcessError
import sys
import tempfile
import time

from check import check_still, check_movie
from store import REPO, LIMIT, FILES, object_id


def api(url, raw=False):
    args = ['gh', 'api']
    if raw:
        args.extend(['-H', 'Accept: application/vnd.github.raw+json'])
    for retry in range(4):
        try:
            data = check_output(args + [f'repos/{REPO}/{url}'], timeout=75)
            return data if raw else json.loads(data)
        except (CalledProcessError, TimeoutError):
            if retry == 3:
                raise
            time.sleep(2**retry)


def download(oid):
    if not re.fullmatch('[a-f0-9]{40}', oid):
        raise ValueError('Bad blob ID')
    chunk = api(f'git/blobs/{oid}', raw=True)
    if object_id(chunk) != oid or not 0 < len(chunk) <= LIMIT:
        raise ValueError(f'Invalid chunk {oid}')
    return chunk


def run(run_id, scratch):
    path = f'actions/runs/{int(run_id)}'
    info = api(path)
    if (info['path'] != '.github/workflows/replay201.yml' or info['head_branch'] != 'main'
            or info['event'] != 'workflow_dispatch' or info['conclusion'] != 'success'):
        raise ValueError(f"Unexpected run or not ready yet ({info['status']})")
    job, = api(path + '/jobs')['jobs']
    notes = api(f"check-runs/{job['id']}/annotations?per_page=100")
    files = {}
    for note in notes:
        msg = note['message']
        if msg.startswith('WATCH201 '):
            name, digest, blobs = json.loads(msg.split(' ', 1)[1])
            if name not in FILES or name in files or not 0 < len(blobs) <= FILES[name] // 4 + 1:
                raise ValueError('Unexpected file')
            files[name] = (digest, blobs)

    with ThreadPoolExecutor(max_workers=3) as pool:
        def load(name):
            digest, blobs = files[name]
            data = b''.join(pool.map(download, blobs))
            if hashlib.sha256(data).hexdigest() != digest or len(data) >= 1_000_000 * FILES[name]:
                raise ValueError(f'File mismatch {name}')
            temp = scratch / name
            temp.write_bytes(data)
            return temp

        record = json.loads(load('Proof.json').read_text())
        site, subject = record['site'], record['subject']
        if (record['sha'] != info['head_sha'] or site not in ['salt','registry','ferry','beds','gallery','zero','taps']
                or (subject not in ['ball','ferry_hand'] if site != 'salt' else subject != '')):
            raise ValueError('Bad source, stop or crew')
        if set(files) != set(FILES) - (set() if subject else {'Focus.mp4'}):
            raise ValueError('Incomplete footage')
        for name in files:
            if name == 'Proof.json':
                continue
            temp = load(name)
            if name.endswith('.mp4'):
                check_movie(temp, 12, 720) if name == 'Play.mp4' else check_movie(temp, 20, 160)
            else:
                check_still(temp)
    dest = Path('review/pass/2.0.1/Watch') / (f'{site}-{subject}' if subject else site)
    if dest.exists() or dest.is_symlink():
        raise ValueError(f'{dest} exists, refusing to replace')
    dest.parent.mkdir(exist_ok=True, parents=True)
    scratch.rename(dest)
    print(dest, record['sha'], record['peak'], record['focus'], flush=True)


if __name__ == '__main__':
    for value in sys.argv[1:]:
        with tempfile.TemporaryDirectory(dir='.') as parent:
            folder = Path(parent) / 'output'
            folder.mkdir()
            run(value, folder)
