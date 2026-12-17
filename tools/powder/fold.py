"""Bake closed castings for the heavy oversnow fittings. Source geometry is never edited."""
from pathlib import Path
import sys,struct
import numpy as np
import fast_simplification as fs
src=Path(sys.argv[1])
for job in ('bike','hauler','buggy','scrapper'):
 rows=[]
 ids=[]
 offset=0
 source=0
 for f in sorted(src.glob(job+'_*.geom')):
  part=int(f.stem.split('_')[-1])
  b=f.read_bytes()
  n=struct.unpack('<I',b[:4])[0]
  v=np.frombuffer(b,dtype='<f4',count=n*3,offset=4).reshape(-1,3)
  t=np.frombuffer(b,dtype='<i4',offset=4+n*12)
  if len(t):v=v[t]
  source+=len(v)//3
  u,idx=np.unique(v.round(5),axis=0,return_inverse=True)
  tri=idx.reshape(-1,3).astype('int32')
  # Collapse same-plane diagonals and sub-texel bevels first. Retain moving axes.
  p,i=fs.simplify(u.astype(float),tri,target_reduction=.77,agg=5)
  rows.append(np.column_stack([p,np.full(len(p),part)]))
  ids.append(i+offset)
  offset+=len(p)
 v=np.concatenate(rows).astype('<f4')
 t=np.concatenate(ids).astype('<i4')
 print(job,source,len(t),len(v),'triangles',flush=True)
 (src/(job+'.cast')).write_bytes(struct.pack('<I',len(v))+v.tobytes()+t.tobytes())
