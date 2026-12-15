extends "res://test/studio_proof.gd"
## High, three-quarter, same steel and directional shadow as the working site.
## Run with -- /absolute/folder [crew numbers] before and after a depot bake.
## -- /absolute/folder review selects the paired audit plates only.
const TILE:=Vector2i(548,552)
const SCALE:=99.

func _proof(key:String,k:int,number:int)->bool:
	if kit:kit.free()
	kit=Node3D.new()
	bench.world.add_child(kit)
	var model:=bench.depot.spawn(key+str([1,2,3,2,3][k]),kit,int(k>2))
	bench.finish.mount(model,key,true)
	var scale:float=bench.depot.catalog[key+str(k)].Head.size
	var camera:=bench.stage_camera
	camera.size=TILE.x*scale/SCALE
	camera.near=1.1
	camera.far=12.
	camera.position=EYE*6.
	camera.look_at(Vector3.ZERO)
	var transform:=camera.global_transform.affine_inverse()
	var lo:=Vector2.INF
	var hi:=-Vector2.INF
	for part:MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
		if part.mesh!=part.get_meta("assembly").full:return false
		var geometry:=part.mesh.surface_get_arrays(0)
		for point in (transform*part.global_transform)*geometry[Mesh.ARRAY_VERTEX]:
			var px:=Vector2(point.x,-point.y)*SCALE/scale
			lo=lo.min(px)
			hi=hi.max(px)
	if not lo.is_finite() or not hi.is_finite() or (hi-lo).x>TILE.x-5 or (hi-lo).y>TILE.y-5:return false
	var offset:=(lo+hi)*.5*scale/SCALE
	camera.translate_object_local(Vector3(offset.x,-offset.y,0.))
	preload("res://src/crew_shadow.gd").fit(kit,bench.sun,2,.018)
	bench.render_target_update_mode=SubViewport.UPDATE_ONCE
	booth.render_target_update_mode=SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	var sample:=booth.get_texture().get_image()
	sample.convert(Image.FORMAT_RGB8)
	if sample.get_size()!=TILE or not write_image("issued-%02d-%d.rgb"%[number,k],sample):return false
	print("CLOSE ",key," ",k,"   ",hi-lo)
	await process_frame
	return true

func run():
	var args:=OS.get_cmdline_user_args()
	if args.size()==0:return fail("Need an absolute directory")
	folder=args[0]
	if DirAccess.make_dir_recursive_absolute(folder)!=OK:return fail("Bad folder")
	var review:=args.size()==2 and args[1]=="review"
	if args.size()==1:work=range(1,11)
	elif review:work=[1,2,4]
	else:
		for x in args.slice(1):work.append(int(x))
	studio_size=TILE
	prepare()
	await process_frame
	if review:
		for order in [[1,0],[1,2],[2,0],[2,2],[4,0],[4,2],[7,0],[9,2],[10,0]]:
			if not await _proof(CREWS[order[0]-1],order[1],order[0]):return fail("Missing issue plate")
	else:
		for i in work:
			for v in 5:
				if not await _proof(CREWS[i-1],v,i):return fail("Could not capture %s refit %s"%[i,v])
	if not await play():return
	print("All issue views on site")
	quit()
