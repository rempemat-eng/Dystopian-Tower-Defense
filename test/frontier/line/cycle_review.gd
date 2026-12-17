extends SceneTree
## Single-release bench. The production viewports and joints are driven by
## controlled trigger times, with native field footage supplied separately.
const R=preload("res://test/frontier/line/roster_proof.gd")
const Stroke=preload("res://src/crew_stroke.gd")
const Hands=preload("res://src/shift_hands.gd")
const Audio=preload("res://src/audio.gd")
const RATE=25
const STRIKE=20
const SIZE=Vector2i(1536,736)
const CELL=Vector2i(502,572)
const FACE=preload("res://art/fonts/barlow-900.ttf")
const GOLD=Color("ecac62")
const BONE=Color("ede3c9")
var folder:String
var recording:=Audio.new()

# One presentation canvas per cell. Unproject once at this camera, then
# paint the same shot / plant / impact functions used by both districts.
class Lane extends "res://src/fx.gd":
	var age:=0.
	func _ready():
		super._ready()
		set_process(false)
		flights.hide()
		_surface({"slate":Color("ab8a6f"),"chalk":Color("e6cba6")})
	func _draw():
		if age<0.:return
		_particles=0
		var scale_:float=app.size.x/app.camera.size/Map.pixels().x
		var zero:Vector2=app.camera.unproject_position(Vector3.ZERO)
		draw_set_transform(zero-Map.ORIGIN*scale_,0.,Vector2.ONE*scale_)
		var job:String=app.key
		var post:Dictionary=app.t
		var duration:float=preload("res://src/main.gd").SHOT_LIFE.get(job,.22)
		for k in app.targets.size():
			var local:float=age-(k*.084 if job=="nest" else .0)
			if local<0.:continue
			var target:Vector3=app.targets[k].position
			var site:=Vector2(target.x,target.z)
			var event:={"age":local,"tx":site.x,"tz":site.y,"type":job,"x":0.,"z":0.,
				"level":post.level,"branch":post.branch,"tower_id":post.id,"target_id":2,
				"radius":site.length(),"hands":app.targets.size(),"seat":k}
			if job=="mortar":
				if local>=duration and local<duration+.38:_shock(Map.screen(site),(local-duration)/.38,post.radius,0.)
			if app.western or job in ["blade","nest"]:
				if local<duration:_shot(event,Map.ORIGIN,local/duration)
			else:
				if job=="condenser":
					event.outlet=app.body.transform*Vector3(-.056,1.297,.793)
				_work(event,local/.75)

