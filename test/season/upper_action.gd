extends SceneTree
## Replay an actual legal order to a six-second close pass. No staged
## targets, equipment, damage, resources, clock changes or scripted motion.
const Film=preload("res://test/season/live_field.gd")
func _initialize():
	var director:=CameraCar.new()
	root.add_child.call_deferred(director)
	director.record.call_deferred()

class CameraCar extends Film.Director:
	const DISTRICT:={"bore":"gallery","clearing":"gallery","cornice":"gallery","manifold":"taps","mainhead":"taps"}
	const SCALE:={"bore":2.75,"clearing":2.56,"cornice":2.45,"manifold":2.72,"mainhead":2.10}
	const RATE:=12
	const FRAMES:=72
	const STEP:=60/RATE
	var key:String
	var style:String
	var subject:int
	var goal:Vector2
	var action_at:int
	var merit:=-1.
	var anchor:Vector2

	func select_action(g,id:int,at:int,where:Vector2,score:float,lead_ticks:int=144):
		if score<=merit or at-spans[g.wave]<lead_ticks+146:return
		merit=score
		wave=g.wave
		goal=where
		subject=id
		start=at-lead_ticks
		action_at=at

	func purchases(g)->Array:
		# Leave the west approach to one Ratchet, put a Gun nest on the
		# east and defer upgrades. A hook on the west would cut the hose.
		if key=="manifold" and style=="weak":return [[1,"nest"]]
		return Gate.order(g,style)

	func choose()->bool:
		var g=Gate.issue(site,style)
		if not g:return false
		var watch:=Gate.new()
		watch.plan=purchases(g)
		var at:=0
		while g.phase=="build":
			var n:int=g.wave
			spans[n]=at
			watch.prepare(g,false)
			if not g.start_wave():return false
			var prev:={}
			for i in 2400:
				if g.phase!="wave":break
				watch.act(g,i)
				g.step(.1)
				at+=6
				if key=="bore" and n>2:
					for t in g.towers:
						if t.type!=key or t.since_shot>=.10:continue
						var hits:int=t.shafts[0].size()+t.shafts[1].size()
						if hits<2:continue
						var extent:=0.
						for row in t.shafts:
							if row:extent=maxf(extent,row.back())
						var point:=Vector2(t.x,t.z)+Vector2.from_angle(t.angle)*extent*.49
						select_action(g,t.id,at,point,float(hits)*2.+.24*t.stage,60)
				else:
					for e in g.enemies:
						if e.get("machine",e.type)!=key:continue
						var point:Vector2=g.map.anchor(e)
						var value:=0.
						match key:
							"manifold":value=e.link
							"clearing":value=e.get("banking",0.)
							"cornice":value=3-e.fences
							"mainhead":value=e.stage
						if value>prev.get(e.id,0.):
							if key in ["mainhead","cornice"]:select_action(g,e.id,at,point,3.-value,120)
							elif key=="clearing":select_action(g,e.id,at,point,value,180)
							else:select_action(g,e.id,at,point,value,198)
						prev[e.id]=value
				g.events.clear()
			if watch.failure or g.phase=="wave":return false
			if merit>0. and wave==n and start+STEP*FRAMES>=at-6:merit=-1.
			if n%5==0 or merit>0.:print("Attempt ",style," ",key," W",n," score ",merit)
			if merit>0. and (key=="cornice" or key=="mainhead" or merit>=.995 and key!="bore" or merit>=4.4):break
		return merit>0.

	func target()->Vector2:
		if key=="bore":return goal
		for e in game.enemies:
			if e.id!=subject:continue
			var point:Vector2=game.map.anchor(e)
			if key=="mainhead":point=point.lerp((e.pins[0]+e.pins[3-e.stage])*.5,.56)
			return point+Vector2.from_angle(e.angle)*.76
		return anchor

	func record():
		tree=get_tree()
		var args:=OS.get_cmdline_user_args()
		if args.is_empty() or not DISTRICT.has(args[0]):return fail("Choose a registered return-line action")
		key=args[0]
		site=DISTRICT[key]
		style=args[1] if args.size()>1 else ("a" if key=="cornice" else "good")
		var orders:=[style] if args.size()>1 else [style,"b","a" if style=="good" else "good","weak"]
		if key=="manifold" and args.size()==1:orders=["weak"]
		var found:=false
		for mode in orders:
			style=mode
			spans.clear()
			merit=-1.
			if choose():
				found=true
				break
		if not found:return fail("No qualifying live event on "+site+" "+style+" "+key)
		print("ACTION ",key," ",site," ",style," W",wave," start ",(start-spans[wave])/60.," s, event ",(action_at-start)/60.," s at ",goal," score ",merit)
		if DisplayServer.get_name()=="headless":
			tree.quit()
			return
		var window:Window=tree.root
		if window.size!=Vector2i(1920,1080):return fail("Expected 1920 x 1080")
		window.unfocusable=true
		window.content_scale_size=Vector2i(1280,720)
		tree.set_script(Gate._file(site,"play"))
		tree.field_order=style
		tree.preset=2
		tree.prefs.auto_graphics=false
		tree.tilt=0
		tree.fade_hud=false
		tree._boot()
		tree.live=false
		tree.audio.set_levels(tree.prefs.music,tree.prefs.effects)
		tree.audio.mute(true)
		tree.cursor=Vector2(-999,-999)
		tree.board.set_process(false)
		await tree.process_frame
		new_shift()
		pilot.plan=purchases(game)
		if not advance_to(start-144) or not play(144):return fail("Lost live campaign")
		anchor=goal
		anchor=target()
		tree.goto(anchor,SCALE[key])
		tree.rigs.render_target_update_mode=SubViewport.UPDATE_WHEN_VISIBLE
		tree.board.snap_counters()
		tree.board.queue_redraw()
		tree.audio.mute(false)
		var motion:=0.
		for i in FRAMES:
			anchor=anchor.lerp(target(),.29)
			tree.lens.goto(anchor,SCALE[key])
			if not play(STEP) or game.wave!=wave or game.phase!="wave":return fail("Cut outside wave")
			for t in game.towers:
				if key=="bore" and t.id==subject and t.since_shot<.11:motion=maxf(motion,t.shafts[0].size()+t.shafts[1].size())
			for e in game.enemies:
				if e.id!=subject:continue
				match key:
					"manifold":motion=maxf(motion,e.link)
					"clearing":motion=maxf(motion,e.get("banking",0.))
					"cornice":motion=maxf(motion,3-e.fences)
					"mainhead":motion=maxf(motion,e.stage)
			await tree.process_frame
		if motion<=0.:return fail("No live trigger in clip")
		print("ACTION COMPLETE ",key," ",style," wave ",wave," movement ",motion," zoom ",tree.lens.zoom)
		tree.quit()
