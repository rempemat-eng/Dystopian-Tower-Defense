extends Node2D
const Frame=preload("res://src/window_frame.gd")
## A roadside camera beside the water convoy. The same miniatures and color
## pass as the board, lit from the west. Only render while the menu is open.
const Illustration=preload("res://src/illustration.gd")
const Batch = preload("res://src/props.gd")
var finish:=preload("res://src/traffic_paint.gd").new()
var view := SubViewport.new()
var distant:Node3D
var rotor:Node3D
var beam:Node3D
var rig:Node3D
var age := 0.0
const PAVING:=-.02
const APRON:=-.038

var light := DirectionalLight3D.new()
var layer := Sprite2D.new()
var ink := ShaderMaterial.new()

func set_quality(tier:int,cast:bool,pixels:=Vector2i(1280,720)):
	finish.set_detail(tier)
	view.size=pixels
	light.shadow_enabled=cast
	Frame.place(layer,pixels)
	ink.set_shader_parameter("detail",tier)

func _ready():
	view.size = Vector2i(1280,720)
	view.own_world_3d = true
	view.msaa_3d = Viewport.MSAA_4X
	view.transparent_bg = true
	add_child(view)
	var camera := Camera3D.new()
	camera.keep_aspect=Camera3D.KEEP_WIDTH
	camera.fov=rad_to_deg(2.*atan(tan(deg_to_rad(17.))*1280./720.))
	view.add_child(camera)
	camera.position = Vector3(0,1.44,5.65)
	camera.look_at(Vector3(0,1.04,0))
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("becbd0")
	env.ambient_light_energy = .82
	camera.environment = env
	view.add_child(light)
	light.position = Vector3(4,4,-6)
	light.look_at(Vector3.ZERO)
	light.light_color = Color("f7cb91")
	light.light_energy = 1.75
	light.shadow_enabled = true
	light.directional_shadow_max_distance = 27
	light.shadow_normal_bias = 1.3
	var key := DirectionalLight3D.new()
	view.add_child(key)
	key.position = Vector3(-7,5,3)
	key.look_at(Vector3.ZERO)
	key.light_energy = .83
	key.light_color = Color("edc9a1")
	ink.shader = preload("res://src/ink.gdshader")
	ink.set_shader_parameter("dusk",.32)
	layer.centered = false
	layer.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	layer.texture = view.get_texture()
	layer.material = ink
	add_child(layer)
	_roadside()
	rig = _place("boss",Vector3(1.17,PAVING,0),-2.2,1.04)
	_place("buggy",Vector3(3.49,PAVING,-2.7),-2.21,1.22)
	_place("bike",Vector3(-.79,PAVING,-.04),-2.2,.99)
	_place("flag",Vector3(5.348,0,-6.53),-.35,1.012)
	_place("hauler",Vector3(.16,APRON,-10.8),-2.13,1.24)
	rotor = _place("mill",Vector3(5.7,0,-13.6),-.35,1.45).find_child("Rotor",true,false)
	beam = _place("pump",Vector3(-2.83,0,-14),-.27,1.37).find_child("Beam",true,false)
	distant=_place("mill",Vector3(7.75,0,-16.3),-.18,.81).find_child("Rotor",true,false)
	_place("kite",Vector3(2.72,4.24,-18.6),-2.2,.94)

func _place(type:String,pos:Vector3,yaw:float,magnitude:float) -> Node3D:
	var board=get_parent().rigs
	if type in ["boss","buggy","bike","hauler","kite"] and board.has_method("display_duty"):
		var vehicle:Node3D=board.display_duty(type,view,2 if pos.z< -6. else 0)
		vehicle.position=pos
		vehicle.rotation.y=yaw
		vehicle.scale*=magnitude
		return vehicle
	var node := board.spawn(type,view) as Node3D
	if type=="boss":preload("res://src/haul_plant.gd").fit(type,0,node)
	elif type in preload("res://src/regulars.gd").ENTRIES:
		var load_id:=2 if pos.z< -6. else 0
		preload("res://src/regulars.gd").fit(type,load_id,node)
	if type in ["mill","pump"]:finish.surface(node)
	else:finish.mount(node,type,false)
	node.position = pos
	node.rotation.y = yaw
	node.scale *= magnitude
	return node

