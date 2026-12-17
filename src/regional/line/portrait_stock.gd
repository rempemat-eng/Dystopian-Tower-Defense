extends RefCounted
## Assemble parked poses from the dispatch workshops. No menu-specific meshes.
const Local=preload("res://src/regional/line/posts.gd")
const Stock=preload("res://src/depots.gd")
const Vehicle=preload("res://src/line_vehicle.gd")
const Fleet=preload("res://src/trial_fleet.gd")
const Return=preload("res://src/regional/return/works.gd")
const Cab=preload("res://src/regional/canal/rules.gd")
var catalogue:=Stock.new()
var local:=Local.new()

func crew(host:Node,job:String,level:int,branch:int,occupied:=true)->Node3D:
	if catalogue.catalog.has(job+"0"):
		var base:=catalogue.spawn(job+str(level),host,branch)
		base.rotation.y=Stock.SETTING
		if occupied:preload("res://src/shift_hands.gd").attend(base,job,level,branch)
		return base
	var post:Node3D
	if job in Local.HOME:post=local._plant(job,level,branch)
	elif job in ["block","sorter"]:post=Return.issue(job,level,branch)
	else:post=local.relief.model(job,level,branch)
	if job in ["scale","gang"]:
		post.bed.contact.hide()
		post.bed.finish(2,0.,0.)
	post.rotation.y=Stock.SETTING
	if occupied and job not in ["blade","nest","ball","ferry_hand","bore"]:preload("res://src/shift_hands.gd").attend(post,job,level,branch)
	host.add_child(post)
	return post

func _lock(train:bool)->Node3D:
	var host:=Node3D.new()
	var shade:=Local.Rigs._shadow_mesh()
	var prior
	for key in (["tractor","lead","rear"] if train else ["dredger"]):
		var part:=Local.Canal.Assembly.new(key,shade)
		part.bed.contact.hide()
		part.bed.finish(2,0.,0.)
		host.add_child(part)
		part.position.x={"tractor":Cab.SPAN,"lead":(Cab.SPAN-Cab.CAB)*.5,"rear":-(Cab.SPAN+Cab.CAB)*.5}.get(key,0.)
		if prior:
			var pin:Vector3=prior.socket(Vector3(2.552,.97,0.) if key=="lead" else Vector3(1.94,1.014,0.))
			var links:=ImmediateMesh.new()
			var bar:=MeshInstance3D.new()
			links.surface_begin(Mesh.PRIMITIVE_LINES)
			for side in [-1.,1.]:
				links.surface_add_vertex(part.socket(Vector3(-1.724,1.037,side*.561)))
				links.surface_add_vertex(pin)
			links.surface_end()
			bar.mesh=links
			host.add_child(bar)
		prior=part
	shade.free()
	return host

func _yard(key:String)->Node3D:
	var shade:=Local.Rigs._shadow_mesh()
	var body:=Local.Dock.Actor.new(key,shade)
	shade.free()
	body.bed.contact.hide()
	body.run({"hp":1,"max_hp":1,"distance":0.,"armor":0,"secured":true,"warning":0.},0.,2)
	return body

func _train(key:String)->Node3D:
	var model:=Fleet.make("train" if key=="draw" else key)
	var axis:=Fleet.FACE.scaled(Vector3.ONE*model.unit)
	for bed in model.beds:
		var box:=Fleet.Drawbar.BOUNDS if key=="draw" else bed.limits
		var pivot:=box.get_center()
		pivot.y=box.position.y
		bed.transform=Transform3D(axis,-(axis*pivot))
		bed.finish(2,0.,0.)
	return model

func rolling(key:String,stop:="")->Node3D:
	# Freeze the screen and nets in their raised poses. The two slip carts
	# belong to the tug until release. Reuse one for the separate field card.
	match key:
		"clearing":return load("res://src/regional/return/fleet/clearing.gd").new()
		"cornice":return load("res://src/regional/return/fleet/cornice.gd").new()
		"manifold":
			var wagon=load("res://src/regional/return/fleet/manifold.gd").new()
			wagon.taps.hide()
			return wagon
		"mainhead":return load("res://src/regional/return/fleet/mainhead.gd").new()
		"shutter":
			var lorry:=preload("res://src/regional/return/fleet/shutter.gd").new()
			lorry.pose(3.,Vector3.ZERO)
			return lorry
		"ward":
			var ward:=preload("res://src/regional/return/fleet/salvage.gd").new()
			ward.pose(1.75,Vector3.ZERO)
			return ward
		"lineboat":return preload("res://src/regional/return/fleet/lineboat.gd").new()
		"ballast","ferry_cart":
			var tug:=preload("res://src/regional/return/fleet/ballast.gd").new()
			if key=="ballast":return tug
			var cart:Node3D=tug.carts.front()
			cart.get_parent().remove_child(cart)
			cart.position=Vector3.ZERO
			tug.free()
			return cart
	var vehicle:=_issue(key)
	preload("res://src/district_finish.gd").dress(vehicle,key,stop)
	return vehicle

func _issue(key:String)->Node3D:
	match key:
		"draw","chief","breaker":return _train(key)
		"chain","dredger":return _lock(key=="chain")
		"dray","service","press":return Local.Mill.convoy(key,0)
		"sling","shop":return _yard(key)
		"flush","boiler":return Local.Thaw.vehicle(key=="boiler",0)
		"pinch","carrier":return Return.issue(key,1,-1)
		"bladder","raft","sled":return local.relief.model(key)
	var actor:=Vehicle.new("collector" if key=="boss" else key)
	actor.exhibit()
	actor.bed.finish(2,0.,0.)
	return actor
