extends "res://test/dry_road/tread_test.gd"
## These contracts never install their skins globally. Verify compatibility
## with the moving campaign rig and the real survey envelope at the Works.
const Issue=preload("res://src/regional/regions/issue.gd")
const Game=preload("res://src/game.gd")
const Span=preload("res://src/bank_span.gd")
const WORKERS={"runner":1,"picker":3,"bowser":2}
const CHAINED={"runner":2,"picker":4,"bowser":4}
const SOFFIT:=Span.RISE-.28-.154-.0335
const CONTACTS={
	"runner-coast":[Vector3(.84,1.606,.374),Vector3(.496,1.513,-.221),Vector3(-1.27,.584,.209)],
	"runner-snow":[Vector3(.836,1.605,.37),Vector3(-.39,1.175,.447),Vector3(-.392,.299,.185)],
	"picker-coast":[Vector3(4.59,2.188,1.391),Vector3(4.415,1.686,.81),Vector3(-1.235,4.209,1.11)],
	"picker-snow":[Vector3(-.278,2.999,-.61),Vector3(3.88,2.578,-1.193),Vector3(-.807,1.932,-.763)],
	"bowser-coast":[Vector3(4.173,4.048,-.009),Vector3(-1.073,5.141,.045),Vector3(2.881,1.904,1.451)],
	"bowser-snow":[Vector3(4.173,4.598,-.009),Vector3(-1.073,5.69,.045),Vector3(3.565,2.154,-1.195)]}

func _surfaces(v:Car,label:String):
	var layers:=v.bed.paint.mesh.surface_get_arrays(0)
	var vertex:PackedVector3Array=layers[Mesh.ARRAY_VERTEX]
	var normal:PackedVector3Array=layers[Mesh.ARRAY_NORMAL]
	var colour:PackedColorArray=layers[Mesh.ARRAY_COLOR]
	var ao:=Vector2(1.,0.)
	var sound:=true
	for i in range(0,vertex.size(),3):
		ao.x=minf(ao.x,colour[i].a)
		ao.y=maxf(ao.y,colour[i].a)
		if not vertex[i].is_finite() or absf(normal[i].length()-1.)>.003:sound=false
	check(sound and vertex.size()>25000,label+" sharp body")
	check(ao.y-ao.x>.33,label+" baked light in the recesses")
	check(layers[Mesh.ARRAY_TEX_UV].size()==vertex.size() and layers[Mesh.ARRAY_TEX_UV2].size()==vertex.size(),label+" edge wear")
	for marker:Vector3 in CONTACTS[label]:
		var nearest:=INF
		for p in vertex:nearest=minf(nearest,p.distance_squared_to(marker))
		check(nearest<.178*.178,label+" missing fitting at "+str(marker))

