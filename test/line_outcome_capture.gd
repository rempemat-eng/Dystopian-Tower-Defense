extends "res://test/menu_capture.gd"
## godot --windowed --resolution 1920x1080 -s test/line_outcome_capture.gd -- /tmp/review
## Real first-stop victory. Only the subsequent route uses example records.
const Ref=preload("res://test/frontier/line/modes_runs.gd")

func run():
	args=OS.get_cmdline_user_args()
	size=Vector2i(1920,1080)
	if args.is_empty() or root.size!=size:
		push_error("Specify a capture directory after -- and a 1920x1080 window")
		quit(1)
		return
	folder=args[0]
	DirAccess.make_dir_recursive_absolute(folder)
	var station=Station.new(false)
	root.add_child(station)
	station.set_process(false)
	await process_frame
	await process_frame
	if not "route-only" in args:
		station.records.teach("deadwater")
		station.desk.selected_stop(0)
		station.desk.issue()
		for i in 6:
			await process_frame
			if station.active:break
		live=station.active
		if not live:
			push_error("No campaign watch")
			quit(1)
			return
		freeze(live)
		live.overlay.set_process(false)
		live.rigs.render_target_update_mode=SubViewport.UPDATE_DISABLED
		if not await victory(station):
			push_error("Expected campaign victory with three stars and a Keep going button")
			quit(1)
			return
		live.action("route")
		for i in 8:
			await process_frame
			if not station.starting and station.desk.visible:break
		if not station.desk.visible:
			push_error("The route did not return")
			quit(1)
			return
	await records(station)
	station.queue_free()
	await process_frame
	quit(int(failures>0))

func victory(station)->bool:
	var g=live.game
	var pilot=Ref.pilot(g,0)
	for wave in range(1,g.waves.size()+1):
		if g.phase!="build":return false
		station.records.learn(Issue.due(g,station.records))
		pilot.prepare(g,true)
		live.action("launch")
		live.wave_intro=0.
		for tick in 2000:
			if g.phase!="wave":break
			pilot.act(g,true,tick)
			g.step(.1)
			live.clock+=.1
			g.events.clear()
		print("Campaign wave ",wave,": ",g.water," water, ",g.scrap," scrap, ",g.phase)
	if g.phase!="won":return false
	live._close_shift()
	live._process(0.)
	await play_image("Victory")
	return station.records.stars(0)==3 and live.overlay.controls.has("keep_going")

func records(station):
	# A second review fixture. The player has reached the coast, cleared
	# both first challenges and banked two Infinite milestones on the Pass.
	var b=station.records
	for index in 6:
		var left:int=[19,18,14,11,15,16][index]
		b.results[b.IDS[index]]={b.CAMPAIGN:Vector2i(b.campaign_stars(left),left)}
	b.challenges[b.IDS[0]]=true
	b.challenges[b.IDS[1]]=true
	b.bank_infinite(0,13)
	b.bank_infinite(1,6)
	station.desk.stop=0
	station.desk.show_map()
	for tab in ["infinite","challenge"]:
		station.desk._open(tab)
		await process_frame
		await snap("Route" if tab=="infinite" else "Challenge")
