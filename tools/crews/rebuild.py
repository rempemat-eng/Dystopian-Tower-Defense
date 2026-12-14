"""Rebuild all crew models. Needs Blender 4.3 and Godot 4.7.2."""
import os
from pathlib import Path
from subprocess import run
from tempfile import TemporaryDirectory

tools = Path(__file__).resolve().parent
project = tools.parents[1]
with TemporaryDirectory() as output:
    run([os.environ.get('BLENDER', 'blender'), '-b', '--factory-startup',
         '--python-exit-code', '1', '-P', tools/'stamp.py', '--', output], check=True)
    run([os.environ.get('GODOT', 'godot'), '--headless', '--path', project,
         '--quit-after', '60', '-s', tools/'pack.gd', '--', output], check=True)
