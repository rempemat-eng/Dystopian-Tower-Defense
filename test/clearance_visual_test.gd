extends SceneTree
## Check the built meshes, not just the broad placement rectangles.
const Game:=preload("res://src/game.gd")
const Rigs:=preload("res://src/rigs.gd")
const Survey:=preload("res://src/site_survey.gd")
const Span:=preload("res://src/bank_span.gd")
var checks:=0
var failed:=0
var scene:=Rigs.new()

func check(ok:bool,note:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(note)

func _initialize():
	call_deferred("_run")

func _run():
	root.add_child(scene)
	for stop in 4:
		var g:=Game.new(stop)
		scene.sync(g,0.)
		_clearance(g,scene.scenery if stop else scene.pass_world)
		_gliders(g)
	for docket in [1,2,3]:_tow(docket)
	_ramp()
	scene.free()
	print("Built clearances: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))

func _clearance(g:Game,world:Node3D):
	var m:=g.map
	var sites:={}
	var blocked:={}
	# Repeat the player survey, including free verge plots between authored
	# pads and the extra choices offered to strip and water crews.
	var survey:=Survey.new()
	var marks:=PackedVector2Array(m.sites)
	for crew in ["repeater","comb","standpipe"]:
		survey.prepare(g,crew)
		for p in survey.spots:
			if p not in marks:marks.append(p)
	for p in marks:
		var cell:=Vector2i(p.floor())
		for i in range(-1,2):
			for j in range(-1,2):
				var key:=cell+Vector2i(i,j)
				if not sites.has(key):sites[key]=[]
				sites[key].append(p)
	for node:MeshInstance3D in world.find_children("*","MeshInstance3D",true,false):
		# Translucent rain, flares and sweeping beams do not occupy a pad.
		if node.name in [&"Sweep",&"CrossRain",&"FurnaceLight",&"OreTrain"] or not node.mesh:continue
		if not node.visible:continue
		var t:=node.global_transform
		var data:=node.mesh.surface_get_arrays(0)
		var verts:PackedVector3Array=t*data[Mesh.ARRAY_VERTEX]
		for v in verts:
			if v.y<=.28 or v.y>=1.6:continue
			var point:=Vector2(v.x,v.z)
			if m.id=="deadwater" and point.distance_squared_to(Vector2(-8.01,3.41))<.39:
				blocked["snag"]=true
			var key:=Vector2i(point.floor())
			if not sites.has(key):continue
			for pad:Vector2 in sites[key]:
				if point.distance_squared_to(pad)<.92*.92:blocked[pad]=true
	for pad in marks:
		check(m.buildable(pad) and not blocked.has(pad),m.title+" crew footprint "+str(pad))
	check(not blocked.has("snag"),m.title+" does not retain the old wash stump")
	for p in m.warning_posts:
		check(not m.buildable(p) and not m.buildable(p+Vector2(.71,.3)),m.title+" chevron footprint")
	if m.id=="limekiln":
		for q in [Vector2(-2.75,-.75),Vector2(-4,-4.5),Vector2(-24.25,-12.5)]:
			check(not m.buildable(q),"No scaffold on a scale lamp or airfield tow")
	if m.id=="coast":
		for q in [Vector2(16.5,12.75),Vector2(12.25,13),Vector2(-22.25,13.)]:
			check(not m.buildable(q),"No scaffold on the quay rail or manifold")

func _gliders(g:Game):
	var wing:=g._make_enemy(g.convoy.k,100)
	for duty in [4,9]:
		g.wave=duty
		var distances:=g.map.sky_distances if duty<g.map.high_from else g.map.ridge_distances
		var target:float=g.map.airfield.get("landing_rise",0.)
		for d in [0.,1.8,3.71]:
			wing.distance=(distances.back()-d)*g.map.glide_ratio(duty)
			g._position(wing)
			var rise:=target*(1.-smoothstep(0.,3.71,d))
			check(is_equal_approx(wing.deck_rise,rise),g.map.title+" airstrip transition")
			var height:float=wing.height+rise
			var projected:=Game.Map.screen(Vector2(wing.x,wing.z))-Game.Map.lift(height)
			check(projected.distance_to(Game.Map.actor(wing))<.001,"Landing and marker agree")
			if d==0.:
				check(is_equal_approx(wing.height,.06),"Presentation deck does not affect combat")

func _tow(docket:int):
	var hauler:=scene.spawn("hauler")
	Rigs.Regulars.fit("hauler",Rigs.Regulars.pick(docket),hauler)
	var verts:=PackedVector3Array()
	for mesh:MeshInstance3D in hauler.find_children("*","MeshInstance3D",true,false):
		verts.append_array(mesh.global_transform*mesh.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])
	hauler.free()
	# The two outermost rail faces are +/-1.199. Leave room for posts
	# and differences between heading and the local tangent on the ramp.
	for step in 31:
		var offset:=step*.03
		var w:={"id":docket,"x":0.,"z":-offset,"angle":0.,"weave":offset,"hooked":true}
		var pose:=Rigs.load_pose(w)
		var safe:=true
		var floor_y:=INF
		for p in pose*verts:
			if absf(p.z)>1.152:safe=false
			floor_y=minf(floor_y,p.y)
		check(floor_y>.017 and floor_y<.052,"Road contact for load %d at %.2f"%[docket,offset])
		check(safe,"Outside runner inside the rail at offset "+str(offset))
		check(Vector2(pose.origin.x,pose.origin.z).distance_to(Game.Map.anchor(w))<.001,"Tow survey point")

func _ramp():
	var g:=Game.new(3)
	var wheelbase:=2.6*.74
	for x:float in [Span.WEST,Span.WEST+.24,Span.EAST-.24,Span.EAST]:
		var e:={"x":x,"segment":Span.TOE+1,"length":2.6}
		g.rules._trim(e)
		var delta:float=tan(e.incline)*wheelbase*.5
		for sign_:float in [-1.,1.]:
			var tyre:float=Span.height(x)+e.axle_rise+delta*sign_
			check(is_equal_approx(tyre,Span.height(x+sign_*wheelbase*.5)),"Axles meet both ramp toes")
		e.segment=Span.TOE-1
		g.rules._trim(e)
		check(not e.has("axle_rise") and not e.has("incline"),"Reset at the surface approach")
