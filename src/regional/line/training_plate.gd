extends SubViewport
## One parked model, redrawn only on selection or resolution changes.
const Stock=preload("res://src/regional/line/portrait_stock.gd")
const Plan=preload("res://src/map.gd")
var stock:=Stock.new()
var camera:=Camera3D.new()
var mount:Node3D
var subject:=""
var bounds:=AABB()

func _init():
	own_world_3d=true
	transparent_bg=true
	render_target_update_mode=SubViewport.UPDATE_DISABLED
	msaa_3d=Viewport.MSAA_4X
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.keep_aspect=Camera3D.KEEP_WIDTH
	var room:=Environment.new()
	room.background_mode=Environment.BG_COLOR
	room.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	room.ambient_light_color=Color("ced7da")
	room.ambient_light_energy=.76
	camera.environment=room
	add_child(camera)
	var key:=DirectionalLight3D.new()
	key.light_color=Color("ffe7ca")
	key.light_energy=1.24
	add_child(key)
	key.basis=Basis.looking_at(Vector3(9.,-12.,-6.))

func issue(job:String,dimensions:Vector2i):
	pose("t:"+job,dimensions)

func pose(id:String,dimensions:Vector2i,branch:=-1,play:=false,occupied:=true,rank:=3):
	var key:=id+"/"+str(branch)+"/"+str(play)+str(occupied)+"/"+str(rank)
	if key==subject and size==dimensions:return
	if mount:mount.free()
	size=dimensions
	subject=key
	var job:=id.substr(2)
	var crew:=id.begins_with("t:")
	mount=Node3D.new()
	add_child(mount)
	if crew:
		var post:=stock.crew(mount,job,1 if branch<0 else rank,branch,occupied)
		if play:
			if stock.catalogue.catalog.has(job+"0"):post.scale*=Plan.tower_scale(Plan.PLAY_ZOOM)
			mount.scale.z=Plan.depth(Plan.PLAY_ZOOM)
	else:
		var vehicle:=stock.rolling(job)
		mount.add_child(vehicle)
		vehicle.rotation.y=-.33 if job in ["chain","draw"] else -.53
		if play:
			if job in Stock.Vehicle.SHARED or job in Stock.Vehicle.LOCALS or job in Stock.Vehicle.FINALS or job=="boss":
				vehicle.scale=Vector3(1.,Plan.vehicle_height(Plan.PLAY_ZOOM),1.05)
			mount.scale.z=Plan.depth(Plan.PLAY_ZOOM)
	for part in mount.find_children("*","MeshInstance3D",true,false):
		if part.name in ["Contact","Shadow","Underside"]:part.hide()
	# Frame the projected envelope rather than sharing a guessed radius.
	var axis:=Basis.looking_at(-Plan.EYE,Vector3.UP)
	var first:=true
	for part:MeshInstance3D in mount.find_children("*","MeshInstance3D",true,false):
		if not part.mesh or not part.is_visible_in_tree():continue
		var transform:=part.global_transform
		var box:=part.mesh.get_aabb()
		for j in 8:
			var point:=axis.inverse()*(transform*box.get_endpoint(j))
			bounds=AABB(point,Vector3.ZERO) if first else bounds.expand(point)
			first=false
	camera.basis=axis
	camera.position=axis*(bounds.get_center()+Vector3.BACK*14.)
	camera.size=maxf(.5,maxf(bounds.size.x,bounds.size.y*float(size.x)/size.y)*1.054)
	if play:camera.size=size.x/(Plan.pixels(Plan.PLAY_ZOOM).x*1.5)
	render_target_update_mode=SubViewport.UPDATE_ONCE
