extends SceneTree
## Optional long run. No fabricated late-wave state or income. A cleared
## profile grants access, then every command uses the normal play controls.
## godot --headless -s test/overtime_replay_test.gd -- [stop|all] [mode|all] [last]
## Defaults to Standard on each stop, ending after the first inspection.
## Use -- all 1 22 to cover the first two books and both handovers.
const Game:=preload("res://src/game.gd")
const Driver:=preload("res://test/defense.gd")
const Profile:=preload("res://src/profile.gd")
const Orders:=preload("res://test/legacy_orders.gd")
const PLANS:=[Driver.PLANS.Glass,Driver.QUARRY.Prism,Orders.CLOSED,Driver.COAST.Beacon]
const GATE_SIGHT:="m2 v1 u2 u2 u1 r3 v3 u3 r4 v4 u4 x5 v5 u5 f1 u6 u6"
# The return pair occupies pad 07. Move the extra Ratchet to pad 02,
# which is open in Overtime. Drought keeps the original extension.
const RETURN_EXTENSION:="r1 v7 u7 f8 u8 u8 m9 u9 u9 f10 v10 u10 x7 u11 u11"
# If the first refit list is full, bring up reserves at the remaining
# surveyed positions. Salt has no spare pads after the last refit.
const BACKUP:=[[16,15,12,13,11,8],[15,0,12,7,8],[],[10,11,3,12]]
const TIMEOUT:=180.
const FRAME:=.125
var checks:=0
var failed:=0
var label:=""

func check(ok:bool,why:String)->bool:
	checks+=1
	if not ok:
		failed+=1
		push_error(label+" / "+why)
	return ok

