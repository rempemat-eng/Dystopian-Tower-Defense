extends SceneTree
## Exercise actual calls, visible bodywork and steering at fixed budgets.
## Check raw donors independently to catch accidental duplicate surfaces.
const Kit=preload("res://src/regulars.gd")
const Rigs = preload("res://src/rigs.gd")
const Game = preload("res://src/game.gd")
const Crane = preload("res://src/salt_crane.gd")
# Open wheels and rider, third axle and folding lift, extended recovery
# frame. Keep one surface on all three, even with the added silhouette.
const BUDGETS := {
	"bike":[1152,1], "buggy":[1580,4], "hauler":[1920,1],
	"scrapper":[1280,1], "kite":[528,1], "crawler":[1416,1],
	"tipper":[1960,6], "flatbed":[1516,5], "tender":[1040,4],
	"boss":[4823,1], "rake":[2054,7], "jack":[2052,6], "tug":[2458,5],
}
# Road kits can add a front joint to a baked car or a retracting axle
# assembly. No other decoration is allowed to add its own surface.
# Three field rebuilds retain identical draw counts, including each
# split steering pivot. Cap triangles against the heaviest field repair.
const ISSUED:={
	"bike":[2085,2], "buggy":[3435,4], "hauler":[3750,2],
	"scrapper":[3245,2], "kite":[925,1], "crawler":[2245,1],
	"tipper":[3100,6], "flatbed":[3870,5], "tender":[2410,5],
}
var checks := 0
var failed := 0
var rigs := Rigs.new()

func _initialize():
	call_deferred("run")

func check(ok:bool,label:String):
	checks += 1
	if not ok:
		failed += 1
		push_error(label)

func _triangles(mesh:Mesh) -> int:
	var count := 0
	for i in mesh.get_surface_count():
		var data := mesh.surface_get_arrays(i)
		if data[Mesh.ARRAY_INDEX] != null:
			count += data[Mesh.ARRAY_INDEX].size()
		else:
			count += data[Mesh.ARRAY_VERTEX].size()
	return count/3

func _budget():
	for key in BUDGETS:
		var model := rigs.spawn(key)
		var triangles := 0
		var surfaces := 0
		var ticket:=false
		# Charge even hidden parts, such as a folded brake board or an idle
		# warning light. Deploying those parts never adds new geometry.
		for child:MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
			triangles += _triangles(child.mesh)
			surfaces += child.mesh.get_surface_count()
			var inks:PackedColorArray=child.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
			var expected:=preload("res://src/dispatch.gd").RUST.srgb_to_linear()
			for color in inks:
				if absf(color.r-expected.r)<.005 and absf(color.g-expected.g)<.005 and absf(color.b-expected.b)<.005:
					ticket=true
					break
		check(ticket,key+" carries the Board dispatch mark")
		check(triangles>0 and triangles<=BUDGETS[key][0],"%s: %d triangles"%[key,triangles])
		check(surfaces>0 and surfaces<=BUDGETS[key][1],"%s: %d surfaces"%[key,surfaces])
		model.free()

func _dispatch():
	check(Kit._issue_book.size()==27,"All rolling poses are loaded from the shift library")
	for key:String in ISSUED:
		for job in 3:
			var model:=rigs.spawn(key)
			var linkage:=Kit.fit(key,job,model)
			var calls:=0
			var cost:=0
			for child:MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
				calls+=child.mesh.get_surface_count()
				cost+=_triangles(child.mesh)
			check(calls==ISSUED[key][1] and cost<=ISSUED[key][0],"%s %d: %d triangles, %d surfaces"%[key,job,cost,calls])
			if linkage:
				var anchor:=linkage.front.position
				linkage.advance(1.4,-.18,3.2)
				var turned:=linkage.front.position
				check(absf(turned.y-anchor.y)<=.01 and anchor.x==turned.x and anchor.z==turned.z and linkage.front.rotation.y<-.17,key+" steers at its step and stays in the wheel arch")
				if key=="tender":
					model.advance({"afloat":true},1.,.5)
					linkage.advance(1.5,-.18,3.3)
					check(linkage.front.global_position.y>anchor.y+.06 and is_zero_approx(linkage.front.rotation.y),"Pilot locks inboard as both axles retract")
			model.free()

