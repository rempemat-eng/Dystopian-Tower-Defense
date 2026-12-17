extends Node
## Optional native stills. Replay standard orders with the same input cadence
## and fixed step as the reference. Fit and Play use one simulation frame.
const Gate=preload("res://test/season/gate.gd")
var out:String

func _at(line,wave:int,point:int)->bool:
	var g=line.g
	var pilot:=Gate.new()
	pilot.plan=Gate.order(g,"good")
	if wave==0:return true
	var frames:=0
	while g.phase=="build" and g.wave<=wave:
		pilot.prepare(g,false)
		line.gross=line.earned()
		if not g.start_wave():return false
		var sample:=0
		while g.phase=="wave" and sample<2100:
			if g.wave==wave and sample==point:
				line.elapsed=frames/60.
				line.board.snap_counters()
				line.show_step(0.)
				return true
			pilot.act(g,sample)
			for tick in 6:
				g.step(1./60.)
				frames+=1
				if g.wave==wave and point-sample<8:
					line.elapsed=frames/60.
					line.show_step(1./60.)
				else:g.events.clear()
				if g.phase!="wave":break
			sample+=1
	return false

func _frame(line,stem:String,zoom:float,focus:Vector2,visible:bool)->bool:
	line.hud_visible=visible
	line.goto(focus,zoom)
	line.show_step(0.)
	line.board.snap_counters()
	line.board.queue_redraw()
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img:Image=line.root.get_texture().get_image()
	if not img or img.get_size()!=Vector2i(1920,1080):return false
	return img.save_png(out.path_join(stem+".png"))==OK

func run(args:PackedStringArray):
	var line=get_tree()
	line.live=false
	line.audio.mute(true)
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		line.root.unfocusable=true
		line.root.mode=Window.MODE_WINDOWED
		line.root.borderless=true
		line.root.size=Vector2i(1920,1080)
		line.root.position=Vector2i.ZERO
		await RenderingServer.frame_post_draw
		line._size()
	out=args[1]
	var wave:=int(args[2]) if args.size()>2 else 0
	var deciseconds:=roundi(float(args[3])*10.) if args.size()>3 else 0
	var focus:=Vector2(float(args[4]),float(args[5])) if args.size()>5 else Vector2.ZERO
	if not out.is_absolute_path() or DirAccess.make_dir_recursive_absolute(out)!=OK:
		push_error("Supply the absolute output directory")
		line.quit(2)
		return
	if not _at(line,wave,deciseconds):
		push_error("Capture outside live duty at %s wave %d, phase %s"%[args[0],line.g.wave,line.g.phase])
		line.quit(2)
		return
	if DisplayServer.get_name()=="headless":
		# Exercise the same commissioner and dispatch logic without image output.
		print("Ready: %s W%d, %d on road, %d posts"%[line.g.map.title,line.g.wave,line.g.enemies.size(),line.g.towers.size()])
		line.quit()
		return
	for row in [["Fit",1.,Vector2.ZERO,true],["Play",1.65,focus,true],["Clear",1.65,focus,false]]:
		if not await _frame(line,row[0],row[1],row[2],row[3]):
			push_error("Native capture failed at "+row[0])
			line.quit(2)
			return
	print("Captured %s W%d, %d on road, %d posts"%[line.g.map.title,line.g.wave,line.g.enemies.size(),line.g.towers.size()])
	line.quit()
