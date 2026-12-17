extends SceneTree
## The same controls, terminal traffic tick, receipt and handover used live.
## Shorten the run by marking the last wave's queue as already dispatched.
func _initialize():
	var walk:=Probe.new()
	root.add_child(walk)
	walk.call_deferred("run")

class Probe extends Node:
	const Book=preload("res://src/regional/line/book.gd")
	const Station=preload("res://src/regional/line/station.gd")
	const Trial=preload("res://src/regional/line/ultra.gd")
	const Wave=preload("res://src/wave_start.gd")
	var checks:=0
	var failed:=0
	var shots:=""
	var station:=Station.new(false)

	func check(ok:bool,label:String):
		checks+=1
		if not ok:
			push_error(label)
			failed+=1

	func key(code:int):
		var event:=InputEventKey.new()
		event.keycode=code
		event.pressed=true
		station.desk._input(event)

	func pause_for(n:=3):
		for j in n:await get_tree().process_frame

	func still(id:String):
		if shots.is_empty():return
		await RenderingServer.frame_post_draw
		var image:=get_tree().root.get_texture().get_image()
		check(image.get_size()==Vector2i(1920,1080) and image.save_png(shots.path_join(id+".png"))==OK,"Save "+id)

	func run():
		var args:=OS.get_cmdline_user_args()
		var tree:=get_tree()
		if args and args[0].is_absolute_path():
			shots=args[0]
			DirAccess.make_dir_recursive_absolute(shots)
			tree.root.size=Vector2i(1920,1080)
		tree.root.add_child(station)
		await pause_for(4)
		var r:=station.records
		var d:=station.desk
		key(KEY_U)
		check(not d.ultra and not "ultra" in d.controls,"No early contract")
		for id in Book.IDS:
			r.results[id]={Book.CAMPAIGN:Vector2i(2,14)}
			r.lessons[id]=true
		var earned:=r.earned()
		d.selected_stop(15)
		d.show_map()
		await pause_for()
		check(d.controls.has("ultra"),"Final clear opens the board")
		await still("01-Route")
		key(KEY_U)
		await pause_for()
		check(d.contract()==3 and d.controls.has("roster") and not d.sheet.visible,"Ultra route page")
		for section in 4:
			d._open("set"+str(section))
			await pause_for(2)
			check(d.stop==section*4,"Set tab")
			for i in 4:check(d.controls.has("stop"+str(d.stop+i)),"Four stops per set")
		key(KEY_4)
		await pause_for(2)
		await still("02-Preview")
		for site in [0,15]:
			d.selected_stop(site)
			key(KEY_R)
			await pause_for(2)
			check(station.panel.ultra and station.panel.order.size()==6,"Choose six")
			station.panel._pick(0)
			station.panel._choose("nest")
			station.panel._activate("confirm")
			await pause_for()
			check(d.ultra and r.ultra_loadout(site)[0]=="nest","Roster stays separate")
			var ordered:=r.ultra_loadout(site)
			key(KEY_ENTER)
			for leg in 3:
				await pause_for(8)
				if station.current!=site:
					push_error("Failed to mount %d, leg %d"%[site,leg])
					tree.quit(1)
					return
				var east:bool=station.district
				var g=tree.g if east else station.active.game
				print("Ultra test | ",site+1," ",leg+1," | ",g.map.title)
				check(g.map.id==Book.IDS[site] and g.line_contract==3 and g.map.equipment.ultra_leg==leg,"Correct encounter")
				check(g.wave==1 and g.waves.size()==4 and g.water==20 and g.towers.is_empty() and g.scrap==Trial.SPEND[leg],"Fresh site")
				check(g.loadout==ordered,"Same six")
				check(not g.challenge and not g.overtime and not g.keep_going(),"Exclusive mode")
				var retry:=Wave.new()
				retry.take(g,0.)
				check(not retry.wave,"No wave replay")
				if site==15 and leg==0:await still("03-Opening")
				if site==15 and leg==2:
					# Give the receipt an actual best crew and real salvage.
					for slot in [0,1]:check(g.build(g.map.sites[slot],"nest"),"Deploy both approaches")
					check(g.start_wave(),"Launch full opening escort")
					for tick in 18000:
						if g.phase!="wave":break
						g.step(g.TICK)
					check(g.phase=="build" and g.run_summary().best.get("type")=="nest","Real result crew")
				g.water=10+leg
				g.wave=4
				check(g.start_wave(),"Launch terminal wave")
				g._cursor=g.dispatch().formation.length()
				if east:tree.tick(g.TICK)
				else:
					g.step(g.TICK)
					station.active._close_shift()
				await pause_for(3)
				var page=tree.board if east else station.active.overlay
				check(g.phase=="won" and r.ultra_leg(site)==(leg+1)%3,"Save receipt")
				check(not page.controls.has("keep_going") and not page.controls.has("restart") and not page.controls.has("retry_wave"),"No replay or overtime")
				check(page.controls.has("next_stop")==bool(leg<2),"Next encounter")
				station.report(g)
				check(r.ultra_leg(site)==(leg+1)%3 and earned==r.earned(),"No repeated progress or currency")
				if site==15 and leg==2:await still("05-Seal")
				var button:="next_stop" if leg==1 else "route"
				if east:tree.menu_action(button)
				else:station.active.action(button)
				if leg==1:continue
				await pause_for(6)
				check(d.visible and d.ultra and d.stop==site,"Return to contract desk")
				if leg==0:
					key(KEY_R)
					check(not station.panel and not d.controls.has("roster"),"Roster locked")
					if site==15:await still("04-Checkpoint")
					key(KEY_ENTER)
			check(r.ultra_best(site)==33,"Total reserve")
			# A replay failure must invalidate the checkpoint and suppress
			# the global wave retry. Earlier seals and stamps survive.
			check(r.ultra_assign(site,ordered) and r.ultra_bank(site,0,ordered,13),"Issue second encounter")
			key(KEY_ENTER)
			await pause_for(8)
			var live=tree.g if station.district else station.active.game
			check(live.map.equipment.ultra_leg==1 and live.start_wave(),"Replay second encounter")
			live.water=0
			if station.district:tree.tick(live.TICK)
			else:
				live.step(live.TICK)
				station.active._close_shift()
			await pause_for()
			check(r.ultra_leg(site)==0 and r.ultra_best(site)==33 and r.earned()==earned,"Failure preserves past seal only")
			var receipt=tree.board if station.district else station.active.overlay
			check(receipt.controls.has("route") and not receipt.controls.has("next_stop") and not receipt.controls.has("retry_wave"),"Loss returns to desk")
			if station.district:
				tree.key(KEY_Y)
				tree.menu_action("route")
			else:
				station.active.action("retry_wave")
				station.active.action("route")
			check(live.phase=="lost","Wave retry blocked")
			await pause_for(5)
			check(d.visible and d.ultra and "roster" in d.controls,"Choose a new roster after loss")
		key(KEY_ESCAPE)
		await pause_for(2)
		check(not d.ultra and d.sheet.visible and d.contract()==0,"Back to normal route")
		station.queue_free()
		await pause_for(2)
		print("Ultra route | %d checks | %d failed"%[checks,failed])
		tree.quit(int(failed>0))
