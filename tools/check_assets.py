"""Fail if a shipped non-code file is missing from ASSETS.md.

Run from the project root: python3 tools/check_assets.py
"""
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parent.parent
CODE = {'.gd', '.uid', '.import', '.gdshader', '.gdshaderinc'}


def shipped():
    listed = subprocess.run(['git', 'ls-files', 'art', 'src'], cwd=ROOT,
                            capture_output=True, text=True, check=True).stdout.split('\n')
    return [p for p in listed if p and Path(p).suffix not in CODE]


def main():
    manifest = (ROOT / 'ASSETS.md').read_text(encoding='utf-8')
    missing = [p for p in shipped() if f'`{p}`' not in manifest]
    for p in missing:
        print('Missing from ASSETS.md:', p)
    print(f'Asset provenance: {len(shipped())} checks, {len(missing)} failed')
    return 1 if missing else 0


if __name__ == '__main__':
    sys.exit(main())
