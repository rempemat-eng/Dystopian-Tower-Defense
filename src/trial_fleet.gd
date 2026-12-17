extends RefCounted
## Shared Dry Road workshop stock. Extra campaign kits live in line_fleet.res.
const Trim=preload("res://src/haul_trim.gd")
const Drawbar=preload("res://src/trial_drawbar.gd")
const MapDef=preload("res://src/map.gd")
const SHADE=preload("res://src/trial_enamel.gdshader")
const SURFACE=preload("res://art/surface.png")
const BOOK="res://art/trial_fleet.res"
const FACE=Basis(Vector3.UP,PI)
const SEAT=.041
const LINE_DONORS:={"bike":"runner","scrapper":"picker","hauler":"bowser","crawler":"auger"}
static var _stock:Dictionary

static func make(job:String,load_id:=-1)->Drive:
	if _stock.is_empty():_stock=load(BOOK).get_meta("fleet")
	var data:Dictionary=_stock[job]
	var drive:=Drive.new()
	drive.name="Trial_"+job
	drive.job=job
	drive.load_id=load_id
	drive.unit=data.length/data.bounds.size.x
	var line_job=LINE_DONORS.find_key(job)
	var socket:String=job if line_job==null else line_job
	for k in data.parts.size():
		if load_id>=0 and k!=load_id:continue
		var bed:=Bed.new()
		bed.assemble(data.parts[k])
		drive.add_child(bed)
		drive.beds.append(bed)
		if job in ["train","chief","breaker"]:
			bed.enamel.set_shader_parameter("char_level",.48 if job=="chief" else .91)
			if k==0:
				Trim.seat(bed,drive.unit,data.bounds,job)
				drive.road_stance(bed)
		if job=="runner":drive.road_stance(bed)
		# The raised Breaker body has its own mesh. Pin the fitted shell.
		bed.pin(str(socket,k) if data.parts.size()>1 else socket)
		if job=="picker":
			for hinge in bed.joints:
				if hinge.kind=="hook":drive.bind_hook(hinge)
	return drive

# Vertices stay in workshop space. Parts rotate around their own centres,
# retaining the original grain, edge coordinates and baked cavity shading.
class Joint extends MeshInstance3D:
	var pivot:Vector3
	var axis:Vector3
	var radius:float
	var steer:bool
	var kind:String

	func swing(spin:Basis):
		transform=Transform3D(spin,pivot-spin*pivot)

