extends "res://test/performance.gd"
## Real play evidence. See review/logic/README.md.
## Begin every run at the depot's starting watch. No receipts or injected units.
const Surveyor:=preload("res://src/surveyor.gd")
const Span:=preload("res://src/bank_span.gd")
const SIZE:=Vector2i(1920,1080)
const SAMPLE:=3 # 50 ms, five visible frames per pilot command
const STEPS:=TICKS/SAMPLE
const LIVE:=120 # include 2 s of real effects before stopping the clock
const LATE:=8
const Matrix=preload("res://test/frontier/line/west_matrix.gd")
const Commission=preload("res://src/regional/line/commission.gd")
const ORDERS=Matrix.LABELS
func plans(stop:int)->Dictionary:
	var routes:=super.plans(stop).duplicate()
	routes[Matrix.LABELS[stop]]=Matrix.ORDERS[stop]
	routes[Matrix.SALES[stop]]=Matrix.SOLD[stop]
	return routes

func issue_line(g,short:=false):
	var book:=Commission.Book.new(false)
	for i in g.stop:book.results[Commission.Book.IDS[i]]={"Standard":Vector2i(1,1)}
	if not Commission.issue(g,book,g.stop,short):error("Could not sign out campaign roster")

const SECTIONS:={
	"deadwater":["approach","reservoir","return"],
	"limekiln":["high grade","rail grade","common road"],
	"salt":["lease","assay","manifest"],
	"coast":["inbound","low road","return span"],
}
const DEST:="res://review/logic"

# Use the live chainage, never infer a branch from x or an overlapping road pixel.
func section(g,e)->String:
	if e.type=="kite" or e.burrowed or e.get("gallery",false) or abs(e.x)>27.:return ""
	var n:int=e.segment
	var band:=0
	match g.map.id:
		"deadwater":
			var junction:=G.Map.Pass.CROSSING
			band=int(n>=junction.x)+int(n>=junction.y)
		"limekiln":band=2 if e.distance>=g.map.merge else int(e.grade)
		"salt":band=int(n>=13*G.Map.STEP)+int(n>=25*G.Map.STEP)
		"coast":
			if n>=Span.TOE and e.height<.05:return ""
			band=2 if n>=Span.TOE else int(n>=5*G.Map.STEP)
	return SECTIONS[g.map.id][band]

func counts(g)->Dictionary:
	var result:={}
	for label in SECTIONS[g.map.id]:result[label]=0
	for e in g.enemies:
		var label:=section(g,e)
		if label:result[label]+=1
	return result

# The first priority is simultaneous traffic on all the working roads.
# Favour a train spread over the site above another knot at the entrance.
func candidate(g, tick:int, shots:Dictionary)->Dictionary:
	var roads:=counts(g)
	var lanes:=0
	var ground:=0
	for n in roads.values():
		if n:lanes+=1
		ground+=n
	var scattered:={}
	var reaches:={}
	for e in g.enemies:
		if not section(g,e):continue
		scattered[Vector2i(floori(e.x/7.),floori(e.z/5.))]=true
		reaches[floori(e.distance*10./g.map.distances.back())]=true
	var score:=lanes*10000+reaches.size()*100+scattered.size()*18+ground*3+shots.size()*5
	return {"wave":g.wave,"tick":tick,"score":score,"roads":roads,"ground":ground,
		"crews":g.towers.size(),"vehicles":g.enemies.size(),"firing":shots.keys()}

func search(stop:int,plan:String)->Dictionary:
	var d:=D.new(plans(stop)[plan],true)
	d.g=G.new(stop,1)
	issue_line(d.g)
	d.signed_out=true
	d.field_orders=3
	var g:=d.g
	var best:={}
	for wave in range(1,11):
		d.prepare_profile(plan)
		if not d.signed_out or d.transferred or not g.start_wave():break
		var tick:=0
		var kick:=-100
		while g.phase=="wave" and d.clock<150.:
			if wave<LATE:
				advance(d,TICKS)
				continue
			d.act()
			for step in STEPS:
				g.events.clear()
				g.step(G.TICK*SAMPLE)
				tick+=SAMPLE
				if g.phase!="wave":break
				var shots:={}
				for e in g.events:
					if e.kind=="shot" and not e.jump:shots[e.tower_id]=true
					if e.kind=="impact" and e.type=="mortar":kick=tick
				if tick<LIVE or tick-kick<12 or g.towers.size()<4 or g.enemies.size()<8 or not shots:continue
				var sample:=candidate(g,tick,shots)
				if not best or sample.score>best.score:best=sample
			d.elapsed+=.25
			d.clock+=.25
			g.events.clear()
		clear_wrecks(d)
		print("SCAN ",plan," W",wave," ",g.water,"/",g.scrap," candidate ",best.get("tick","−"))
		if g.phase!="build":break
	if best.is_empty():
		error("No late-wave firing window for "+plan)
		return {}
	best.plan=plan
	best.stop=stop
	best.map=g.map.id
	print("WINDOW ",JSON.stringify(best))
	return best

