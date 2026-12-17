extends SceneTree
## Campaign review. Replay the paid opening and the same six-tick decisions
## twice. No enemies, weapons, credits, timings or equipment are injected.
func _initialize():
	var reel:=Reel.new()
	root.add_child.call_deferred(reel)
	reel.begin.call_deferred()

class Reel extends "res://test/ultra/film.gd".Director:
	const Gate=preload("res://test/season/gate.gd")
	const West=preload("res://test/frontier/line/modes_runs.gd")
	const Pressure=preload("res://test/frontier/line/pressure.gd")
	var subject:=""
	var order:=[]
	var ranks:=[]
	var clock:=0
	var middle:=0
	var stills:={}
	var last:=0
	var driver
	var selected:={}
	var catches:=[]
	var current:={}

	func lineup(book)->bool:
		for i in at:book.results[Book.IDS[i]]={Book.CAMPAIGN:Vector2i(1,10)}
		book.teach(site)
		return not east or book.assign(at,ranks)

	func issue():
		if not east:return West.issue(at,0)
		var book:=Book.new(false)
		if not lineup(book):return null
		var g=Gate._file(site,"register").make(Book.Shifts.mode(at,0))
		if not Station.Commission.issue(g,book,at):return null
		Book.Shifts.apply(g,at,0)
		Station.Commission.open_ground(g)
		return g

	func employ(g):
		if not east:return West.pilot(g,at)
		if order.is_empty() or g.towers:return null
		if not g.build(g.map.sites[order[0][0]],order[0][1]):return null
		var paid:=Gate.new()
		paid.plan=order.slice(1)
		return paid

	func named(g):
		if g.wave==1:return g.enemies.front() if g.enemies else {}
		for e in g.enemies:
			if g.wave==middle and e.get("foreman",false):return e
			if g.wave==last and Gate.closing(site,e):return e
		return {}

	func contact(ev,g,local_tick:int):
		if ev.kind!="shot" or not subject or ev.type!=subject:return
		var points:=0.
		for t in g.towers:
			if t.id==ev.tower_id:
				# Prefer contact with a real queue or an actual shot on
				# arrival rather than a swing past an empty lane.
				var rating:float=t.pushes.size() if subject=="ball" else clampf(1.-t.landing_age,0.,1.)*3.
				points=rating*100.+t.stage*2+mini(g.enemies.size(),12)
				break
		var x:float=(ev.x+ev.tx)/2.
		var z:float=(ev.z+ev.tz)/2.
		catches.append({"post":ev.tower_id,"cab":ev.target_id,"wave":g.wave,"at":local_tick,
			"score":points,"x":x,"z":z})

	func measure()->bool:
		var g=issue()
		if not g:return false
		var buyer=employ(g)
		if not buyer:return false
		var meter:=Pressure.new()
		last=g.waves.size()
		for i in last:
			if g.waves[i].has("foreman") and (not middle or absi(2*i+2-last)<absi(2*middle-last)):middle=i+1
		if not middle:return false
		var ledger:=[]
		var high:=-INF
		sheet={"spans":[0],"reserve":[],"scrap":[]}
		while g.phase=="build" and ledger.size()<last:
			var w:int=g.wave
			var left:int=g.water
			var initial:=clock
			var flow:=[]
			var passing:=0
			var best:=-INF
			var busy:=0
			var mark:=-1
			meter.start(g)
			buyer.prepare(g,not east)
			if not g.start_wave():return false
			for j in 2400:
				if g.phase!="wave":break
				if east:buyer.act(g,j)
				else:buyer.call("act",g,true,j)
				meter.sample(g)
				g.step(.1)
				clock+=6
				var volume:int=g.enemies.size()
				for ev in g.events:
					if ev.kind in ["leak","cutoff"]:meter.gate(ev)
					if ev.kind in ["shot","impact","act","shunt"]:volume+=1
					contact(ev,g,clock)
				g.events.clear()
				flow.append(volume)
				passing+=volume
				if j>=600:passing-=flow[j-600]
				if j>=599 and g.phase=="wave" and passing>busy:
					mark=clock-3600
					busy=passing
				if w not in [1,middle,last] or g.phase!="wave":continue
				var cab:Dictionary=named(g)
				if not cab:continue
				var value:float=-absf(cab.age-(6. if w==1 else 9.))+.26*mini(g.enemies.size(),12)
				if value>best:
					best=value
					stills[str(w)]=clock
			if g.phase=="wave" or east and buyer.failure:return false
			meter.finish(g)
			var p:Dictionary=meter.rows.back()
			var risk:float=p.reach+3*(left-g.water)+1.5*p.peak+15.*(1.-float(p.idle)/flow.size())
			var row:={"wave":w,"name":p.name,"seconds":flow.size()/10.,"loss":left-g.water,"peak":p.peak,
				"reach":p.reach,"risk":risk,"eligible":mark>=0,"reserve":g.water,"scrap":g.scrap}
			ledger.append(row)
			print("Watch ",site," W",w," at ",clock," ticks, reserve ",g.water," scrap ",g.scrap," sales ",g.ledger.sales)
			if risk>=high and mark>=0:
				high=risk
				selected={"wave":w,"start":mark,"name":p.name}
			for entry in catches:
				if entry.at-180<initial or entry.at+306>=clock:continue
				if entry.score>current.get("score",-1.):current=entry
			catches.clear()
			sheet.spans.append(clock)
			sheet.reserve.append(g.water)
			sheet.scrap.append(g.scrap)
		if g.phase!="won" or g.repairs or g.spell_casts or g.ledger.sales or stills.size()!=3 or selected.is_empty():return false
		if east and not current:return false
		plan={"site":site,"sha":OS.get_environment("GITHUB_SHA"),"subject":subject,"kit":g.tower_types(),
			"orders":order,"ledger":ledger,"peak":selected,"sheet":sheet,"focus":current,"photos":stills,
			"snapshot":[1,middle,last],"engine":Engine.get_version_info().string}
		var out:=FileAccess.open(folder.path_join("Plan.json"),FileAccess.WRITE)
		if not out:return false
		out.store_string(JSON.stringify(plan,"  ")+"\n")
		out.close()
		print("Measured ",site," W",selected.wave," reserve ",g.water," ",stills," ",current)
		return true

	func begin():
		tree=get_tree()
		var args:=OS.get_cmdline_user_args()
		if args.size()!=2:return fail("Expected output directory and take")
		folder=args[0]
		shot=args[1]
		site=OS.get_environment("STOP")
		at=Book.IDS.find(site)
		east=site in Gate.SITES
		if not east and site!="salt":return fail("Unsupported stop")
		if shot=="Measure":
			subject=OS.get_environment("SUBJECT")
			if east:
				var data=JSON.parse_string(OS.get_environment("ORDERS"))
				if not data is Dictionary or data.get("site",site)!=site or subject not in ["ball","ferry_hand"]:return fail("Wrong order")
				ranks=data.kit
				if subject not in ranks or ranks.size()!=6:return fail("Wrong roster")
				for step in data.schedule:
					var duty=step[1] if step[1] is String else int(step[1])
					if (duty not in ranks if duty is String else duty not in [0,1]) or step[0]<0:return fail("Bad purchase")
					order.append([int(step[0]),duty])
			if not measure():return fail("No winning order, eligible minute or target")
			tree.quit()
			return
		plan=JSON.parse_string(FileAccess.get_file_as_string(folder.path_join("Plan.json")))
		if plan.sha!=OS.get_environment("GITHUB_SHA") or plan.site!=site:return fail("Different source")
		ranks=plan.kit
		for step in plan.orders:order.append([int(step[0]),step[1] if step[1] is String else int(step[1])])
		sheet=plan.sheet
		current=plan.focus
		subject=plan.subject
		middle=int(plan.snapshot[1])
		last=int(plan.snapshot[2])
		await dispatch()

	func dispatch():
		var display:Window=tree.root
		display.unfocusable=true
		if display.size!=SIZE:
			display.mode=Window.MODE_WINDOWED
			display.borderless=true
			display.current_screen=int(OS.get_environment("SCREEN"))
			display.size=SIZE
			await tree.process_frame
		if display.size!=SIZE:return fail("Expected 1920 x 1080")
		display.content_scale_size=Vector2i(1280,720)
		station=Station.new(false)
		display.add_child(station)
		station.set_process(false)
		for i in 3:await tree.process_frame
		if not lineup(station.records):return fail("Illegal loadout")
		station.desk.selected_stop(at)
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
			if not app:return fail("No western controller")
			app.set_process(false)
			app.set_process_input(false)
			app.quality.configure(1,false)
			app._apply_graphics()
			game=app.game
			board=app.overlay
			lens=app.surveyor
		if game.line_contract!=0 or game.map.id!=site or game.tower_types()!=ranks:return fail("Wrong campaign")
		app.cursor=Vector2(-999,-999)
		board.set_process(false)
		driver=employ(game)
		if not driver:return fail("Could not hire first crew")
		if shot=="Photos":await still()
		elif shot in ["Play","Focus"]:await action()
		else:return fail("Wrong take")

	func cue()->bool:
		if game.phase=="build":
			if now!=int(sheet.spans[game.wave-1]):return false
			if game.wave>1:
				var k:int=game.wave-2
				if game.water!=int(sheet.reserve[k]) or game.scrap!=int(sheet.scrap[k]):
					problem="Receipt differs on W%d"%(k+1)
					return false
			driver.prepare(game,not east)
			# Launch through the same dispatcher as a player. In particular
			# the eastern lobby picks up the first crew before the order buys
			# it, and the launch command puts down its placement overlay.
			if east:
				app.key(KEY_SPACE)
				if app.chosen or app.selected!=-1:
					problem="Placement cursor survived launch"
					return false
			else:app.action("launch")
			tick=0
		if game.phase!="wave":return false
		if tick%6==0:
			if east:driver.act(game,tick/6)
			else:driver.call("act",game,true,tick/6)
		if east:problem=driver.failure
		return not problem

	func centre()->Vector2:
		if shot=="Focus":return Vector2(current.x,current.z)
		var e:Dictionary=named(game)
		return game._point(e)*.84 if e else super.centre()

	func still():
		for i in SHOTS.size():
			var wave:=int(plan.snapshot[i])
			var goal:=int(plan.photos[str(wave)])
			if not advance(maxi(now,goal-144),false):return fail("Failed to seek photo")
			settle()
			if not advance(goal,true) or not named(game) or game.wave!=wave:return fail("Marked convoy missing")
			lock_view(centre())
			await tree.process_frame
			await RenderingServer.frame_post_draw
			var image:Image=tree.root.get_texture().get_image()
			if image.get_size()!=SIZE or image.save_png(folder.path_join(SHOTS[i]+".png"))!=OK:return fail("Native still")
			proof[SHOTS[i]]={"wave":wave,"tick":goal,"reserve":game.water,"traffic":game.enemies.size()}
		finish()

	func action():
		if Engine.get_write_movie_path().is_empty():return fail("Enable movie writer")
		var close:=shot=="Focus"
		var fps:=20 if close else 12
		var zoom:=2.35 if close else ZOOM
		var first:=int(current.at)-180 if close else int(plan.peak.start)
		var end:=first+(480 if close else 3600)
		var mixer=app.audio if east else app.sound
		mixer.mute(true)
		if not advance(maxi(0,first-144),false):return fail("Lost before take")
		settle()
		if not advance(first,true):return fail("No moving lead-in")
		mixer.mute(false)
		# Keep the original 35-degree tilt. Only the detail camera changes zoom.
		focus=centre()
		lens.goto(focus,zoom)
		for j in 14:lens.advance(.15)
		app.rigs.set_view(lens.zoom,lens.offset)
		app.rigs.render_target_update_mode=SubViewport.UPDATE_WHEN_VISIBLE
		board.snap_counters()
		board.queue_redraw()
		proof.start=first
		proof.wave=game.wave
		proof.zoom=lens.zoom
		if game.wave!=int(current.wave if close else plan.peak.wave):return fail("Unexpected first wave")
		var taps:=0
		var hits:=0
		while now<end:
			focus=focus.lerp(centre(),1.-exp(-1.7/fps))
			lens.goto(focus,zoom)
			if not advance(now+60/fps,true) or game.wave!=proof.wave or game.phase!="wave":return fail("Brief clip")
			if close:
				for post in game.towers:
					if post.id==int(current.post):
						if post.type!=subject:return fail("Wrong crew")
						if not frames:taps=post.shots
						hits=post.shots-taps
			await tree.process_frame
			frames+=1
		if close and hits<1:return fail("No release on camera")
		if close:proof.releases=hits
		proof.ticks=now-first
		proof.frames=frames
		proof.fps=fps
		finish()
