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
	var pass_run:=Game.new()
	var data:=Road.Pass.definition()
	data.id="fixture"
	data.title="Survey"
	data.road=[Vector2(-22,0),Vector2(-8,0),Vector2(12,0)]
	data.start=Vector2.ZERO+Vector2(0,2)
	data.soft=[Vector2i(5,8)]
	data.blocks=[]
	data.grates=[18]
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
	check(trial.map.soft(6) and not pass_run.map.soft(6),"Dive markers")
	check(trial.map.valve(Vector2(-8,0))==18 and not trial.map.buildable(Vector2(-8,0)),"Road, spill and build rules agree")
	check(trial.towers.front().x==0 and trial.towers.front().z==2,"Map starter")
	check(trial.start_wave(),"Start test route")
	trial.step(20)
	check(trial.phase=="won" and trial.wave==1 and trial.run_summary().stars==3,"Victory follows local waves and goals")
	check(pass_run.map.id=="deadwater" and pass_run.wave==1 and pass_run.convoy.r.hp==84 and pass_run.waves.size()==10,"Simultaneous games are independent")
	for i in Road.MAPS.size():
		var g:=Game.new(i)
		check(g.map.buildable(g.map.start_site),"Starter on open land")
		check(g.map.sky.back()==g.map.road.back() and g.map.ridge.back()==g.map.road.back(),"Routes terminate at the same depot")
		for row in g.waves:
			for code in row.formation.replace(" ",""):
				if not g.convoy.has(code):check(false,"Unknown vehicle "+code)
			check(row.gap>0 and row.spacing>0 and row.scale>0,"Positive timing and health")
	print("Map data: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)
