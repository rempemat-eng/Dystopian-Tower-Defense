extends Node3D
## Reuse the campaign's road survey, paint, tyre wear and water shader.
const Batch=preload("res://src/quarry_mesh.gd")
const Road=preload("res://src/asphalt.gd")
var paint:=preload("res://src/traffic_paint.gd").new()
var water:ShaderMaterial
var rng:=RandomNumberGenerator.new()

func yard(stop:String,boat:bool,survey:=0):
	rng.seed=1389
	paint.set_map(stop)
	paint.set_detail(2)
	var soil:=Color({"thaw":"bec3c2","salt":"847e73","limekiln":"817c70","dock":"716b5e","coast":"706b60"}.get(stop,"9b7f65"))
	if survey:soil=Color(preload("res://test/concepts/field_light.gd").BOOK[survey][0])
	var b:=Batch.new()
	for x in range(-12,12):
		for z in range(-8,8):
			var p:=Vector3(x,-.017,z)
			b.quad(p,p+Vector3.RIGHT,p+Vector3.RIGHT+Vector3.BACK,p+Vector3.BACK,soil.darkened(rng.randf()*.06))
			for i in rng.randi_range(0,5):
				var a:=p+Vector3(rng.randf(),0.,rng.randf())
				b.block(a,Vector3(.07,.036,.055)*rng.randf_range(.41,.94),.016,soil.darkened(rng.randf()*.31),rng.randf()*3.)
	if boat:
		for s in [-1.,1.]:
			for i in range(-8,8):
				var p:=Vector3(i*1.5,.095,s*2.12)
				b.block(p,Vector3(1.494,.25,.36),.03,Color("807869"))
				b.box(p+Vector3(0.,0.,s*2.1),Vector3(1.5,.2,4.),Color("746f62"))
				b.block(p+Vector3(.33,.025,-s*.21),Vector3(.13,.37,.11),.02,Color("503f32"))
				b.block(p+Vector3(.33,.03,-s*.26),Vector3(.176,.048,.05),.01,Color("665346"))
		var river:=Batch.new()
		river.box(Vector3(0.,-.016,0.),Vector3(24.,.032,4.04),Color("b6b6b6"))
		water=ShaderMaterial.new()
		water.shader=preload("res://src/coast_water.gdshader")
		for k in ["deep","crest","foam_colour"]:
			water.set_shader_parameter(k,Color({"deep":"173333","crest":"50716c","foam_colour":"8fa79e"}[k]).srgb_to_linear())
		var channel:=river.finish("Approach")
		channel.material_override=water
		add_child(channel)
	var mesh:=b.finish("Hardstand")
	paint.surface(mesh)
	add_child(mesh)

func route(p:Vector3,turn:float,half:=1.16):
	var b:=Batch.new()
	var prev:=[]
	var track:=[]
	for i in 121:
		var x:=(i-60)*.2
		var row:=[]
		for q in [-1.,-.912,-.79,-.63,-.5,-.36,-.2,0.,.2,.36,.5,.63,.79,.912,1.]:
			var drift:=rng.randf_range(-.047,.047) if absf(q)==1. else 0.
			row.append(Vector3(x,-.019 if absf(q)==1. else 0.,half*q+drift))
		if prev:
			for k in row.size()-1:Road.panel(b,prev,row,k,Color("514e4b"))
		prev=row
		track.append(Vector2(x,0.))
	for i in range(-8,8):
		for q in [-.78,.78,0.]:
			if q==0. and half<.8:continue
			var v:=Vector3(i*1.5,.006,half*q)
			Road.stripe(b,v,v+Vector3.RIGHT*(.79 if q==0. else 1.45),.045,Color("c69a58" if q==0. else "b1a896"))
	Road.new(true).lay(b,track,.002,Color("887764"),Color("524f4a"),418,[17,31,59])
	var mesh:=b.finish("HaulRoad")
	mesh.position=p
	mesh.rotation.y=turn
	paint.surface(mesh)
	add_child(mesh)
