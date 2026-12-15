extends "res://test/dry_road/shop.gd"
## Removable fittings in the donor's coordinate system. The treads, fork
## and door bars stay in the same place on both versions of each lorry.
const TAR=Color("303132")
const OILSKIN=Color("c98634")
const KEEL=Color("3a6768")
const OXBLOOD=Color("853a2b")
const BLUE=Color("465d6a")
const DUCK=Color("c7baa1")
const ICE=Color("d5d8c9")

func _init(mesh):
	p=mesh

func finish(winter:bool,paint:Dictionary):
	for i in p.verts.size():
		var v:Vector3=p.verts[i]
		var c:Color=p.colors[i]
		c=paint.get(c,c)
		# Leave brush marks along the tide line. On the upland route only
		# upward ledges catch rime. Rubber stays dark in both versions.
		var ripple:=sin(v.x*13.+v.z*11.)*.04+sin(v.x*4.+v.y*6.)*.056
		if winter:
			var frost:=clampf(.33+ripple*4.,0.,.56)
			var ledge:=smoothstep(.64,.98,p.normals[i].y)
			c=c.lerp(ICE,ledge*frost*minf(c.v*1.4,.87))
		elif c.v>.33:
			var stain:=smoothstep(.01,.17,.62+ripple-v.y)
			c=c.lerp(Color("5f6860"),stain*.39)
		p.colors[i]=c

# Ladder chain with two side rails and cross links following the profile
# of the tyre. A link here is a bent bar, so the fitted radius stays small.
func chains(hub:Vector3,r:float,w:float):
	var gauge:=r*.013
	var count:=18
	for k in count:
		var a:=TAU*k/count
		var tangent:=Vector3(-sin(a),cos(a),0.)
		var ray:=Vector3(cos(a),sin(a),0.)
		var across:=hub+ray*(r-gauge)
		pipe(across-Z*w*.368,across+Z*w*.368,gauge,STEEL,6)
		for s:float in S:
			var ctr:=hub+Z*s*w*.515
			var end:=ctr+ray*r*.695
			var next:=ctr+Vector3(cos(a+TAU/count),sin(a+TAU/count),0.)*r*.695
			var knuckle:=across+Z*s*w*.457-ray*r*.034
			pipe(end,next,gauge,BRIGHT,6)
			pipe(end,knuckle,gauge,STEEL,6)
			pipe(knuckle,across+Z*s*w*.327,gauge,BRIGHT,6)
			pipe(end-tangent*r*.027,end+tangent*r*.027,gauge*1.66,IRON,6)

# Deck fenders. Lash each end of the cork to a frame or top rail.
func fender(start:Vector3,end:Vector3,r:float,toe:Vector3,heel:Vector3):
	var d:=(end-start).normalized()
	pipe(start,end,r,TAR,18)
	pipe(start-d*r*.53,start,r*.53,TAR,16,r)
	pipe(end,end+d*r*.53,r,TAR,16,r*.53)
	for point in [start,end]:
		var dir:Vector3=d if point==start else -d
		pipe(point,point+dir*r*.39,r*1.026,DUCK,20)
		var eye:Vector3=point-dir*r*.49
		pipe(eye,eye-dir*r*.31,r*.35,IRON,10)
		pipe(eye,toe if point==start else heel,r*.105,BRIGHT,8)
