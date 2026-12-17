extends SceneTree
## Exercise actual title, roster, control hand-off, field notes, final
## settlement, next-stop transitions and return to a live route. The
## terminal simulation tick starts with the final convoy already spent.
func _initialize():
	var probe:=Walk.new()
	root.add_child(probe)
	probe.call_deferred("run")

class Walk extends Node:
	const Book=preload("res://src/regional/line/book.gd")
	var checks:=0
	var failed:=0

	func check(ok:bool,reason:String):
		checks+=1
		if not ok:
			push_error(reason)
			failed+=1

	func run():
		var tree:=get_tree()
		var title=preload("res://main.tscn").instantiate()
		title.profile_path=""
		tree.root.add_child(title)
		for j in 3:await tree.process_frame
		var count:=tree.root.get_child_count()
		title.prefs.graphics=0
		title.action("regional")
		for j in 4:await tree.process_frame
		var link=title.regional
		for i in 7:link.records.results[Book.IDS[i]]={Book.CAMPAIGN:Vector2i(2,15)}
		link.desk.selected_stop(7)
		link.desk.issue()
		for i in range(7,Book.IDS.size()):
			var label:String=Book.NAMES[i]
			print("Next stop    ",label)
			for j in 7:await tree.process_frame
			check(link.district and link.current==i and not link.starting,"Mounted "+label)
			if link.current!=i:
				tree.quit(1)
				return
			check(title.prefs.line_stop==i+1 and title.last_stop_name()==label,"Title remembers "+label)
			if i==9:check("t:ball" in link.pending,"First draw unlocks Wrecking ball")
			if i==13:check("t:bore" in link.pending,"Snow gallery unlocks Bore gun")
			if i==11:check("t:ferry_hand" in link.pending,"Chain ferry unlocks Quay runner")
			if link.panel:
				check(not tree.live,"Dispatch waits for the card at "+label)
				link.panel.dismiss()
			for j in 2:await tree.process_frame
			var g=tree.g
			check(tree.live and g.map.id==Book.IDS[i] and g.phase=="build" and g.wave==1,"Playable opening at "+label)
			if i>=8:
				check(g.towers.is_empty() and tree.chosen==g.loadout[0],"Place slot one at "+label)
				check(g.scrap>=g.tower_spec(tree.chosen).cost,"Can afford the opening at "+label)
				for key in [KEY_D,KEY_K,KEY_N,KEY_C]:tree.key(key)
				check(tree.g==g and not tree.relief and not tree.back and g.line_contract==0,"Trial hotkeys inactive at "+label)
				var valid:=false
				for p in g.map.sites:
					if g.build(p,tree.chosen):
						valid=true
						break
				check(valid,"Slot one fits on a surveyed site at "+label)
				tree._cancel()
			g.wave=g.waves.size()
			check(g.start_wave(),"Launch final wave at "+label)
			g._cursor=g.dispatch().formation.length()
			tree.tick(g.TICK)
			for j in 3:await tree.process_frame
			check(link.records.cleared(i) and tree.modal=="won","End receipt at "+label)
			if Book.IDS[i]=="taps":
				var earned:int=link.records.earned()
				check(link.ending!=null and not tree.live,"The first campaign finale holds Victory")
				link.report(g)
				check(link.records.earned()==earned,"No repeat award after the film starts")
				for key in [KEY_RIGHT,KEY_SPACE,KEY_ESCAPE]:
					var event:=InputEventKey.new()
					event.keycode=key
					event.pressed=true
					link._input(event)
				check(link.ending.page==3,"First escape skips the film, keeping credits")
				link.ending.advance()
				for j in 3:await tree.process_frame
				check(not link.ending and tree.live and tree.modal=="won","Closing credits restores Victory")
				check(link.records.earned()==earned,"Closing the film never grants extra stamps")
			check(tree.board.controls.has("keep_going"),"Infinite entry at "+label)
			var next:=i<Book.IDS.size()-1
			check(tree.board.controls.has("next_stop")==next,"Next button only for released stops at "+label)
			if next:
				check(tree.next_stop_name()==Book.NAMES[i+1],"Next button names its destination at "+label)
				tree.menu_action("next_stop")
			else:tree.menu_action("route")
		for j in 5:await tree.process_frame
		check(link.desk.visible and link.desk.stop==Book.IDS.size()-1 and link.desk.is_processing_input(),"Campaign remains interactive after victory")
		check(link.desk.controls.has("stop"+str(link.desk.stop)),"Final mark on the return sheet")
		link.desk._open("title")
		for j in 3:await tree.process_frame
		check(title.visible and title.regional==null and tree.root.get_child_count()==count,"All mounted districts released")
		title.queue_free()
		for j in 2:await tree.process_frame
		print("Return route    %d checks    %d failed"%[checks,failed])
		tree.quit(int(failed>0))