# Live game and genuine inputs only. The command clock is independent of rendering.
func play(target:Dictionary)->Dictionary:
	app.profile.set_lesson_complete(target.stop)
	app.new_run(false,[target.stop,1,0])
	var d:=D.new(plans(target.stop)[target.plan],true)
	d.g=app.game
	d.signed_out=true
	d.field_orders=3
	var g:=d.g
	var ends:=[]
	for wave in range(1,target.wave+1):
		d.prepare_profile(target.plan)
		if g.wave!=wave or not d.signed_out or d.transferred or not g.start_wave():
			error("Cannot play wave %d of %s"%[wave,target.plan])
			return {}
		var tick:=0
		var watching:=false
		while g.phase=="wave" and d.clock<150.:
			if wave<target.wave or tick+TICKS<=target.tick-LIVE:
				advance(d,TICKS)
				tick+=TICKS
				continue
			if not watching:
				watching=true
				app.clock=d.elapsed
				app._process(0.)
				app.overlay._process(0.)
			d.act()
			for frame in STEPS:
				app._process(SAMPLE*G.TICK)
				app.overlay._process(SAMPLE*G.TICK)
				tick+=SAMPLE
				if tick!=target.tick:continue
				if app.game!=g or g.phase!="wave" or g.wave!=wave or app.modal!="" or app.tutor.practicing():
					error("Game left the requested wave")
					return {}
				var shots:={}
				for e in app.effects:
					if e.kind=="shot" and not e.jump and e.age==0.:shots[e.tower_id]=true
				var live:=candidate(g,tick,shots)
				if app.layer.position!=Vector2.ZERO:
					error("Sample falls inside camera kick")
					return {}
				if live.crews<4 or live.vehicles<8 or not shots:
					error("Need four crews, eight vehicles and a shot on the captured frame")
					return {}
				if target.has("score") and (live.score!=target.score or live.roads!=target.roads or live.vehicles!=target.vehicles):
					error("Live inputs diverged from scan")
					return {}
				live.merge({"map":g.map.id,"dispatch":g.dispatch().name,"mode":"Standard","campaign":"Regional Line","plan":target.plan,
					"orders":plans(target.stop)[target.plan],"previous_waves":ends,"scrap":g.scrap,"water":g.water,
					"seconds":snappedf(tick*G.TICK,.01),"clock":app.clock,"preset":"High","zoom":Surveyor.PLAY_ZOOM,
					"pixel_size":[SIZE.x,SIZE.y],"grid_px":120,"views":[]})
				return live
			d.elapsed+=.25
			d.clock+=.25
		clear_wrecks(d)
		print("PLAY ",target.plan," W",wave," ",g.water,"/",g.scrap)
		ends.append({"wave":wave,"water":g.water,"scrap":g.scrap})
	error("End of replay before sample")
	return {}

const WINDOWS:={"Fit":Vector2(.5,.5),"NW":Vector2.ZERO,"NE":Vector2.RIGHT,"SW":Vector2.DOWN,"SE":Vector2.ONE}
const FRAME:=Surveyor.FRAME
const TILTS:=["Standard","Overhead","Low"]
const PITCHES:=[35.,48.,29.]
const PLAY_HEIGHT:=[1.16,1.30,1.10]

