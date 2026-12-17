"""Only add completed Ultra proofs to this one existing private draft."""
from hashlib import sha256
import json
import os
from pathlib import Path
import subprocess
import sys
from urllib.request import Request, urlopen
from plan import SITES

ID=487006835
REPO='rempemat-eng/Dystopian-Tower-Defense'
BASE=f'repos/{REPO}/releases/{ID}'


def private():
    if (os.environ.get('GITHUB_REPOSITORY')!=REPO or os.environ.get('GITHUB_REF')!='refs/heads/campaign-qa' or
            os.environ.get('GITHUB_EVENT_NAME') not in ('push','workflow_dispatch')):
        raise SystemExit('Only campaign-qa may record the 2.0.0 preview.')
    release=json.loads(subprocess.check_output(['gh','api',BASE]))
    if release['id']!=ID or release['draft'] is not True or release['tag_name']!='v2.0.0':
        raise SystemExit('Refusing to attach to anything but the 2.0.0 draft.')
    return {f["name"]:f for f in release["assets"]}


def send(path):
    mime='video/mp4' if path.suffix=='.mp4' else 'application/zip'
    digest='sha256:'+sha256(path.read_bytes()).hexdigest()
    assets=private()
    # Never remove or overwrite any asset, including after a partial retry.
    asset=assets.get(path.name)
    if not asset:
        url=f'https://uploads.github.com/{BASE}/assets?name={path.name}'
        request=Request(url, data=path.read_bytes(), method='POST', headers={
            'Content-Type':mime, 'Authorization':'Bearer '+os.environ['GH_TOKEN']})
        with urlopen(request, timeout=180) as response:
            asset=json.load(response)
    if asset['state']!='uploaded' or asset['digest']!=digest or asset['name']!=path.name:
        raise SystemExit('Draft attachment did not match '+path.name)
    print(path.name,digest)


if __name__=='__main__':
    site=os.environ['STOP']
    prefix=f'Ultra-{SITES.index(site)+1:02}-{site}'
    revision=prefix+'-Dusk' if site=='taps' else prefix
    expected=[prefix+'-Frames.zip',prefix+'-Play.mp4']
    if len(sys.argv)==1:
        ready=private()
        complete=all(ready.get(n.replace(prefix, revision),{}).get('state')=='uploaded' for n in expected)
        print('This draft already has both assets, skipping.' if complete else 'Existing draft verified.')
        with open(os.environ['GITHUB_OUTPUT'],'a') as f:f.write('done='+str(complete).lower()+'\n')
    else:
        directory=Path(sys.argv[1])
        for name in expected:
            file=directory/name
            if file.is_symlink() or not file.is_file() or not file.stat().st_size:raise SystemExit('Missing '+name)
        for name in expected:
            file=directory/name
            if prefix!=revision:file=file.rename(directory/name.replace(prefix,revision))
            send(file)
        private()
