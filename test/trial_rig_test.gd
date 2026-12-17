extends SceneTree
## Exercise actual render sync, including a live roster after the gated trial.
const Rigs=preload("res://src/rigs.gd")
const Fleet=Rigs.Trial
const Bar=Fleet.Drawbar
const Game=Rigs.Game
const VEHICLES={"runner":"b","breaker":"r","picker":"s","auger":"c","bowser":"h","chief":"r","train":"X"}
const MOVING={"runner":"wheel","breaker":"shoe","picker":"hook","auger":"drill","bowser":"wheel","chief":"flag","train":"wheel"}
const LENGTHS={"runner":1.2,"breaker":1.51,"picker":1.47,"auger":2.05,"bowser":2.05,"chief":1.8,"train":6.55}
var checks:=0
var failures:=0
var scene:Rigs
var g:=Game.new(0)
var convoy:={}
var clock:=0.

func _initialize():call_deferred("run")
func check(ok:bool,label:String):
	checks+=1
	if ok:return
	push_error(label)
	failures+=1

func sync(dt:float):
	clock+=dt
	scene.sync(g,clock)

func drive(job:String)->Fleet.Drive:
	return scene.instances[convoy[job].id].trial

func joint(job:String)->Fleet.Joint:
	for part in drive(job).beds[0].joints:
		if part.kind==MOVING[job]:return part
	return null

func fittings():
	var before:={}
	for job in VEHICLES:
		var actor:=drive(job)
		var bed:=actor.beds[0]
		var geometry:Dictionary=Fleet._stock[job]
		check(bed.paint.visible and bed.contact.visible and bed.paint.mesh!=null,job+" has finished body and contact")
		check(is_equal_approx(geometry.bounds.size.x*actor.unit,LENGTHS[job]),job+" uses the measured envelope")
		check(bed.paint.mesh.get_surface_count()==1 and bed.paint.mesh.surface_get_array_len(0)>6000,job+" full detail")
		check(joint(job)!=null,job+" articulated fitting")
		if joint(job):before[job]=joint(job).transform
		convoy[job].distance+=.23
		g._position(convoy[job])
	convoy.chief.flag=1.9
	convoy.breaker.compression=1.
	convoy.picker.hook=10
	for e in g.enemies:e.hp-=1
	sync(.08)
	for job in before:
		check(not joint(job).transform.is_equal_approx(before[job]),job+" responds to movement")
		before[job]=joint(job).transform
		check(drive(job).beds[0].strike>0.,job+" cab damage cue")
	check(drive("train").beds[2].strike==0.,"A tractor hit leaves the rear tank alone")
	sync(0.)
	for job in before:check(joint(job).transform.is_equal_approx(before[job]),job+" held under pause")
	convoy.train.tank_hp-=13
	sync(.24)
	var train:=drive("train")
	check(train.beds[2].strike>0. and train.beds[1].strike==0. and train.beds[0].strike==0.,"A coupling hit lights only its tank")
	sync(0.)
	check(train.beds[2].strike>0.,"An impact holds on pause")
	convoy.auger.burrowed=true
	sync(.22)
	check(not drive("auger").beds[0].visible and not drive("auger").beds[0].contact.visible,"Buried Auger hides both body and contact")
	convoy.auger.burrowed=false
	sync(.22)
	check(drive("auger").beds[0].visible and drive("auger").beds[0].contact.visible,"Auger returns from a dig")
	for tier in [0,1,2]:
		scene.set_quality(tier)
		scene.set_view([1.,1.65,3.][tier],Vector2.ZERO)
		sync(.1)
		for job in VEHICLES:
			var actor:=drive(job)
			check(actor.beds[0].low==(tier==0),job+" material preset")
			check(actor.get_parent_node_3d().scale.is_equal_approx(Vector3.ONE),job+" locked physical size")
			check(actor.beds[0].strike==0.,job+" flash cleared")

