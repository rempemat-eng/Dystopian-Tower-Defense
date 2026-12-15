extends "res://test/dry_road/regions/fittings.gd"
## Detachable winter running gear. The older fitting was static. Merge the
## new steel with its own wheel on export so the links roll with the tread.
func shod(b,hub:Vector3,r:float,width:float):
	var begin:=p.verts.size()
	chains(hub,r,width)
	# One set screw and one bright connecting plate identify the join.
	var bias:=Z*width*.517*signf(hub.z)
	pipe(hub+X*r*.695+bias,hub+X*r*.695+bias*1.12,r*.042,STEEL,8)
	pipe(hub+X*r*.695+bias*1.119,hub+X*r*.695+bias*1.154,r*.026,RUST,6)
	b.joint(begin,"wheel",hub,r)

func fairlead(a:Vector3,normal:Vector3,r:float):
	var d:=normal.normalized()
	pipe(a-d*r*.29,a+d*r*.32,r,IRON,16)
	pipe(a+d*r*.29,a+d*r*.48,r*.89,STEEL,16)
	pipe(a+d*r*.45,a+d*r*.64,r*.54,INK,8)