func _roadside():
	var b := Batch.new()
	b.box(Vector3(0,-.27,-24),Vector3(86,.4,65),Color("a57555").srgb_to_linear())
	var asphalt := Color("52483f").srgb_to_linear()
	# The near lane angles across the frame under the lead vehicle.
	var path := Vector3(.46,0,-1).normalized()
	var across := path.cross(Vector3.UP)
	var near := Vector3(-1,PAVING,4)
	var far := near+path*36
	b.line(near,far,5.3,asphalt)
	# A worn loading spur connects the Bowser's bay to the downhill lane.
	var bay:=Vector3(.16,APRON,-10.8)
	var lead:=Vector3(-.53,0,.848).normalized()
	var elbow:=bay+lead*1.76
	var join:=Vector3(1.67,APRON,-6.48)
	var slab:=Color("706050").srgb_to_linear()
	b.line(bay-lead*2.1,elbow+lead*.39,2.82,slab)
	b.line(elbow-(join-elbow).normalized()*.52,join,2.61,slab.darkened(.064))
	for side in [-1.,1.]:
		var a:Vector3=bay+lead.cross(Vector3.UP)*side*.494+Vector3.UP*.003
		b.line(a-lead*1.18,a+lead*1.82,.22,slab.darkened(.27))
		b.line(a+lead*1.82,join+Vector3.RIGHT*side*.588+Vector3.UP*.004,.205,slab.darkened(.21))
		for piece in 5:
			var edge:Vector3=a+lead.cross(Vector3.UP)*side*.73+lead*(piece*.612-1.7)
			b.line(edge,edge+lead*.49,.058,Color("c3a575").srgb_to_linear())
	for s in [-1,1]:
		var v:Vector3 = across*2.54*s+Vector3.UP*.012
		for j in 63:
			var a:=near+v+path*(j*.552)+across*(.025*sin(1.88*j))
			if s==-1 and j in range(19,25):continue
			if j%17!=6:b.line(a,a+path*(.523+.044*sin(j*3.73)),.059+.015*cos(j*4.89),Color("b3a087").srgb_to_linear())
			var dirt:Vector3=a+across*s*(.111*sin(j*3.91)+.124)
			b.line(dirt,dirt+path*.697-across*.09,.28+.164*cos(2.11*j),Color("84634d").srgb_to_linear())
	for j in 16:
		var p := near + path*(j*1.64)+Vector3.UP*.009
		b.line(p,p+path*.8,.115,Color("c29d64").srgb_to_linear())
	for j in 170:
		var p := near+path*fmod(j*1.63,13.)+across*(sin(j*41.5)*2.56)+Vector3.UP*.005
		b.line(p,p+path*(.07+.18*absf(sin(j*7.))),.018,Color("736154").srgb_to_linear())
	for item in [[-18,-23,12,10],[-10,-29,11,7],[-5,-35,4,4.2],[-2,-36,3,3],
			[5,-39,5,2.5],[14,-35,5,5],[21,-30,7,8],[29,-23,9,13]]:
		var x:float=item[0]
		var z:float=item[1]
		var r:float=item[2]
		var h:float=item[3]
		var base := b.ring(x,-.3,z,r,r,13)
		for band in [[.31,.76,"775243"],[.49,.54,"594441"],[.87,.51,"87614d"],[.95,.56,"513934"],[1,.49,"a47858"]]:
			var edge := b.ring(x,h*band[0],z,r*band[1],r*band[1],13)
			for k in edge.size():
				edge[k]+=Vector3(sin(k*6.89+x),sin(k*4.17+z),cos(k*4.83+x))*r*Vector3(.167,.084,.159)
			b.band(base,edge,Color(band[2]).srgb_to_linear())
			base = edge
	for i in 100:
		var x := sin(5.2*i)*8
		var z := -11.3+cos(i*1.5)*13
		var r := .068+fmod(i*12.25,.22)
		if absf(x+z*.46-.84)<3.02+r:continue
		if x> -2.3 and x<3.8 and z> -14. and z< -4.75:continue
		var rim := b.ring(x,r*.58,z,r*.6,r*.62,6,x)
		b.band(b.ring(x,-.11,z,r,r,6,x),rim,Color("70493b").srgb_to_linear())
		b.cap(rim,Color("b68960").srgb_to_linear())
	var lot:=b.mesh()
	finish.surface(lot)
	view.add_child(lot)

func _process(dt):
	age += minf(dt,.1)
	rotor.rotation.z = -.27*age
	distant.rotation.z = -.37*age+.41
	preload("res://src/pass_works.gd").stroke(beam,age*.84)
	# Only the pump and windmills move while the convoy is parked.
	queue_redraw()

func _draw():
	# Interpolate between the changes in the sky gradient directly in the
	# root canvas. The convoy is resolved separately at native window size.
	var top:=-Frame.extra
	var previous:=Color("343e45")
	for bottom:float in [134.,142.,150.,325.,400.]:
		var y:=bottom*.0035
		var c:=Color("343e45").lerp(Color("ad6b4b"),minf(1.,y*1.91))
		c=c.lerp(Color("dfb375"),clampf((y-.47)*1.5,0,1))
		draw_polygon([Vector2(0,top),Vector2(1280,top),Vector2(1280,bottom),Vector2(0,bottom)],
				[previous,previous,c,c])
		previous=c
		top=bottom
	draw_rect(Rect2(0,400,1280,320+Frame.extra),Color("c6915d"))
	Illustration.disc(self,Vector2(869,195),149,Color("dbb68533"))
	Illustration.disc(self,Vector2(869,195),134,Color("ead4af"))
	for i in 35:
		var x := fmod(i*461.0+age*(i%3+1)*1.5,1670.)-360
		var y := 21+fmod(i*77.,234)
		var w := 45+i%7*38
		Illustration.silhouette(self,[Vector2(x,y),Vector2(x+w*.6,y-4),Vector2(x+w,y),Vector2(x+w*.3,y+3)],Color("e6c09451"))
