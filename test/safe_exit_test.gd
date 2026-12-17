extends SceneTree
## Exercise the real drawn buttons and cross the boundary between the two
## campaign controllers. Keep the book and all progress in memory.
func _initialize():
	var probe:=Probe.new()
	root.add_child(probe)
	probe.call_deferred("run")

class Probe extends Node:
	const Station=preload("res://src/regional/line/station.gd")
	const Book=Station.Book
	var line:=Station.new(false)
	var checks:=0
	var failed:=0
	var text:=[]

	func expect(ok:bool,msg:String):
		checks+=1
		if not ok:
			failed+=1
			push_error(msg)

	func caption(_face,_at,s,_align,_width,_px,_zone):text.append(s)

	func stage():
		return get_tree() if line.district else line.active

	func hud():
		return get_tree().board if line.district else line.active.overlay

	func draw():
		text.clear()
		hud().text_probe=caption
		hud().queue_redraw()
		for i in 2:await get_tree().process_frame

	func button(id:String):
		var c:Dictionary=hud().controls
		expect(c.has(id),str(line.current)+" / missing "+id)
		if not c.has(id):return
		var event:=InputEventMouseButton.new()
		event.position=c[id].get_center()
		event.button_index=MOUSE_BUTTON_LEFT
		for down in [true,false]:
			event.pressed=down
			if line.district:stage().command(event)
			else:stage()._input(event)

	func key(code:Key):
		var e:=InputEventKey.new()
		e.keycode=code
		e.pressed=true
		if line.district:stage().command(e)
		else:stage()._input(e)

	func arrive(stop:int):
		for i in 9:await get_tree().process_frame
		expect(line.current==stop and not line.starting and not line.desk.visible,"Arrived at "+Book.NAMES[stop])
		expect(stage().game.map.id==Book.IDS[stop] and stage().game.mode==1 and stage().game.wave==1,"New duty in the selected mode")

	func pause_checks():
		var game=stage().game
		key(KEY_P)
		await draw()
		key(KEY_B)
		expect(stage().modal=="pause" and not line.starting,"B cannot leave a paused shift")
		if line.district:
			key(KEY_S)
			await draw()
			var before:int=stage().prefs.music
			button("music_down" if before>0 else "music_up")
			key(KEY_B)
			expect(stage().modal=="settings" and stage().prefs.music!=before,"Settings stay open and accept a volume change")
			button("resume")
			await draw()
			expect(stage().modal=="pause","Settings Back restores pause")
		button("route")
		await draw()
		expect(stage().modal=="leave" and hud().controls.size()==2,"Leave has an isolated confirmation")
		key(KEY_B)
		key(KEY_ENTER)
		expect(stage().modal=="leave" and not line.starting,"Stray keys cannot confirm")
		key(KEY_ESCAPE)
		await draw()
		expect(stage().modal=="pause" and stage().game==game,"Escape preserves this exact attempt")
		key(KEY_P)

	func loss_checks():
		var g=stage().game
		g.last_leak="Bowser"
		g.water=0
		g.phase="lost"
		if not line.district:stage()._close_shift()
		await draw()
		key(KEY_B)
		expect(not line.starting and "NEXT TRY" in text and "NO SCORE" not in text,"A loss without a scored crew offers advice")
		expect("next_stop" not in hud().controls,"A defeat cannot skip a stop")
		button("restart")
		await draw()
		expect(stage().game!=g and stage().game.phase=="build","Restart starts the same stop again")

	func victory(stop:int):
		var g=stage().game
		g.phase="wave"
		g.wave=g.waves.size()
		g._finish_wave()
		if line.district:stage().line_result.call(g)
		else:stage()._close_shift()
		await draw()
		key(KEY_B)
		expect(not line.starting and line.records.cleared(stop),"B cannot leave a result")
		var c:Dictionary=hud().controls
		expect("route" in c and "restart" in c,"Campaign and restart remain available")
		if stop==Book.IDS.size()-1:
			expect(not c.has("next_stop"),"The final stop cannot loop around")
			if Book.IDS[stop]=="taps":
				expect(line.ending!=null and not get_tree().live,"A completed film cannot reopen Victory early")
				button("route")
				expect(not line.starting,"Clicks below the film cannot exit")
				line.ending.show_credits()
				line.ending.advance()
				for i in 3:await get_tree().process_frame
				await draw()
				expect(not line.ending and get_tree().live,"Credits hand input back to the receipt")
			button("route")
			return
		expect(("NEXT STOP   /   "+Book.NAMES[stop+1].to_upper()) in text,"The primary action names its destination")
		if c.has("next_stop"):
			expect(c.next_stop.end.x<c.route.position.x and c.restart.position.y>c.route.end.y,"Restart is apart from both safe actions")
		button("next_stop")
		await arrive(stop+1)

	func quick_play():
		var tree:=get_tree()
		var app=preload("res://main.tscn").instantiate()
		app.profile_path=""
		tree.root.add_child(app)
		app.set_process(false)
		app.profile.set_lesson_complete(0)
		app.profile.set_lesson_complete(1)
		app.action("play")
		app.action("pause")
		app.action("menu")
		expect(app.modal=="leave","Quick play confirms the other exit too")
		app.action("resume")
		expect(app.modal=="pause" and app.has_save,"Cancelling leaves the checkpoint intact")
		app.action("resume")
		app.game.phase="wave"
		app.game.wave=10
		app.game._finish_wave()
		app._close_shift()
		expect(app.next_stop_name()==Book.NAMES[1],"Quick play offers the next classic stop")
		app.action("next_stop")
		expect(not app.modal and not app.title_scene and app.game.stop==1 and app.game.wave==1,"Quick play advances directly")
		app.queue_free()
		await tree.process_frame

	func run():
		var tree:=get_tree()
		tree.root.add_child(line)
		line.set_process(false)
		for i in 3:await tree.process_frame
		for i in 3:line.records.results[Book.IDS[i]]={"Standard":Vector2i(2,10)}
		line.records.teach("coast")
		line.desk.selected_stop(3)
		line.desk.mode=1
		line.desk.issue()
		await arrive(3)
		for stop in [3,4]:
			await pause_checks()
			await loss_checks()
			await victory(stop)
		key(KEY_P)
		await draw()
		button("route")
		await draw()
		button("leave_now")
		for i in 5:await tree.process_frame
		expect(line.current==-1 and line.desk.stop==5 and line.desk.visible,"Confirmed departure returns to this stop")
		for i in range(5,Book.IDS.size()-1):line.records.results[Book.IDS[i]]={"Standard":Vector2i(2,10)}
		line.desk.selected_stop(Book.IDS.size()-1)
		line.desk.issue()
		await arrive(Book.IDS.size()-1)
		await victory(Book.IDS.size()-1)
		for i in 5:await tree.process_frame
		expect(line.current==-1 and line.desk.visible,"Return after last stop")
		line.queue_free()
		await tree.process_frame
		await quick_play()
		print("Safe exit: %d checks, %d failed"%[checks,failed])
		tree.quit(int(failed>0))
