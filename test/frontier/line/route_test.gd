extends SceneTree
## Real controllers and buttons. Only the end-of-tenth-wave condition
## is supplied rather than spending eight playthroughs testing a return.
func _initialize():
	var test:=Walk.new()
	root.add_child(test)
	test.call_deferred("run")

class Walk extends Node:
	const Station=preload("res://src/regional/line/station.gd")
	const Book=Station.Book
	const Plate=Station.Desk
	var checks:=0
	var failed:=0
	func expect(condition:bool,label:String):
		checks+=1
		if not condition:
			failed+=1
			push_error(label)

	func key(desk,code:int):
		var press:=InputEventKey.new()
		press.keycode=code
		press.pressed=true
		desk._input(press)

	func click(desk:Plate,code:String):
		var down:=InputEventMouseButton.new()
		down.position=desk.controls[code].get_center()
		down.button_index=MOUSE_BUTTON_LEFT
		down.pressed=true
		desk._input(down)
		down.pressed=false
		desk._input(down)

	func hashes()->PackedStringArray:
		var sum_:=PackedStringArray()
		for path in ["user://return.json","user://profile.json",Book.FILE]:
			sum_.append(FileAccess.get_sha256(path) if FileAccess.file_exists(path) else "")
		return sum_

	func run():
		var tree:=get_tree()
		var previous:=hashes()
		var link:=Station.new(false)
		tree.root.add_child(link)
		for j in 3:await tree.process_frame
		var desk:=link.desk
		var records:=link.records
		var empty:=tree.root.get_child_count()
		expect(records.available(0) and not records.available(1),"First duty")
		key(desk,KEY_LEFT)
		expect(desk.stop==7,"Inspect the far end")
		click(desk,"send")
		expect(desk.visible and link.current==-1 and desk.notice!="","A click on a locked job never opens it")
		key(desk,KEY_RIGHT)
		for i in 8:
			print("Dispatching ",Book.NAMES[i])
			expect(desk.visible and desk.stop==i and records.available(i),"Return cursor at %d"%i)
			# A held press or release over a different post cannot launch.
			key(desk,KEY_1+i)
			click(desk,"mode"+str(i%3))
			expect(desk.mode==i%3,"Mode applied")
			if i%2:key(desk,KEY_ENTER)
			else:click(desk,"send")
			for j in 3:await tree.process_frame
			expect(not desk.visible and not link.starting and link.current==i,"One active stop")
			var g:Station.Stage.Game=tree.g if link.district else link.active.game
			expect(g.map.id==Book.IDS[i] and g.reserve_id==Book.STOCK[i] and g.mode==i%3,"Correct live game")
			expect(g.wave==1 and g.waves.size()==10,"Full dispatch book")
			expect(not records.stamp(i,g),"Early return earns no stamp")
			expect(g.postings!=null and g.loadout==records.loadout(i),"Full roster issued")
			if link.panel:
				expect(not link.pending.is_empty(),"Encounter before dispatch")
				link.panel.dismiss()
				await tree.process_frame
			if link.district:
				tree.key(KEY_C)
				expect(not tree.contracts_open and tree.contract==0 and tree.g==g,"First shift cannot spend challenge credit")
				tree.key(KEY_P)
				expect(tree.hold,"Can pause in district")
				tree.key(KEY_S)
				expect(tree.hold and tree.pause_settings,"Settings never restart or unpause the yard")
				tree.key(KEY_ESCAPE)
				expect(tree.hold and not tree.pause_settings,"Back from yard settings")
				tree.key(KEY_P)
				tree.key(KEY_SPACE)
				tree.key(KEY_P)
				tree.key(KEY_Y)
				expect(not tree.hold and g.phase=="build" and not tree.dispatch_save.ready(g),"Y restores a regional dispatch once")
			else:
				expect(link.active.rigs is Station.Stage.Yard.Stage,"One issued rig")
				link.active.tutor.close()
				link.active.action("pause")
				expect(link.active.modal=="pause","Can pause in campaign")
				await tree.process_frame
				await tree.process_frame
				var controls=link.active.overlay.controls
				expect(controls.has("route") and not controls.has("menu"),"A single exit to the trial survey")
				link.active.action("settings")
				await tree.process_frame
				await tree.process_frame
				expect(link.active.modal=="settings" and not controls.has("dry_road") and controls.has("resume"),"No unrelated menu switches")
				link.active.action("resume")
				expect(link.active.modal=="pause","Back to pause")
				link.active.action("resume")
			g.phase="wave"
			g.wave=10
			g._finish_wave()
			expect(g.phase=="won","Tenth wave closes")
			g.overtime=true
			expect(not records.stamp(i,g),"Overtime cannot unlock")
			g.overtime=false
			g.challenge=true
			expect(not records.stamp(i,g),"A dry challenge cannot unlock")
			g.challenge=false
			if link.district:
				tree.line_result.call(g)
				expect(tree.contracts_open,"A held road opens replay contracts")
				tree.key(KEY_B)
				expect(not link.starting,"B is inactive on district results")
				tree.menu_action("route")
			else:
				link.active._close_shift()
				link.active.action("route")
			for j in 4:await tree.process_frame
			expect(records.cleared(i) and records.stars(i)>0 and records.best(i,i%3).y==g.water,"Stored per-mode result")
			expect(not records.stamp(i,g),"No repeat stamp")
			expect(not records.best(i,(i+1)%3).x,"Other difficulties still unplayed")
			expect(desk.visible and tree.root.get_child_count()==empty,"Detached driver and screen restored")
			expect(previous==hashes(),"Trial never writes to Continue or physical book in tests")
		expect(records.total()>=8 and records.total()<=24,"Best three stamps per stop")
		# A sold restart cannot advance and a pause return is permitted.
		for i in [0,2,7]:
			click(desk,"stop"+str(i))
			key(desk,KEY_SPACE)
			for j in 3:await tree.process_frame
			if link.panel:link.panel.dismiss()
			if link.district:
				tree.key(KEY_P)
				tree.menu_action("route")
				expect(tree.modal=="leave","District confirms discarding")
				tree.menu_action("leave_now")
			else:
				link.active.action("pause")
				link.active.action("route")
				expect(link.active.modal=="leave","Line confirms discarding")
				link.active.action("leave_now")
			for j in 4:await tree.process_frame
			expect(desk.visible and desk.stop==i and link.current==-1,"Pause returns to its own stop")
		print("Linked line: %d checks, %d failed"%[checks,failed])
		tree.quit(1 if failed else 0)