func _motion():
	for key in ["b","h","s","k","c"]:
		var g := Game.new()
		var spec:Dictionary = g.convoy[key]
		var actor := g._make_enemy(spec,spec.hp)
		var copy := g._make_enemy(spec,spec.hp)
		rigs.sync(g,0.)
		var rig:Rigs.Rig = rigs.instances[actor.id]
		var other:Rigs.Rig = rigs.instances[copy.id]
		var drive := rig.truck
		var portrait := rigs.portraits.get_node(spec.type.capitalize()+"/Paint") as MeshInstance3D
		var still := portrait.mesh
		var parked:=other.head.mesh
		check(rig.head.mesh==still and parked!=still,spec.type+" first dispatch matches the guide while its neighbour has a second kit")
		var poses := {}
		var fits := true
		var cost := _triangles(still)
		for i in Rigs.Fleet.STEPS:
			var phase := float(i)*TAU/Rigs.Fleet.STEPS
			drive.advance(phase*drive.radius,phase/12.9)
			poses[rig.head.mesh] = true
			var points:PackedVector3Array = rig.head.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
			for point in points:
				if not point.is_finite() or absf(point.x)>spec.length*.5 or point.y<-.02:
					fits = false
			check(_triangles(rig.head.mesh)==cost,spec.type+" keeps one triangle budget across poses")
		check(fits,spec.type+" stays in the lane envelope through a full rotation")
		check(poses.size()==Rigs.Fleet.STEPS,spec.type+" reaches all shaft poses")
		check(other.head.mesh==parked and portrait.mesh==still,spec.type+" motion cannot rotate a parked neighbour or the atlas")
		actor.distance=.32
		actor.angle=-.54
		rigs.sync(g,.12)
		var at_pause := rig.head.mesh
		var wheel:=Transform3D.IDENTITY
		if rig.running:
			wheel=rig.running.front.transform
			check(rig.running.front.rotation.y>.01 and absf(rig.running.front.rotation.z)>.1,spec.type+" steers on a live change in heading")
		rigs.sync(g,.12)
		if rig.running:check(wheel.is_equal_approx(rig.running.front.transform),spec.type+" freezes at its steering angle")
		check(at_pause!=still and at_pause==rig.head.mesh and poses.has(at_pause),spec.type+" reuses a baked pose and freezes on pause")

func _flight():
	const Fx=preload("res://src/fx.gd")
	const Map=Rigs.Map
	const OFF=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var time:=0.
	for stop in 4:
		var g:=Game.new(stop)
		g.wave=9
		g._next_id=1+stop%3
		var e:=g._make_enemy(g.convoy.k,100)
		var path:=g.map.ridge_distances
		var ratio:=g.map.glide_ratio(g.wave)
		var right:=0.
		var left:=0.
		for tier in 3:
			rigs.sun.shadow_enabled=tier==2
			rigs.set_quality(tier)
			Map.pitch=Map.TILTS[tier]
			Map.magnification=[1.,Map.PLAY_ZOOM,3.][tier]
			rigs.set_view(Map.magnification,Vector2.ZERO)
			for d:float in [0.,.52,2.,3.7,6.,8.,11.,14.,17.,20.,23.,26.,path.back()-1.4,path.back()]:
				e.distance=d*ratio
				g._position(e)
				var before:=e.duplicate(true)
				time+=.37
				rigs.sync(g,time)
				var rig:Rigs.Rig=rigs.instances[e.id]
				right=maxf(right,rig.rotation.x)
				left=minf(left,rig.rotation.x)
				var slope:Vector2=rigs.sail.get_shader_parameter("slope")
				var ray:=Rigs.CrewShadow.ray(rigs.sun)
				var line:=slope/Vector2(1.,rigs.world.scale.z)
				var cast:=rig.get_node("WingShadow") as MeshInstance3D
				check(cast.visible and cast.material_override==rigs.sail and cast.cast_shadow==OFF and rig.head.cast_shadow==OFF and not rig.shade,"Only one sail shadow at any quality")
				check(line.length()>.12 and line.length()<.38 and line.normalized().dot(ray.normalized())>.99999,"Cruise offset follows the site sun through Fit and Play")
				check(absf(rig.rotation.x)<=.281*e.flight+.0001,"Glider levels at the strip")
				if e.flight<.001:check(absf(rig.rotation.z)<.001,"No chassis shake on landing")
				var gauge:=Fx._gauge_lift(e,rig)
				var unit:=Vector3(0.,Map.lift(1.).y,-Map.pixels().y)
				var high:=-INF
				for point in rig.transform*rig.head.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
					high=maxf(high,unit.dot(point-Vector3(e.x,e.height+e.deck_rise,e.z)))
				check(gauge>high+2.,"Ticks clear wing %d at %.1f m, tier %d, margin %.1f px"%[stop,d,tier,gauge-high])
				var hold:=rig.transform
				rigs.sync(g,time)
				check(hold.is_equal_approx(rig.transform) and e==before,"No motion on pause or simulation changes")
		check(right>.085 and left<-.085,"Glider banks naturally to both sides")
	Map.pitch=Map.PITCH
	Map.magnification=1.
	rigs.set_view(1.,Vector2.ZERO)

# Measure each loaded tread against the local grade. Include the outer
# side of a steered axle, rather than accepting one buried plus one lifted.
func _tread(axle:MeshInstance3D,pose:Transform3D,single:bool)->Vector2:
	var l:=INF
	var r:=INF
	for v:Vector3 in pose*axle.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		if single or v.z<-.055:l=minf(l,v.y)
		if single or v.z>.055:r=minf(r,v.y)
	return Vector2(minf(l,r),maxf(l,r))

