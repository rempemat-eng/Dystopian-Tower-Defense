"""Blender batch AO. Model data here come entirely from the Godot kit."""
from math import sin,cos,pi
import sys
from pathlib import Path
from mathutils import Vector
from mathutils.bvhtree import BVHTree
import numpy as np

def bake(src):
    a = np.fromfile(src, '<f4')
    count = a.size // 10
    pos, normals, color = a[:3*count].reshape(-1,3), a[3*count:6*count].reshape(-1,3), a[6*count:].reshape(-1,4)
    assert np.isfinite(a).all() and count%3==0
    tree = BVHTree.FromPolygons(pos.tolist(),np.arange(count).reshape(-1,3).tolist(),all_triangles=True)
    # Weld only identical positions for the exposure calculation. Probe both
    # sides of the thin double-sided sheet stock as well as the wheel wells.
    points, back = np.unique(pos.round(4),axis=0,return_inverse=True)
    dirs=[]
    for i in range(22):
        t=i*2.399963229728653
        h=(i+0.5)/22*1.32-.32
        r=(1-h*h)**.5
        dirs.append(Vector((r*cos(t),h,r*sin(t))))
    vis=[]
    for p in points:
        v=Vector(p)
        total=0
        for d in dirs:
            hit=tree.ray_cast(v+d*.011,d,1.56)[3]
            total+=1 if hit is None else .74*min(hit,1.)**.61
        vis.append((total/len(dirs))**.68)
    index=back.reshape(-1)
    color[:,3]=np.clip(np.asarray(vis)[index],0.,1.)
    # Barycentric distance, in metres, to the nearest folded or outer edge.
    # Hide coplanar diagonal seams, including on lightly curved bodywork.
    corners=pos.reshape((-1,3,3))
    d=np.roll(corners,-1,axis=1)-corners
    area=np.linalg.norm(np.cross(d[:,0],d[:,1]),axis=1)
    alt=area[:,None]/np.maximum(np.linalg.norm(d,axis=2),.00001)
    pairs=np.stack((index,np.roll(index.reshape(-1,3),-1,axis=1).reshape(-1)),axis=1)
    edges, orbits=np.unique(np.sort(pairs,axis=1),axis=0,return_inverse=True)
    orbits=orbits.reshape(-1)
    largest=np.zeros((len(edges),3),np.float32)-2
    smallest=-largest
    np.maximum.at(largest,orbits,normals)
    np.minimum.at(smallest,orbits,normals)
    show=(np.linalg.norm(largest-smallest,axis=1)>.55)|(np.bincount(orbits)==1)
    fields=np.zeros_like(pos).reshape(-1,3,3)
    for j in range(3):fields[:,(j+2)%3,j]=alt[:,j]
    fields=np.where(show[orbits].reshape(-1,1,3),fields,1.)
    with src.with_suffix('.stock').open('wb') as out:
        a.tofile(out)
        fields.astype('<f4').tofile(out)
    print(src.name, len(points), pos.min(0), pos.max(0), np.mean(vis),flush=True)
if __name__ == '__main__':
    for arg in sys.argv[sys.argv.index('--')+1:]:bake(Path(arg))
