extends SceneTree
## Keep the scale comparison reproducible against 1.0, including both quarry grades.
const Game=preload("res://src/game.gd")
const Map=Game.Map
var checks:=0
var failed:=0

func check(ok:bool, label:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(label)

func _survey():
	for i in 4:
		var m=Map.new(i)
		for grade in (2 if m.merge>=0 else 1):
			var lengths:Array=m.lengths(grade)
			var ratio:float=(lengths.back()-lengths[0])/[85.31,71.08 if grade==0 else 72.96,58.39,87.05][i]
			check(ratio>=1.5 and ratio<=2.,m.title+" road length")
			for p in m.route(grade):
				if absf(p.x)<=Map.ENTRY_LIMIT:
					check(Rect2(0,86,1280,524).has_point(Map.screen(p)),m.title+" visible lane at fit")
					check(m.spill_site(p),m.title+" accepts a release at every in-bounds lane sample")
		for site in m.sites:
			check(m.buildable(site),m.title+" placement "+str(site))
		if m.equipment.restriction=="pad":
			check(m.sites.size()==11,"Rail yard uses eleven pads")
		else:
			# Keep the historic half-metre grid for single roads. The quarry's
			# two narrow benches need quarter-metre sampling along both grades.
			var samples:=4 if m.merge>=0 else 2
			var area:=0.
			for x in range(-27*samples,27*samples+1):
				for z in range(-13*samples,13*samples+1):
					if m.buildable(Vector2(x,z)/samples):area+=1./(samples*samples)
			var ratio:float=area/[192.8125,157.625,1.,156.1875][i]
			check(ratio>1.5 and ratio<2.,m.title+" usable building area")
	var g:=Game.new(1)
	for grade in 2:
		var e:=g._make_enemy(g.convoy.r,100,grade)
		check(not Game._targetable("repeater",e),"An unseen approach grants no free shots")
		e.x=Map.ENTRY_LIMIT*(1 if grade else -1)
		check(Game._targetable("repeater",e),"Both margins open on the same frame")

func _overpass():
	var g:=Game.new(3)
	g.start_wave()
	var top:=g._make_enemy(g.convoy.h,100)
	var bank:=g._make_enemy(g.convoy.h,100)
	top.distance=g.map.distances[317]
	bank.distance=g.map.distances[120]
	g._position(top)
	g._position(bank)
	check(Game._in_range(top,bank,1.) and top.height>2.4 and bank.height==0.,"Intake return crosses the tidal bank")
	check(Map.actor(bank).y-Map.actor(top).y>20.,"Overlapping traffic projects at two heights")
	check(g.use_spill(Vector2(bank.x,bank.z),0.) and g._wet(bank) and not g._wet(top),"A flood reaches the lower road only")
	var on_span:=Game.new(3)
	on_span.start_wave()
	check(on_span.use_spill(Vector2(top.x,top.z)) and on_span._wet(top) and not on_span._wet(bank),"Water aimed onto the deck stays off the road below")
	g._kill(top)
	var w:Dictionary=g.wrecks.front()
	check(Map.actor(w)==Map.actor(top),"New wreck holds its deck position")
	check(not g.contested(w),"No cross-deck contest")
	g._cross(bank,bank.distance+.5)
	check(g.wrecks.size()==1,"Lower convoy cannot crush a deck load")

func _closing_trains():
	var run:=Game.new(1)
	run.wave=8
	run.rules.leak(run,{})
	run.wave=9
	check(run.challenge_met(),"Eight does not count against the closing pair")
	run.rules.leak(run,{})
	var saved:=run.rules.encode(run)
	check(not run.challenge_met() and not run.rules.decode(run,saved),"A previous leak cannot be injected before the ninth train")
	var fresh:=Game.new(1)
	fresh.wave=10
	check(fresh.challenge_met() and fresh.rules.decode(fresh,saved) and not fresh.challenge_met(),"Save the ninth train verdict for the last dispatch")
	check(not fresh.rules.decode(fresh,{"approach_leaked":"yes"}),"Reject corrupt quarry progress")
	run=Game.new(1)
	run.wave=10
	run.final_leaks=1
	check(not run.challenge_met(),"The last train still counts")

func _initialize():
	_closing_trains()
	_survey()
	_overpass()
	print("Road layouts: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