class Stand extends R.Plate:
	const Rope=preload("res://src/haul_lines.gd")
	var harness:Rope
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
	var lane:Lane
	var strip:MeshInstance3D
	var lead:MeshInstance3D
	var targets:Array[Node3D]=[]
	var selected:=1
	var rigs:
		get:return self
	var square:=Vector2(1.33,2.32)
	func working_tip(fx:Dictionary)->Vector3:
		if key=="nest":return body.muzzle(fx)
		var delta:=Stock.Stock.origin(key,t.level,t.branch,0.)-home
		return pitch.transform*delta

	func road():
		var kit:=Hands.Kit.new()
		var iron:=Color("423d37")
		var edge:=Color("c7ac79")
		var bed:=Color("716252")
		kit.block(Vector3(0.,-.046,square.y),Vector3(8,.084,1.06),.012,iron)
		for side in [-.448,.448]:
			kit.beam(Vector3(-4,.003,square.y+side),Vector3(4,.003,square.y+side),.017,.029,bed)
		for j in 24:
			var at:=Vector3(-4.+.359*j,.009,square.y+.39)
			kit.beam(at,at+Vector3(.169,.0,0.),.021,.014,edge)
		for j in 8:
			var at:=Vector3(-3.+.769*j,.008,square.y-.207)
			kit.beam(at,at+Vector3(.014,.0,.223),.012,.007,bed)
		var n:int=t.hands if key=="nest" else 1
		for j in n:
			var here:=Vector3(square.x if n==1 else (j-(n-1)*.5)*.542,.0,square.y)
			kit.block(here+Vector3.UP*.047,Vector3(.424,.081,.241),.022,bed)
			for side in [-.147,.147]:
				var axle:Vector3=here+Vector3(side,.072,0.)
				kit.pipe(axle-Vector3.BACK*.143,axle+Vector3.BACK*.145,.067,Hands.OIL,12)
			var plate:=Hands.Kit.new()
			plate.block(Vector3(0,.301,0),Vector3(.413,.429,.043),.037,Color("9e4a32"))
			plate.block(Vector3(0,.30,.034),Vector3(.342,.35,.026),.026,Color("bd7647"))
			for i in 3:
				plate.beam(Vector3(-.103+i*.083,.218,.053),Vector3(-.059+i*.083,.39,.053),.018,.027,Hands.RIM)
			plate.pipe(Vector3(-.209,.096,0),Vector3(.209,.096,0),.044,Hands.OIL,12)
			var flag:=Hands.piece(mount,plate,"CatchBoard")
			flag.position=here
			targets.append(flag)
		Hands.piece(mount,kit,"Track_"+key+str(n))
		var contact:=Stock.Local.Rigs._shadow_mesh()
		mount.add_child(contact)
		contact.scale=Vector3(.914,1.,.71)
		contact.position=Vector3(.041,.001,-.034)
		if key=="comb":
			body.rotation.y=-square.angle()
			strip=stock.catalogue.mat_instance(mount)
			lead=stock.catalogue.lead_instance(mount)
			strip.mesh=stock.catalogue.strip(t.level+2,t.level+2)
			lead.show()
		lane=Lane.new()
		add_child(lane)
	func pose_targets(age:float):
		lane.age=age
		lane.queue_redraw()
		for i in targets.size():
			var a:=age-(.084*i if key=="nest" else .42 if key=="mortar" else .0)
			targets[i].rotation.x=0. if a<0. else .55*sin(a*17.)*exp(-4.7*a)
	func arrange(job:String,choice:int,rank:=3):
		var roster:=["repeater","mortar","comb","winch"]
		if job not in roster:roster.append(job)
		R.Portable.apply(game,roster)
		game.towers.clear()
		key=job
		id=choice
		title="ISSUE    /    1" if choice<0 else ("Q" if choice==0 else "E")+"    /    "+game.tower_paths(job)[choice].cap_name.to_upper()
		var level:=1 if choice<0 else rank
		t=game.tower_stats(key,level,choice)
		t.merge({"type":key,"x":0.,"z":0.,"level":level,"branch":choice,"id":1,"shots":0,"cooldown":0.,"lock":-1,"angle":.0})
		if key in game.Siege.BASE:
			t.stage=[0,3,5,6][level]
			game.Siege.prepare(game,t)
		game.towers.append(t)
		period=1./t.rate
		western=stock.catalogue.catalog.has(job+"0")
		pose("t:"+key,CELL,choice,false,true,rank)
		body=mount.get_child(0)
		if western:
			body.rotation.y=0.
			# Match the live build order. A portrait has a seated watch already.
			# Seating first would rotate the operator twice during the canopy test.
			var former:=body.get_node_or_null("Watch")
			if former:former.free()
			Stock.Stock.lay_out(body,job)
			pitch=body.get_node("Head")
			home=pitch.position
		else:
			body.free()
			stock.local.sync(mount,game,0.,2)
			body=mount.get_child(0)
			for node in body.find_children("*","MeshInstance3D",true,false):
				if node.name in ["Contact","Shadow","Underside"]:node.hide()
			body.rotation.y=Stock.Stock.SETTING
		if key in ["nest","blade","bore"]:body.rotation.y=0.
		if key=="nest":square=Vector2(.0,2.269)
		elif key=="sight":square=Vector2(1.491,1.873)
		elif key=="blade":square=Vector2(1.646,2.237)
		elif key=="mortar":square=Vector2(1.674,2.486)
		var panel:=maxf(3.382,camera.size*1.182)
		if key=="nest":panel=3.618
		if key=="blade":panel=4.04
		if key=="mortar":panel=3.66
		camera.size=panel
		var dx:float={"nest":.0,"blade":.674,"pitch":.54}.get(key,.372)
		var dy:float=.097 if key in ["repeater","watch"] else -.104
		if key in ["gang","scale","bell","decant","capstan","condenser","block","grit","sorter"]:
			var high:=bounds.end.y+.173
			var low:=-square.y*Plan.EYE.y-.214
			dy=(high+low)*.5
			camera.size=maxf(panel,(high-low)*CELL.x/CELL.y)
		camera.position=camera.basis*Vector3(dx,dy,14.)
		road()
		render_target_update_mode=SubViewport.UPDATE_ALWAYS

	func advance(frame:int):
		var now:=frame/float(RATE)
		var age:=(frame-STRIKE)/float(RATE)
		var u:=clampf(age/period,0.,1.)
		var active:=age>=0.
		t.cooldown=maxf(0.,period-age) if active else 0.
		t.shots=int(active)
		t.lock=1 if age>-.37 and not active else -1
		t.angle=square.angle()-(.267 if key=="blade" else .677)*(1.-smoothstep(-.42,-.012,age))
		pose_targets(age)
		t.stroke=maxf(0.,(.45 if key=="condenser" else .42)-age) if active and key in ["scale","condenser"] else 0.
		t.sounded=maxf(0.,.43-age) if active and key=="bell" else 0.
		t.water=.33 if active else .0
		if not western:
			if key=="ball":
				t.throw=square.length()
				t.wind=-age if age<0. and age>=game.Siege.SWING*-1. else 0.
				t.hit=active
				t.cooldown=maxf(0.,period-game.Siege.SWING-age) if active else 0.
			if key=="bore":
				t.since_shot=age if active else 10.
				t.elevation=atan2(.53-body.BASE.y,square.length())
				t.shafts=[[square.length()/cos(t.elevation)],[]]
			if key=="ferry_hand":
				t.yaw=0.
				t.side=1 if square.y>=0. else -1
				t.aim_at=Vector3(square.x,.53,square.y)
				t.since_shot=age if active else 10.
				t.landing_age=maxf(0.,age+.39)
			if key=="blade":
				t.throw=square.length()
				t.drop=maxf(0.,-age)
				t.lock=2 if age>=-t.wind and age<0. else -1
				if active:t.cooldown=maxf(0.,period-t.wind-age)
			if key=="nest":
				t.chairs=[]
				for k:int in t.hands:
					var elapsed:=age-.084*k
					var delta:=targets[k].position-preload("res://src/regional/line/extra_watch.gd").seat(k,t.hands)
					var yaw:float=atan2(delta.z,delta.x)+.485*(1.-smoothstep(-.31,0.,elapsed))
					t.chairs.append({"aim":targets[k].position,"yaw":yaw,"pulse":maxf(0.,period-elapsed) if elapsed>=0. else 0.})
			stock.local.sync(mount,game,now,2)
			# These visits are rig effects, so the 2D effect layer alone
			# cannot show them. Use the same local eye and load timing.
			if key in ["gang","capstan"]:
				if not harness:
					harness=Rope.new()
					mount.add_child(harness)
				var eye:Vector3
				if key=="gang":
					eye=body.socket(preload("res://src/regional/canal/sockets.gd").HEAD)
				else:
					eye=body.transform*Rope.mooring_eye(t.branch)
				harness.begin(1)
				harness.pull(eye,targets[0].transform*Vector3(.0,.3,.052),age/Rope.pull_time(key))
				harness.end()
			return
		var since:=age if active else INF
		if key=="winch":
			var rate:=Stroke.cable(age>=0 and u<.64,false,since)
			pitch.rotation.z+=rate*(now-last)
			var mate:=body.get_node_or_null("Fittings")
			if mate:mate.rotation.z-=rate*(now-last)*.646
			t.latch=1 if active and u<.64 else -1
			if not harness:
				harness=Rope.new()
				mount.add_child(harness)
			harness.begin(1)
			if t.latch>=0:
				harness.pay(Rope.exit_at(t,false),targets[0].position+Vector3.UP*.3,smoothstep(0.,.072,age),u*2.)
			harness.end()
		elif key=="comb":
			var out:=1.-Stroke.window(age,0.,.24,period,period+.24)
			pitch.rotation.z=Stroke.comb(out,since)
			strip.visible=out>.001
			strip.position=Vector3(square.x,.067,square.y-.57*(1.-out))
			strip.scale.z=.57*maxf(.002,out)
			stock.catalogue.splice(lead,body,pitch.get_meta("assembly").size,Vector3(square.x,.11,square.y-.57*(1.-.05*out)))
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
	func _ready():
		# Transparent viewport pixels already contain colour multiplied
		# by coverage. Applying alpha twice turns white vapour grey.
		var stock:=CanvasItemMaterial.new()
		stock.blend_mode=CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA
		for i in 3:
			var tile:=TextureRect.new()
			tile.texture=part[i].get_texture()
			tile.material=stock
			tile.position=Vector2(8+509*i,78)
			add_child(tile)
	func _draw():
		draw_rect(Rect2(Vector2.ZERO,SIZE),Color("172326"))
		draw_string(FACE,Vector2(24,57),caption,HORIZONTAL_ALIGNMENT_LEFT,-1,44,BONE)
		draw_string(FACE,Vector2(844,53),"UNION    /    LANE CHECK         35°       × 1",HORIZONTAL_ALIGNMENT_RIGHT,664,27,GOLD)
		for i in 3:
			var p:=Vector2(8+509*i,78)
			draw_rect(Rect2(p,CELL),Color("b8ae97"))
			draw_string(FACE,Vector2(p.x+13,692),part[i].title,HORIZONTAL_ALIGNMENT_LEFT,475,29,BONE if not i else GOLD)
		var pos:=12.+float(frame)/run*1512.
		draw_rect(Rect2(12,713,1512,5),Color("516363"))
		draw_rect(Rect2(12,713,pos-12.,5),Color("dda357"))
		draw_rect(Rect2(12.+float(STRIKE)/run*1512.,704,3,22),BONE)

