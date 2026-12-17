extends SceneTree
## Capture an unmodified section of the campaign order centred on a siege post.
const Film=preload("res://test/season/live_field.gd")
func _initialize():
	var reel:=Reel.new()
	root.add_child.call_deferred(reel)
	reel.record.call_deferred()

class Reel extends Film.Director:
	const JOB:={"draw":"ball","ferry":"ferry_hand"}
	const FRAMES:=108
	const RATE:=12
	var crew:String
	var goal:Vector2

	func find_shot()->bool:
		var g=Gate.issue(site)
		var order:=Gate.new()
		order.plan=Gate.order(g,"good")
		var at:=0
		var best:=-1.
		while g.phase=="build":
			var turn:int=g.wave
			spans[turn]=at
			order.prepare(g,false)
			if not g.start_wave():return false
			var post:={}
			for t in g.towers:
				if t.type==crew:post=t
			var actions:=[]
			var shifts:=[]

			for i in 2200:
				if g.phase!="wave":break
				order.act(g,i)
				var before:int=post.get("shots",0)
				var move:float=post.get("haul",0.)
				g.step(.1)
				if post:
					if post.shots>before:actions.append(at)
					if move<=0. and post.get("haul",0.)>0.:shifts.append(at)
				g.events.clear()
				at+=6
			if order.failure or g.phase=="wave":return false
			if not post or not actions:continue
			for pos in shifts+actions:
				var first:int=pos-96
				var end:int=first+FRAMES*5
				if first<spans[turn]+144 or end>at-24:continue
				var points:=0.
				for shot_at in actions:
					if first+60<shot_at and shot_at<end-25:points+=1.
				if not points:continue
				for crossing in shifts:
					if first+24<crossing and crossing<end-150:points+=3.
				if best>=points:continue
				best=points
				goal=Vector2(post.x,post.z)
				wave=turn
				start=first
			if best>=4.:break
		return best>0.

	func record():
		tree=get_tree()
		site=OS.get_cmdline_user_args()[0]
		crew=JOB[site]
		if not find_shot():return fail("No qualifying action")
		print("POST ",site," W",wave," ",(start-spans[wave])/60.,"s ",goal)
		if DisplayServer.get_name()=="headless":
			tree.quit()
			return
		var window:Window=tree.root
		if window.size!=Vector2i(1920,1080):return fail("Expected native 1080p")
		window.unfocusable=true
		window.content_scale_size=Vector2i(1280,720)
		tree.set_script(Gate._file(site,"play"))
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
		if not advance_to(start-144) or not play(144):return fail("Lost live campaign")
		tree.goto(goal,2.65)
		tree.rigs.render_target_update_mode=SubViewport.UPDATE_WHEN_VISIBLE
		tree.board.snap_counters()
		tree.board.queue_redraw()
		tree.audio.mute(false)
		var shots:=-1
		var post:={}
		for t in game.towers:
			if t.type==crew:post=t
		if not post:return fail("Missing crew")
		shots=post.shots
		for i in FRAMES:
			if not play(5) or game.wave!=wave or game.phase!="wave":return fail("Cut outside wave")
			await tree.process_frame
		if post.shots==shots:return fail("No live releases")
		print("REEL ",crew," W",wave," releases ",post.shots-shots," ",tree.lens.zoom)
		tree.quit()
