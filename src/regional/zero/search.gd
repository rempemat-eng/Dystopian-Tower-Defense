extends Node3D
## A belt drive slews an old locomotive lamp between three fixed detents.
## Only the lit ground moves, never a UI cone or full-screen tint.
const L=preload("res://src/regional/zero/lamp.gd")
const B=preload("res://src/fieldworks.gd")
const IRON=Color("3a3430")
const GREY=Color("8a897c")
const BRASS=Color("ad8044")
const OX=Color("87482e")
const H:=2.62
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
var turn:MeshInstance3D
var floor_light:MeshInstance3D
var glass:MeshInstance3D
const RADIUS:=L.REACH
const HALF_WIDTH:=L.CONE

func _init(b:B,map):
	name="YardLight"
	position=Vector3(L.BASE.x,0,L.BASE.y)
	var p:=position
	b.block(p+Y*.117,Vector3(.626,.251,.589),.082,Color("846d5c"))
	b.block(p+Y*.278,Vector3(.523,.102,.464),.035,IRON)
	b.pipe(p+Y*.294,p+Y*(H-.244),.098,Color("5c675f"),10,.067)
	for i in 4:
		var n:=X.rotated(Y,PI*.5*i+.085)
		b.beam(p+n*.197+Y*.312,p+Y*.74,.049,.082,OX)
	for h:float in [.35,.76,1.96,2.16]:
		b.pipe(p+Y*h,p+Y*(h+.05),.118,BRASS if h>2. else IRON,12)
	var motor:=p+Z*.137+Y*.971
	b.block(motor,Vector3(.301,.58,.233),.037,OX)
	for i in 4:
		b.beam(motor+Vector3(-.107,.04*i,.121),motor+Vector3(.107,.04*i,.121),.027,.019,IRON)
	b.pipe(p+Z*.093+Y*.212,motor+Z*.042,.023,GREY)
	b.pipe(motor,p+Z*.094+Y*2.26,.017,IRON)
	b.pipe(p+Y*(H-.418),p+Y*(H-.278),.167,IRON,14)
	var top:=B.new()
	top.pipe(-Y*.296,-Y*.254,.19,BRASS,14)
	top.pipe(-Y*.254,-Y*.204,.192,GREY,14)
	for side:float in [-1.,1.]:
		var ear:=Z*.22*side
		top.beam(ear*.71-Y*.244,ear,.059,.08,IRON)
		top.pipe(ear*.69,ear*1.15,.044,BRASS,10)
	var bore:=Vector3(.942,-.336,0.)
	top.pipe(-bore*.248,bore*.177,.141,Color("3d5151"),16,.204)
	top.pipe(-bore*.249,-bore*.188,.157,IRON,14)
	top.pipe(bore*.157,bore*.275,.225,IRON,18)
	top.pipe(bore*.209,bore*.238,.232,BRASS,18)
	for i in 8:
		var rad:=Z.rotated(bore,TAU*i/8.)
		top.pipe(bore*.257+rad*.211,bore*.283+rad*.211,.012,GREY,6)
	turn=top.finish("Gimbal")
	add_child(turn)
	turn.position=Y*H
	var bulb:=B.new()
	bulb.pipe(bore*.271,bore*.281,.176,Color("ffdf8d"),22)
	glass=bulb.finish("Lens",true)
	turn.add_child(glass)
	var film:=B.new()
	# The faint edge starts behind the near skirt of the lamp. A radially
	# softened patch lets the road wear carry through, even on Low.
	var old:=PackedVector3Array()
	for j in 17:
		var edge:=X.rotated(Y,lerpf(-HALF_WIDTH,HALF_WIDTH,j/16.))
		var row:=PackedVector3Array([edge*.38,edge*RADIUS])
		if j:film.quad(old[0],old[1],row[1],row[0],Color.WHITE)
		old=row
	floor_light=film.finish("Lit cobbles")
	floor_light.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://src/regional/zero/beam.gdshader")
	mat.set_shader_parameter("radius",RADIUS)
	mat.set_shader_parameter("spread",tan(HALF_WIDTH))
	# The engine house cuts the quarry-side edge of the sweep. The
	# other stop buildings all lie behind the lamp or beyond its reach.
	for house in map.SCENERY:
		if house[0]!="engine":continue
		var near_corner:Vector2=house[1]-house[2]-L.BASE
		var far_corner:Vector2=house[1]+house[2]-L.BASE
		mat.set_shader_parameter("house",Vector4(near_corner.x,near_corner.y,far_corner.x,far_corner.y))
	floor_light.material_override=mat
	floor_light.position=Y*.059
	add_child(floor_light)

func follow(angle:float):
	turn.rotation.y=-angle
	floor_light.rotation.y=-angle
