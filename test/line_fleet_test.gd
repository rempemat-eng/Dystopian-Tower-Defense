extends SceneTree
## Campaign counterpart to the original rig, door, paint and recovery tests.
## Exercise the live scene so changing the renderer cannot strand this test.
const Game=preload("res://src/game.gd")
const Delivery=preload("res://src/line_rigs.gd").Delivery
const Line=preload("res://src/line_vehicle.gd")
const Roster:={"bike":"wheel","hauler":"wheel","scrapper":"hook","crawler":"drill",
	"kite":"prop","tipper":"hopper","flatbed":"ramp","tender":"screw","buggy":"brakelid",
	"collector":"plough","rake":"bucket","jack":"boom","tug":"lantern"}
var seen:={}
var failed:=0
var checks:=0
var app
var board
func check(ok:bool,msg:String):
	checks+=1
	if not ok:
		push_error(msg)
		failed+=1

func _initialize():call_deferred("run")

func exercise(g:Game,vehicle:Dictionary):
	var rig:Delivery=board.instances[vehicle.id]
	var v:Line=rig.van
	var key:=v.key
	seen[key]=true
	var nameplate:=board.portraits.get_node(key.capitalize()) as Line
	check(nameplate.bed.paint.mesh==v.bed.paint.mesh,key+" shared with the guide")
	check(nameplate.bed.enamel!=v.bed.enamel,key+" private damage paint")
	var natural:=v.bed.limits.size*v.unit
	check(natural.x<=vehicle.length+.0001,key+" length")
	check(natural.z<=1.04 or key=="kite",key+" in-lane width")
	check(v.parts(Roster[key]).size()>0,key+" main joint")
	# The sealed Auger has opaque louvres. The Picker has a driver,
	# a rigger and a lookout. Never leave an unseated head on the tracks.
	var workers:int={"crawler":0,"scrapper":3,"hauler":2}.get(key,1)
	check(v.parts("look").size()==workers,key+" exposed operator count")
	check(rig.trial==null and not vehicle.has("trial"),key+" campaign job")
	check(v.bed.paint.mesh.surface_get_array_len(0)>6000,key+" visible material stock")
	var paused:=[]
	for j in v.bed.joints:
		check(j.transform.is_finite() and is_equal_approx(j.basis.determinant(),1.0),key+" rigid "+j.kind)
		paused.append(j.transform)
	var frozen:=rig.transform
	board.sync(g,.6)
	for j in v.bed.joints.size():
		check(paused[j].is_equal_approx(v.bed.joints[j].transform),key+" paused "+v.bed.joints[j].kind)
	check(rig.transform.is_equal_approx(frozen),key+" paused position")
	if key=="kite":
		check(rig.has_node("WingShadow") and not rig.shade,"single airborne shadow")
		check(absf(rig.position.y-vehicle.height-Game.Map.glider_height(vehicle.flight)-vehicle.get("deck_rise",0.))<.165,"flight height")
		check(v.bed.enamel.get_shader_parameter("wing"),"woven canvas material")
	else:check(rig.shade!=null,key+" contact")
	if key=="crawler":check(not rig.shade.visible and not v.visible,"underground")
	if key=="tender":check(v.deployment==1. and not rig.shade.visible and v.parts("float").size()==2,"both pods")
	if key=="buggy":check(v.parts("brakelid")[0].rotation.z<-1.3,"braking")
	if key=="flatbed":check(v.parts("ramp")[0].rotation.z<-.20,"recovery ramp")
	if key=="tipper":check(v.parts("hopper")[0].rotation.z<-.10,"working hopper")
	if key=="jack":
		var shoe=v.parts("stabiliser")[0]
		check(absf(shoe.position.z)>.23,"support released")
	if key in Line.FINALS:
		var panels:=v.parts("plate")
		check(panels.size()==(8 if key=="jack" else 4),key+" plates")
		check(panels.filter(func(j):return j.visible).size()==3,key+" warning armor")
		for j in panels:
			if j.visible:
				var inside:Vector3=j.pivot-Vector3.BACK*signf(j.pivot.z)*.259
				check((j.transform*inside).y>j.pivot.y+.2,key+" shield rises clear of the diagonal support")
		if key=="rake":check(v.parts("embers")[0].visible,"heat before burst")
		if key=="tug":check(v.parts("lens")[0].visible,"search beam before shutoff")

