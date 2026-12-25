extends SceneTree
## Native comparison plates. Run in a display with -- OUTPUT [study|-] [crew,crew...]
## Pass -- OUTPUT all to capture all active nine-step silhouettes at Play 100%.
## The monitor study is confined to this private portrait renderer.
const Study=preload("res://test/frontier/line/upgrade_proof.gd")
const Plan=Study.Plan
const Monitor=preload("res://tools/crews/standpipe_study.gd")
const Kit=Study.Kit
const JOBS:={"comb":[0,1,2,3,4,5,6,7,8],"blade":[0,1,2],"decant":[0,1,2],
	"gang":[0,1,2],"capstan":[0,1,2],"condenser":[2,6,7],"standpipe":[0,1,2,5,8]}
const KEYS:=["I","II","III","L1","L2","L3","R1","R2","R3"]
var plate:=Study.Plate.new()
var failures:=0

func _initialize():
	call_deferred("_shoot")

func _shoot():
	var args:=OS.get_cmdline_user_args()
	if args.is_empty() or DisplayServer.get_name()=="headless":quit(2);return
	var dir:=args[0]
	if DirAccess.make_dir_recursive_absolute(dir)!=OK:quit(2);return
	var jobs:=JOBS.keys()
	if args.size()>2:jobs=Array(args[2].split(","))
	var study:=args.size()>1 and args[1]=="study"
	var survey:=args.size()>1 and args[1]=="all"
	var manifest:={}
	if survey:jobs=Study.Book.ISSUE.keys()
	root.add_child(plate)
	root.size=Vector2i(320,180)
	root.unfocusable=true
	var count:=0
	for job:String in jobs:
		var g:=Study.Game.new()
		var kit:=["repeater","comb","mortar","winch"]
		if job not in kit:kit.append(job)
		if not Study.Portable.apply(g,kit):quit(2);return
		g.line_contract=0
		var stages:Array=range(KEYS.size()) if survey else JOBS[job]
		if survey:manifest[job]=Study.Names["t:"+job][0]
		for index:int in stages:
			var t:Dictionary=g.field_stats(job,Study.STAGES[index],Study.BRANCHES[index])
			var mount:=Node3D.new()
			plate.add_child(mount)
			if study and job=="standpipe":
				Monitor.propose(mount,t.level,t.stage,t.branch)
			elif job in Study.Portable.Siege.BASE:
				# These integral rigs take the exact paid stage. A portrait
				# selected by machinery level alone skips II, III, L2 and R2.
				# Keep their live parked pose and scale. In particular,
				# the shore trestle only aligns at multiples of 22.5°.
				mount.add_child(plate.stock.local._plant(job,t.level,t.branch,t.stage))
			else:
				var post:=plate.stock.crew(mount,job,t.level,t.branch,true)
				Kit.fit(post,job,t.stage,t.branch)
			for part in mount.find_children("*","MeshInstance3D",true,false):
				if part.name in ["Contact","Shadow","Underside"]:part.hide()
			for zoom:float in ([1.] if survey else [1.,1.65,0.]):
				var close:=zoom==0.
				plate.size=Vector2i(620,520) if close else Vector2i(224,192)
				mount.scale=Vector3.ONE
				if not close:
					mount.scale.z=Plan.depth(zoom)
					if plate.stock.catalogue.catalog.has(job+"0"):mount.scale*=Plan.tower_scale(zoom)
				plate.camera.basis=Basis.looking_at(-Plan.EYE,Vector3.UP)
				plate.camera.size=plate.size.x/((161. if job=="condenser" else 192.) if close else 1.5*Plan.pixels(zoom).x)
				plate.camera.position=Plan.EYE*14.+Vector3.UP*((1.01 if job=="condenser" else .78) if close else .65)
				plate.render_target_update_mode=SubViewport.UPDATE_ONCE
				await RenderingServer.frame_post_draw
				var image:=plate.get_texture().get_image()
				var area:=image.get_used_rect()
				var key:="%s-%s-%s.png"%[job,KEYS[index],"close" if close else str(roundi(zoom*100))]
				if area.size.x<16 or not Rect2i(Vector2i.ONE,plate.size-2*Vector2i.ONE).encloses(area):
					push_error("Empty or cropped: %s %s"%[key,area])
					failures+=1
				if image.save_png(dir.path_join(key))!=OK:failures+=1
				count+=1
			if study and job=="standpipe" and KEYS[index]=="L3":
				# One long monitor, four bearings. The fixed pilot levers are
				# driven by the same Watch cycle used for the clearance samples.
				plate.size=Vector2i(428,386)
				plate.camera.size=3.22
				plate.camera.position=Plan.EYE*14.+Vector3.UP*.605
				for quarter in 4:
					var tick:int=[11,3,6,9][quarter]
					var phase:=float(tick)/11.
					Monitor.turn(mount.get_child(0),quarter*PI*.5,phase,quarter*18.+phase)
					plate.render_target_update_mode=SubViewport.UPDATE_ONCE
					await RenderingServer.frame_post_draw
					var frame:=plate.get_texture().get_image()
					var bounds:=frame.get_used_rect()
					if bounds.size.x<100 or not Rect2i(Vector2i.ONE,plate.size-2*Vector2i.ONE).encloses(bounds):
						push_error("Cropped turn at %d degrees"%[quarter*90])
						failures+=1
					if frame.save_png(dir.path_join("turn-%d.png"%quarter))!=OK:failures+=1
					count+=1
			mount.free()
		print("Captured ",job)
	if survey and failures==0:
		var file:=FileAccess.open(dir.path_join("roster.json"),FileAccess.WRITE)
		if not file:quit(2);return
		file.store_string(JSON.stringify(manifest))
		file.close()
	print("Native survey: %d views, %d failed"%[count,failures])
	quit(int(failures>0))
