"""Photograph the review diorama from the exact game orthographic projection."""
import sys,os
here=os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0,here)
os.chdir(here)
from yardkit import *
import json
args=sys.argv[sys.argv.index('--')+1:]
if not bpy.app.background:raise RuntimeError('Use Blender background mode')
task=args[0]
if task not in ('traffic','plate','sky','detail'):raise ValueError(task)
samples=int(args[1]) if len(args)>1 else 4
s=bpy.context.scene
bpy.ops.wm.read_factory_settings(use_empty=True)
s=bpy.context.scene
s.render.engine='CYCLES';s.cycles.device='CPU';s.cycles.samples=samples
s.cycles.use_denoising=False
s.cycles.max_bounces=3;s.cycles.diffuse_bounces=1;s.cycles.glossy_bounces=1;s.cycles.transparent_max_bounces=3
s.cycles.sample_clamp_indirect=2;s.cycles.use_adaptive_sampling=True
s.cycles.adaptive_threshold=.028;s.cycles.adaptive_min_samples=3
s.render.resolution_percentage=100;s.render.film_transparent=False
s.render.image_settings.file_format='PNG';s.render.image_settings.color_mode='RGB'
s.render.use_persistent_data=True
s.view_settings.view_transform='AgX';s.view_settings.look='AgX - Medium High Contrast';s.view_settings.exposure=.105
s.world=bpy.data.worlds.new('Chalk sky');s.world.use_nodes=True
env=s.world.node_tree.nodes.get('Background');env.inputs[0].default_value=(.61,.77,1.0,1);env.inputs[1].default_value=.56
light=bpy.data.lights.new('Four o clock','SUN');light.angle=radians(6.);light.color=(1,.849,.682);light.energy=3.85
sun=obj(light,(-16,-6,10));sun.rotation_euler=Vector((-16,-6,10)).to_track_quat('Z','Y').to_euler()
cam=bpy.data.cameras.new('Pass • projection');cam.type='ORTHO';cam.clip_end=400.
view=obj(cam);s.camera=view
elev=asin(.75);view.rotation_euler=(pi*.5-elev,0,0)
def snap(name,p,w,h,ppm,spp=samples):
    view.location=Vector(p)+Vector((0,-cos(elev),sin(elev)))*105
    cam.ortho_scale=w/ppm
    s.render.resolution_x=w;s.render.resolution_y=h
    s.cycles.samples=spp;s.render.filepath=os.path.abspath(name+'.png')
    print('PLATE',name,len(s.objects),flush=True)
    bpy.ops.render.render(write_still=True)
if task in ('traffic','plate','sky','detail'):
    from passage import *
    os.makedirs('new',exist_ok=True)
    earth();asphalt();outcrop();inventory();life()
    env_objects=list(s.collection.objects)
    fleet_bodies=company(traffic=task=='traffic')
    sky=task=='sky'
    if sky:
        for key in ['repeater2','repeater3']:
            for ob in fleet_bodies[key]:ob.hide_render=True
        fleet_bodies.update(company(True))
    if task=='traffic':
        ppm=1920./56./U
        snap('new/busy',(0,.2142857/(.75*ppm),0),1280,608,ppm*2,20)
    else:
        prefix='new/sky' if sky else 'new/'
        # Fit 1920x1080, centre pixel 1380.0,684.21429. Crop x 1060-1700, y 532-836.
        ppm=1920./56./U
        aim=(0,.2142857/(.75*ppm),0)
        if task!='detail':
            snap(prefix+'proof',aim,640,304,ppm,24)
            for group_obs in fleet_bodies.values():
                for ob in group_obs:ob.visible_camera=False
            snap(prefix+'ground',aim,1280,608,ppm*2,10)
            for ob in env_objects:
                if ob.type in ['MESH','FONT','CURVE']:ob.visible_camera=False
            for group_obs in fleet_bodies.values():
                for ob in group_obs:ob.visible_camera=True
            s.render.film_transparent=True;s.render.image_settings.color_mode='RGBA'
            snap(prefix+'ink',aim,1280,608,ppm*2,28)
        if sky or task=='detail':
            s.render.film_transparent=False;s.render.image_settings.color_mode='RGB'
            for ob in env_objects:
                if ob.type in ['MESH','FONT','CURVE']:ob.visible_camera=True
            if sky:
                s.render.use_border=True;s.render.use_crop_to_border=True
                s.render.border_min_x=.35;s.render.border_max_x=.86
                s.render.border_min_y=.48;s.render.border_max_y=.95
            snap(prefix+'detail',(0,0,0),3840,1824,ppm*6,samples)