func stop_test(stop:int):
	var g:=Game.new(stop)
	for ticket in g.convoy:
		var unit:Dictionary=g.convoy[ticket]
		var e:=g._make_enemy(unit,unit.hp)
		e.distance=18.+e.id*3.
		g._position(e)
	board.sync(g,0.)
	for e in g.enemies:
		e.distance+=.7
		g._position(e)
		if e.type=="boss":
			e.warning=.8
			e.armor=3
		if e.type=="buggy":e.chute=1.
		if e.type=="flatbed":e.working=true
		if e.type=="tender":e.afloat=true
		if e.type=="crawler":
			e.burrowed=true
			e.burrowed=true
	board.sync(g,.6)
	for e in g.enemies:exercise(g,e)
	var boss:Dictionary=g.enemies.filter(func(e):return e.type=="boss")[0]
	var rig:Delivery=board.instances[boss.id]
	boss.armor=1
	boss.warning=0.
	boss.hp-=1
	board.animate({"kind":"rush"},.71)
	board.sync(g,.71)
	check(rig.van.discharge==.71 and rig.struck==.71,"final duty impact")
	check(rig.van.parts("plate").filter(func(j):return j.visible).size()==1,"lost doors stay off")
	board.sync(g,1.42)
	check(rig.van.bed.strike==0.,"flash decays")
	for tier in [0,1,2]:
		board.set_quality(tier)
		board.sync(g,1.42)
		for e in g.enemies:
			var van:Line=board.instances[e.id].van
			check(van.bed.low==(tier==0),van.key+" material tier")
	if stop==2:
		var truck:Dictionary=g.enemies.filter(func(e):return e.type=="flatbed")[0]
		var earlier=board.instances[truck.id]
		truck.type="buggy"
		board.sync(g,1.43)
		check(board.instances[truck.id]!=earlier and board.instances[truck.id].van.key=="buggy","replacement keeps serial")
	var tanker:Dictionary=g.enemies.filter(func(e):return e.type=="hauler")[0]
	var cast:Line=board.instances[tanker.id].van
	g._kill(tanker)
	var load_:Dictionary=g.wrecks.back()
	for i in 22:
		load_.weave=clampf((i-10)*.09,0.,.9)
		load_.hooked=i>10
		board.sync(g,1.5+.05*i)
		var part:Delivery=board.instances[(1<<32)+tanker.id]
		var van:=part.van
		check(cast.issued==van.issued and cast.bed.paint.mesh==van.bed.paint.mesh,"same donor after crash")
		var h:=INF
		var edge:=0.
		for yz in van.bed.profile:
			var p:Vector3=van.bed.transform*Vector3(van.center.x,yz.x,yz.y)
			h=minf(h,p.y)
			edge=maxf(edge,absf(p.z))
		check(absf(h)<.0001 and edge<.87,"support and rail clearance on tip "+str(edge))
		check(Vector2(part.position.x,part.position.z).distance_to(Game.Map.anchor(load_))<.0002,"wreck and tow point")

func pause_and_turn():
	for stop in [2,3]:
		var g:=Game.new(stop)
		var e:=g._make_enemy(g.convoy.d if stop==2 else g.convoy.t,100)
		e.working=true
		e.afloat=stop==3
		var last:=g._make_enemy(g.convoy.X,400)
		last.warning=.8
		board.sync(g,0.)
		var van:Line=board.instances[e.id].van
		check(van.deployment==1.,"Cold pause keeps a working rig deployed")
		if stop==2:check(board.instances[last.id].van.lift<-.1,"Jack stays lowered")
	var g:=Game.new()
	var r:=g._make_enemy(g.convoy.r,84)
	board.sync(g,0.)
	r.distance+=.15
	r.angle-=.07
	board.sync(g,.1)
	var rig:Delivery=board.instances[r.id]
	for j in rig.van.parts("wheel"):
		if j.steer:
			var yaw:=atan2(j.basis.z.x,j.basis.z.z)
			check(yaw>0. and yaw<.239,"Wheel steers into the bend")

# Ask the actual viewport camera for each socket's logical pixel. This
# independently includes pan, bank, stance and the Fit transform on world.
func _pixel(part:MeshInstance3D,at:Vector3)->Vector2:
	return board.stage_camera.unproject_position(part.global_transform*at)*1280./board.size.x

