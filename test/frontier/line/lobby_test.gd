extends SceneTree
## Use the actual title and both shift controllers. An empty profile path
## keeps this test out of a caller's campaign, even after an assertion fails.
func _initialize():
	var probe:=Probe.new()
	root.add_child(probe)
	probe.call_deferred("tour")

class Probe extends Node:
	var count:=0
	var failures:=0

	func check(ok:bool,message:String):
		count+=1
		if not ok:
			push_error(message)
			failures+=1

	func key(target,code:Key):
		var event:=InputEventKey.new()
		event.keycode=code
		event.pressed=true
		target._input(event)

	func tour():
		var tree:=get_tree()
		var title=preload("res://main.tscn").instantiate()
		title.profile_path=""
		tree.root.add_child(title)
		for step in 3:await tree.process_frame
		var children:=tree.root.get_child_count()
		check("begin_line" in title.overlay.controls and "regional" in title.overlay.controls,"Main route and opening shift")
		title.prefs.tilt=1
		title.prefs.music=3
		title.prefs.graphics=0
		key(title,KEY_ENTER)
		for step in 5:await tree.process_frame
		var hub=title.regional
		check(hub!=null and not title.visible,"First launch gives window to line")
		if not hub:tree.quit(1);return
		check(hub.current==0 and hub.active.tutor.step=="place","First play opens on the Pass")
		check(hub.active.surveyor.zoom==1.,"First map opens at Fit")
		check(hub.active.tutor.short_prompts(),"Fresh campaign shows the concise road lesson")
		check(hub.active.prefs.music==3 and hub.active.prefs.graphics==0,"Preferences honoured")
		check(not hub.panel and hub.pending.is_empty(),"First dispatch opens straight on the crossing")
		if hub.panel:key(hub.panel,KEY_ESCAPE)
		await tree.process_frame
		check(hub.panel==null and hub.records.met.size()>=5,"Notes filed")
		hub.active.tutor.finish()
		# An arrival note disables the desk until the next map visit.
		hub._notes(["v:bike"])
		key(hub.panel,KEY_ESCAPE)
		await tree.process_frame
		check(hub.records.taught("deadwater"),"Skip is permanent")
		hub.active.surveyor.goto(Vector2.ZERO,1.4)
		for i in 15:hub.active.surveyor.advance(.15)
		hub.active.action("pause")
		key(hub.active,KEY_B)
		for i in 4:await tree.process_frame
		check(title.prefs.zoom==140 and title.prefs.line_stop==1,"Keep the chosen distance and last stop")
		check(hub.desk.is_processing_input(),"Leave restores real route input after a note")
		key(hub.desk,KEY_2)
		check("Deadwater Pass" in hub.desk.notice,"Locked stop explains prerequisite")
		key(hub.desk,KEY_1)
		for step in 4:await tree.process_frame
		var map=hub.desk
		check(map.visible and hub.current==-1,"One exit to the line")
		for code in [KEY_A,KEY_R,KEY_T]:
			key(map,code)
			await tree.process_frame
			check(hub.panel!=null,"Mounted page "+str(code))
			if hub.panel:key(hub.panel,KEY_ESCAPE)
			for step in 2:await tree.process_frame
			check(hub.panel==null and map.visible and map.is_processing_input(),"Exit page "+str(code))
		map._open("reset")
		key(map,KEY_ESCAPE)
		check(not map.confirm_reset and hub.records.taught("deadwater"),"Escape cancels reset")
		map.issue()
		for step in 4:await tree.process_frame
		check(not hub.panel and hub.active.tutor.step.is_empty(),"No repeated lesson or notes")
		hub.active.action("pause")
		hub.active.action("restart")
		await tree.process_frame
		check(hub.active.game.postings!=null and hub.active.game.loadout==hub.records.loadout(0),"Restart stays linked")
		hub.home()
		for step in 4:await tree.process_frame
		hub.records.results["mill"]={"Standard":Vector2i(2,10)}
		map.selected_stop(6)
		map.issue()
		for step in 5:await tree.process_frame
		check(hub.district and tree.g.reserve_id=="fuel","Title to diesel region")
		if hub.panel:key(hub.panel,KEY_ESCAPE)
		check(tree.preset==0 and tree.tilt==1,"Regional lens settings")
		tree.key(KEY_T)
		tree.key(KEY_P)
		tree.key(KEY_B)
		for step in 4:await tree.process_frame
		check(hub.current==-1 and title.prefs.tilt==2,"Lens change returns home")
		key(map,KEY_ESCAPE)
		for step in 3:await tree.process_frame
		check(tree.root.get_child_count()==children and title.visible and title.regional==null,"Back to original window")
		check("regional" in title.overlay.controls and "begin_line" not in title.overlay.controls,"No repeated first launch")
		title.action("regional")
		for step in 3:await tree.process_frame
		title.regional.desk._open("classic")
		for step in 2:await tree.process_frame
		check(title.visible and title.modal=="route","Old route still available")
		title.queue_free()
		for step in 2:await tree.process_frame
		print("Lobby: %d checks, %d failed"%[count,failures])
		tree.quit(1 if failures else 0)
