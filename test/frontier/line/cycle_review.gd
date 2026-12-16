extends SceneTree
## Single-release bench. The production viewports and joints are driven by
## controlled trigger times, with native field footage supplied separately.
const R=preload("res://test/frontier/line/roster_proof.gd")
const Stroke=preload("res://src/crew_stroke.gd")
const Hands=preload("res://src/shift_hands.gd")
const Audio=preload("res://src/audio.gd")
const RATE=20
const STRIKE=16
const SIZE=Vector2i(1536,640)
const CELL=Vector2i(502,476)
const FACE=preload("res://art/fonts/barlow-900.ttf")
const GOLD=Color("ecac62")
const BONE=Color("ede3c9")
var folder:String
var recording:=Audio.new()

class Stand extends R.Plate:
	var game:=R.Game.new()
	var key:String
	var body:Node3D
	var pitch:Node3D
	var home:Vector3
	var t:Dictionary
	var period:float
	var title:String
	var western:bool
	var last:=0.
	var id:int
	func arrange(job:String,choice:int):
		var roster:=["repeater","mortar","comb","winch"]
		if job not in roster:roster.append(job)
		R.Portable.apply(game,roster)
		game.towers.clear()
		key=job
		id=choice
		title="ISSUE    /    1" if choice<0 else ("Q" if choice==0 else "E")+"    /    "+game.tower_paths(job)[choice].cap_name.to_upper()
		var level:=1 if choice<0 else 3
		t=game.tower_stats(key,level,choice)
		t.merge({"type":key,"x":0.,"z":0.,"level":level,"branch":choice,"id":1,"shots":0,"cooldown":0.,"lock":-1,"angle":.0})
		game.towers.append(t)
		period=1./t.rate
		western=stock.catalogue.catalog.has(job+"0")
		pose("t:"+key,CELL,choice)
		body=mount.get_child(0)
		if western:
			pitch=body.get_node("Head")
			home=pitch.position
		else:
			body.free()
			stock.local.sync(mount,game,0.,2)
			body=mount.get_child(0)
			for node in body.find_children("*","MeshInstance3D",true,false):
				if node.name in ["Contact","Shadow","Underside"]:node.hide()
			body.rotation.y=Stock.Stock.SETTING
		if key=="blade":
			camera.size=4.57
			camera.position+=Vector3(.602,.22,.28)
		elif key=="nest":camera.size*=1.08
		else:camera.size*=1.195
		render_target_update_mode=SubViewport.UPDATE_ALWAYS

	func advance(frame:int):
		var now:=frame/float(RATE)
		var age:=(frame-STRIKE)/float(RATE)
		var u:=clampf(age/period,0.,1.)
		var active:=age>=0.
		t.cooldown=maxf(0.,period-age) if active else 0.
		t.shots=int(active)
		t.lock=1 if age>-.37 and not active else -1
		t.angle=-.211+.285*smoothstep(-.376,-.012,age)
		t.stroke=maxf(0.,(.45 if key=="condenser" else .42)-age) if active and key in ["scale","condenser"] else 0.
		t.sounded=maxf(0.,.43-age) if active and key=="bell" else 0.
		t.water=.33 if active else .0
		if not western:
			if key=="blade":
				t.throw=2.144
				t.drop=maxf(0.,-age)
				t.lock=2 if age>=-t.wind and age<0. else -1
				if active:t.cooldown=maxf(0.,period-t.wind-age)
			if key=="nest":
				t.chairs=[]
				for k:int in t.hands:
					var elapsed:=age-.084*k
					var yaw:float=TAU*k/t.hands+.236+.372*smoothstep(-.31,0.,elapsed)
					t.chairs.append({"yaw":yaw,"pulse":maxf(0.,period-elapsed) if elapsed>=0. else 0.})
			stock.local.sync(mount,game,now,2)
			return
		var since:=age if active else INF
		if key=="winch":
			var rate:=Stroke.cable(age>=0 and u<.64,false,since)
			pitch.rotation.z+=rate*(now-last)
			var mate:=body.get_node_or_null("Fittings")
			if mate:mate.rotation.z-=rate*(now-last)*.646
			t.latch=1 if active and u<.64 else -1
		elif key=="comb":
			var out:=1.-Stroke.window(age,0.,.24,period,period+.24)
			pitch.rotation.z=Stroke.comb(out,since)
		else:
			var travel:=Stroke.pose(key,since,u if active else 1.,id,key=="rack" and id==0)
			var drop:=.026 if key=="mortar" else (.014 if key=="rack" else .004)
			pitch.position=home+Vector3(travel.y,-drop*travel.x,0.).rotated(Vector3.UP,-t.angle)
			pitch.rotation=Vector3(0,-t.angle+travel.w,travel.z)
			var joint:=body.get_node_or_null("Fittings")
			if joint:
				joint.rotation.y=-t.angle+(.581 if key=="pitch" else -.233)-travel.w*.63
				joint.rotation.z=travel.z*.76
			var drum:=pitch.get_node_or_null("Drum")
			if drum and since<.39:drum.rotation.x+=(now-last)*18.*(1.-smoothstep(.06,.39,since))
		Hands.attend(body,key,t.level,id,t,now)
		last=now

