"""Water main study, procedural stock in metres, Blender 4.3."""
import bpy,os,random,math
from math import *
from mathutils import Vector,Quaternion,Euler,Matrix
P={
'iron':'493e35','steel':'80786c','edge':'a69d8b','silver':'c4beb0','tar':'232224','rubber':'29272a','rust':'944525','oxide':'a34329','red':'ce4f33','ochre':'d59130','cream':'ded1af','chalk':'f5edcf','teal':'30756e','blue':'476979','green':'676b52','glass':'283c41','wood':'907257','pine':'ab8b63','timber':'594331','canvas':'9c8b67','sack':'b69e71','cloth':'574535','leather':'573c29','concrete':'a19780','mud':'685340','copper':'aa623c','amber':'eca338','lamp':'ffe2a1','ink':'211f1c','white':'fff3d8','water':'49a399',
'silt':'987b59','dirt':'956742','stone':'b58d63','rock':'856243','asphalt':'48423f','tarpatch':'393737','grass':'907340','straw':'d4b476','root':'72613f','dust':'c8a978','bark':'694f3a','valve':'274e48','brass':'cda159','stripe':'dcaf5d','twine':'937451','char':'3d3830'}
def linear(v):
    v=v/255.
    return v/12.92 if v<.04045 else ((v+.055)/1.055)**2.4
def col(code,gain=1):
    h=P.get(code,code).strip('#')
    return tuple(gain*linear(int(h[i:i+2],16)) for i in (0,2,4))+(1.,)
mats={}
def mat(key):
    if not isinstance(key,str):return key
    if key in mats:return mats[key]
    m=bpy.data.materials.new('DP  •  '+key);mats[key]=m;m.use_nodes=True
    c=col(key);m.diffuse_color=c
    return m

def obj(data,center=(0,0,0),rot=(0,0,0)):
    ob=bpy.data.objects.new(data.name,data);bpy.context.scene.collection.objects.link(ob)
    ob.location=center
    ob.rotation_euler=rot.to_euler() if isinstance(rot,Quaternion) else rot
    return ob

def mesh(verts,faces,mat,bevel=0,smooth=False):
    me=bpy.data.meshes.new('Stock');me.from_pydata(verts,[],faces);me.materials.append(globals()['mat'](mat))
    ob=obj(me)
    if smooth:me.polygons.foreach_set("use_smooth",[True]*len(faces))
    if bevel>0:
        b=ob.modifiers.new('Round worn edge','BEVEL'); b.width=bevel;b.segments=2;b.harden_normals=True;b.angle_limit=.55
    return ob
def orient(ob,c,rot):
    ob.location=c;ob.rotation_euler=rot.to_euler() if isinstance(rot,Quaternion) else rot;return ob
def box(center,size,mat,bevel=.012,rot=(0,0,0)):
    x,y,z=[abs(i)*.5 for i in size]
    v=[(a*x,b*y,k*z) for k in (-1,1) for a,b in ((-1,-1),(1,-1),(1,1),(-1,1))]
    f=[(3,2,1,0),(4,5,6,7)]+[(i,(i+1)%4,4+(i+1)%4,4+i) for i in range(4)]
    return orient(mesh(v,f,mat,min(bevel,.88*min(x,y,z))),center,rot)
def axis(d):
    return Vector((0,0,1)).rotation_difference(Vector(d).normalized())
def cyl(a,b,r,mat,n=16,bevel=.006,r2=None):
    d=Vector(b)-Vector(a); h=d.length/2;R=r if r2 is None else r2
    v=[(x*cos(t*tau/n),x*sin(t*tau/n),z) for z,x in ((-h,r),(h,R)) for t in range(n)]
    f=[(i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n)]+[tuple(reversed(range(n))),tuple(range(n,2*n))]
    ob=mesh(v,f,mat,min(bevel,.42*r,.8*h))
    if n>=12:
        for i in range(n):ob.data.polygons[i].use_smooth=True
    return orient(ob,Vector(a)+d*.5,axis(d))
def beam(a,b,w,h,mat,bevel=.006):
    d=Vector(b)-Vector(a)
    return box(Vector(a)+d*.5,(d.length,w,h),mat,bevel,(0,-atan2(d.z,hypot(d.x,d.y)),atan2(d.y,d.x)))
def ball(center,radii,mat,rot=(0,0,0),n=16):
    x,y,z=(radii,)*3 if isinstance(radii,(int,float)) else radii
    m=max(n//2,4)
    v=[(x*cos(a*tau/n)*sin(b*pi/m),y*sin(a*tau/n)*sin(b*pi/m),-z*cos(b*pi/m)) for b in range(1,m) for a in range(n)]
    last=len(v);v += [(0,0,-z),(0,0,z)]
    f=[(a+b*n,(a+1)%n+b*n,(a+1)%n+b*n+n,a+b*n+n) for a in range(n) for b in range(m-2)]
    for a in range(n):f.extend([(a,last,(a+1)%n),(last-n+a,last-n+(a+1)%n,last+1)])
    return orient(mesh(v,f,mat,0,True),center,rot)
def ring(center,axis,r,minor,mat,n=24):
    k=10 if n>=24 else 7
    v=[((r+minor*cos(j*tau/k))*cos(i*tau/n),(r+minor*cos(j*tau/k))*sin(i*tau/n),minor*sin(j*tau/k)) for i in range(n) for j in range(k)]
    def q(i,j):return i%n*k+j%k
    f=[(q(i,j),q(i+1,j),q(i+1,j+1),q(i,j+1)) for i in range(n) for j in range(k)]
    return orient(mesh(v,f,mat,0,True),center,globals()['axis'](axis))
def wire(points,r,mat):
    c=bpy.data.curves.new('Service line','CURVE');c.dimensions='3D';c.resolution_u=4;c.bevel_depth=r;c.bevel_resolution=2
    c.materials.append(globals()['mat'](mat));s=c.splines.new('BEZIER');s.bezier_points.add(len(points)-1)
    for p,v in zip(s.bezier_points,points):
        p.co=v;p.handle_left_type='AUTO';p.handle_right_type='AUTO'
    return obj(c)
font=None
def label(text,center,size,mat,rot=(pi/2,0,0)):
    global font
    if not font:font=bpy.data.fonts.load(os.path.join(os.environ['GAME'],'art/fonts/barlow-condensed.ttf'))
    c=bpy.data.curves.new('Crew stencil','FONT');c.body=text;c.font=font;c.align_x='CENTER';c.align_y='CENTER';c.size=size;c.extrude=.0004
    c.materials.append(globals()['mat'](mat));return obj(c,center,rot)

def group(fn,c=(0,0,0),angle=0.,scale=1.):
    coll=bpy.context.scene.collection.objects
    n=len(coll);fn()
    bits=coll[n:]
    rot=Matrix.Rotation(angle,4,'Z')
    for ob in bits:
        if ob.parent:continue
        ob.location=Vector(c)+rot@(ob.location*scale)
        ob.rotation_euler=(rot@ob.rotation_euler.to_matrix().to_4x4()).to_euler()
        ob.scale*=scale
    return bits