class Bed extends Node3D:
	var paint:=MeshInstance3D.new()
	var enamel:=ShaderMaterial.new()
	var joints:Array[Joint]=[]
	var contact:MeshInstance3D
	# The local finish is shared by the moving subassemblies. Normalise
	# hits to this chassis, including swaps to a regional body in place.
	var limits:AABB:
		set(value):
			limits=value
			enamel.set_shader_parameter("shell_center",value.get_center())
			enamel.set_shader_parameter("shell_scale",Vector3.ONE/value.size.max(Vector3.ONE*.001))
	var profile:PackedVector2Array
	var low:=false
	var strike:=-1.
	var wear:=-1.
	var tank_hit:=-INF

	func assemble(data:Dictionary):
		enamel.shader=SHADE
		limits=data.bounds
		profile=data.profile
		enamel.set_shader_parameter("surface",SURFACE)
		paint.mesh=data.skin
		paint.material_override=enamel
		paint.name="Paint"
		add_child(paint)
		for part in data.joints:
			var j:=Joint.new()
			j.kind=part.kind
			j.pivot=part.at
			j.axis=part.axis
			j.radius=part.radius
			j.steer=part.steer
			j.mesh=part.mesh
			j.material_override=enamel
			add_child(j)
			joints.append(j)

	# Workshop-space vertices on the sprung body. Pin every donor,
	# including a detached tank, before its first hit. Otherwise that
	# hit reads the mesh back and walks up to 150k vertices in play.
	# Re-bake with profiles_test.gd -- emit-hinges after changing stock.
	const HINGE:={
		"dredger":Vector3(-.256597400,2.697999954,1.548539400),
		"tractor":Vector3(.364999950,1.971500039,1.260760069),
		"lead":Vector3(.039500002,1.881253958,.899690032),
		"rear":Vector3(.039500002,1.881253958,.899690032),
		"pinch":Vector3(.356499970,.988499939,.722999990),
		"bike":Vector3(-0.384000003,1.134999990,0.481999993),
		"scrapper":Vector3(-0.197783127,2.713116407,1.221705437),
		"hauler":Vector3(0.039078206,3.348210096,1.345000029),
		"buggy":Vector3(0.192879990,1.260284662,0.896256685),
		"kite":Vector3(0.213368148,2.275131464,3.347274780),
		"snowhauler":Vector3(0.083362788,3.284497976,1.363000035),
		"coasthauler":Vector3(0.272500038,3.425512075,1.406000018),
		"sled":Vector3(-0.096740127,0.863000035,0.480740100),
		"crawler":Vector3(-0.173414052,0.989267707,1.452000022),
		"tipper":Vector3(-1.013915896,1.973990560,1.384485245),
		"flatbed":Vector3(1.375119925,1.359999895,1.042916536),
		"tender":Vector3(-0.086971380,1.791751027,0.844999969),
		"collector":Vector3(0.255000114,2.917000055,1.699000001),
		"rake":Vector3(-0.383000016,2.608000040,1.749600053),
		"jack":Vector3(0.251999974,2.566127062,1.672196269),
		"tug":Vector3(-0.189499974,3.263500214,1.773000002),
		"bladder":Vector3(-0.474073142,2.208492994,0.978775263),
		"raft":Vector3(0.636999965,1.670047283,1.392609239),
		"sling":Vector3(-0.286500007,3.181117058,1.146284103),
		"shop":Vector3(-0.054545403,4.033999920,1.695884347),
		"breaker":Vector3(0.145350382,1.101486802,1.266000032),
		"chief":Vector3(0.198610663,1.441579938,0.792073011),
		"train0":Vector3(-8.405235291,3.363152027,1.257770181),
		"train1":Vector3(0.323000014,3.237499952,1.521499872),
		"train2":Vector3(9.106999397,3.237499952,1.537499905),
	}
	static var seams:={}
	func pin(job:String):
		if HINGE.has(job):seams[paint.mesh]=HINGE[job]
	static var flap:Array
	var skirt:MeshInstance3D
	func loose_plate(distance:float):
		if wear<.28 or wear>=1.:
			if skirt:skirt.visible=false
			return
		if not skirt:
			if not flap:
				var b:=preload("res://src/quarry_mesh.gd").new()
				b.box(Vector3(.18,-.35,0),Vector3(1.,.76,.075),Color("5c4334"))
				b.box(Vector3(.18,-.32,0),Vector3(.95,.55,.08),Color("a89474"))
				b.box(Vector3(.18,-.68,0),Vector3(1.,.09,.092),Color("d9c192"))
				b.pipe(Vector3(0,0,-.09),Vector3(0,0,.09),.092,Color("313133"))
				var plate:=b.finish("Torn sill")
				flap=[plate.mesh,plate.material_override]
				plate.free()
			var bounds:=paint.mesh.get_aabb()
			if not seams.has(paint.mesh):
				var best:=INF
				var hinge:=bounds.get_center()
				var target:=Vector3(.0,.055,.46)
				for v:Vector3 in paint.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
					var d:=((v-bounds.get_center())/bounds.size.max(Vector3.ONE*.001)).distance_squared_to(target)
					if d<best:
						best=d
						hinge=v
				seams[paint.mesh]=hinge
			skirt=MeshInstance3D.new()
			skirt.mesh=flap[0]
			skirt.material_override=flap[1]
			paint.add_child(skirt)
			skirt.position=seams[paint.mesh]
			skirt.scale=Vector3.ONE*minf(bounds.size.x*.16,bounds.size.y*.34)
		skirt.visible=true
		skirt.rotation=Vector3(-.51-.16*sin(distance*5.),0.,-.24-.22*wear)

	func finish(quality:int,impact:float,damage:float):
		if low!=(quality==0):
			low=quality==0
			enamel.set_shader_parameter("low",low)
		if strike!=impact:
			strike=impact
			enamel.set_shader_parameter("strike",strike)
		if wear!=damage:
			wear=damage
			enamel.set_shader_parameter("damage",wear)

	func mark(pose:Transform3D,depth:float,show_contact:bool):
		if not contact:return
		contact.visible=show_contact
		if not show_contact:return
		var center:=pose*limits.get_center()
		center.y=depth
		var axes:=pose.basis.orthonormalized().scaled_local(
			Vector3(limits.size.x*.542,1.,limits.size.z*.588)*pose.basis.x.length())
		contact.transform=Transform3D(axes,center)

	# Find the lowest part of the actual body as the tank tips over.
	# The rolled silhouette can have a different support at every angle.
	func rolled(roll:float,unit:float)->Transform3D:
		var v:=Vector2.from_angle(roll)
		var floor_y:=INF
		var inner:=INF
		var outer:=-INF
		for p in profile:
			floor_y=minf(floor_y,p.x*v.x-p.y*v.y)
			var crosswise:=p.x*v.y+p.y*v.x
			inner=minf(inner,crosswise)
			outer=maxf(outer,crosswise)
		var b:=FACE*Basis(Vector3.RIGHT,roll)
		return Transform3D(b.scaled(Vector3.ONE*unit),
			Vector3(limits.get_center().x,-floor_y,(inner+outer)*.5)*unit)