func cables():
	const Map=Game.Map
	const Fx=preload("res://src/fx.gd")
	var fx:Fx=app.effects_layer
	var g:=Game.new(2)
	var picker:=g._make_enemy(g.convoy.s,78)
	var truck:=g._make_enemy(g.convoy.d,107)
	var boss:=g._make_enemy(g.convoy.X,380)
	var old_pitch:=Map.pitch
	var old_zoom:=Map.magnification
	var old_pan:=Map.translation
	var clock:=0.
	for e in [picker,truck,boss]:
		e.x=1.37*e.id
		e.z=.42*e.id
		e.height=1.12
		e.incline=.146
		e.axle_rise=.048
	board.sync(g,clock)
	for angle:float in Map.TILTS:
		Map.pitch=angle
		for z:float in [1.,Map.PLAY_ZOOM,3.]:
			Map.magnification=z
			Map.translation=Vector2(57,-31)
			board.set_view(z,Map.translation,true)
			for pull in [false,true]:
				picker.hook=-1 if pull else 52
				picker.tow=52 if pull else -1
				truck.working=true
				boss.warning=.3 if pull else 1.4
				boss.rush=.4 if pull else 0.
				for e in [picker,truck,boss]:
					e.angle+=.58
					e.distance+=.38
				clock+=.23
				board.sync(g,clock)
				var jack:Line=board.instances[boss.id].van
				var flatbed:Line=board.instances[truck.id].van
				var derrick:Line=board.instances[picker.id].van
				var magnet:=Fx.BossSignals.magnet(boss,fx._vehicle_socket(boss,"jack"))
				var light:=Fx.Exchange.work_light(truck,fx._vehicle_socket(truck,"flatbed"))
				# Centre of the illuminated hoop, fifth bend of the hook
				# and midpoint of the mast beacon in the actual model stock.
				var coil:=_pixel(jack.parts("coil")[0],Vector3(-3.091,3.024,0))
				var hook:=_pixel(derrick.parts("hook")[0],Vector3(5.518,2.405,0))
				var beacon:=_pixel(flatbed.bed.paint,Vector3(.811,2.599,.812))
				check(magnet.distance_to(coil)<.02,"Jack cable follows its swinging magnet")
				check(light.distance_to(beacon)<.02,"Repair lead follows the sprung work light")
				check(fx._picker_eye(picker).distance_to(hook)<.02,"Picker line follows paid and taut tackle")
	var trial:=picker.duplicate()
	trial.trial="picker"
	check(fx._picker_eye(trial).is_equal_approx(Map.actor(trial)-Map.lift(.5*Map.vehicle_height())),"Do not tether a trial Picker to an old campaign rig with the same serial")
	truck.type="buggy"
	board.sync(g,clock)
	check(not fx._vehicle_socket(truck,"flatbed").is_finite(),"A recovery handoff cannot leave a stale beacon")
	var dry:=preload("res://src/trial_game.gd").new()
	var driver:=dry._make_enemy(dry.convoy.s,78)
	board.sync(dry,clock)
	for angle:float in Map.TILTS:
		Map.pitch=angle
		for z:float in [1.,Map.PLAY_ZOOM,3.]:
			Map.magnification=z
			board.set_view(z,Map.translation,true)
			for pull in [false,true]:
				driver.hook=-1 if pull else 52
				driver.tow=52 if pull else -1
				driver.angle+=.46
				driver.distance+=.54
				clock+=.21
				board.sync(dry,clock)
				var found:=false
				for part in board.instances[driver.id].trial.beds[0].joints:
					if part.kind=="hook":
						var tip:=_pixel(part,Vector3(5.518,2.405,0))
						found=fx._picker_eye(driver).distance_to(tip)<.02
				check(found,"Dry Road cable stays inside moving hook")
	Map.pitch=old_pitch
	Map.magnification=old_zoom
	Map.translation=old_pan
	board.set_view(old_zoom,old_pan,true)

# Trace endpoints and the navigation cue start at the simulated route
# altitude. Compare them to a real camera projection of the moving wing.
# Permit the small periodic heave, but never a missing route or deck rise.
func flights():
	const Map=Game.Map
	const Fx=preload("res://src/fx.gd")
	var old_pitch:=Map.pitch
	var old_zoom:=Map.magnification
	var old_pan:=Map.translation
	var clock:=0.
	for stop in 4:
		var g:=Game.new(stop)
		var wing:=g._make_enemy(g.convoy.k,100)
		for wave in [4,9]:
			g.wave=wave
			var total:float=g.map.distances.back()
			for i in 3:
				Map.pitch=Map.TILTS[i]
				Map.magnification=[1.,Map.PLAY_ZOOM,3.][i]
				Map.translation=Vector2(-55,18)
				board.set_view(Map.magnification,Map.translation,true)
				for d in [0.,1.7*g.map.glide_ratio(wave),total*.48,total-1.6*g.map.glide_ratio(wave),total]:
					wing.distance=d
					g._position(wing)
					clock+=.21
					board.sync(g,clock)
					var rig:Delivery=board.instances[wing.id]
					var origin:Vector3=rig.global_position+Vector3.UP*.51*Map.vehicle_height()
					var pixel:Vector2=board.stage_camera.unproject_position(origin)*1280./board.size.x
					var tower:={"type":"repeater","id":-5,"x":1.,"z":2.,"level":1,"branch":-1}
					g._trace(tower,wing,{},"",0.)
					var shot:Dictionary=g.events.back()
					var impact:=Map.screen(Vector2(shot.tx,shot.tz))-Map.lift(shot.target_height)-Vector2(0,Fx._impact_lift(shot))
					var cue:=Map.actor(wing)-Vector2(0,Map.glider_lift(wing.flight))
					check(impact.distance_to(cue)<.01,"Glider cue and shot disagree")
					check(impact.distance_to(pixel)<Map.lift(.154*wing.flight).y+.02,"%s wave %s at %.2f m misses the Glider by %.2f pixels"%[g.map.title,wave,d,impact.distance_to(pixel)])
	Map.pitch=old_pitch
	Map.magnification=old_zoom
	Map.translation=old_pan
	board.set_view(old_zoom,old_pan,true)

func run():
	app=preload("res://main.tscn").instantiate()
	app.profile_path=""
	root.add_child(app)
	app.set_process(false)
	board=app.rigs
	for stop in 4:
		stop_test(stop)
		await process_frame
	pause_and_turn()
	flights()
	cables()
	check(seen.size()==Roster.size(),"all 13 campaign models")
	app.sound._music.stop()
	app.free()
	print("Line vehicles: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