# Pan to the four legal limits. Each frustum is expressed back in Fit
# coordinates, so this check covers even the ground outside the road.
func place(cam:Surveyor,view:String)->Rect2:
	if view=="Fit":cam.reset()
	elif view=="Play":cam.play_view(0,true)
	else:
		cam.goto((WINDOWS[view]*FRAME-G.Map.ORIGIN)/G.Map.pixels(1.),Surveyor.PLAY_ZOOM)
		for i in 12:
			if not cam.advance(.15):break
	# Convert each display pixel to a Fit ground pixel independently on
	# both axes. Play uses each tilt's actual launch framing.
	var ratio:=G.Map.pixels(1.)/G.Map.pixels(cam.zoom)
	var lens:=Rect2(G.Map.ORIGIN-(G.Map.ORIGIN+cam.offset)*ratio,FRAME*ratio)
	var zoom:=1. if view=="Fit" else Surveyor.PLAY_ZOOM
	if not is_equal_approx(cam.zoom,zoom) or not Rect2(Vector2.ZERO,FRAME).grow(.002).encloses(lens):
		error("Lens outside Fit on "+view)
	elif view!="Play" and lens.position.distance_to((FRAME-lens.size)*WINDOWS[view])>.002:
		error("Pan limit mismatch on "+view)
	return lens

func verify_lenses(lenses:Dictionary):
	if lenses.size()!=5 or not lenses.Fit.is_equal_approx(Rect2(Vector2.ZERO,FRAME)):
		error("Expected Fit and four pans")
		return
	for a in ["NW","NE","SW","SE"]:
		var corner:Vector2=WINDOWS[a]*FRAME
		if not lenses[a].grow(.002).has_point(corner) or not lenses[a].has_point(FRAME*.5):
			error("Missing coverage at "+a)

func cell(p:Vector2)->String:
	if not Rect2(Vector2.ZERO,SIZE).has_point(p):return ""
	return char(65+floori(p.y/120.))+str(1+floori(p.x/120.))

func positions(g,origins:Dictionary)->Dictionary:
	var locations:={}
	for group in ["towers","enemies","wrecks"]:
		var labels:={}
		var pixels:={}
		for unit in g.get(group):
			var id:int=unit.id
			if group=="towers":id=-id
			if group=="wrecks":id+=1<<32
			var rig:Node3D=app.rigs.instances[id]
			if not rig.visible:continue
			# The label follows the model, including its height above the road.
			# Compare its foot on the ground between otherwise unequal lenses.
			var point:=rig.global_position
			var camera:Camera3D=app.rigs.stage_camera
			var shift:Vector2=app.layer.position/FRAME*Vector2(SIZE)
			var p:=camera.unproject_position(point)*Vector2(SIZE)/Vector2(app.rigs.size)+shift
			var label:=cell(p)
			if label:
				labels[str(unit.id)]=label
				point.y=0.
				var foot:=camera.unproject_position(point)*Vector2(SIZE)/Vector2(app.rigs.size)+shift
				pixels[str(unit.id)]=[p.x,p.y,foot.y]
		locations[group]=labels
		origins[group]=pixels
	return locations

func state_stamp(g)->String:
	# No visual state belongs here. Compare the actual roster, positions,
	# traffic and salvage before and after changing the camera.
	var rows:=[g.wave,g.water,g.scrap,app.clock]
	for group in ["towers","enemies","wrecks"]:
		rows.append(group)
		for unit in g.get(group):
			var row:=[]
			for key in ["id","type","x","z","height","distance","hp","hook","tow","level","branch","value","owner"]:
				row.append(unit.get(key))
			rows.append(row)
	return JSON.stringify(rows).sha256_text()

# Project the real east tank of the Pass pump pair and two road waypoints.
# Only the JSON records these reference points. No marks cover the image.
func landmarks(g,camera:Camera3D)->Dictionary:
	var pad:Vector2=g.map.SCENERY[12][1]
	var tank:=Vector3(pad.x+1.54,1.31,pad.y)
	var refs:={}
	var points:={"west":tank-Vector3.RIGHT*.94,"east":tank+Vector3.RIGHT*.94,
		"north":tank-Vector3.BACK*.94,"south":tank+Vector3.BACK*.94}
	for n in [27,28]:
		var point:Vector2=g.map.road[n*G.Map.STEP]
		points["road"+str(n)]=Vector3(point.x,0.,point.y)
	for key in points:
		var projected:=camera.unproject_position(G.Map.stage(points[key]))*Vector2(SIZE)/Vector2(app.rigs.size)
		if not cell(projected):error("Pass reference out of frame: "+key)
		refs[key]=[projected.x,projected.y]
	var width:float=refs.east[0]-refs.west[0]
	var height:float=refs.south[1]-refs.north[1]
	if absf(width-height)>.05:error("Fit tank changed shape")
	return refs