class Drive extends Node3D:
	var beds:Array[Bed]=[]
	var job:String
	var socket_part:MeshInstance3D
	var socket_at:Vector3
	var load_id:=-1 # -1 live, 0 Bowser wreck, 1 or 2 dropped tank
	var unit:float
	var bar:Drawbar
	var last:=INF
	var heading:=0.
	var steer:=0.
	var travel:=0.
	var dip:=0.
	var speed:=-1.
	var submerged:=0.
	var born:=-INF
	var release_offset:=Transform3D.IDENTITY
	var rake:=Transform3D.IDENTITY
	static var tread_stock:={}
	# Use the same hub clearance on the dispatch body and the replacement
	# wheels with chains. Always start from the workshop dimensions.
	func road_stance(bed:Bed):
		match job:
			"runner":
				fork_clearance(bed)
				offroad(bed,1.115,.062,.016)
			"buggy":
				flare(bed,Vector3(1.425,.529,0.),.195)
				offroad(bed,1.315,.089,.053)
			"breaker":
				flare(bed,Vector3(2.076,.552,0.),.211)
				offroad(bed,1.329,.086,.043)

	# Refit tyre vertices once, in donor coordinates. Hub centres rise by
	# precisely the radius difference. Suspension never scales an axle.
	func offroad(bed:Bed,ratio:float,angle:float,track:float):
		var nose:=bed.limits.get_center()
		for j in bed.joints:
			if j.kind!="wheel":continue
			if j.steer:
				nose.x=j.pivot.x
				nose.y=j.pivot.y
				continue
			var hub:Vector3=j.pivot
			var offset:=Vector3(0.,j.radius*(ratio-1.),signf(hub.z-nose.z)*track/unit)
			var source:=j.mesh
			if not tread_stock.has(source):
				var items:=source.surface_get_arrays(0)
				var ring:PackedVector3Array=items[Mesh.ARRAY_VERTEX]
				for k in ring.size():
					var local:=ring[k]-hub
					ring[k]=hub+offset+Vector3(local.x*ratio,local.y*ratio,local.z*1.07)
				items[Mesh.ARRAY_VERTEX]=ring
				var issued:=ArrayMesh.new()
				issued.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,items)
				tread_stock[source]=issued
			j.mesh=tread_stock[source]
			j.pivot+=offset
			j.radius*=ratio
		var tilt:=Basis(Vector3.BACK,angle)
		rake=Transform3D(tilt,nose-tilt*nose)
		bed.paint.transform=rake
		for j in bed.joints:
			if j.kind!="wheel":j.transform=rake

	# Re-press the rear quarter panels around the enlarged wheel opening.
	# The inner rails, spindle and bed stay fixed. Fade at the panel seams.
	static var quarter_panels:={}
	# Separate the two fork legs at the rim. Preserve the dropout bolts
	# and the narrow steering head. The tyre runs through the middle.
	func fork_clearance(bed:Bed):
		var source:=bed.paint.mesh
		if not quarter_panels.has(source):
			var arrays:=source.surface_get_arrays(0)
			var verts:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
			for i in verts.size():
				var v:=verts[i]
				if v.x>-.78 or absf(v.z)>.2:continue
				var lip:=smoothstep(.10,.32,v.x+1.49)*(1.-smoothstep(-1.04,-.78,v.x))
				verts[i].z+=signf(v.z)*.068*lip
			arrays[Mesh.ARRAY_VERTEX]=verts
			var revised:=ArrayMesh.new()
			revised.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
			quarter_panels[source]=revised
		bed.paint.mesh=quarter_panels[source]

	func flare(bed:Bed,centre:Vector3,delta:float):
		var source:=bed.paint.mesh
		if not quarter_panels.has(source):
			var arrays:=source.surface_get_arrays(0)
			var verts:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
			for i in verts.size():
				var v:=verts[i]
				var edge:=smoothstep(.66,.854,absf(v.z))
				if edge<=0. or absf(v.x-centre.x)>1.4:continue
				var d:=Vector2(v.x-centre.x,v.y-centre.y)
				var r:=d.length()
				var arch:=smoothstep(.265,.497,r)*(1.-smoothstep(.821,1.354,r))
				if arch<=0.:continue
				var out:=d.normalized()*(edge*arch*delta)
				verts[i]+=Vector3(out.x,out.y,0.)
			arrays[Mesh.ARRAY_VERTEX]=verts
			var revised:=ArrayMesh.new()
			revised.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
			quarter_panels[source]=revised
		bed.paint.mesh=quarter_panels[source]

	var prior_hp:=-1.
	var struck:=-INF

	# Both Picker bodies use the same donor mesh. Store the eye in the
	# moving hook's coordinates so suspension and cable angle carry it.
	func bind_hook(hook:Joint):
		socket_part=hook
		socket_at=hook.pivot+Vector3(.057,-2.302,0.)

	func shadows(source:MeshInstance3D):
		for k in beds.size():
			var copy:=source if k==0 else source.duplicate() as MeshInstance3D
			beds[k].contact=copy
			add_child(copy)

	# Wheel travel in donor coordinates. The rear tray on the Picker and
	# battery on the Runner have different gaps to the tyre crown. Limit the
	# combined load from leaning, braking and a strike, preserving direction.
	static func travel_stop(code:String,ride:Vector3,metres_per_unit:float)->Vector3:
		if code not in ["scrapper","picker","bike","runner"]:return ride
		var bike:=code in ["bike","runner"]
		var room:=.113 if bike else .027
		ride.y=maxf(ride.y,(.008-room)*metres_per_unit)
		var drop:=absf(ride.x)*(.26 if bike else 1.48)+absf(ride.z)*(1.29 if bike else 3.34)
		var allowance:=room+ride.y/metres_per_unit
		if drop>allowance:
			var ratio:=allowance/drop
			ride.x*=ratio
			ride.z*=ratio
		return ride

	func _rolling(e:Dictionary,dt:float):
		var distance:float=e.distance
		var angle:float=e.angle
		if dt>0. and is_finite(last):
			var run:=distance-last
			var now:=clampf(run/dt,0.,1.85*e.speed)
			var aim:=0.
			if run>.0001:
				aim=atan2(e.length*.53*angle_difference(angle,heading),run)
			steer=lerpf(steer,clampf(aim,-.238,.238),1.-exp(-dt*15.))
			travel=lerpf(travel,smoothstep(.05,e.speed,now),1.-exp(-dt*12.))
			if speed>=0.:dip=clampf(dip+(speed-now)*.012,-.017,.037)*exp(-dt*8.)
			speed=now
		if dt>0. or not is_finite(last):
			last=distance
			heading=angle

	func _wheels(bed:Bed,e:Dictionary,distance:float,time:float,steering:float):
		for joint in bed.joints:
			match joint.kind:
				"wheel","roller":
					var turn:=Basis(Vector3.BACK,fposmod(distance/(unit*joint.radius),TAU))
					if joint.steer:
						var yaw:=clampf(steering,-.062,.062) if job=="runner" else steering
						turn=Basis(Vector3.UP,yaw)*turn
					joint.swing(turn)
				"look":
					# Keep both hands on the controls. A driver checks the turn,
					# a lookout scans the queue above the recovery cab. Pausing
					# freezes both the clock and the suspension response.
					var phase:=time*1.53+float(e.id)*.76+joint.pivot.x*1.871
					var glance:=sin(phase)*(.48+.52*sin(phase*.67))
					var optics:=job=="picker" and joint.pivot.y>4.
					var yaw:=.027*glance if optics else glance*.124+steering*.44
					var nod:=.009*cos(phase*.71) if optics else .034*cos(phase*.71)+dip*.85
					joint.swing(Basis(joint.axis,yaw)*Basis(Vector3.BACK,nod))
				"drill":
					joint.swing(Basis(joint.axis,fposmod(distance*5.2+(submerged if e.get("burrowed",false) else 2.-submerged)*TAU,TAU)))
				"shoe":
					joint.transform=Transform3D(Basis.IDENTITY,Vector3.RIGHT*.087*smoothstep(0.,1.,e.get("compression",0.)))
				"flag":
					var lift:=smoothstep(0.,.22,e.get("flag",0.))
					joint.swing(Basis(Vector3.BACK,.56*lift)*Basis(Vector3.UP,sin(time*7.)*(.053+.18*lift)))
				"hook":
					var paying:bool=e.get("hook",-1)>=0
					var taut:bool=e.get("tow",-1)>=0
					var bow:float=.39 if paying else .66 if taut else .051*travel*sin(time*3.4)
					joint.swing(Basis(Vector3.BACK,bow)*Basis(Vector3.RIGHT,steering*.31))

	func _train(map:MapDef,e:Dictionary,clock:float,quality:int,flash:float):
		if not bar:bar=Drawbar.new(map.route(e.get("grade",0)),Drawbar.BOUNDS,Drawbar.LENGTH,map.lengths(e.get("grade",0))[0])
		var frames:=bar.follow(e.distance)
		var inverse:=get_parent_node_3d().transform.affine_inverse()
		for k in 3:
			var bed:=beds[k]
			bed.visible=k<=e.tanks and frames.size()==3
			bed.contact.visible=bed.visible
			if not bed.visible:continue
			bed.transform=inverse*frames[k]
			var target:bool=k==e.tanks
			var health:float=float(e.hp)/maxf(1.,e.max_hp) if not k else 1.
			if k and target:health=float(e.tank_hp)/maxf(1.,e.tank_max)
			# The cab and exposed tank are separate targets. Each tank owns
			# its own flash so a fresh coupling never inherits a dropped hit.
			var wear:=clampf(1.-health,0.,1.)
			if k and bed.wear>=0. and wear>bed.wear:bed.tank_hit=clock
			bed.finish(quality,impact(clock-bed.tank_hit) if k else flash,wear)
			bed.loose_plate(e.distance)
			bed.mark(bed.transform,.028,true)
			# Track steering at the joint in front of each independently
			# turning bed, including the tangent before the gate.
			var i:=bar.chain.bsearch(bar.station[k])
			var course:=bar.road[i-1].angle_to_point(bar.road[i])
			var axis:=bar.point[k+1].angle_to_point(bar.point[k])
			_wheels(bed,e,bar.station[k],clock,clampf(angle_difference(course,axis),-.32,.32))

	static func impact(age:float)->float:
		return 1.-smoothstep(.014,.105,age)

	func advance(map:MapDef,e:Dictionary,clock:float,dt:float,quality:int,hit:float,joining:bool):
		var parent:=get_parent_node_3d()
		var point:=MapDef.anchor(e)
		var floor_y:=SEAT+float(e.get("height",0.))+float(e.get("axle_rise",0.))
		parent.transform=Transform3D(Basis(Vector3.UP,-e.angle)*Basis(Vector3.BACK,e.get("incline",0.)),
			Vector3(point.x,floor_y,point.y))
		var bed:=beds[0]
		if load_id>=0:
			if not is_finite(born):
				born=clock-(.54 if joining else 0.)
				if not joining and load_id>0 and e.has("release_station"):
					# On a turn the hitch chord and road tangent differ.
					# Start exactly on the rolling bed before settling onto
					# the road centreline or moving with the recovery cable.
					var trace:=Drawbar.new(map.route(e.get("grade",0)),Drawbar.BOUNDS,Drawbar.LENGTH,map.lengths(e.get("grade",0))[0])
					var pose:=trace.follow(e.release_station)
					if pose.size()>load_id:
						release_offset=parent.transform.affine_inverse()*pose[load_id]*bed.rolled(0.,unit).affine_inverse()
			var tipped:=smoothstep(0.,.42,clock-born)
			var drag:=smoothstep(.0,.9,absf(e.get("weave",0.)))
			bed.transform=bed.rolled((1.39+.17*drag)*tipped,unit)
			if load_id>0 and tipped<1.:
				bed.transform=release_offset.interpolate_with(Transform3D.IDENTITY,tipped)*bed.transform
			bed.mark(bed.transform,.028,true)
			bed.finish(quality,0.,tipped)
			return
		if prior_hp>=0 and e.hp<prior_hp:struck=clock
		prior_hp=e.hp
		struck=maxf(hit,struck)
		var flash:=impact(clock-struck)
		if job=="train":
			_train(map,e,clock,quality,flash)
			return
		_rolling(e,dt)
		var origin:=bed.limits.get_center()
		origin.y=bed.limits.position.y
		var scale_basis:=FACE.scaled(Vector3.ONE*unit)
		bed.transform=Transform3D(scale_basis,-(scale_basis*origin))
		var buried:bool=e.get("burrowed",false)
		if job=="auger":
			const DrillTrail=preload("res://src/drill_trail.gd")
			submerged=DrillTrail.depth(e,submerged,dt,joining)
			parent.rotate_object_local(Vector3.BACK,DrillTrail.angle(submerged,buried or e.get("cut_shield",false)))
			parent.position.y-=.85*smoothstep(0.,1.,submerged)
			bed.visible=submerged<1.
		bed.mark(bed.transform,.028,not buried)
		bed.finish(quality,flash,clampf(1.-float(e.hp)/maxf(1.,e.max_hp),0.,1.))
		bed.loose_plate(e.distance)
		_wheels(bed,e,e.distance,clock,steer)
		# The body springs pivot over the suspension. The tyre contact
		# and the tow point stay on the surveyed road.
		var wobble:float=sin(e.distance*5.7+e.id*1.77)*.009*travel
		if bed.wear>=.82:wobble+=.05*travel*sin(e.distance*4.35)
		var lean:=steer*(.52 if job=="runner" else -.147)*travel
		# Compress over the front axle while the Breaker loads its buffers.
		var brace:float=e.get("compression",0.) if job=="breaker" else 0.
		var ride:=travel_stop(job,Vector3(lean,0.,dip+wobble-flash*.015-.056*brace),unit)
		var tilt:=Basis(Vector3.RIGHT,ride.x)*Basis(Vector3.BACK,ride.z)
		var axle:=origin+Vector3.UP*bed.limits.size.y*.21
		var transfer:=Transform3D(tilt,axle-tilt*axle)*rake
		bed.paint.transform=transfer
		for joint in bed.joints:
			if joint.kind not in ["wheel","roller"]:
				joint.transform=transfer*joint.transform
