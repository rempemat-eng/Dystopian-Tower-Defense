extends SubViewport
## Photograph the current crew once at native window density. This is a
## separate world with the actual level-one shop model and articulated parts.
const Local=preload("res://test/frontier/line/posts.gd")
const Stock=preload("res://src/depots.gd")
var catalogue:=Stock.new()
var local:=Local.new()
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
	if job==subject and size==dimensions:return
	if mount:mount.free()
	size=dimensions
	subject=job
	if catalogue.catalog.has(job+"0"):
		mount=catalogue.spawn(job+"1",self,-1)
		Stock.lay_out(mount,job)
	else:
		mount=local.post_model(job)
		for bed in mount.get_children():
			if bed.has_method("finish") and bed.name=="Bed":bed.finish(2,0.,0.)
		if job not in ["scale","condenser","bell"]:mount.rotation.y=-.49
		add_child(mount)
	# Frame the projected envelope rather than sharing a guessed radius.
	var axis:=Basis.looking_at(Vector3(0.,-.59,-1.),Vector3.UP)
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
	camera.position=axis*(bounds.get_center()+Vector3.BACK*8.)
	camera.size=maxf(.5,maxf(bounds.size.x,bounds.size.y*float(size.x)/size.y)*1.054)
	render_target_update_mode=SubViewport.UPDATE_ONCE
