extends "res://test/frontier/line/inspection.gd"
## Actual campaign meshes, four fixed bearings and one common side scale.
## -- /absolute/output [optional job keys]
const Hands=preload("res://src/shift_hands.gd")
const Plan=preload("res://src/map.gd")
const Trade=preload("res://src/regional/line/trade.gd")
func render(path:String):
	plate.render_target_update_mode=SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	var im:=plate.get_texture().get_image()
	if im.save_png(base.path_join(path+".png"))!=OK:quit(1)
	var box:=im.get_used_rect()
	if not Rect2i(Vector2i.ONE,plate.size-Vector2i.ONE*2).encloses(box):printerr("Edge: ",path)

func run():
	var args:=OS.get_cmdline_user_args()
	base=args[0]
	DirAccess.make_dir_recursive_absolute(base)
	root.add_child(plate)
	for group in Index.FLEET+[Index.WATCH]:
		var crew:bool=group==Index.WATCH
		for id:String in group:
			if args.size()>1 and not id in args:continue
			var key:=("t:" if crew else "v:")+id
			print("ORBIT ",id)
			if crew:
				for revision in [-1,0,1]:
					plate.pose(key,Vector2i(480,346),revision)
					var rest:=plate.camera.transform
					var focus:=rest.origin-rest.basis.z*14.
					var size:=plate.camera.size
					for i in 4:
						var axis:=Basis(Vector3.UP,PI*.5*i+.32)*rest.basis
						var box:=range_of(plate.mount,axis)
						plate.camera.basis=axis
						plate.camera.position=axis*(box.get_center()+Vector3.BACK*14.)
						plate.camera.size=maxf(box.size.x,box.size.y*480./346.)*1.04
						await render(id+str(revision)+"-"+str(i))
					plate.camera.transform=rest
					plate.camera.size=size
			plate.pose(key,Vector2i(936,454) if id=="bell" else Vector2i(936,382),-1)
			plate.mount.get_child(0).rotation.y=0.
			var envelope:=range_of(plate.mount,Basis.IDENTITY)
			plate.mount.position.x=-envelope.position.x-2.55
			# A second person, always the same Union checker at 1.75 m.
			var visitor:=Hands.new()
			plate.mount.add_child(visitor)
			visitor.task="winch"
			visitor.person(visitor,Vector3.ZERO,false,false)
			visitor.rotation.y=-.47
			var bounds:=range_of(visitor,Basis.IDENTITY)
			visitor.scale*=.60/bounds.size.y
			var feet:=range_of(visitor,Basis.IDENTITY).position.y
			visitor.global_position=Vector3(-3.02,-feet,0.)
			plate.camera.basis=Basis.IDENTITY
			plate.camera.position=Vector3(0.,1.75 if id=="bell" else 1.355,14.)
			plate.camera.size=936./116.
			await render("scale-"+id)
	quit()

func range_of(parent:Node3D,axis:Basis)->AABB:
	var first:=true
	var box:=AABB()
	for node:MeshInstance3D in parent.find_children("*","MeshInstance3D",true,false):
		if not node.mesh or not node.is_visible_in_tree() or node.name=="StackHeat":continue
		var bounds:=node.get_aabb()
		for k in 8:
			var p:=axis.inverse()*(node.global_transform*bounds.get_endpoint(k))
			box=AABB(p,Vector3.ZERO) if first else box.expand(p)
			first=false
	return box
