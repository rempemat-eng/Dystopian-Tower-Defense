extends SceneTree
## Test the district version of the Ledger through actual mouse input.
## The scene tree changes scripts when mounted, so a child owns the probe.
func _initialize():
	var test:=Foreman.new()
	root.add_child(test)
	test.call_deferred("run")

class Foreman extends Node:
	const Station=preload("res://src/regional/line/station.gd")
	const Map=preload("res://src/map.gd")
	const ORDERS:=[
		["nest","blade","sight","pitch","flak","mortar"],
		["gang","decant","grit","capstan","scale","standpipe"],
		["bell","condenser","block","sorter","winch","standpipe"]]
	var count:=0
	var failed:=0
	var completed:=0
	var yard
	var crew:=""
	func check(ok:bool,why:String)->bool:
		count+=1
		if not ok:
			failed+=1
			if failed<16:push_error(yard.g.map.id+" / "+crew+" / "+why)
		return ok

	func draw_cards():
		yard.live=false
		yard.tick(0.)
		yard.board.queue_redraw()
		await get_tree().process_frame
		yard.live=true

	func press(p:Vector2):
		var event:=InputEventMouseButton.new()
		event.button_index=MOUSE_BUTTON_LEFT
		event.position=p
		event.pressed=true
		yard.board._unhandled_input(event)

	func button(key:String)->bool:
		if not check(yard.board.controls.has(key),"Missing "+key):return false
		press(yard.board.controls[key].get_center())
		return true

	func check_valve(post:Dictionary):
		var g=yard.g
		var stock:int=g.water
		if not button("surge"):return
		check(g.water==stock,"No debit between waves")
		# Supply one target at the near pad. Freeze time between clicks.
		g.phase="wave"
		var cab:Dictionary=g._make_enemy(g.convoy.b,500)
		cab.distance=16.
		cab.x=post.x+.1
		cab.z=post.z
		button("surge")
		check(g.water==stock-1 and post.valve>0. and yard.note.contains(yard.unit()),"Meter and receipt use the local reserve")
		button("surge")
		check(g.water==stock-1,"Cooldown blocks repeat clicks")
		g.enemies.clear()
		g.phase="build"

	func visit(key:String,branch:int):
		crew=key
		var g=yard.g
		if not button(key) or not check(yard.chosen==key,"Select"):return
		var found:=false
		for pad in g.map.sites:
			var p:=Map.screen(pad)
			if not Rect2(60,130,1160,410).has_point(p) or not g.legal_site(pad,key):continue
			yard.cursor=p
			yard.update_survey()
			if key in g.TYPES:
				check(yard.rigs.ghost_type==key and yard.rigs._ghost_valid and is_instance_valid(yard.rigs.ghost),"Standard survey ghost")
			else:
				check(yard.rigs.trade==key and yard.rigs.approved and is_instance_valid(yard.rigs.stake),"Regional survey ghost")
			press(p)
			found=true
			break
		if not check(found and g.towers.size()==2 and g.towers.back().type==key,"Placement"):return
		var post:Dictionary=g.towers.back()
		var order:="alternate" if branch else "upgrade"
		await draw_cards()
		if key=="standpipe" and branch==0:check_valve(post)
		if not check(post.get("stage",0)==1,"Every issued crew opens on Issue"):return
		for next in range(2,7):
			var due:int=g.scrap-post.upgrade_cost
			var fork:=next==4
			check(("alternate" in yard.board.controls)==fork,"Choose Q or E only after III")
			yard.key(KEY_U if fork else KEY_E)
			check(post.stage==next-1,"An inactive key cannot buy a refit")
			if not button(order if fork else "upgrade"):return
			check(g.scrap==due and post.stage==next and post.branch==(branch if next>=4 else -1),"Charge once on correct branch")
			button(order if fork else "upgrade")
			check(g.scrap==due and post.stage==next,"Stale pointer cannot purchase twice")
			await draw_cards()
		check(not yard.board.controls.has("upgrade") and not yard.board.controls.has("alternate"),"Refit ends at five upgrades")
		var refund:int=g.scrap+post.refund
		if not button("sell"):return
		await draw_cards()
		check(g.towers.size()==1 and g.scrap==refund and yard.selected<0,"Return to roster")
		completed+=1

	func run():
		yard=get_tree()
		var link:=Station.new(false)
		yard.root.add_child(link)
		for i in 3:await yard.process_frame
		var b:=link.records
		for id in Station.Book.IDS:b.results[id]={"Standard":Vector2i(2,10)}
		b.learn(Station.Book.Fields.CARDS.keys())
		for stop in range(4,8):
			for team in ORDERS:
				if not b.assign(stop,team):
					yard.quit(1)
					return
				link.desk.stop=stop
				link.begin()
				for j in 4:await yard.process_frame
				if link.panel:link.panel.dismiss()
				yard.g.scrap=20000
				await draw_cards()
				for job in team:
					for side in 2:await visit(job,side)
				link.home()
				for i in 4:await yard.process_frame
		print("District crew controls: ",completed," forks, ",count," checks, ",failed," failed")
		yard.quit(int(failed>0 or completed!=144))
