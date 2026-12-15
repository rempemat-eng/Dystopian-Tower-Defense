extends "res://test/studio_proof.gd"
## Two native lenses on the new packed stock. Production shader, grade,
## light, pivots and joints. The matte inspection floor comes from Bench.
const Fleet=preload("res://src/trial_fleet.gd")
# Focal point and width in full-size workshop metres, then bearing and pitch.
const DETAIL={
	"runner":[Vector3(-.133,1.34,.076),1.37,33.,16.],
	"breaker":[Vector3(.128,1.286,.963),1.59,15.,17.],
	"picker":[Vector3(-2.141,4.999,-.294),2.293,28.,14.],
	"auger":[Vector3(-1.01,1.792,.212),2.589,55.,22.],
	"bowser":[Vector3(-.262,5.373,.133),2.57,35.,18.],
	"chief":[Vector3(-.343,1.758,-.053),3.411,32.,13.],
	"train":[Vector3(-8.77,5.152,.354),2.494,29.,14.]
}

func _aim(pivot:Vector3,lens:float,degrees:float):
	var eye:=Vector3(0.,sin(deg_to_rad(degrees)),cos(deg_to_rad(degrees)))
	var cam:=bench.stage_camera
	cam.position=pivot+eye*7.
	cam.look_at(pivot)
	cam.size=lens
	cam.near=.1
	cam.far=16.

func _angle(job:String,drive:Fleet.Drive,offset:=0.):
	drive.rotation.y=deg_to_rad(19. if job=="train" else 29.)+offset
	_aim(Vector3.ZERO,5.,35.)
	var inverse:=bench.stage_camera.global_transform.affine_inverse()
	var lo:=Vector2.INF
	var hi:=-Vector2.INF
	for part:MeshInstance3D in drive.find_children("*","MeshInstance3D",true,false):
		if not part.visible:continue
		var mesh=part.mesh.surface_get_arrays(0)
		for v:Vector3 in (inverse*part.global_transform)*mesh[Mesh.ARRAY_VERTEX]:
			var q:=Vector2(v.x,v.y)
			lo=lo.min(q)
			hi=hi.max(q)
	var span:=hi-lo
	var aspect:=float(studio_size.x)/studio_size.y
	var cam:=bench.stage_camera
	cam.size=maxf(span.x,span.y*aspect)*1.092
	cam.translate_object_local(Vector3((hi.x+lo.x)*.5,(hi.y+lo.y)*.5,0.))
	print(job," overall projected size ",span*studio_size.x/cam.size)

func _photo()->Image:
	bench.render_target_update_mode=SubViewport.UPDATE_ONCE
	booth.render_target_update_mode=SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	var photo:=booth.get_texture().get_image()
	photo.convert(Image.FORMAT_RGB8)
	await process_frame
	return photo

func run():
	var args:=OS.get_cmdline_user_args()
	if args.is_empty():return fail("Supply the output directory")
	directory=args[0]
	if DirAccess.make_dir_recursive_absolute(directory)!=OK:return fail("Bad folder")
	studio_size=Vector2i(752,528)
	prepare()
	await process_frame
	for job in (args.slice(1) if args.size()>1 else DETAIL.keys()):
		var drive:=Fleet.make(job)
		var bounds:AABB=Fleet._stock[job].bounds
		bench.world.add_child(drive)
		drive.scale=Vector3.ONE*drive.unit
		drive.position.y=-bounds.position.y*drive.unit
		for bed in drive.beds:
			drive._wheels(bed,{"id":3},0.,1.25,.0)
		_angle(job,drive)
		var full:=await _photo()
		var focus:Array=DETAIL[job]
		drive.rotation.y=deg_to_rad(focus[2])
		_aim(drive.global_transform*focus[0],focus[1]*drive.unit,focus[3])
		var detail:=await _photo()
		if full.get_size()!=studio_size or detail.get_size()!=studio_size:return fail("Non-native capture")
		var plate:=Image.create(studio_size.x*2+8,studio_size.y,false,Image.FORMAT_RGB8)
		plate.fill(Color("182224"))
		var frame:=Rect2i(Vector2i.ZERO,studio_size)
		plate.blit_rect(full,frame,Vector2i.ZERO)
		plate.blit_rect(detail,frame,Vector2i(studio_size.x+8,0))
		var name:String=job.capitalize() if job not in ["train","chief"] else "LastDraw" if job=="train" else "RoadBoss"
		if plate.save_png(directory.path_join(name+".png"))!=OK:return fail("Cannot write "+name)
		drive.free()
		print("Verified two native panels for ",job)
	letterbox.free()
	booth.free()
	quit()