func inspect(view:String,lens:Rect2,choice:int)->Dictionary:
	var g=app.game
	app.overlay.show()
	app.rigs.set_view(app.surveyor.zoom,app.surveyor.offset)
	app._process(0.)
	if not app.overlay.visible or not app.navigation.visible or not app.rigs.sun.shadow_enabled or app.quality.tier!=2:
		error("Expected live HUD, controls and High shadows")
	var camera:Camera3D=app.rigs.stage_camera
	var pitch:=asin(camera.global_transform.basis.z.normalized().y)
	var px:=G.Map.pixels(app.surveyor.zoom)
	var depth:=px.y/px.x
	var goal:float=1. if view=="Fit" else PLAY_HEIGHT[choice]/Surveyor.PLAY_ZOOM
	if absf(rad_to_deg(pitch)-PITCHES[choice])>.001 or absf(depth-goal)>.0001:
		error("Unexpected pitch or depth correction on "+TILTS[choice]+view)
	for point:Vector2 in [g.map.start_site,g.map.DEPOT]:
		var projected:Vector2=camera.unproject_position(G.Map.stage(Vector3(point.x,0.,point.y)))*FRAME/Vector2(app.rigs.size)
		if projected.distance_to(G.Map.screen(point))>.1 or G.Map.ground(projected).distance_to(point)>.01:
			error("World and camera disagree on "+view)
	var fit:=Rect2(lens.position*Vector2(SIZE)/FRAME,lens.size*Vector2(SIZE)/FRAME)
	var origins:={}
	var labels:=positions(g,origins)
	return {"view":view,"tilt":TILTS[choice],"fit_pixels":[fit.position.x,fit.position.y,fit.size.x,fit.size.y],
		"pitch_deg":snappedf(rad_to_deg(pitch),.001),"zoom":app.surveyor.zoom,
		"depth_ratio":depth,"depth_scale":depth/sin(pitch),
		"cells":labels,"origins_px":origins,"shots":[]}

func snapshot(path:String,filename:String)->Dictionary:
	await RenderingServer.frame_post_draw
	var frame:Image=root.get_texture().get_image()
	if not frame or frame.get_size()!=SIZE or root.size!=SIZE or app.rigs.size!=SIZE:
		error("Expected native 1920 × 1080 throughout")
		return {}
	var output:=path.path_join(filename)
	if frame.save_png(output)!=OK:
		error("Could not write "+output)
		return {}
	var digest:=FileAccess.get_sha256(output)
	if digest.is_empty():error("Cannot read "+output)
	return {"file":filename,"sha256":digest}

func record(live:Dictionary,path:String):
	var lenses:={}
	var hashes:={}
	var g=app.game
	var comparison:=options.has("--tilts")
	live.projection="survey-v2"
	live.state_sha256=state_stamp(g)
	live.missing=[]
	for lane in live.roads:
		if not live.roads[lane]:live.missing.append(lane)
	print("LIVE ",JSON.stringify(live))
	if not live.missing.is_empty():
		error("Incomplete road coverage: "+str(live.missing))
		return
	if not dry:
		if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path))!=OK:
			error("Cannot create "+path)
			return
		live.renderer=RenderingServer.get_current_rendering_method()
		live.device=RenderingServer.get_video_adapter_name()
		live.engine=Engine.get_version_info().string
	var names:Array=["Fit","Play"] if comparison else WINDOWS.keys()
	for choice in (3 if comparison else 1):
		app.set_tilt(choice,true)
		for view:String in names:
			lenses[view]=place(app.surveyor,view)
			var meta:=inspect(view,lenses[view],choice)
			meta.state_sha256=state_stamp(g)
			if comparison and view=="Fit":
				meta.landmarks_px=landmarks(g,app.rigs.stage_camera)
			live.views.append(meta)
			if failed:return
			for hud in ([true] if comparison else [true,false]):
				app.navigation.visible=hud
				app.overlay.visible=hud
				if hud:
					app.overlay.queue_redraw()
					app.navigation.queue_redraw()
				if not dry:
					if hud:
						# Let the native portrait atlas and one-shot masks settle.
						for i in 2:await process_frame
					var filename:String=TILTS[choice]+view+".png" if comparison else view+("-HUD.png" if hud else "-Clear.png")
					var frame:=await snapshot(path,filename)
					if failed:return
					if hashes.has(frame.sha256):
						error("Duplicate frame "+frame.file)
						return
					hashes[frame.sha256]=true
					meta.shots.append(frame)
				if app.clock!=live.clock or g!=app.game or g.wave!=live.wave or counts(g)!=live.roads or app.overlay.visible!=hud or app.navigation.visible!=hud or meta.state_sha256!=live.state_sha256 or state_stamp(g)!=live.state_sha256:
					error("Frame drift on "+view)
					return
	if not comparison:verify_lenses(lenses)
	if failed:return
	if dry:
		print("Grid dry pass ",g.map.id)
		return
	var file:=FileAccess.open(path.path_join("Tilts.json" if comparison else "Frame.json"),FileAccess.WRITE)
	if not file:
		error("Cannot save frame metadata")
		return
	file.store_string(JSON.stringify(live,"\t")+"\n")
	file.close()
	print("Recorded ",path)

