extends RefCounted
## The old repair department still issues the service docket. Canvas
## gores make a soft pear above the rig, with all seams stitched in 3D.
const B=preload("res://src/quarry_mesh.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const LINEN=Color("d8bb8e")
const OX=Color("974530")
const OIL=Color("392e2b")
const HIDE=Color("75442f")
const GREY=Color("7f8985")
const BRASS=Color("d59941")
const TEAL=Color("436962")
const RADII:=[.203,.298,.492,.653,.718,.734,.703,.614,.457,.247,.067]
const ELEV:=[.752,.89,1.11,1.329,1.517,1.676,1.857,2.054,2.21,2.315,2.35]
const SEC:=16

static func _skin(i:int,j:int,mid:=false)->Vector3:
	var a:float=(i+(.5 if mid else 0.))*TAU/SEC
	return Vector3(cos(a),0.,sin(a))*(RADII[j]+(.018 if mid else 0.))+Y*ELEV[j]

static func _put(b:B,host:Node3D,tag:String,at:Vector3):
	var piece:=b.finish(tag)
	host.add_child(piece)
	piece.position=at
	return piece

static func make()->Node3D:
	var rig:=Node3D.new()
	var cloth:=B.new()
	for i in SEC:
		for j in RADII.size()-1:
			var c:Color=[LINEN,Color("ba975f"),OX,HIDE,LINEN,Color("b49973"),TEAL,TEAL][i%8]
			if j==1 or j==8:c=OX
			if (i==3 and j in [3,4]) or (i==6 and j==5):c=LINEN
			if j==0:c=OIL
			var a:=_skin(i,j)
			var u:=_skin(i,j+1)
			var v:=_skin(i,j+1,true)
			var w:=_skin(i,j,true)
			cloth.quad(a,u,v,w,c)
			cloth.quad(w,v,_skin(i+1,j+1),_skin(i+1,j),c.darkened(.046))
			cloth.pipe(a,u,.009 if i%2==0 else .005,OIL if i%2==0 else HIDE,5)
			if j==3 or j==6:cloth.pipe(a,_skin(i+1,j),.009,OIL,6)
			if i in [3,6] and j in [3,5]:
				for k in 5:
					var p:=a.lerp(u,k*.19)
					cloth.beam(p,p.lerp(w,.17)+Z*.016,.012,.014,LINEN)
		if i%2==0:
			var tether:=_skin(i,0)
			cloth.pipe(tether,Vector3(signf(tether.x)*.233,.21,signf(tether.z)*.178),.012,OIL,7)
	cloth.pipe(Y*2.346,Y*2.39,.092,OIL,16)
	cloth.pipe(Y*.709,Y*.77,.183,HIDE,16)
	for i in 5:
		cloth.block(Y*(.028+i*.047),Vector3(.484,.048,.363),.042,HIDE.lightened(.041*i))
	for side in [-1.,1.]:
		for s in [-1.,1.]:
			var p:=Vector3(.217*s,0.,.174*side)
			cloth.pipe(p,p+Y*.242,.018,OIL)
		cloth.beam(Vector3(-.224,.228,.177*side),Vector3(.224,.228,.177*side),.039,.031,OIL)
		cloth.pipe(Vector3(-.246,.004,.088*side),Vector3(-.246,.286,.088*side),.067,TEAL)
		cloth.pipe(Vector3(-.244,.28,.088*side),Y*.565,.018,OIL)
	cloth.pipe(Y*.524,Y*.614,.084,OIL,12,.124)
	cloth.pipe(Y*.596,Y*.657,.09,BRASS,12)
	_put(cloth,rig,"Patchwork",Vector3.ZERO)
	var stove:=B.new()
	stove.pipe(Vector3.ZERO,Y*.224,.077,Color("ffbb62"),9,.021)
	_put(stove,rig,"Stove",Y*.632)
	var hand:=B.new()
	hand.pipe(-Y*.18,Y*.038,.081,Color("ab6433"),10,.116)
	hand.pipe(Y*.027,Y*.104,.094,LINEN,10,.072)
	hand.pipe(Y*.082,Y*.203,.069,OIL,10)
	hand.pipe(Y*.148,Y*.214,.082,BRASS,12,.044)
	hand.block(Vector3(.061,.131,0),Vector3(.028,.034,.115),.006,GREY)
	hand.block(Vector3(-.092,-.114,.104),Vector3(.173,.163,.084),.011,TEAL)
	hand.block(Vector3(-.092,-.102,.149),Vector3(.134,.026,.017),.005,LINEN)
	for side in [-1.,1.]:
		var knee:=Vector3(.132,-.214,side*.065)
		var elbow:=Vector3(.036,-.098,side*.133)
		hand.pipe(Vector3(0,-.16,side*.041),knee,.05,OIL)
		hand.pipe(knee,knee+Vector3(-.03,-.104,0),.042,OIL)
		hand.pipe(Y*.022,elbow,.049,HIDE)
		hand.pipe(elbow,Vector3(.17,.057*side,side*.079),.036,LINEN)
	_put(hand,rig,"Fitter",Vector3(.082,.308,.023))
	var line:=B.new()
	line.pipe(Vector3.ZERO,-Y,.012,OIL,7)
	_put(line,rig,"Fall",Vector3(.234,.222,0.)).hide()
	var flare:=B.new()
	for k in 8:
		var side:=X.rotated(Y,k*2.4)
		flare.pipe(side*.019,side*(.11+k*.021)+Y*(.06+k*.017),.018,Color("ffd28b"),5,.004)
	_put(flare,rig,"Work",Vector3.ZERO).hide()
	return rig

# Tank seam, measured from the deck of the tanker. Its position is
# independent of the sway of the basket and follows either direction of travel.
static func seam(target:Dictionary)->Vector3:
	return Vector3(target.x,target.get("height",0.)+1.285,target.z)+Z.rotated(Y,-target.get("angle",0.))*.142

static func drift(rig:Node3D,g,e:Dictionary,time:float):
	var left:float=e.get("service_left",0.)
	var fitter:=rig.get_node("Fitter") as Node3D
	var at:=Vector3(.082,.308,.023)
	var hook:Vector3=rig.get_node("Fall").position
	var line:=rig.get_node("Fall") as Node3D
	var flash:=rig.get_node("Work") as Node3D
	var stove:=rig.get_node("Stove") as Node3D
	stove.scale.y=.75+.33*sin(12.*time+e.id)
	rig.rotation.z=.032*sin(1.83*time+e.id)
	fitter.position=at
	fitter.rotation.z=-.16
	line.visible=false
	flash.visible=false
	if left<=0.:return
	for target in g.enemies:
		if target.id!=e.get("fix",-1):continue
		var contact:=rig.transform.affine_inverse()*seam(target)
		var u:=smoothstep(0.,.51,1.92-left)*smoothstep(0.,.353,left)
		var dest:=contact+Vector3(-.143,.328,.06)
		# Step over the basket rim before descending, then retrace the same
		# path on the return. The falls leave the outside of the rim.
		var step:=smoothstep(0.,.23,u)
		var fall:=smoothstep(.23,1.,u)
		var sill:=hook+Vector3(.208,.239,0.)
		fitter.position=at.lerp(sill,step).lerp(dest,fall)+Y*sin(step*PI)*.118
		fitter.rotation.z=-.16-.51*u
		var delta:=fitter.position-hook
		if delta.y<-.05:
			line.visible=true
			line.basis=Basis(Quaternion(-Y,delta.normalized())).scaled_local(Vector3(1.,delta.length(),1.))
		flash.visible=fall>.92 and sin(38.*left)>-.3
		flash.position=contact
		flash.rotation.y=left*9.7
		break