func _suspension():
	const Span=preload("res://src/bank_span.gd")
	var g:=Game.new(3)
	var time:=0.
	for spec in [g.convoy.b,g.convoy.r,g.convoy.s,g.convoy.h,g.convoy.c,g.convoy.t,
			Game.new(2).convoy.d,Game.new(1).convoy.t,
			Game.new().convoy.X,Game.new(1).convoy.X,Game.new(2).convoy.X,g.convoy.X]:
		for docket in (1 if spec.type=="boss" else 3):
			# Twenty-one IDs complete one rotation of the dispatch book.
			g._next_id=(g._next_id/21+1)*21+docket+1
			var e:=g._make_enemy(spec,500)
			var name_:=str(e.get("machine",e.type))+str(docket)
			e.angle=0.
			e.x=0.
			e.z=0.
			e.height=0.
			e.distance=1.
			rigs._vehicle(e,time,0.)
			var rig:Rigs.Rig=rigs.instances[e.id]
			var gear:=rig.running
			var low:=INF
			var high:=-INF
			for j in 70:
				# Engine speed remains requested while the queue prevents
				# actual progress. Hit the rear as it reaches the incline.
				e.prior=e.distance
				if j<14 or j>=46:e.distance+=e.speed*Game.TICK
				if j<13:e.angle+=.026
				if j==53:e.hp-=20
				e.incline=Span.incline(-6.,e.length*.74) if j>=50 else 0.
				time+=Game.TICK
				rigs._vehicle(e,time,Game.TICK)
				if j==12:
					check(rig.weight_shift<-.24 and (rig.rotation.x>0.)==(e.type=="bike"),name_+" rider leans in, loads roll out")
					if gear:check(gear.front.rotation.y<-.03,name_+" front axle follows turn")
				if j==18:
					check(rig.last_speed==0. and rig.dive<-.012,name_+" reacts to a real stop")
					var held:=rig.transform
					var axle:=gear.front.transform if gear else Transform3D.IDENTITY
					rigs._vehicle(e,time,0.)
					check(held.is_equal_approx(rig.transform) and (not gear or gear.front.transform.is_equal_approx(axle)),name_+" paused mid-transfer")
				if j==45:check(absf(rig.dive)<.001 and rig.travel<.016,name_+" stops rocking in line")
				if j==49:check(rig.dive>.008,name_+" acceleration lifts the nose")
				var grade:=Basis(Vector3.UP,rig.rotation.y)*Basis(Vector3.BACK,e.incline)
				var pose:=Transform3D(grade.transposed(),Vector3.ZERO)*rig.transform
				if gear:
					for axle:MeshInstance3D in [gear.front,gear.rear]:
						if not axle:continue
						var y:=_tread(axle,pose*axle.transform,gear.single)
						low=minf(low,y.x)
						high=maxf(high,y.y)
				if (not gear or not gear.rear) and j%3==0:
					var bottom:=INF
					for v:Vector3 in rig.head.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
						if v.y<.14 and (not gear or v.x<0.):bottom=minf(bottom,(pose*v).y)
					low=minf(low,bottom)
					high=maxf(high,bottom)
			check(low>.013 and high<.045,name_+" tyres remain on the .024 to .027 roadbed, %.3f to %.3f m"%[low,high])

func _wreck():
	var crane := Crane.new(Game.new(2).map)
	root.add_child(crane)
	var portrait := rigs.portraits.get_node("Hauler/Paint") as MeshInstance3D
	check(crane.wreck.get_node("Paint").mesh==portrait.mesh,"The banked Bowser reuses the road tanker")
	crane.free()
	for id in [1,2,3]:_tow(id)

func _tow(id:int):
	var g:=Game.new()
	g._next_id=id
	var load:=g._make_enemy(g.convoy.h,1)
	load.x=2.
	load.z=.04
	load.angle=.85
	g._kill(load)
	var w:Dictionary=g.wrecks.back()
	var issued:=Kit._issue_book["hauler"+str(Kit.pick(id))].body as Mesh
	var vertices:PackedVector3Array=issued.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	for weave in [0.,.1,.23,.35,.6,.9]:
		w.hooked=weave>0.
		w.weave=weave
		rigs.sync(g,weave)
		var body:Rigs.Rig=rigs.instances[(1<<32)+w.id]
		check(body.get_node("Hauler/Paint").mesh==issued,"Overturned vehicle keeps its original docket")
		var foot:=INF
		for p in body.transform*vertices:foot=minf(foot,p.y)
		check(foot>=.018 and foot<=.051,"Overturned cage rests on the road as a tow tightens")
		var shadow:=body.shade.transform
		var axle:=Vector2(body.basis.x.x,body.basis.x.z).normalized()
		var shadow_axis:=Vector2(shadow.basis.x.x,shadow.basis.x.z).normalized()
		check(absf(axle.dot(shadow_axis))>.9999,"Wreck contact follows yaw, not just road direction")
		check(Vector2(shadow.origin.x,shadow.origin.z).is_equal_approx(Game.Map.anchor(w)),"Survey mark and wreck contact stay together")

func run():
	root.add_child(rigs)
	_budget()
	_dispatch()
	_motion()
	_wreck()
	_flight()
	_suspension()
	rigs.free()
	print("Fleet: %d checks, %d failed" % [checks,failed])
	quit(1 if failed else 0)