func _test(job:String,region:String):
	var key:String=Issue.CODES[job]
	var label:=job+"-"+region
	var donor:=Car.new(key)
	var van:=Car.new(key)
	check(not Issue.fit(van,"sand"),"Unsupported region")
	if not Issue.fit(van,region):
		check(false,label+" design no longer mounts")
		van.free()
		donor.free()
		return
	# A reissued rig must neither drop the winter chains nor raise the hub
	# again when the same yard loads another shift.
	if job=="runner":
		var wheel=van.parts("wheel").filter(func(j):return not j.steer)[0]
		var fixed:Vector3=wheel.pivot
		var radius:float=wheel.radius
		var mesh:Mesh=wheel.mesh
		check(Issue.fit(van,region),label+" remount")
		check(fixed==wheel.pivot and radius==wheel.radius and mesh==wheel.mesh,label+" one tyre refit only")
		check(absf((van.bed.transform*fixed).y-radius*van.unit)<.001,label+" chained hub on ground")
	var turn:=van.bed.limits.size*van.unit
	var ref:=donor.bed.limits.size*donor.unit
	check(is_equal_approx(ref.x,turn.x) and is_equal_approx(ref.z,turn.z),label+" same footprint")
	check(donor.bed.paint.mesh!=van.bed.paint.mesh,label+" private issue")
	check(turn.y<=ref.y+.001,label+" within standard headroom")
	var raised:=turn.y*1.07+.041+.024+turn.x*.025+.05*turn.z
	check(SOFFIT-raised>.23,label+" below flyover at Play")
	check(van.parts("look").size()==WORKERS[job],label+" seated crew")
	var chained:=0
	for j in van.bed.joints.size():
		var part:=van.bed.joints[j]
		var original:=donor.bed.joints[j]
		if part.kind!="wheel":continue
		var addition:int=part.mesh.surface_get_array_len(0)-original.mesh.surface_get_array_len(0)
		if addition>0:
			chained+=1
			check(addition>8000 and not part.steer,label+" rear chains")
		var radial:=0.
		for p:Vector3 in part.mesh.surface_get_arrays(0)[0]:
			radial=maxf(radial,Vector2(p.x-part.pivot.x,p.y-part.pivot.y).length())
		check(radial<=part.radius*1.01 and radial>=part.radius*.984,label+" clearance at "+str(part.pivot))
	check(chained==(CHAINED[job] if region=="snow" else 0),label+" chain count")
	_surfaces(van,label)
	if job!="bowser":
		var result:=inspect(van)
		check(result.gap>.001 and result.gap<.35,label+" moving tread "+str(result))
		check(result.loose==0,label+" no low chain")
	var e:=Event.duplicate()
	for grade in 3:
		van.drive(e,1.,.1,grade,0.,Vector3(.012,.003,.01),.187,.75)
		check(van.bed.low==(grade==0),label+" graphics tier")
		var frozen:=[]
		for part in van.bed.joints:frozen.append(part.transform)
		van.drive(e,1.,.0,grade,0.,Vector3(.012,.003,.01),.187,.75)
		var stable:=true
		for j in frozen.size():
			if not frozen[j].is_equal_approx(van.bed.joints[j].transform):stable=false
		check(stable,label+" no pause drift")
	if job=="picker":
		var hook:=van.socket_part
		var poses:=[]
		for state in 3:
			e.hook=17 if state==1 else -1
			e.tow=17 if state==2 else -1
			van.drive(e,.5,.05,2,0.,Vector3.ZERO,.0,.0)
			var contact:Vector3=hook.transform*van.socket_at
			poses.append(contact)
			check(contact.x>5.25 and contact.y>2.2,label+" free of stowed sling")
		check(poses[2].x>poses[1].x and poses[1].x>poses[0].x,label+" hook, then tow")
	if job=="bowser":
		_fenders(van,label)
		for i in 15:
			var roll:=van.bed.rolled(i*.117,van.unit)
			var h:=INF
			var edge:=0.
			for point in van.bed.profile:
				var p:Vector3=roll*Vector3(van.center.x,point.x,point.y)
				h=minf(h,p.y)
				edge=maxf(edge,absf(p.z))
			check(absf(h)<.0001 and edge<.85,label+" ground contact on tip "+str(i))
	# The first donor remains untouched, as do later allocations.
	var clean:=Car.new(key)
	check(clean.bed.paint.mesh==donor.bed.paint.mesh,label+" campaign unaffected")
	print(label,"  footprint ",turn,"  soffit margin ",SOFFIT-raised,"  chain sets ",chained)
	clean.free()
	van.free()
	donor.free()

func _initialize():
	quit(1)
	for region in ["coast","snow"]:
		for job in Issue.CODES:_test(job,region)
	print("Regional checks ",checks,", ",failed," failed")
	quit(int(failed>0))

# A high load used to fit under the flyover yet rub the third axle on
# every turn. Sweep the centre and two shoulders of all eight tyres,
# including the inside chain on the winter truck. Ignore the hub itself.
func _fenders(van:Car,label:String):
	var shell:=van.bed.paint.mesh.generate_triangle_mesh()
	for direction:float in [-1.,0.,1.]:
		for heave:float in [0.,-.023]:
			var ride:=Vector3(direction*.054,heave,.037 if direction else .0)
			van.drive(Event,.53,0.,1,0.,ride,direction*.238,.83)
			Issue.bump_stops(van)
			var pose:=van.bed.paint.transform
			Issue.bump_stops(van)
			check(van.bed.paint.transform.is_equal_approx(pose),label+" no spring drift")
			for j in van.parts("wheel"):
				var yaw:=absf(atan2(j.basis.z.x,j.basis.z.z))
				var clear:=yaw<=Issue.LOCK+.001
				var from_hub:Transform3D=pose.affine_inverse()*j.transform
				var bands:=[Vector2(0.,.842),Vector2(-.32,.81),Vector2(.32,.81)]
				if label.ends_with("snow") and j.pivot.x>0.:
					bands.append(Vector2(-.426*signf(j.pivot.z),.664))
				for band:Vector2 in bands:
					var c:Vector3=j.pivot+Vector3.BACK*band.x
					for i in 36:
						var d:=Vector3(cos(TAU*i/36.),sin(TAU*i/36.),0.)
						var a:=from_hub*(c+d*.466)
						var b:=from_hub*(c+d*band.y)
						if shell.intersect_segment(a,b) or shell.intersect_segment(b,a):
							clear=false
							break
				check(clear,label+" tread travel "+str(j.pivot))
