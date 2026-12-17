extends SceneTree
## Real controllers and buttons. Only the end-of-final-wave condition
## is supplied rather than spending a full campaign testing a return.
func _initialize():
	var test:=Walk.new()
	root.add_child(test)
	test.call_deferred("run")

class Walk extends Node:
	const Station=preload("res://src/regional/line/station.gd")
	const Book=Station.Book
	const Plate=Station.Desk
	const Shifts=Book.Shifts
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
		expect(desk.stop==Book.IDS.size()-1,"Inspect the far end")
		await tree.process_frame
		click(desk,"first_page")
		expect(desk.stop==7,"Back across the fold")
		await tree.process_frame
		click(desk,"next_page")
		expect(desk.stop==8,"Next page starts at The long siphon")
		key(desk,KEY_PAGEUP)
		key(desk,KEY_PAGEDOWN)
		expect(desk.stop==8,"Page keys work across the fold")
		desk.selected_stop(Book.IDS.size()-1)
		await tree.process_frame
		click(desk,"send")
		expect(desk.visible and link.current==-1 and desk.notice!="","A click on a locked job never opens it")
		key(desk,KEY_RIGHT)
		for i in Book.IDS.size():
			print("Dispatching ",Book.NAMES[i])
			expect(desk.visible and desk.stop==i and records.available(i),"Return cursor at %d"%i)
			# A held press or release over a different post cannot launch.
			key(desk,KEY_1+i%8)
			if i>=8:
				click(desk,"stop"+str(i))
				expect(desk.stop==i,"Click preserves the full stop ID")
			var difficulty:=Shifts.mode(i,0)
			var count:=Shifts.count(i,0)
			expect(desk.contract()==0 and desk.mode==difficulty,"The stop sets campaign difficulty")
			key(desk,KEY_D)
			expect(desk.mode==difficulty and not desk.controls.has("mode0"),"No difficulty switch")
			click(desk,"challenge")
			expect(desk.contract()==0 and "Clear" in desk.notice,"First clear gates Challenge")
			key(desk,KEY_I)
			expect(desk.contract()==0 and "Clear" in desk.notice,"First clear gates Infinite")
			click(desk,"campaign")
			if i%2:key(desk,KEY_ENTER)
			else:click(desk,"send")
			for j in 3:await tree.process_frame
			expect(not desk.visible and not link.starting and link.current==i,"One active stop")
			var g:Station.Stage.Game=tree.g if link.district else link.active.game
			expect(g.map.id==Book.IDS[i] and g.reserve_id==Book.STOCK[i] and g.mode==difficulty,"Correct live game")
			expect(g.wave==1 and g.waves.size()==count and g.line_contract==0,"Full dispatch book")
			expect(not records.stamp(i,g),"Early return earns no stamp")
			expect(g.postings!=null and g.loadout==records.loadout(i),"Full roster issued")
			if link.panel:
				expect(not link.pending.is_empty(),"Encounter before dispatch")
				link.panel.dismiss()
				await tree.process_frame
			# Inspect the actual player dispatch, including all added waves.
			var board=tree.board if link.district else link.active.overlay
			for n in range(1,count+1):
				g.wave=n
				var ticket:=g.dispatch()
				var line:String=tree.dispatch_note() if link.district else board.dispatch_preview(g)
				expect(not line.is_empty(),"Wave %d has a usable dispatch on %s"%[n,g.map.id])
				if link.district and ticket.has("brief") and not g.inspection() and "D" not in ticket.formation:
					if i==8 and n==1:expect("cistern" in line and "riders" in line,"Teach the shortcut before the first launch")
					else:expect(line==ticket.brief,"Authored hint follows the manifest on %s / %d"%[g.map.id,n])
				if ticket.has("foreman"):
					var lead:Dictionary=g.convoy[ticket.foreman]
					var warning:String=board.foreman_label(g)
					expect(board.vehicle_name(lead) in warning and "double chevron" in warning,"Name the reinforced cab and marker")
					var health:int=roundi(roundi(lead.hp*ticket.scale)*g.FOREMAN_SCALE)
					expect(("%d HP"%health) in board.hull_label(g,lead),"Manifest reports the marked cab's extra hull")
				if i==0:
					var lesson:String=board.lesson_tip()
					expect(("Toll collector" in lesson)==(n>=count-2),"Warn for the actual Pass finale on wave %d"%n)
					if n==count-1:expect("WAVE %d"%count in lesson,"Forecast names the last wave")
				if n>1:
					var bonus:=g.clear_bonus(n-1)
					var receipt:String=board.clear_receipt(g,19+bonus)
					expect(receipt.begins_with("19 earned"),"Clear receipt uses the previous wave's bonus")
			g.wave=1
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
			g.wave=count
			g._finish_wave()
			expect(g.phase=="won","Final wave closes")
			g.overtime=true
			expect(not records.stamp(i,g),"Overtime cannot unlock")
			g.overtime=false
			g.challenge=true
			expect(not records.stamp(i,g),"A dry challenge cannot unlock")
			g.challenge=false
			if link.district:
				tree.line_result.call(g)
				if Book.IDS[i]=="taps":
					expect(link.ending!=null and not tree.live,"The first Tap street clear opens the line film")
					if link.ending:
						link.ending.show_credits()
						link.ending.advance()
						for j in 2:await tree.process_frame
					expect(link.ending==null and tree.live,"A single exit returns to the winning receipt")
				expect(tree.contracts_open,"A held road opens replay contracts")
				tree.key(KEY_B)
				expect(not link.starting,"B is inactive on district results")
				tree.menu_action("route")
			else:
				link.active._close_shift()
				link.active.action("route")
			for j in 4:await tree.process_frame
			expect(records.cleared(i) and records.stars(i)>0 and records.best_campaign(i).y==g.water,"Stored the Campaign result")
			expect(not records.stamp(i,g),"No repeat stamp")
			expect(records.total()<=3*(i+1),"Fourth star requires the challenge")
			expect(desk.visible and tree.root.get_child_count()==empty,"Detached driver and screen restored")
			expect(previous==hashes(),"Trial never writes to Continue or physical book in tests")
		expect(records.total()>=Book.IDS.size() and records.total()<=3*Book.IDS.size(),"Best three stamps per stop")
		# Clearing a stop unlocks both additional orders on that stop alone.
		click(desk,"challenge")
		expect(desk.challenge and not desk.infinite,"Mouse selects Challenge")
		click(desk,"infinite")
		expect(desk.infinite and not desk.challenge,"Mouse selects Infinite")
		key(desk,KEY_R)
		key(link.panel,KEY_ESCAPE)
		await tree.process_frame
		expect(desk.infinite and desk.visible,"Selecting a loadout keeps the contract")
		key(desk,KEY_P)
		expect(desk.contract()==0,"P returns to Campaign")
		# A pause return is permitted on each controller in every contract.
		for sample in [[0,0],[2,1],[3,2],[6,1],[7,2],[8,1],[9,2],[10,1],[11,2],[12,1],[13,2],[14,1],[15,2]]:
			var i:int=sample[0]
			var contract:int=sample[1]
			if not desk.controls.has("stop"+str(i)):
				key(desk,KEY_PAGEUP if i<8 else KEY_PAGEDOWN)
				await tree.process_frame
			click(desk,"stop"+str(i))
			expect(desk.contract()==0,"Changing stops returns to Campaign")
			key(desk,[KEY_P,KEY_C,KEY_I][contract])
			expect(desk.contract()==contract and desk.mode==Shifts.mode(i,contract),"Hotkey selects one contract")
			key(desk,KEY_SPACE)
			for j in 3:await tree.process_frame
			if link.panel:link.panel.dismiss()
			var run=tree.g if link.district else link.active.game
			expect(run.line_contract==contract and run.challenge==(contract==1) and run.overtime==(contract==2),"Issued contract")
			expect(run.waves.size()==Shifts.count(i,contract),"Advertised initial length")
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
		# Resume the actual defence on both controller types. Save on wave
		# five, then lose the sixth before returning to the regional record.
		for i in [1,6,9,11,12,13,14,15]:
			desk.selected_stop(i)
			desk.issue()
			for j in 4:await tree.process_frame
			if link.panel:link.panel.dismiss()
			var run=tree.g if link.district else link.active.game
			var live=tree.board if link.district else link.active.overlay
			run.wave=run.waves.size()
			run.phase="wave"
			run._finish_wave()
			if link.district:tree.line_result.call(run)
			else:link.active._close_shift()
			live.queue_redraw()
			for j in 3:await tree.process_frame
			expect(not link.ending,"A replay skips the first-clear film")
			expect(live.controls.has("keep_going"),"Victory button is visible")
			var kept=records.total()
			var baseline=records.earned()
			if link.district:tree.menu_action("keep_going")
			else:link.active.action("keep_going")
			expect(run.phase=="build" and run.overtime and run.infinite_held()==0 and desk.infinite,"First extra train")
			for j in 5:
				run.start_wave()
				run._finish_wave()
			expect(records.earned()==baseline+1 and records.best_infinite(i)==5,"Fifth receipt before defeat")
			run.start_wave()
			run.water=0
			run._finish_wave()
			if link.district:
				tree.line_result.call(run)
				tree.menu_action("route")
			else:
				link.active._close_shift()
				link.active.action("route")
			for j in 4:await tree.process_frame
			expect(records.earned()==baseline+1 and records.total()==kept and records.cleared(i),"Infinite loss kept the stars and stamp")
		print("Linked line: %d checks, %d failed"%[checks,failed])
		tree.quit(1 if failed else 0)