func articulation():
	var train:=drive("train")
	var e:Dictionary=convoy.train
	var curve:=train.bar
	var max_error:=0.
	var valid:=true
	var stop:float=g.map.distances[-1]
	for s in [-.25,0.,.21,3.6,43.,81.,97.,98.47,105.,stop]:
		e.distance=s
		g._position(e)
		sync(.04)
		for k in 2:
			var pin:=Vector3(Bar.ANCHOR[k+1],1.2,0.)
			var a:=train.beds[k].global_transform*pin
			var b:=train.beds[k+1].global_transform*pin
			max_error=maxf(max_error,a.distance_to(b))
		var axles:=curve.train_axles(s)
		valid=valid and axles[0]==s and axles[1]<s and axles[2]<axles[1] and curve.tail(s,2)<axles[2]
		valid=valid and curve.tail(s,0)>curve.tail(s,1) and curve.tail(s,1)>curve.tail(s,2)
	check(valid and max_error<.00002,"Actual train meshes meet at both pins, error %.8f"%max_error)
	check(Fleet._stock.train.bounds.is_equal_approx(Bar.BOUNDS),"Offline geometry agrees with simulation scale")
	e.distance=98.47
	g._position(e)
	sync(.04)
	for k in [2,1]:
		e.tank_hp-=9
		sync(.025)
		check(train.beds[k].strike>0.,"The exposed tank responds before release")
		var release:=train.beds[k].global_transform
		e.tanks-=1
		e.tank_hp=e.tank_max if e.tanks else 0
		var drop:={"id":700+k,"owner":-1,"release_station":e.distance,"trial":"train","tank":k,"distance":curve.train_axles(e.distance)[k],"segment":0}
		g._position(drop)
		g.wrecks.append(drop)
		sync(.01)
		check(train.beds[e.tanks].strike==0.,"A newly exposed tank or cab cannot inherit the last hit")
		var load_rig:Rigs.Rig=scene.instances[(1<<32)+drop.id]
		var bed:=load_rig.trial.beds[0]
		check(bed.paint.mesh==train.beds[k].paint.mesh,"Same tank on uncoupling")
		check(bed.global_transform.is_equal_approx(release),"No turn or position jump as a tank leaves its pin")
		check(not train.beds[k].visible and not train.beds[k].contact.visible,"Detached tank leaves no double shadow")
		for i in 8:
			sync(.06)
			var low:=INF
			for p in bed.profile:
				var v:=bed.transform*Vector3(bed.limits.get_center().x,p.x,p.y)
				low=minf(low,v.y)
			check(absf(low)<.0001,"Rolling tank supported at every sample")
	check(train.beds[0].visible,"Cab survives both couplings")
	var tank:Dictionary=convoy.bowser
	var skin:=drive("bowser").beds[0].paint.mesh
	g.enemies.erase(tank)
	g.wrecks.append({"id":tank.id,"owner":convoy.picker.id,"trial":"bowser","angle":tank.angle,"x":tank.x,"z":tank.z,"hooked":true,"weave":.55})
	sync(.1)
	var fallen:Rigs.Rig=scene.instances[(1<<32)+tank.id]
	check(not scene.instances.has(tank.id) and fallen.trial.beds[0].paint.mesh==skin,"Towed Bowser keeps body and retires live rig")

func run():
	quit(1)
	scene=Rigs.new()
	root.add_child(scene)
	var n:=0
	for job in VEHICLES:
		var e:=g._make_enemy(g.convoy[VEHICLES[job]],100)
		e.distance=14.+5.*n if job!="train" else 98.47
		e.trial=job
		if job=="train":
			e.tanks=2
			e.tank_hp=145
			e.tank_max=145
		g._position(e)
		convoy[job]=e
		n+=1
	sync(0.)
	fittings()
	articulation()
	var resumed:=Game.new(0)
	var auger:=resumed._make_enemy(resumed.convoy.c,100)
	auger.trial="auger"
	auger.burrowed=true
	scene.sync(resumed,3.)
	var tunnel:Fleet.Drive=scene.instances[auger.id].trial
	check(not tunnel.beds[0].visible and not tunnel.beds[0].contact.visible,"An Auger already in a dig stays below ground during a paused join")
	auger.burrowed=false
	scene.sync(resumed,3.22)
	check(tunnel.beds[0].visible and tunnel.beds[0].contact.visible,"A previously buried Auger resurfaces with its shadow")
	var ordinary:=Game.new(0)
	var first:=ordinary._make_enemy(ordinary.convoy.b,48)
	scene.sync(ordinary,0.)
	check(scene.instances[first.id].trial==null and scene.instances[first.id].running!=null,"Trial never changes the ordinary rider")
	scene.free()
	print("Trial stock: ",checks," checks, ",failures," failed")
	quit(int(failures>0))
