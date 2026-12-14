"""Bake MAIN 06 for the fixed game camera from its metre-scale art study.

From the project root, run
    blender -b --factory-startup --python-exit-code 1 -P tools/bake_shed.py
Requires Blender 4.3 and Godot 4.7.2. Set GODOT to override the executable.
Pass -- <study folder> after the Python file to use an alternate source.
"""

import os
import struct
import subprocess
import sys
import tempfile
from pathlib import Path
from random import Random

import bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree

root = Path(__file__).resolve().parents[1]
study = Path(sys.argv[sys.argv.index('--')+1]) if '--' in sys.argv else root/'review/v1.3/study'
os.environ['GAME'] = str(root)
sys.dont_write_bytecode = True
sys.path.insert(0, str(study))
import yard
import yardkit


def tube(a, b, r, mat, n=16, bevel=.006, r2=None):
    # Keep curvature where it changes the silhouette of the rain tank.
    segments = 24 if r > .6 else (10 if r > .1 else 6)
    return yardkit.cyl(a, b, r, mat, min(n, segments), 0, r2)


def hoop(center, axis, r, minor, mat, n=24):
    return yardkit.ring(center, axis, r, minor, mat, min(n, 20 if r > .5 else 12))


def simplify(ob):
    if ob.type == 'FONT':
        ob.data.resolution_u = 3
        ob.data.extrude = 0
        return
    if ob.type == 'CURVE':
        ob.data.bevel_resolution = 0
        ob.data.resolution_u = 2
        return
    for modifier in ob.modifiers:
        modifier.show_viewport = False
    if len(ob.data.polygons) < 56:
        return
    mod = ob.modifiers.new('Fit camera', 'DECIMATE')
    if 'roofing' in ob.name or 'patch' in ob.name:
        # Merge long rows of coplanar triangles along the folds.
        mod.decimate_type = 'DISSOLVE'
        mod.angle_limit = .037
    else:
        mod.ratio = .078 if ob.name.startswith(('Motor cover','Tank shell')) else .31


def build():
    yard.cyl = tube
    yard.ring = hoop
    parts = yardkit.group(yard.yard)
    for ob in parts:
        simplify(ob)
    bpy.context.view_layer.update()
    graph = bpy.context.evaluated_depsgraph_get()
    palette = {m: name for name, m in yardkit.mats.items()}
    points, normals, colors, faces = [], [], [], []
    rng = Random(973)
    for ob in parts:
        evaluated = ob.evaluated_get(graph)
        model = evaluated.to_mesh()
        name = palette[ob.data.materials[0]]
        paint = yardkit.col(name, rng.uniform(.93,1.07))
        model.transform(ob.matrix_world)
        model.update()
        model.calc_loop_triangles()
        if max(ob.dimensions) < .052:  # pinheads
            evaluated.to_mesh_clear()
            continue
        for f in model.loop_triangles:
            if f.area < 1e-6 or f.normal.z < -.982:
                continue
            offset = len(points)
            faces.append((offset, offset+1, offset+2))
            for index in reversed(f.vertices):
                v = model.vertices[index]
                x, y, z = v.co
                contact = .78 + .22*min(1.,z/.77)
                if -.535 < x < 1.254 and -2.18 < y < 1.0 and .2 < z < 2.33:
                    contact *= .68
                points.append(v.co.copy())
                normal = v.normal if model.polygons[f.polygon_index].use_smooth else f.normal
                normals.append(normal.copy())
                colors.append([channel*contact for channel in paint[:3]])
        evaluated.to_mesh_clear()
    return points, normals, colors, faces


def pack(out):
    points, normals, colors, faces = build()
    tree = BVHTree.FromPolygons(points, faces, all_triangles=True)
    # Fixed orthographic camera and raking light. Preserve the rim of
    # each occluding surface by also testing points just inside its corners.
    eye = Vector((-.05944, -.65876, .75)).normalized()
    sun = Vector((-.77, -.32, .62)).normalized()
    for face in faces:
        a, b, c = (points[i] for i in face)
        center = (a+b+c)/3
        samples = [center] + [points[i].lerp(center,.019) for i in face]
        if all(tree.ray_cast(p+eye*.001, eye)[0] is not None for p in samples):
            if tree.ray_cast(center+sun*.001, sun)[0] is not None:
                continue
        for i in face:
            x, y, z = points[i]
            u, v, w = normals[i]
            out.write(struct.pack('<9f', x, z, -y, u, w, -v, *colors[i]))


with tempfile.TemporaryDirectory() as directory:
    raw = Path(directory)/'main_06.raw'
    with raw.open('wb') as out:
        pack(out)
    subprocess.run([os.environ.get('GODOT','godot'), '--headless', '--path', str(root),
                    '-s', 'tools/pack_shed.gd', '--', str(raw)], check=True)
