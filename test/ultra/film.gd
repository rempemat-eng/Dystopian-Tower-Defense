extends SceneTree
## Detached capture driver. Let the actual station install the eastern scene
## script or western controller. No profile, game constants or units are edited.
func _initialize():
	var director:=Director.new()
	root.add_child.call_deferred(director)
	director.record.call_deferred()

class Director extends Node:
	const Runs=preload("res://test/ultra/runs.gd")
	const Entry=Runs.Entry
	const Book=Entry.Book
	const Station=preload("res://src/regional/line/station.gd")
	const SIZE:=Vector2i(1920,1080)
	const SHOTS:=["Opening","Midpoint","Final"]
	const ZOOM:=1.65
	var tree
	var station
	var app
	var board
	var lens
	var game
	var pilot
	var east:bool
	var folder:String
	var site:String
	var plan:Dictionary
	var leg:int
	var at:int
	var sheet:Dictionary
	var shot:String
	var movie:bool
	var now:=0
	var tick:=0
	var frames:=0
	var focus:=Vector2.ZERO
	var proof:={}
	var problem:=""

	func fail(reason:String):
		push_error(site+" "+shot+" "+reason+" "+problem)
		tree.quit(1)

	func record():
		tree=get_tree()
		var args:=OS.get_cmdline_user_args()
		if args.size()!=2:return fail("Use OUT Opening|Midpoint|Final|Play")
		folder=args[0]
		shot=args[1]
		movie=shot=="Play"
		plan=JSON.parse_string(FileAccess.get_file_as_string(folder.path_join("Plan.json")))
		if not plan or (not movie and shot not in SHOTS):return fail("Missing plan or shot")
		site=plan.site
		at=Book.IDS.find(site)
		east=at>=4
		leg=int(plan.peak.leg)-1 if movie else SHOTS.find(shot)
		sheet=plan.legs[leg]
		proof={"site":site,"commit":plan.commit,"leg":leg+1,"shot":shot,"engine":Engine.get_version_info().string}
		print("Ultra camera ",site," ",shot," E",leg+1)
		var display:Window=tree.root
		if display.size!=SIZE:
			display.mode=Window.MODE_WINDOWED
			display.borderless=true
			display.current_screen=int(OS.get_environment("SCREEN"))
			display.size=SIZE
			await tree.process_frame
		if display.size!=SIZE:return fail("Expected 1920 x 1080, got "+str(display.size))
		display.unfocusable=true
		display.content_scale_size=Vector2i(1280,720)
		station=Station.new(false)
		display.add_child(station)
		station.set_process(false)
		for i in 3:await tree.process_frame
		var r=station.records
		r.results=Entry.signed_book().results
		r.teach(site)
		# Use the earned checkpoint, including the signed kit and carried
		# reserve from the strict 1× run. It gives no in-wave resources.
		if r.ultra_loadout(at)!=plan.kit:return fail("Roster changed")
		for i in leg:
			if not r.ultra_bank(at,i,plan.kit,int(plan.legs[i].held.back())):return fail("Invalid checkpoint")
		station.desk.selected_stop(at)
		station.desk._set_contract(3)
		station.desk.issue()
		for i in 12:
			await tree.process_frame
			if station.active or station.district:break
		if east:
			if not station.district:return fail("No yard")
			app=tree
			app.live=false
			app.quality.configure(1,false)
			app._apply_preset()
			app.audio.set_levels(app.prefs.music,app.prefs.effects)
			game=app.g
			board=app.board
			lens=app.lens
		else:
			app=station.active
			if not app:return fail("No campaign")
			app.set_process(false)
			app.set_process_input(false)
			app.quality.configure(1,false)
			app._apply_graphics()
			game=app.game
			board=app.overlay
			lens=app.surveyor
		if game.line_contract!=3 or game.map.id!=site or game.tower_types()!=plan.kit or game.map.equipment.ultra_leg!=leg:return fail("Wrong dispatch")
		if game.water!=20 or game.scrap!=Runs.Ultra.SPEND[leg] or game.towers:return fail("Wrong opening funds")
		app.cursor=Vector2(-999,-999)
		board.set_process(false)
		pilot=Runs.Buyer.new()
		pilot.plan=Runs.order(game,at)
		if movie:await shoot()
		else:await photo()

	func cue()->bool:
		if game.phase=="build":
			if now!=int(sheet.spans[game.wave-1]):
				problem="Wave clock drift on W%d at %d"%[game.wave,now]
				return false
			if game.wave>1:
				var k:int=game.wave-2
				if game.water!=int(sheet.held[k]) or game.scrap!=int(sheet.scrap[k]):
					problem="W%d receipt mismatch, %d reserve and %d scrap"%[k+1,game.water,game.scrap]
					return false
			pilot.prepare(game,false)
			if east:app.key(KEY_SPACE)
			else:app.action("launch")
			tick=0
		if game.phase!="wave":return false
		if tick%6==0:pilot.act(game,tick/6)
		problem=pilot.failure
		return problem.is_empty()

	# Stop exactly on each order, wave boundary or requested movie frame.
	# One movie frame consumes five fixed simulation ticks. Every sixth
	# simulation tick the paid order has another chance to buy or salvage.
	func advance(until:int,visible:bool)->bool:
		while now<until:
			if not cue():return false
			var n:=mini(mini(until-now,6-tick%6),int(sheet.spans[game.wave])-now)
			if n<1:
				problem="Expected wave end at tick %d"%now
				return false
			if visible:
				if east:app.live=true
				app._process(n/60.)
				if east:app.live=false
			else:
				game.step(n/60.)
				game.events.clear()
				if east:app.elapsed+=n/60.
				else:app.clock+=n/60.
			tick+=n
			now+=n
		return true

	func centre()->Vector2:
		if not game.enemies:return focus
		var point:=Vector2.ZERO
		var hero:=Vector2.ZERO
		var strong:=false
		for e in game.enemies:
			var p:=Vector2(e.x,e.z)
			point+=p
			if e.type in ["boss","press","shop","boiler"] or e.get("foreman",false):
				hero=p
				strong=true
		point/=game.enemies.size()
		return point.lerp(hero,.80)*.95 if strong else point*.84

	func lock_view(point:Vector2):
		focus=point
		lens.goto(focus,ZOOM)
		for i in 14:lens.advance(.15)
		app.rigs.set_view(lens.zoom,lens.offset)
		if not east:
			app.navigation.refresh()
			app.ground.queue_redraw()
		else:app.air.queue_redraw()
		app.rigs.render_target_update_mode=SubViewport.UPDATE_WHEN_VISIBLE
		board.snap_counters()
		board.queue_redraw()

	func settle():
		var t:float=app.elapsed if east else app.clock
		app.rigs.sync(game,t-.42)
		app.rigs.sync(game,t)

	func photo():
		var wave:=int(plan.snapshots[leg])
		var start:=int(sheet.spans[wave-1])
		var stop:=int(sheet.spans[wave])
		# Lead with a real group, show the locked dial under pressure,
		# and end on the local machine while the escort is still on screen.
		var target:=start+int((stop-start)*(.34 if leg==0 else .53))
		if leg==2:
			if not advance(start,false):return fail("Seek finale")
			var found:=false
			while now<stop-60:
				if not advance(now+6,false):return fail("Find machine")
				for cab in game.enemies:
					if cab.type in ["boss","press","shop","boiler"] and (at<8 or Runs.Gate.closing(site,cab)):
						found=true
						break
				if found:break
			if not found:return fail("No local machine")
			target=mini(stop-30,now+384)
		if not advance(maxi(now,target-144),false):return fail("Seek still")
		settle()
		if not advance(target,true) or game.wave!=wave:return fail("Missed convoy")
		while game.enemies.size()<2 and now<stop-120 and leg<2:
			if not advance(now+6,true):return fail("Waiting for convoy")
		if game.enemies.is_empty():return fail("Empty still")
		if leg==2 and not game.enemies.any(func(c):return c.type in ["boss","press","shop","boiler"] and (at<8 or Runs.Gate.closing(site,c))):
			return fail("Machine gone")
		lock_view(centre())
		await tree.process_frame
		await RenderingServer.frame_post_draw
		var image:Image=tree.root.get_texture().get_image()
		if image.get_size()!=SIZE or image.save_png(folder.path_join(shot+".png"))!=OK:return fail("Native capture failed")
		proof.wave=wave
		proof.seconds=(now-start)/60.
		proof.traffic=game.enemies.size()
		finish()

	func shoot():
		if Engine.get_write_movie_path().is_empty():return fail("Movie writer disabled")
		var first:=int(plan.start)
		var span:=int(plan.frames)
		if first>0:
			var mixer=app.audio if east else app.sound
			mixer.mute(true)
			if not advance(maxi(0,first-144),false):return fail("Seek film")
			settle()
			if not advance(first,true):return fail("No live approach")
			mixer.mute(false)
		elif not cue():return fail("Opening")
		lock_view(centre() if game.enemies else game._point(game.towers.front()))
		proof.start=first
		proof.first_wave=game.wave
		for i in span:
			if i%60==0:print("Film ",site," ",i,"/",span," wave ",game.wave)
			focus=focus.lerp(centre(),1.-exp(-1.7/12.))
			lens.goto(focus,ZOOM)
			if not advance(now+5,true):return fail("Short take")
			await tree.process_frame
			frames+=1
		if frames!=span or now!=first+5*span:return fail("Wrong length")
		proof.last_wave=game.wave
		proof.ticks=now-first
		proof.frames=frames
		finish()

	func finish():
		proof.reserve=game.water
		proof.scrap=game.scrap
		proof.kit=game.tower_types()
		var saved:=FileAccess.open(folder.path_join(shot+".json"),FileAccess.WRITE)
		if not saved:return fail("Receipt writer")
		saved.store_string(JSON.stringify(proof,"  ")+"\n")
		saved.close()
		print("Captured ",site," ",frames," ",shot," W",game.wave," ",now)
		tree.quit()
