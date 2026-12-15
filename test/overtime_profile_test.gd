extends SceneTree
## Checkpoint boundaries are deliberately constructed here. The replay
## suite exercises the same save paths after playing the opening shifts.
const Game=preload("res://src/game.gd")
const Profile=preload("res://src/profile.gd")
var path:="user://ot-proof-%d.json"%OS.get_process_id()
var checks:=0
var failures:=0

func check(ok:bool,why:String):
	checks+=1
	if not ok:
		failures+=1
		push_error(why)

func _initialize():
	quit(1)
	var p:=Profile.new(path)
	var first:=shift(0,1,1)
	check(not p.save_run(first),"A locked stop cannot save an extra shift")
	first.phase="lost"
	check(not p.finish(first) and p.overtime_best(0,1)==0,"A locked stop cannot earn a score")
	for i in Profile.playable_count():
		var campaign:=Game.new(i)
		campaign.phase="won"
		check(p.finish(campaign),"Ordinary clearance unlocks Overtime")
	p.prefs.music=37
	var prior:=p._records.duplicate(true)
	boundaries(p)
	check(p._records==prior and not p.seen_ending,"Overtime never awards stars or the harbour ending")
	scores(p)
	corruption(p)
	compatibility(p)
	for file in [path,path+".tmp"]:
		if FileAccess.file_exists(file):DirAccess.remove_absolute(file)
	print("Overtime profile: %d checks, %d failed"%[checks,failures])
	quit(int(failures>0))

func shift(stop:int,mode:int,wave:int)->Game:
	var g:=Game.new(stop,mode,0,{},false,true)
	g.wave=wave
	g.ledger.waves=Game.CLEAR_BONUS*(wave-1)
	g.scrap+=g.ledger.waves
	g._next_id+=50*(wave-1)
	return g

func boundaries(p:Profile):
	for stop in Profile.playable_count():
		for mode in Game.MODES.size():
			check(p.overtime_best(stop,mode)==0,"The record starts empty for every mode")
			for wave in [1,9,10,11,14,15,16,101]:
				var g:=shift(stop,mode,wave)
				var order:=g.dispatch().duplicate(true)
				var streams:=g.waves.size()
				check(p.save_run(g) and p.overtime_best(stop,mode)==wave-1,"Record only completed waves at %d"%wave)
				check(not p.checkpoint.has("formation") and not p.checkpoint.has("waves"),"Orders stay out of the checkpoint")
				var disk:=Profile.new(path)
				var restored:=disk.restore()
				check(restored!=null and restored.overtime and not restored.challenge,"Unambiguous variant for each receipt")
				if restored==null:continue
				check(restored.wave==wave and restored.mode==mode and restored.stop==stop and disk.overtime_best(stop,mode)==wave-1,"Continue has its own selector")
				check(restored.dispatch()==order and restored.waves.size()==streams,"Resume regenerates the same short dispatch")
				if wave>1:
					check(restored.stand_down() and disk.finish(restored) and not disk.has_run(),"Restored dispatch can stand down")
					check(disk.challenge_wins(stop)==0 and disk.record_for(stop)==p.record_for(stop),"No challenge or regular win on stand-down")
	# The upper bound needs no extra rows or simulation steps. Long-lived
	# equipment can exceed the old ten-wave damage and braking caps.
	var high:=shift(3,2,Profile.MAX_OVERTIME_WAVE)
	high.towers[0].braking=21000.
	high.towers[0].dealt=20000000
	high.towers[0].kills=12000
	high._next_tower=13000
	check(p.save_run(high),"Valid upper bound")
	var restored:=Profile.new(path).restore()
	check(restored!=null and restored.dispatch()==high.dispatch() and restored.towers[0].kills==12000,"Long counter round trip")
	check(FileAccess.get_file_as_bytes(path).size()<Profile.MAX_BYTES,"Bounded profile size")
	high.wave+=1
	check(not p.save_run(high),"Oversized wave refused before writing")
	check(not p.save_run(shift(0,0,0)),"Zero wave rejected")
	var mixed:=shift(0,0,1)
	mixed.challenge=true
	check(not p.save_run(mixed),"Challenge and Overtime are exclusive")

func scores(p:Profile):
	var short:=shift(1,2,17)
	check(p.save_run(short) and p.overtime_best(1,2)==100,"Restart never lowers the best")
	check(short.stand_down() and p.finish(short) and p.finish(short),"Repeated result is harmless")
	check(Profile.new(path).overtime_best(1,2)==100,"Early departure keeps the older best on disk")
	var lost:=shift(1,2,132)
	lost.phase="lost"
	lost.water=0
	check(p.finish(lost) and Profile.new(path).overtime_best(1,2)==131,"A loss banks the previous wave")
	check(p.overtime_best(1,0)==100 and p.overtime_best(0,2)==100,"Difficulty and stop records are independent")
	check(p.overtime_best(-1,0)==0 and p.overtime_best(2,3)==0,"Unknown stop or mode has no result")
	check(not p.prior_best(1),"Overtime is separate from prior campaign records")
	var in_flight:=shift(1,2,133)
	check(in_flight.start_wave() and not p.save_run(in_flight) and p.overtime_best(1,2)==131,"No mid-wave credit")
	var impossible:=shift(0,1,1)
	impossible.phase="won"
	check(not p.finish(impossible),"Cannot cash out at the opening gate")
	impossible.wave=2
	impossible.water=0
	check(not p.finish(impossible),"Dry reserve cannot stand down")