func geometry_checks():
	var lenses:={}
	var cam:=Surveyor.new()
	for view:String in WINDOWS:lenses[view]=place(cam,view)
	verify_lenses(lenses)
	cam.reset()
	if cell(Vector2.ZERO)!="A1" or cell(Vector2(120,120))!="B2" or cell(Vector2(SIZE)-Vector2.ONE)!="I16" or cell(Vector2(SIZE)) or cell(-Vector2.ONE):
		error("Cell boundary error")

func run():
	geometry_checks()
	if failed or OS.get_cmdline_user_args()==PackedStringArray(["--check"]):
		if not failed:print("Grid and pan limits OK")
		quit(int(failed))
		return
	for arg in OS.get_cmdline_user_args():
		var kv:=arg.split("=",true,1)
		if kv[0] not in ["--stop","--plan","--out","--at","--dry","--scan","--tilts","--photo"] or options.has(kv[0]) or ((kv.size()==1)!=(kv[0] in ["--dry","--scan","--tilts","--photo"])):
			error("Unknown, incomplete or duplicate option "+arg)
			quit(1)
			return
		options[kv[0]]=kv[1] if kv.size()>1 else true
	var comparison:=options.has("--tilts")
	if comparison:
		if options.get("--stop","0")!="0":
			error("The tilt comparison uses Deadwater Pass")
			quit(1)
			return
		options["--stop"]="0"
	var dest:String=options.get("--out","res://review/tilts" if comparison else DEST)
	if options.get("--stop","") not in ["0","1","2","3"] or not dest.is_absolute_path() or (options.has("--out") and dest.contains("://")):
		error("Use --stop=0..3 and optionally --out=/absolute/root")
		quit(1)
		return
	var stop:=int(options["--stop"])
	var key:String=options.get("--plan",ORDERS[stop])
	dry=options.has("--dry")
	if not plans(stop).has(key) or (not dry and not options.has("--scan") and DisplayServer.get_name()=="headless"):
		error("Unknown plan or headless capture without --dry or --scan")
		quit(1)
		return
	var chosen:Dictionary
	if options.has("--at"):
		var parts:PackedStringArray=options["--at"].split(":")
		if options.has("--scan") or parts.size()!=2 or parts[0] not in ["8","9","10"] or not parts[1].is_valid_int() or int(parts[1])<LIVE or int(parts[1])%SAMPLE or int(parts[1])>9000:
			error("Use --at=wave:tick, wave 8–10 and tick in multiples of three")
			quit(1)
			return
		chosen={"stop":stop,"plan":key,"wave":int(parts[0]),"tick":int(parts[1])}
	else:chosen=search(stop,key)
	if failed or options.has("--scan"):
		if not failed and chosen.roads.values().has(0):error("Incomplete section coverage "+str(chosen.roads))
		quit(int(failed))
		return
	root.unfocusable=true
	app=preload("res://src/regional/line/linked.gd").new()
	app.commission=issue_line
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.set_process_input(false)
	app.overlay.set_process(false)
	app.cursor=Vector2(-999,-999)
	app.sound.mute(true)
	if not dry:
		# Allow the host's window constraints to settle before the main play
		# viewport is sized. Never resample a frame from the wrong window.
		for i in 2:await process_frame
		root.size=SIZE
		await process_frame
	app.prefs.graphics=2
	app.prefs.auto_graphics=false
	app.quality.configure(2,false)
	app._apply_graphics()
	var live:=play(chosen)
	if not failed:await record(live,dest if comparison else dest.path_join(live.map))
	app.sound._music.stop()
	await process_frame
	quit(int(failed))