func _initialize():
	quit(1)
	var args:=OS.get_cmdline_user_args()
	var last:=int(args[2]) if args.size()>=3 else 15
	if not check(last>=15,"Run through at least the first book"):return
	var runs:=0
	for stop in PLANS.size():
		if args.size()>0 and args[0]!="all" and int(args[0])!=stop:continue
		for mode in 3:
			if args.size()<2 and mode!=1:continue
			if args.size()>=2 and args[1]!="all" and int(args[1])!=mode:continue
			var path:="user://overtime_%d_%d_%d.json"%[OS.get_process_id(),stop,mode]
			replay(stop,mode,last,path)
			if FileAccess.file_exists(path):DirAccess.remove_absolute(path)
			runs+=1
	check(runs>0,"No matching contract")
	print("Overtime replays: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))

# Compare decisions and receipts, not object identities or the angular
# rounding of a swivel carried through a JSON round trip.
func snapshot(g:Game)->Array:
	var rigs:=[]
	for tower in g.towers:
		rigs.append([tower.id,tower.type,tower.level,tower.branch,tower.priority,tower.kills,tower.dealt])
	return [g.stop,g.mode,g.overtime,g.wave,g.phase,g.water,g.scrap,g.loadout,g.pickups,g.ledger,rigs,g.rules.encode(g)]

func reserve(d:Driver):
	var g:=d.g
	if d.orders or g.wave<=10:return
	for tower in g.towers:
		while tower.level<3:
			if not g.upgrade(tower.id,0):return
	var wings:=str(g.dispatch().formation).count("k")
	var air:="flak" if "flak" in g.loadout else "repeater"
	var unit:="sight" if g.inspection() or wings<4 else air
	for bay in BACKUP[g.stop]:
		if not g.build(g.map.sites[bay],unit):continue
		var tower:Dictionary=g.towers.back()
		if unit=="sight":g.set_priority(tower.id,"strongest")
		while tower.level<3:
			if not g.upgrade(tower.id,int(unit==air)):return
		break

func issue(d:Driver):
	if d.g.fan and d.g.wave>d.bearings.size():
		# Reset the fan from an actual build interval, using established
		# bearings aimed at alternating entrances.
		d.bearings.append(Driver.FAN_AIMS[(d.g.wave-1)%Driver.FAN_AIMS.size()])
	d.prepare()
	if d.g.wave>10 and d.g.water<6 and d.g.can_repair():
		d.g.repair()
	reserve(d)

func play(d:Driver,speed:int)->Dictionary:
	var g:=d.g
	var n:=g.wave
	var inspection:=g.inspection()
	var forecast:=g.dispatch().duplicate(true)
	var bodies:=str(forecast.formation).replace(" ","").length()
	var peak:=0
	var leaked:={}
	var opening:=g.water
	var deployed:=0
	var local_machine:=""
	issue(d)
	var opening_crew:=g.towers.size()
	if not check(g.start_wave(),"launch %d"%n):return {}
	check(not g.stand_down(),"No cashing out during train %d"%n)
	# Decisions stay one quarter of a simulated second apart. At 2x the
	# clock receives one 125 ms frame, at 1x it receives two of them.
	while g.phase=="wave" and d.clock<TIMEOUT:
		d.act()
		if n>10 and d.last_wash!=n and g.spill_ready():
			for e in g.enemies:
				if (inspection and e.type=="boss" and not e.warning and e.distance>g.map.distances.back()*.68) or (not inspection and g.scrap>=g.spill_cost()+Game.START_SCRAP and e.jammed and e.type in Game.HEAVIES and e.x>-10):
					if g.use_spill(Vector2(e.x,e.z)):
						d.last_wash=n
						d.spills+=1
						break
		for tick in (2 if speed==1 else 1):
			g.step(FRAME*speed)
		d.clock+=2.*FRAME
		d.elapsed+=2.*FRAME
		peak=maxi(peak,g.enemies.size())
		if inspection and not local_machine:
			for e in g.enemies:
				if e.type=="boss":
					local_machine=e.get("name",e.type)
					break
		for event in g.events:
			if event.kind=="leak":leaked[event.type]=leaked.get(event.type,0)+1
			if event.kind=="kill" or event.kind=="leak":deployed+=1
		g.events.clear()
	if g.phase=="build":
		for w in g.wrecks.duplicate():g.collect(w.id)
	check(g.phase in ["lost","build"] and d.clock<TIMEOUT,"Train %d drains within %.0fs"%[n,TIMEOUT])
	check(g.wave==n+int(g.phase=="build"),"Count only a completed train %d"%n)
	check(g.water>0 if g.phase=="build" else g.water==0,"Water agrees with result")
	if n>10:
		check(peak<=Game.Overtime.LIMIT,"Live traffic cap, train %d"%n)
	if g.phase=="build":
		if inspection:
			check(local_machine==g.convoy.X.get("name","boss"),"Local inspection actually went through dispatch")
		check(g.enemies.is_empty() and g.pending.is_empty(),"Empty road after %d"%n)
		check(deployed==bodies,"Every listed cab accounted for on train %d"%n)
	var row:={"wave":n,"name":forecast.name,"inspection":inspection,"scale":snappedf(forecast.scale,.001),
		"machine":local_machine,"start_crews":opening_crew,"spills":d.spills,"expected":bodies,"resolved":deployed,"seconds":d.clock,"peak":peak,"speed":speed,"crews":g.towers.size(),
		"water":g.water,"from":opening,"scrap":g.scrap,"leaks":leaked,"phase":g.phase}
	return row

func replay(stop:int,mode:int,last:int,path:String):
	var dry_exchange:=stop==2 and mode==2
	var name:String=Driver.OT_NAMES[stop]
	if stop==2:name="Gate sight" if dry_exchange else "Return pair"
	label="%s / %s / %s"%[Profile.stop_name(stop),Game.MODES[mode],name]
	var profile:=Profile.new(path)
	var regular:=Game.new(stop,mode)
	# Only seed access. No score, money, towers or checkpoint from this
	# fixture is carried into the shift.
	regular.phase="won"
	if not check(profile.finish(regular),"regular clear unlocks shift"):return
	var stars:=profile.total_stars()
	var d:=Orders.pilot(PLANS[stop])
	if dry_exchange:
		# Long sight on pad 02 covers both sides of the Rail jack's rush.
		# Focus the Ratchets and save the repair money for its warning.
		d.orders=GATE_SIGHT.split(" ",false)
		d.final_anchors=true
		d.use_repairs=false
	d.g=Game.new(stop,mode,0,{},false,true)
	check(d.g.overtime and not d.g.stand_down(),"No score on a fresh shift")
	for n in range(1,last+1):
		if dry_exchange:d.use_spills=n==10
		var g:=d.g
		var row:=g.dispatch().duplicate(true)
		if not check(g.wave==n and g.phase=="build","Build before %d"%n):return
		check(g.inspection()==(n>=10 and n%5==0),"Inspection schedule %d"%n)
		if n<=10:
			check(row==regular.waves[n-1],"Authored timetable %d"%n)
		else:
			var count:=str(row.formation).replace(" ","").length()
			check(count>0 and count<=96 and row.spacing>0. and row.gap>=0. and is_finite(row.scale) and row.scale>0.,"Bounded dispatch %d"%n)
			check(str(row.formation).count("X")==int(g.inspection()),"Local machine only on the inspection")
		var twin:Driver
		if n>=11 and (n%5==1 or g.inspection()):
			if not check(profile.save_run(g),"Checkpoint after %d"%(n-1)):return
			profile=Profile.new(path)
			var resumed:=profile.restore()
			if not check(resumed!=null,"Read checkpoint for %d"%n):return
			check(profile.overtime_best(stop,mode)==n-1,"Bank only through wave %d"%(n-1))
			check(resumed.dispatch()==row and snapshot(resumed)==snapshot(g),"Restore crew, reserve and next convoy for %d"%n)
			if n==11:
				var extra:String=RETURN_EXTENSION if stop==2 and not dry_exchange else Driver.OT_EXTENSIONS[stop]
				d.orders.append_array(extra.split(" ",false))
				# Continue the original in parallel for one full generated
				# train. This catches hidden state omitted by the checkpoint.
				twin=Orders.pilot(PLANS[stop])
				twin.g=g
				twin.orders=d.orders.duplicate()
				twin.final_anchors=d.final_anchors
				twin.use_repairs=d.use_repairs
				twin.use_spills=d.use_spills
				twin.signed_out=true
				twin.elapsed=d.elapsed
				twin.births=d.births.duplicate()
			d.g=resumed
		var result:=play(d,1 if n<=10 else 2)
		print("OT ",stop," ",mode," ",JSON.stringify(result))
		if not result:return
		if twin:
			play(twin,1)
			check(snapshot(d.g)==snapshot(twin.g),"Restored 2x train agrees with uninterrupted 1x")
		if d.g.phase=="lost":
			check(n>10,"Opening order must reach Overtime")
			break
	if d.g.phase=="build":
		check(d.g.stand_down() and d.g.phase=="won","Stand down at the last paid break")
	var score:=d.g.wave-1
	if score>=15:check(d.g.towers.size()>=7,"Built extra positions from earned receipts")
	check(d.g.phase in ["won","lost"] and d.g.run_summary().stars==0,"Overtime awards no stars")
	check(profile.finish(d.g),"Close the ledger")
	profile=Profile.new(path)
	check(profile.overtime_best(stop,mode)==score and not profile.has_run(),"Persist last completed wave only")
	check(profile.total_stars()==stars and profile.challenge_wins(stop)==0,"Separate campaign and challenge records")
	print("SHIFT ",label," / ",d.g.phase," / score ",score," / reserve ",d.g.water," / scrap ",d.g.scrap)
