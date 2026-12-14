extends SceneTree
## Contracts between the flight decks, moving fleet and dispatch desk.
const Game=preload("res://src/game.gd")
var checked:=0
var broken:=0

func check(ok:bool,text:String):
	checked+=1
	if not ok:
		push_error(text)
		broken+=1

func car(g:Game,key:String,d:float)->Dictionary:
	var e:=g._make_enemy(g.convoy[key],2000)
	e.distance=d
	g._position(e)
	return e

func _initialize():
	quit(1)
	for stop in 4:
		var g:=Game.new(stop)
		var m:=g.map
		for wave in [4,9]:
			g.wave=wave
			var wing:=car(g,"k",0.)
			check(wing.flight==0. and is_equal_approx(wing.height,m.airfield.high),"Wheels on launch strip")
			check(not m.buildable(Vector2(wing.x,wing.z)),"Launch kept clear")
			for end in [false,true]:
				var clear:=true
				for k in 38:
					var d:=.1*k*m.glide_ratio(wave)
					wing.distance=m.distances.back()-d if end else d
					g._position(wing)
					var pos:=Vector2(wing.x,wing.z)
					# The ascent may cross the shoulder only above the tallest load.
					if m.distance_to_road(pos)<1.6 and wing.height+1.7*wing.flight<4.:clear=false
					for part in m.SCENERY:
						if ((pos-part[1]).rotated(part[3]).abs()-part[2]).max(Vector2.ZERO).length()<.93:clear=false
				check(clear,"%s wave %d clear approach, arrival=%s"%[m.title,wave,end])
			var last:=0.
			for k in 16:
				wing.distance=k*.25*m.glide_ratio(wave)
				g._position(wing)
				check(wing.flight>=last,"Continuous climb")
				last=wing.flight
			check(is_equal_approx(wing.flight,1.),"Clear of hill")
			wing.distance=m.distances.back()
			g._position(wing)
			check(wing.flight<.0001 and is_equal_approx(wing.height,.06),"Approach ends on apron")
			var pennant:=Vector2(wing.x,wing.z)
			check(not m.buildable(pennant) and m.distance_to_road(pennant)>1.8,"Dedicated landing bay")
	var pass_run:=Game.new()
	var tanker:=car(pass_run,"X",18.)
	for attempt in 2:
		pass_run._kill(car(pass_run,"h",19.))
		pass_run._cross(tanker,19.1)
		check(tanker.armor==(4 if attempt==0 else 0),"No spare rack after first crush")
		tanker.armor=0
	var salt:=Game.new(2)
	var jack:=car(salt,"X",9.)
	salt._kill(car(salt,"h",11.4))
	for frame in 150:check(salt._drive(jack)==0.,"Carrier holds the working radius")
	check(salt._drive(jack)==0. and jack.armor==8 and jack.fold_time>0.,"Eight panels fold during short stop")
	for i in 41:salt._drive(jack)
	check(salt._drive(jack)>0.,"One deployment, no permanent stop")
	salt._kill(car(salt,"h",11.8))
	jack.armor=0
	jack.rest=0.
	check(not salt.rules.windup(salt,jack),"A second load cannot refill damaged guards")
	var gate:=Game.new(2)
	var center:float=gate.map.traffic.centers[0]
	var crane:=car(gate,"X",center-3.)
	gate._kill(car(gate,"h",center-.4))
	check(gate.rules.windup(gate,crane),"Liftable before the barrier drops")
	gate.map.traffic.down=1
	gate.rules.resolve(gate,crane)
	check(gate.wrecks.size()==1 and crane.armor==0,"No lift through a closing barrier")
	print("Dispatch: %d checks, %d failed"%[checked,broken])
	quit(int(broken!=0))
