"""Photograph the unbaked reference constructors with the study's Cycles stock.

blender -b --factory-startup -t 2 --python-exit-code 1 -P test/crew_relight.py -- /tmp/35 [01 ...]
"""
import math
import os
import sys
from pathlib import Path
from time import monotonic
import bpy
import numpy as np
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[1]
os.environ['GAME'] = str(ROOT)
sys.dont_write_bytecode = True
sys.path.insert(0, str(ROOT / 'tools/crews'))
# Use the original shader-equipped stock and the signed model constructors.
sys.path.insert(0, str(ROOT / 'review/v1.3/study'))
import yardkit as kit
sys.path.pop(0)
import watch, dispatch, bench, recovery, union, mains

FAMILIES = [watch.ratchet, mains.fire, bench.pit, bench.rifle, dispatch.rack,
            watch.flak, union.comb, recovery.winch, union.standpipe, dispatch.spot]
W, H, PPM = 850, 756, 142.
PITCH, YAW = map(math.radians, [35., 25.])
right = Vector((math.cos(YAW), math.sin(YAW), 0))
front = Vector((right.y, -right.x, 0))
up = Vector((0, 0, 1))
eye = front * math.cos(PITCH) + up * math.sin(PITCH)
rise = up * math.cos(PITCH) - front * math.sin(PITCH)
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.render.engine = 'CYCLES'
scene.cycles.device = 'CPU'
scene.cycles.samples = int(os.getenv("STUDY_SAMPLES", "5"))
scene.cycles.use_adaptive_sampling = True
scene.cycles.adaptive_min_samples = 3
scene.cycles.adaptive_threshold = .05
scene.cycles.use_denoising = False
scene.cycles.max_bounces = 2
scene.cycles.diffuse_bounces = 1
scene.cycles.glossy_bounces = 1
scene.cycles.sample_clamp_indirect = 2
scene.render.resolution_x = W
scene.render.resolution_y = H
scene.render.resolution_percentage = 100
scene.render.image_settings.file_format = 'PNG'
scene.render.image_settings.color_mode = 'RGB'
scene.render.use_persistent_data = True
scene.view_settings.view_transform = 'AgX'
scene.view_settings.look = 'AgX - Medium High Contrast'
scene.view_settings.exposure = .105
scene.world = bpy.data.worlds.new('Chalk sky')
scene.world.use_nodes = True
sky = scene.world.node_tree.nodes.get('Background')
sky.inputs[0].default_value = (.61, .77, 1., 1.)
sky.inputs[1].default_value = .64
light = bpy.data.lights.new('Shift end', 'SUN')
light.angle = math.radians(6.)
light.color = (1., .849, .682)
light.energy = 3.2
sun = kit.obj(light, (-10, -8.5, 13))
sun.rotation_euler = sun.location.to_track_quat('Z','Y').to_euler()
lens = bpy.data.cameras.new('Main 06')
lens.type = 'ORTHO'
lens.ortho_scale = W / PPM
camera = kit.obj(lens)
camera.rotation_euler = eye.to_track_quat('Z','Y').to_euler()
scene.camera = camera
floor = bpy.data.materials.new('Matte table')
floor.use_nodes = True
bsdf = floor.node_tree.nodes.get('Principled BSDF')
bsdf.inputs['Base Color'].default_value = kit.col('a59e91')
bsdf.inputs['Roughness'].default_value = 1.
kit.box((0, 0, -.06), (60., 60., .12), floor, 0)


def bounds(items):
    graph = bpy.context.evaluated_depsgraph_get()
    extent = []
    for obj in items:
        part = obj.evaluated_get(graph)
        mesh = part.to_mesh()
        xyz = np.empty((len(mesh.vertices), 3), np.float32)
        mesh.vertices.foreach_get("co", xyz.ravel())
        part.to_mesh_clear()
        world = np.asarray(part.matrix_world)
        projected = ((xyz @ world[:3, :3].T) + world[:3, 3]) @ np.asarray([right, rise]).T
        if projected.size:
            extent += [projected.min(axis=0), projected.max(axis=0)]
    return np.min(extent, axis=0), np.max(extent, axis=0)


def staff():
    # A 1.76 m survey staff replaces the former scale mannequin.
    kit.box((0, 0, .021), (.37, .29, .042), 'iron')
    for i in range(16):
        kit.box((0, 0, .055 + .11 * i), (.088, .076, .11), 'cream' if i % 2 else 'oxide', .002)


def shoot(out, index, slot):
    start = monotonic()
    objects = scene.collection.objects
    n = len(objects)
    FAMILIES[index - 1](slot)
    lo, hi = bounds(objects[n:])
    width, height = (hi - lo) * PPM
    assert width < 692 and height < H - 5, (index, slot, width, height)
    mid = (hi + lo) / 2
    cx = 490  # all references leave the same margin for the staff
    target = right * (mid[0] - (cx - W / 2) / PPM) + rise * mid[1]
    camera.location = target + 20 * eye
    x = target.dot(right) + (min(108, cx - width / 2 - 54) - W / 2) / PPM
    kit.group(staff, right * x - front * ((lo[1] + .18) / math.sin(PITCH)), YAW)
    scene.render.filepath = str(out / ('reference-%02d-%d.png' % (index, slot)))
    bpy.ops.render.render(write_still=True)
    print('REFERENCE', index, slot, width, height, monotonic() - start, flush=True)
    for obj in list(objects)[n:]:
        bpy.data.objects.remove(obj, do_unlink=True)


args = sys.argv[sys.argv.index('--') + 1:]
output = Path(args[0]).resolve()
output.mkdir(parents=True, exist_ok=True)
for number in map(int, args[1:] or range(1, 11)):
    for row in range(3):
        shoot(output, number, row)
