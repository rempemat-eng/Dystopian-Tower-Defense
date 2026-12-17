"""Bake the miniature studies to 3D vertex-lit pieces. Blender 4.3."""
import sys, os, math, json, struct
from pathlib import Path
HERE=Path(__file__).resolve().parent
os.environ['GAME']=str(HERE.parents[1])
sys.dont_write_bytecode=True
sys.path.insert(0,str(HERE))
from yardkit import *
import watch,dispatch,bench,recovery,union,mains,works,yardkit
from mathutils.bvhtree import BVHTree
from random import Random
import numpy as np
OUT=Path(sys.argv[sys.argv.index('--')+1])
OUT.mkdir(exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
root=bpy.context.scene.collection.objects
protos={'repeater':watch.ratchet,'pitch':mains.fire,'mortar':bench.pit,'sight':bench.rifle,'rack':dispatch.rack,'flak':watch.flak,'comb':union.comb,'winch':recovery.winch,'standpipe':union.standpipe,'watch':dispatch.spot}
X,Y,Z=Vector((1,0,0)), Vector((0,1,0)),Vector((0,0,1))
class Study:
    pass
s=Study()

def cap(fn,code,origin):
    def mark(*args,**kwargs):
        n=len(root)
        result=fn(*args,**kwargs)
        target=origin(*args) if callable(origin) else origin
        if code=='First':
            if 'Head' not in s.info:
                chosen='Head'
            elif 'Fittings' not in s.info:
                chosen='Fittings'
            else:return result
        else:chosen=code
        if chosen not in s.info:
            s.info[chosen]=target
        for ob in root[n:]:
            ob['part']=chosen
            if ob.get('rotor'):ob['part']='Drum'
        return result
    return mark

def mark_mod(module,name,fn,part='First'):
    setattr(module,name,cap(getattr(module,name),part,fn))

def deck():return [1.25,1.49,1.779][s.k]
def mark_ra(k):
    if k==0:return (.284,.026,deck()),-.219
    if k==1:return (.136,-.01,deck()+.269),-.131
    return ((-.182,.589,deck()+.519),.112) if 'Head' in s.info else ((.451,-.357,deck()),-.324)
def mark_pit(tall=False):
    if tall:return (-.01,-.163,.052),-.257
    if s.k==1:
        i=1 if 'Head' in s.info else -1
        return (.609*i,.42*i,.052),-.255+.074*i
    return (-.173,-.097,.052),-.301

mark_mod(watch,'_rat_head',mark_ra)
mark_mod(bench,'_form',mark_pit)
mark_mod(bench,'_profile',lambda *args:((0,-.211,[.747,1.899,.389][s.k]+.942),-.164))
mark_mod(watch,'_cloud',lambda k,h:((0,0,h+.982),-.271 if k!=2 else -.304))
mark_mod(mains,'_silhouette',lambda p,d,mode:(tuple(p),math.atan2(d[1],d[0])))
for name in ['_bottle_bank','_long_pair']:
    mark_mod(dispatch,name,lambda *args:(tuple(args[-1].origin),-.374))
mark_mod(dispatch,'_lamp',lambda x,y,b,h,yaw,*a:((x,y,b),yaw))
for module in (union,recovery):
    mark_mod(module,'_reel',lambda x,y,z,*_ : ((x,y,z),0.))
mark_mod(union,'monitor',lambda *args:((.193,0,[1.401,1.957,1.697][s.k]),-.235))

# Standard stock has different tessellation budgets for the overview and
# the close camera. Keep all painted shapes at both distances.
def tube(a,b,r,mat,n=16,bevel=.006,r2=None):
    if not s.far:
        return raw_tube(a,b,r,mat,n,bevel,r2)
    count=6 if r>=.215 else 4
    ob=raw_tube(a,b,r,mat,min(n,count),0,r2)
    if n>=10:
        for poly in list(ob.data.polygons)[:-2]:poly.use_smooth=True
    return ob
def ring_lod(c,axis,r,minor,mat,n=24):
    if not s.far:return raw_ring(c,axis,r,minor,mat,n)
    if minor<.032:return
    if s.t in ['comb','winch'] and r>.32 and n==32:
        p=Vector(c)
        if mat=='iron':return
        # A painted winding catches the same highlight from every angle.
        step=Vector(axis)*minor
        return tube(p-step,p+step,r+minor,mat,8)
    return raw_ring(c,axis,r,minor,mat,7)
def sphere_lod(c,r,mat,rot=(0,0,0),n=16):return raw_ball(c,r,mat,rot,6 if s.far else n)
raw_tube=yardkit.cyl;raw_ring=yardkit.ring;raw_ball=yardkit.ball
for module in (yardkit,works,union,watch,mains,dispatch,bench,recovery):
    module.cyl=tube;module.ring=ring_lod;module.ball=sphere_lod
# Retain the original fastener pattern on the working model.
bolts=mains._bolts
mains._bolts=lambda *a,**kw:None if s.far else bolts(*a,**kw)

def additions(t,b):
    # A single, local change of silhouette signals the new shift. The
    # largest canvas, second watch and tall platform belong to level three.
    if t=='repeater':
        if b:
            for a in [-1,1]:
                beam((-.617,a*.697,1.25),(-.628,a*.697,1.896),.092,.121,'iron')
            box((-.606,.591,1.558),(1.12,.713,.387),'wood')
            box((-.638,.557,1.809),(1.124,.79,.118),'pine')
            works.sheet(.482,-1.078,1.716,.947,.763,'oxide')
            watch._seat(-.717,.521,1.853,'iron')
        else:
            p=Vector((-.536,-.333,.952))
            n=len(root)
            cyl(p-X*.183,p+X*.276,.196,'iron',18)
            for a in [-.139,.221]:cyl(p+X*a,p+X*(a+.042),.201,'steel',20)
            for y in [-1,1]:
                box((-.551,-.343+y*.177,.953),(.221,.037,.143),'rust')
            for ob in root[n:]:
                ob['part']='Drum'
            s.shift=True
            works.sheet(.597,-1.078,1.69,.744,.714,'oxide')
    elif t=='sight':
        # No elevated side furniture in the swivel's swept volume.
        works.sheet(-.061,-1.268,.612,.91,.241,'oxide' if b else 'blue')
    elif t=='pitch':
        if b:
            mains._wheel((.363,-.549,1.781),-Y,.286,'ochre')
            mains._dial((.531,-.488,2.038),.167)
            box((.246,-.561,1.479),(.721,.236,.556),'oxide')
        else:
            mains._pot((-.84,-.664,.995),.937,.311,134)
            box((.135,-1.039,1.287),(.831,.122,.613),'iron')
    elif t=='flak':
        if b:
            a=Vector((-.812,.463,.385))
            cyl(a,a+Z*1.925,.064,'iron')
            works.dish(*tuple(a+Z*1.925),.402)
        else:
            for i in [-1,1]:watch._tin((i*.528,-1.046,.047),'blue')
            for a in [-.29,.31]:
                beam((a,.683,.645),(a,.601,1.608),.103,.096,'steel')
            works.sheet(0,.685,1.051,1.39,.604,'blue')
    elif t=='mortar':
        if b:
            bench._tripod(-.859,-.726,.097,.731,.289,False)
            bench._glass(-.857,-.728,.932,-.467,.858)
            box((-.693,-.978,.311),(.471,.246,.523),'oxide')
        else:
            bench._bank(.766,.19,.427,-1.351,1.562,1,Random(51))
            bench._chest(.862,.241,.067,.117,'oxide')
            bench._roll(.843,.211,.486,.198)
    elif t=='rack':
        if b:
            dispatch._telephone(.617,-1.172,.497,True)
            cyl((-.977,-.936,.187),(-.965,-.978,1.871),.047,'iron')
            wire([(-.965,-.978,1.871),(-.655,-1.039,.726),(.583,-1.146,.616)],.029,'rubber')
        else:
            dispatch._stores(-.744,-1.214,.486,'teal',-.031)
            dispatch._stores(-.744,-1.214,.865,'teal',.049)
            for x in [-.966,.924]:
                box((x,-.516,.241),(.133,.468,.365),'steel')
    elif t=='watch':
        if b:
            dispatch._telephone(-.653,-.467,2.171,True)
            cyl((-.971,.551,2.214),(-1.027,.486,3.817),.042,'steel')
            for z in [3.527,3.793]:
                beam((-1.292,.47,z),(-.697,.471,z),.053,.051,'ochre')
        else:
            box((-.738,.61,2.558),(.423,.461,.776),'oxide')
            cyl((-.738,.61,2.886),(-.738,.61,3.219),.173,'amber')
            cyl((-.738,.61,3.2),(-.738,.61,3.269),.208,'steel')
    elif t=='standpipe':
        if b:
            union._console(-.887,.521,'WASH','teal')
            box((-.911,.795,.697),(.887,.123,.842),'iron')
        else:
            b=Vector((-.239,.945,.059))
            cyl(b,b+Z*1.253,.242,'blue',18)
            ball(b+Z*1.257,(.229,.229,.211),'teal')
            for i in [.236,1.011]:cyl(b+Z*i,b+Z*(i+.109),.259,'iron')
            wire([b+Z*1.417,(.049,.847,1.492),(.14,.183,.892)],.033,'teal')
    elif t=='winch':
        if b:
            for i in [-1,1]:
                beam((.398,-.311+i*.385,.413),(.487,-.311+i*.385,.845),.101,.154,'steel')
            cyl((.487,-.696,.845),(.487,.074,.845),.31,'red',16)
        else:
            for y in [-.893,.893]:
                beam((.186,y,.437),(1.222,y,2.749),.136,.131,'steel')
            box((1.222,0,2.749),(.218,1.838,.161),'ochre')
    elif t=='comb':
        if b:
            box((1.16,.776,1.16),(.832,.103,.522),'cream')
            label('STOP',(1.16,.715,1.16),.251,'oxide')
            for a in [-1,1]:beam((1.16+a*.263,.768,.08),(1.16+a*.263,.768,1.322),.053,.069,'oxide')
        else:
            recovery._tape(1.295,.558)
            box((1.295,.568,.794),(.662,.904,.336),'teal')

def build(t,k):
    s.t=t;s.k=1 if k==2 else (2 if k==4 else 0)
    s.level=[1,2,3,2,3][k]
    s.shift=False
    s.info={'Plinth':((0,0,0),0)}
    bench.WATCH_TIER=k
    bench.LOW_SHADE=s.far
    protos[t](s.k)
    if k in [1,3]:additions(t,k==3)
    if t=='repeater' and k in [1,2]:
        center=(-.536,-.333,.952) if s.shift else (0,0,.926)
        pivot,yaw=s.info['Head']
        r=Matrix.Rotation(yaw,3,'Z')
        if s.shift:
            for ob in root:
                if ob.get('part')=='Drum':
                    ob.location=Vector(pivot)+r@ob.location
                    ob.rotation_euler=(r@ob.rotation_euler.to_matrix()).to_euler()
        s.info['Drum']=(tuple(Vector(pivot)+r@Vector(center)),yaw)
    for ob in root:
        if not s.far:
            # Preserve the original wire profiles and planks. A single
            # chamfer suffices on stock narrower than a pixel at 2x.
            if ob.type=='FONT':
                ob.data.resolution_u=4
                ob.data.extrude=0
            if ob.type=='MESH':
                for m in ob.modifiers:
                    if m.type=='BEVEL':
                        if m.width<.004:m.show_viewport=False
                        elif m.width<.014:m.segments=1
            continue
        if ob.type=='FONT':
            ob.data.resolution_u=2
            ob.data.extrude=0
        elif ob.type=='CURVE':
            ob.data.bevel_resolution=0
            ob.data.resolution_u=1
        elif ob.type=='MESH':
            for m in ob.modifiers:m.show_viewport=False
            if len(ob.data.polygons)>=43:
                m=ob.modifiers.new('Distant stock','DECIMATE')
                m.ratio=.084
    bpy.context.view_layer.update()

# Keep surface identity separate from the livery. UV2 stores one
# material class and the longitudinal axis in the part's local space.
CLASSES={key:i for i,keys in enumerate([
    '', 'wood pine timber root bark',
    'steel silver edge copper brass rust', 'oxide red ochre cream chalk teal blue green valve stripe white',
    'iron tar rubber glass char ink asphalt tarpatch',
    'concrete mud stone rock silt dust dirt',
    'canvas sack cloth leather straw twine grass', 'lamp amber water'
]) for key in keys.split()}
# Some surfaces use a literal swatch instead of named stock. Keep
# the enamel drum and faded awnings in the correct finish family.
CLASSES.update({'#44616b':6,'#697f81':6,'#a67432':3,'#c2ad87':6,'#d1c097':6,'#8cbdb3':7})
# Bench shade patches and locker bottles use literal canvas and glass swatches.
CLASSES.update(dict.fromkeys(('#7d7850','#a89370','#565742','#55493e','#706341'),6))
CLASSES.update(dict.fromkeys(('#799054','#b37731'),4))

def surface(ob,part):
    key=ob.data.materials[0].name.split('•')[-1].strip()
    tag=8 if ob.type=='FONT' else CLASSES[key]
    basis=Matrix.Rotation(-s.info[part][1],3,'Z')@ob.matrix_world.to_3x3().normalized()
    axis=max((axis*size for axis,size in zip(basis.col,ob.dimensions)),key=lambda d:d.x*d.x+d.y*d.y)
    return tag, float(abs(axis.y)>abs(axis.x))

def extract():
    graph=bpy.context.evaluated_depsgraph_get()
    data=[]
    for ob in root:
        part=ob.get('part','Plinth')
        if s.far and (ob.type=='FONT' or (ob.type=='CURVE' and ob.data.bevel_depth<.023)):continue
        size=sorted(ob.dimensions)
        if s.far and (size[2]<.196 or size[1]<.064):
            continue
        ev=ob.evaluated_get(graph)
        me=ev.to_mesh()
        me.transform(ob.matrix_world)
        me.update()
        me.calc_loop_triangles()
        if not len(me.loop_triangles):
            ev.to_mesh_clear();continue
        c=(tuple(me.materials[0].diffuse_color)[:3],surface(ob,part))
        corner=me.corner_normals
        for f in me.loop_triangles:
            if f.area < (.000122 if s.far else 1.5e-7) or (s.far and f.normal.z<-.938):continue
            vs=tuple(me.vertices[i] for i in f.vertices)
            co=tuple(v.co.copy() for v in vs)
            normals=tuple(corner[i].vector.copy() if corner[i].vector.length_squared>.5 else f.normal.copy() for i in f.loops)
            data.append((part,co,normals,c))
        ev.to_mesh_clear()
    return data

dirs=[Vector((cos(i*tau/6+.257),sin(i*tau/6+.257),.797)).normalized() for i in range(6)]+[Z,Vector((-.787,-.363,.494)).normalized()]
def sample_sky(tree,far):
    # Include both the skylight overhead and shallow reflected light.
    # Preserve the original Low visibility and the packed alpha interval.
    rays=dirs if far else [Vector((cos(i*tau/11+.18),sin(i*tau/11+.18),.32+.35*(i%3))).normalized() for i in range(11)]+[Z]
    visibility={}
    pos_grid,normal_grid=(30,8) if far else (87,17)
    def shade(v,n):
        key=(tuple(round(a*pos_grid) for a in v),tuple(round(b*normal_grid) for b in n))
        if key not in visibility:
            score=0.
            for d in rays:
                ray=(d+n*.62).normalized()
                d0=tree.ray_cast(v+n*.006+Z*.004+ray*.003,ray,1.221)[3]
                score+=1. if d0 is None else pow(d0/1.221,.676)
            visibility[key]=.507+.493*(score/len(rays))
        return visibility[key]
    return shade

def refine(group):
    # Tank walls end beneath collars. Planks and long pipes also end
    # under trim. Interpolating only those shaded ends blackens the span.
    # Sample the middle of long faces without rounding or moving
    # the original silhouette. Stay in the same local frame as the pivot.
    blocks=[]
    points=[]
    for part in group.values():
        v=np.fromfile(OUT/part['file'],dtype='f').reshape(-1,3,12)
        x,z,my=part['origin']
        rot=Matrix.Rotation(part['yaw'],3,'Z')@Matrix(((1,0,0),(0,0,-1),(0,1,0)))
        pivot=Vector((x,-my,z))
        points.append(v[:,:,:3].reshape(-1,3)@np.array(rot).T+np.array(pivot))
        blocks.append((part,v,rot,pivot))
    cloud=np.vstack(points)
    tree=BVHTree.FromPolygons(cloud.tolist(),np.arange(len(cloud)).reshape(-1,3).tolist(),all_triangles=True)
    shade=sample_sky(tree,False)
    for part,v,rot,pivot in blocks:
        density=np.array([1/.59,1/.37,1/.59],dtype='f')
        tall=np.max(np.ptp(v[:,:,:3],axis=1)*density,axis=1)>1
        a=v[:,1,:3]-v[:,0,:3]
        b=v[:,2,:3]-v[:,0,:3]
        tall &= np.linalg.norm(np.cross(a,b),axis=1)>.009
        if not tall.any():continue
        out=[v[~tall]]
        strip=v[tall]
        # Each bisection inserts one sky probe. Shared edges use the
        # same span test on neighbouring planks and cylindrical panels.
        while len(strip):
            spans=abs(strip[:,:,:3]-strip[:,(1,2,0),:3])*density
            edge=np.argmax(np.max(spans,axis=2),axis=1)
            arc=strip[np.arange(len(strip))[:,None],(edge[:,None]+np.arange(3))%3]
            mid=(arc[:,0]+arc[:,1])*.5
            mid[:,3:6]/=np.maximum(1.e-8,np.linalg.norm(mid[:,3:6],axis=1,keepdims=True))
            for sample in mid:
                sample[9]=shade(rot@Vector(sample[:3])+pivot,rot@Vector(sample[3:6]))
            left=arc.copy()
            left[:,1]=mid
            arc[:,0]=mid
            fragments=np.vstack((left,arc))
            more=np.max(np.ptp(fragments[:,:,:3],axis=1)*density,axis=1)>1
            out.append(fragments[~more])
            strip=fragments[more]
        result=np.vstack(out)
        result.tofile(OUT/part['file'])
        part['tri']=len(result)

def write(dst,t,k):
    build(t,k)
    tri=extract()
    points=[v for _,vs,_,_ in tri for v in vs]
    tree=BVHTree.FromPolygons(points,[(i,i+1,i+2) for i in range(0,len(points),3)],all_triangles=True)
    stat=s.far and BVHTree.FromPolygons(points,[(i,i+1,i+2) for i in range(0,len(points),3) if tri[i//3][0]=='Plinth'],all_triangles=True)
    shade=sample_sky(tree,s.far)
    cache={p:[] for p in s.info}
    angles={p:(Vector(origin),Matrix.Rotation(-yaw,3,'Z')) for p,(origin,yaw) in s.info.items()}
    eyes=[Vector((0,-.6614,.75)),Vector((.494,-.436,.75)),Vector((-.568,-.339,.75)),Vector((-.831,-.299,.468)).normalized()]
    for part,vs,ns,c in tri:
        # Remove surfaces enclosed by other fixed pieces. Never hide
        # moving parts or the upper faces turning into view under load.
        center=(vs[0]+vs[1]+vs[2])/3
        if s.far and part=='Plinth' and min(q.z for q in vs)>.031 and all(stat.ray_cast(center+e*.0005,e)[0] is not None for e in eyes):
            if all(stat.ray_cast(q.lerp(center,.05)+e*.0005,e)[0] is not None for q in vs for e in eyes[:2]):continue
        paint,uv=c
        o,r=angles[part]
        for v,n in zip(reversed(vs),reversed(ns)):
            a=shade(v,n)
            pos=r@(v-o);normal=r@n
            cache[part].append((pos.x,pos.z,-pos.y,normal.x,normal.z,-normal.y,*paint,a,*uv))
    cfg={}
    for part,((x,y,z),yaw) in s.info.items():
        if not cache[part]:raise ValueError((part,t,k))
        v=np.array(cache[part],dtype='f')
        f=dst+'_'+part+'.raw'
        v.tofile(OUT/f)
        cfg[part]={'origin':[x,z,-y],'yaw':yaw,'file':f,'tri':len(v)//3}
    if not s.far:refine(cfg)
    print(dst,sum(p['tri'] for p in cfg.values()),flush=True)
    (OUT/(dst+'.json')).write_text(json.dumps(cfg))
    for ob in list(root):bpy.data.objects.remove(ob,do_unlink=True)

for t in sys.argv[sys.argv.index('--')+2:] or list(protos):
    for k in range(5):
        for s.far in [True,False]:
            write(t+str(k)+('_far' if s.far else ''),t,k)