func read_fixture(data:Dictionary)->Profile:
	var out:=FileAccess.open(path,FileAccess.WRITE)
	out.store_string(JSON.stringify(data,"",true,true))
	out.close()
	return Profile.new(path)

func corruption(p:Profile):
	var g:=shift(0,1,101)
	check(p.save_run(g),"Fresh serialised receipt")
	var base:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(path))
	for change in [{"generator":0},{"generator":999},{"wave":0},{"wave":102},{"wave":1.25},{"completed":99},
		{"overtime":false},{"overtime":1},{"restriction":[]},{"challenge":true},{"wave":Profile.MAX_OVERTIME_WAVE+1,"completed":Profile.MAX_OVERTIME_WAVE}]:
		var bad:=base.duplicate(true)
		bad.checkpoint.merge(change,true)
		var disk:=read_fixture(bad)
		check(not disk.has_run() and not disk.checkpoint_notice.is_empty() and disk.overtime_best(0,1)==100 and disk.prefs.music==37,"Bad receipt leaves valid scores and preferences intact")
	for field in ["generator","completed","overtime"]:
		var bad:=base.duplicate(true)
		bad.checkpoint.erase(field)
		check(not read_fixture(bad).has_run(),"No missing "+field)
	var over:=base.duplicate(true)
	over.checkpoint.wave=201
	over.checkpoint.completed=200
	check(not read_fixture(over).has_run(),"No resume beyond the recorded high-water mark")
	var locked:=base.duplicate(true)
	locked.records[0]=[]
	var disk:=read_fixture(locked)
	check(not disk.has_run() and disk.overtime_best(0,1)==0,"No checkpoint or score for an uncleared stop")
	for value in [-1,12.5,101,Profile.MAX_OVERTIME_WAVE,"100",true,null,[]]:
		var bad:=base.duplicate(true)
		bad.overtime_records.deadwater[1].score=value
		disk=read_fixture(bad)
		check(not disk.has_run() and disk.overtime_best(0,1)==0 and disk.overtime_best(0,0)==100 and disk.record_for(0).wins==1,"Edited score isolated from neighbouring records")
	for value in [[],{},null,123,1.35,false,"wrong"]:
		var bad:=base.duplicate(true)
		bad.overtime_records.deadwater[1].receipt=value
		disk=read_fixture(bad)
		check(not disk.has_run() and disk.overtime_best(0,1)==0 and disk.overtime_best(0,2)==100,"Ill-typed or altered receipt rejected")
	var swapped:=base.duplicate(true)
	swapped.overtime_records.deadwater[1]=base.overtime_records.deadwater[2]
	check(not read_fixture(swapped).has_run(),"A score copied from another mode has no matching receipt")
	var remap:=base.duplicate(true)
	remap.stop_ids.reverse()
	remap.records.reverse()
	remap.checkpoint.stop=Profile.playable_count()-1
	disk=read_fixture(remap)
	check(disk.overtime_best(0,1)==100 and disk.overtime_best(1,2)==131 and disk.restore().stop==0,"Stable map identities survive registration changes")

func compatibility(p:Profile):
	for trial in [true,false]:
		var g:=Game.new(0,1,0,{},trial)
		check(p.save_run(g),"Original campaign or challenge accepted")
		var base:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(path))
		base.version=7
		base.erase("overtime_records")
		base.checkpoint.erase("overtime")
		var disk:=read_fixture(base)
		var restored:=disk.restore()
		check(restored!=null and not restored.overtime and restored.challenge==trial and disk.overtime_best(0,1)==0,"v1.3 Continue survives")
		check(disk.save() and Profile.new(path).has_run(),"Rewritten checkpoint remains valid")
		base.checkpoint.wave=11
		check(not read_fixture(base).has_run(),"Campaign and challenge still stop at ten")
		base.checkpoint=Profile._encode(shift(0,1,2))
		check(not read_fixture(base).has_run(),"A version seven save cannot claim Overtime")
	var fresh:=Game.new()
	check(p.save_run(fresh),"Standard unaffected by a stale high-water mark")
	var ordinary:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(path))
	ordinary.overtime_records={"deadwater":["broken",null,4]}
	check(read_fixture(ordinary).has_run(),"Corrupt optional records leave a normal Continue intact")
