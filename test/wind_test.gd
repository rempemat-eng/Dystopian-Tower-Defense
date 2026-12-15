extends SceneTree
const Wind=preload("res://src/wind.gd")
const Map=preload("res://src/map.gd")
const Game=preload("res://src/game.gd")
var checks:=0
var failed:=0

func check(ok:bool,msg:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(msg)

func _initialize():
	quit(1)
	var g:=Game.new(1)
	for pitch:float in Map.TILTS:
		Map.pitch=pitch
		for zoom in [1.,Map.PLAY_ZOOM]:
			_manifest(g.map,zoom)
	Map.pitch=Map.PITCH
	check(not Game.new().aim_fan(0) and not g.aim_fan(NAN),"Fan needs a real bearing at the Cut")
	var p:=Vector2(g.fan.x,g.fan.z)
	for mode in 3:
		var run:=Game.new(1,mode)
		for wave in run.waves:
			check(wave.formation.length()==wave.grades.length(),"Every entry has a grade")
			var counts:=[0,0]
			var valid:=true
			for i in wave.formation.length():
				var ch:String=wave.formation[i]
				if ch==" ":
					valid=valid and wave.grades[i]==" "
				else:
					valid=valid and ch in run.convoy and wave.grades[i] in ["0","1"]
					if ch!="k":counts[int(wave.grades[i])]+=1
					else:valid=valid and wave.grades[i]=="0"
			check(valid,"Every vehicle, glider and working gap has the correct dispatch code")
			check(counts.min()>=3,"Both approaches active")
	check(g.aim_fan(-PI),"Choose bearing while preparing")
	check(g.fan_covers(p+Vector2(-9.5,0),PI) and not g.fan_covers(p+Vector2(-9.51,0),PI),"Radial limit")
	check(g.fan_covers(p+Vector2.from_angle(PI-.47)*5,-PI) and not g.fan_covers(p+Vector2.from_angle(PI-.49)*5,-PI),"Wrap around north-west")
	g.wave=5
	g.start_wave()
	check(not g.aim_fan(.01) and is_equal_approx(g.fan.angle,-PI),"Bearing fixed for the train")
	var bike:=g._make_enemy(g.convoy.b,10)
	bike.weave=1.
	bike.x=p.x-3
	bike.z=p.y
	check(is_equal_approx(g._drive(bike),bike.speed),"Wind cuts the shoulder bonus")
	bike.x=p.x+3
	check(is_equal_approx(g._drive(bike),bike.speed*1.4),"Runner sprints outside the wind")
	g.enemies.clear()
	var t:=g._make_enemy(g.convoy.t,100)
	t.x=p.x-2
	t.z=p.y
	t.angle=0.
	g._dust_step()
	check(g.dust.is_empty() and g.events.back().kind=="scour","Scour instead of cloud")
	t.x=p.x+4
	for i in 35:g._dust_step()
	check(g.dust.is_empty(),"No early emission")
	g._dust_step()
	check(g.dust.size()==1 and is_equal_approx(g.dust.front().x,t.x-.85),"Trail follows tailgate at 0.6 seconds")
	g.enemies.clear()
	for i in 179:g._dust_step()
	check(g.dust.size()==1,"Dust lasts three seconds")
	g._dust_step()
	check(not g.dust,"Dust clears on time")
	var e:=g._make_enemy(g.convoy.r,100)
	e.x=6.
	e.z=1.
	g._place(Vector2(2,1),"sight")
	var gun:Dictionary=g.towers.back()
	gun.lock=e.id
	gun.focus=2
	gun.range=6.
	check(g._target(gun)==e,"Clear sight initially")
	g.dust.append({"x":4.,"z":1.,"time":2.})
	g._shoot(gun)
	check(gun.focus==0 and gun.lock==-1 and e.hp==100,"Obstructed attack loses focus and lock")
	gun.type="watch"
	check(g._target(gun)==e,"Night watch can spot through chalk")
	for type in ["pitch","winch","repeater","sight"]:
		gun.type=type
		e.x=5.01
		check(not g._target(gun),"Direct fire blocked above three metres")
		e.x=5.
		check(g._target(gun)==e,"Close shots retain target")
	e.x=6.
	gun.type="mortar"
	check(g._target(gun)==e,"Stovepipe shoots over chalk")
	gun.type="repeater"
	e.type="kite"
	check(g._target(gun)==e,"Air stays visible")
	e.type="buggy"
	g.dust.front().x=8.
	check(g._target(gun)==e,"Cloud beyond segment leaves shot clear")
	g._finish_wave()
	check(not g.dust,"Clean slate between trains")
	print("Crosswind: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)


func _manifest(map:Map,zoom:float):
	var lens:=preload("res://src/surveyor.gd").new()
	var original:=Map.translation
	for grade in 2:
		# In Play, pan to each actual entrance under the surveyor's limits.
		lens.goto(map.route(grade)[10],zoom)
		for frame in 8:lens.advance(.15)
		var entry:=Map.screen(map.route(grade)[10])
		for scale in [.9,1.,1.15]:
			for tippers in [0,2]:
				var plate:=Wind.manifest_rect(map,grade,tippers,scale)
				var edge:=plate.end.x if grade else plate.position.x
				var clear:=true
				for offset in range(10,map.route(grade).size()):
					var point:=Map.screen(map.route(grade)[offset])
					if absf(point.x-entry.x)>plate.size.x+7.:break
					if plate.grow(Map.pixels().y).has_point(point):clear=false
				check(plate.has_area() and clear and absf(edge-entry.x)<1.,"Dispatch clears the full approach")
				check(plate.position.y>=84.*scale,"A large header never covers the grade dispatch")
		Map.translation=lens.offset+Vector2(0,75.-entry.y)
		check(not Wind.manifest_rect(map,grade,2,1.15).has_area(),"Hide the sign before it crosses its own approach")
		Map.translation=lens.offset+Vector2(136 if grade else -136,0)
		check(not Wind.manifest_rect(map,grade,2,1.).has_area(),"Panning out an entrance hides its plate")
	lens.reset()
	Map.translation=original