class Triptych extends Node2D:
	var part:=[]
	var caption:String
	var frame:int
	var run:int
	func _draw():
		draw_rect(Rect2(Vector2.ZERO,SIZE),Color("172326"))
		draw_string(FACE,Vector2(24,57),caption,HORIZONTAL_ALIGNMENT_LEFT,-1,44,BONE)
		draw_string(FACE,Vector2(844,53),"UNION    /    RELEASE CHECK         35°       × 1",HORIZONTAL_ALIGNMENT_RIGHT,664,27,GOLD)
		for i in 3:
			var p:=Vector2(8+509*i,78)
			draw_rect(Rect2(p,CELL),Color("b8ae97"))
			draw_texture(part[i].get_texture(),p)
			draw_string(FACE,Vector2(p.x+13,596),part[i].title,HORIZONTAL_ALIGNMENT_LEFT,475,29,BONE if not i else GOLD)
		var pos:=12.+float(frame)/run*1512.
		draw_rect(Rect2(12,617,1512,5),Color("516363"))
		draw_rect(Rect2(12,617,pos-12.,5),Color("dda357"))
		draw_rect(Rect2(12.+float(STRIKE)/run*1512.,608,3,22),BONE)

func _initialize():call_deferred("run")

func run():
	var args:=OS.get_cmdline_user_args()
	folder=args[0]
	DirAccess.make_dir_recursive_absolute(folder)
	root.add_child(recording)
	var page:=SubViewport.new()
	page.size=SIZE
	page.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(page)
	var jobs:=R.WATCH.keys() if args.size()==1 else Array(args.slice(1))
	for key in jobs:
		var row:=Triptych.new()
		row.caption="MAIN 06     /     "+str(R.Names["t:"+key][0]).to_upper()
		var longest:=.85
		for side:int in [-1,0,1]:
			var stand:=Stand.new()
			page.add_child(stand)
			stand.arrange(key,side)
			longest=maxf(longest,stand.period)
			row.part.append(stand)
		row.run=STRIKE+ceili((longest+.44)*RATE)
		page.add_child(row)
		var out:=FileAccess.open(folder.path_join(key+".rgb"),FileAccess.WRITE)
		recording._clips[key].save_to_wav(folder.path_join(key+".wav"))
		if key=="mortar":recording._clips.impact.save_to_wav(folder.path_join("impact.wav"))
		for frame in range(-1,row.run):
			row.frame=maxi(frame,0)
			for stand in row.part:stand.advance(row.frame)
			row.queue_redraw()
			await RenderingServer.frame_post_draw
			if frame<0:continue
			var rgb:=page.get_texture().get_image()
			rgb.convert(Image.FORMAT_RGB8)
			out.store_buffer(rgb.get_data())
		out.close()
		print("CYCLE ",key," ",row.run)
		for stand in row.part:stand.free()
		row.free()
	quit()
