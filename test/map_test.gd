extends SceneTree
const Game=preload("res://src/game.gd")
const Road=preload("res://src/map.gd")
var checks:=0
var failed:=0
func check(ok:bool,label:String):
	checks+=1
	if not ok:
		push_error(label)
		failed+=1

func _initialize():
	quit(1)
	for stop in Road.MAPS.size():
		for mode in Game.MODES.size():
			_wave_load(Game.new(stop,mode))
	var assisted:=Game.new(1,0)
	var standard:=Game.new(1)
	for mode in Game.MODES.size():
		var quarry:=Game.new(1,mode)
		var stock:=quarry.scrap
		quarry._kill(quarry._make_enemy(quarry.convoy.t,1,1))
		check(quarry.scrap==stock+2 and quarry.ledger.bounty==2 and quarry.ledger.salvage==0,
			"A lime tipper pays two scrap on every contract")
		check(quarry.convoy.c.reward==3 and quarry.convoy.X.reward==50,"Other quarry bounties stay intact")
	for i in 10:
		var pct:float=[92,92,92,92,92,92,94,96,98,100][i]
		check(is_equal_approx(assisted.waves[i].scale,standard.waves[i].scale*pct/100.0),
			"Cut Relief lets the final four trains close the gap gradually")
	var pass_run:=Game.new()
	var data:=Road.Pass.definition()
	data.id="fixture"
	data.title="Survey"
	data.road=[Vector2(-22,0),Vector2(-8,0),Vector2(12,0)]
	data.start=Vector2.ZERO+Vector2(0,2)
	data.blocks=[]
	data.rocks=[]
	data.scenery=[]
	data.basin=Vector2.ZERO
	data.waves=[{"name":"Trial","formation":"r","scale":.01,"spacing":1.0,"gap":1.0}]
	data.goal=0
	data.star_water=19
	data.equipment={"probe":Vector2(4,-4)}
	var trial:=Game.new(0,1,0,data)
	trial.convoy.r.hp=10
	check(trial.remaining==1 and pass_run.remaining>1,"Local formation and roster")
	check(trial.map.id=="fixture" and trial.map.equipment.has("probe") and trial.map.palette.has("salt"),"Definition carries equipment and palette")
	check(trial.map.road.size()==37 and trial._distances.back()==34,"Length computed from the local curve")
	check(trial.map.spill_site(Vector2(-8,1.17)) and not trial.map.spill_site(Vector2(-8,1.19)),"Aiming stays on the road, including at a joint")
	check(trial.map.spill_site(Vector2(-8,0)) and not trial.map.buildable(Vector2(-8,0)),"Road, spill and build rules agree")
	check(trial.towers.front().x==0 and trial.towers.front().z==2,"Map starter")
	check(trial.start_wave(),"Start test route")
	trial.step(20)
	check(trial.phase=="won" and trial.wave==1 and trial.run_summary().stars==3,"Victory follows local waves and goals")
	check(pass_run.map.id=="deadwater" and pass_run.wave==1 and pass_run.convoy.r.hp==84 and pass_run.waves.size()==10,"Simultaneous games are independent")
	for i in Road.MAPS.size():
		var g:=Game.new(i)
		check(g.map.buildable(g.map.start_site),"Starter on open land")
		check(g.map.sky.back()==g.map.ridge.back() and g.map.sky.back().distance_to(g.map.road.back())<6.2,"Both approaches serve the depot landing")
		for row in g.waves:
			for code in row.formation.replace(" ",""):
				if not g.convoy.has(code):check(false,"Unknown vehicle "+code)
			check(row.gap>0 and row.spacing>0 and row.scale>0,"Positive timing and health")
	print("Map data: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)

# A cheap floor on convoy load, using the same per-vehicle rounding as
# _spawn. Actual difficulty depends on grouping, timing and tower coverage,
# so we also run every purchase order through all ten waves in matrix_test.
func _wave_load(run:Game) -> void:
	var previous := 0
	for wave in run.waves:
		var hp := 0
		for key in wave.formation:
			if key != " ":
				hp += roundi(run.convoy[key].hp * wave.scale)
		check(hp > previous, "%s %s: %s must raise the total incoming HP" % [
			run.map.title,Game.MODES[run.mode],wave.name])
		previous = hp
