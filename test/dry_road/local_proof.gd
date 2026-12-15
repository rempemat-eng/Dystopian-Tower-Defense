extends "res://test/dry_road/cab_proof.gd"
## Inspect the issued actor from opposing quarters using the same grade and
## shadow map as cab_proof. The second view exposes the back of every load.
const Actor=preload("res://src/line_vehicle.gd")
const PLATES:={"buggy":"Buggy","kite":"Glider","tipper":"LimeTipper","flatbed":"Recovery","tender":"Tender","collector":"TollCollector","rake":"KilnRake","jack":"RailJack","tug":"GateTug"}

func run():
	var args:=OS.get_cmdline_user_args()
	if args.is_empty():return fail("Supply the output directory")
	directory=args[0]
	if DirAccess.make_dir_recursive_absolute(directory)!=OK:return fail("Bad folder")
	studio_size=Vector2i(752,528)
	prepare()
	await process_frame
	for job in (args.slice(1) if args.size()>1 else PLATES.keys()):
		var drive:=Actor.new(job)
		bench.world.add_child(drive)
		drive.exhibit()
		if job=="kite":drive.position.y=.3
		var plate:=Image.create(studio_size.x*2+8,studio_size.y,false,Image.FORMAT_RGB8)
		plate.fill(Color("182224"))
		for side in 2:
			_angle(job,drive,PI if side==0 else 0.)
			var shot:=await _photo()
			if shot.get_size()!=studio_size:return fail("Non-native capture")
			plate.blit_rect(shot,Rect2i(Vector2i.ZERO,studio_size),Vector2i((studio_size.x+8)*side,0))
		if plate.save_png(directory.path_join(PLATES[job]+".png"))!=OK:return fail("Cannot write "+job)
		drive.free()
		print("Verified two quarters for ",job)
	letterbox.free()
	booth.free()
	quit()