func _initialize():call_deferred("run")

func run():
	R.Plate.Plan.magnification=3.
	var args:=OS.get_cmdline_user_args()
	folder=args[0]
	DirAccess.make_dir_recursive_absolute(folder)
	root.add_child(recording)
	var page:=SubViewport.new()
	page.size=SIZE
	page.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(page)
	var inspection:="--proof" in args
	if inspection:args.remove_at(args.find("--proof"))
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
		var out:=FileAccess.open(folder.path_join(key+".rgb"),FileAccess.WRITE) if not inspection else null
		recording._clips[key].save_to_wav(folder.path_join(key+".wav"))
		if key=="mortar":recording._clips.impact.save_to_wav(folder.path_join("impact.wav"))
		for frame in range(-1,row.run):
			row.frame=maxi(frame,0)
			for stand in row.part:stand.advance(row.frame)
			if inspection and frame not in [STRIKE-1,STRIKE+1,STRIKE+5]:continue
			row.queue_redraw()
			await RenderingServer.frame_post_draw
			if frame<0:continue
			var rgb:=page.get_texture().get_image()
			rgb.convert(Image.FORMAT_RGB8)
			if inspection:
				if rgb.save_png(folder.path_join(key+"-%02d.png"%frame))!=OK:quit(1);return
			else:out.store_buffer(rgb.get_data())
		if out:out.close()
		print("CYCLE ",key," ",row.run)
		for stand in row.part:stand.free()
		row.free()
	quit()
