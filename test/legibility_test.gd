extends SceneTree
## Exercises actual title, profile, controller handoff, live yard and ending panels.
## Supply an absolute output directory after -- to retain native review images.
func _initialize():
	var walk:=Probe.new()
	root.add_child(walk)
	walk.call_deferred("run")

class Probe extends Node:
	const Book=preload("res://src/regional/line/book.gd")
	const Profile=preload("res://src/profile.gd")
	const Face=preload("res://art/fonts/barlow-900.ttf")
	const Ink=preload("res://src/access/legibility.gd")
	const Last=preload("res://src/regional/line/taps_ending.gd")
	var checks:=0
	var failed:=0
	var shots:=""

	func check(ok:bool,label:String):
		checks+=1
		if not ok:
			push_error(label)
			failed+=1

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
		var path:="user://access-check-%d.json"%OS.get_process_id()
		if FileAccess.file_exists(path):
			tree.quit(1)
			return
		var title=preload("res://main.tscn").instantiate()
		# No campaign or checkpoints from this test are written to a real profile.
		title.profile_path=""
		tree.root.add_child(title)
		# Freeze the backdrop once rendered, preserving the real menu frame.
		title.title_scene.set_process(false)
		title.title_scene.view.render_target_update_mode=SubViewport.UPDATE_ONCE
		await pause_for(2)
		title.profile.path=path
		check(not title.prefs.shake and title.prefs.story_captions==0 and not title.prefs.text_size,"Safe defaults")
		title.action("settings")
		await pause_for()
		for key in ["keyboard","colorblind","shake","scale_up","text_size2","story_captions1","tag_mode2"]:
			check(title.overlay.controls.has(key),"Settings "+key)
		title._update_pref("shake")
		title.kick_age=0.
		title._camera(0.)
		check(title.layer.position.y==3. and title.ground.position==title.effects_layer.position,"Optional camera movement")
		title._update_pref("shake")
		title.kick_age=0.
		title._camera(.01)
		check(title.layer.position==Vector2.ZERO and title.ground.position==Vector2.ZERO and title.effects_layer.position==Vector2.ZERO,"Fixed camera")
		for key in ["colorblind","text_size2","story_captions1"]:title._update_pref(key)
		var saved=Profile.new(path).prefs
		check(saved.text_size==2 and saved.colorblind and saved.story_captions==1 and not saved.shake,"Persistent preferences")
		for i in 4:
			var first:float=Ink.PIGMENT[i].srgb_to_linear().get_luminance()+.05
			var second:float=Ink.stencil(i).srgb_to_linear().get_luminance()+.05
			var ratio:=maxf(first,second)/minf(first,second)
			print("Stencil ",i+1," | %.2f"%ratio)
			check(ratio>=4.5,"Stencil contrast "+str(i+1))
		check(Ink.fitted(Face,"Ready",15,220)==20 and Ink.fitted(Face,"Ready",15,20)==15,"Large text yields to the column")
		await pause_for()
		await still("Settings")
		title.action("resume")
		for plate in [preload("res://src/ending.gd"),Last]:
			for mode in 3:
				var page=plate.new()
				page.configure({"story_captions":mode,"text_size":2})
				page._process(9.)
				check(page.page==(0 if mode==1 else 1),"Pace of caption %d"%mode)
				page.free()
		title.show_ending()
		title.ending.set_process(false)
		title.ending._process(40.)
		check(title.ending.page==0,"First ending waits indefinitely")
		title.ending.advance()
		check(title.ending.page==1,"Manual turn advances one page")
		title.ending.show_credits()
		title.ending.advance()
		check(not title.ending,"Credits return normally")
		var demo=Last.new()
		demo.configure(title.prefs)
		tree.root.add_child(demo)
		demo.set_process(false)
		demo._process(50.)
		await pause_for()
		await still("Subtitles")
		demo.queue_free()
		title.action("regional")
		await pause_for(5)
		var link=title.regional
		var r=link.records
		for id in Book.IDS:
			r.results[id]={Book.CAMPAIGN:Vector2i(2,14)}
			r.lessons[id]=true
		var selected:=["repeater","winch","blade","watch","nest","mortar"]
		link.desk.selected_stop(15)
		link.desk.show_map()
		link.desk._open("ultra")
		check(r.ultra_assign(15,selected),"Loadout for all four departments")
		for leg in 2:check(r.ultra_bank(15,leg,selected,14),"Load checkpoint")
		title.prefs.zoom=165
		link.desk.issue()
		await pause_for(2)
		if link.current!=15:
			push_error("Could not commission")
			tree.quit(1)
			return
		var g=tree.g
		# Retain the same geometry and simulation timestamp across the pair.
		tree.live=false
		tree._cancel()
		for i in 4:
			var placed:=false
			for idx in [4,5,6,7,2,3,0,1,10,11,12,13,14,15]:
				if idx<g.map.sites.size() and g.build(g.map.sites[idx],selected[i]):
					placed=true
					break
			check(placed,"Crew "+selected[i])
		tree.goto(Vector2.ZERO,1.65)
		# Let the installation, dust and first-placement hint run their
		# normal course before freezing the paired pictures.
		for step in 22:tree.tick(.1)
		for tower in g.towers:
			if tower.type in g.TYPES:
				var post=tree.rigs.instances.get(-tower.id)
				check(post!=null and post.temporary==null,"Installed "+tower.type)
		for mode in [false,true]:
			tree._setting("colorblind")
			tree._setting("text_size2" if mode else "text_size0")
			tree.show_step(0.)
			tree.rigs.render_target_update_mode=SubViewport.UPDATE_ONCE
			await pause_for(2)
			check(Ink.marked==mode and Ink.text_size==(2 if mode else 0),"Switch live marks")
			await still("Play-safe" if mode else "Play-standard")
		tree._setting("story_captions0")
		tree._setting("shake")
		saved=Profile.new(path).prefs
		check(saved.shake and not saved.story_captions and saved.colorblind and saved.text_size==2,"Yard saves before returning to the map")
		link.home(false)
		await pause_for(6)
		for i in 2:
			if not title.regional:break
			link.desk._open("title")
			await pause_for()
		title.queue_free()
		await pause_for()
		DirAccess.remove_absolute(path)
		print("Access | %d checks | %d failed"%[checks,failed])
		tree.quit(int(failed>0))
