extends SceneTree
const G=preload("res://src/game.gd")
var checks:=0
var fails:=0
func check(ok:bool,label:String):
	checks+=1
	if not ok:
		fails+=1
		push_error(label)

func unit(g:G,key:String,d:float)->Dictionary:
	var e:=g._make_enemy(g.convoy[key],5000)
	e.distance=d
	g._position(e)
	return e

func _initialize():
	quit(1)
	var g:=G.new()
	for pair in [[18,6],[24,6],[30,3],[33,3],[36,3],[39,3],[42,0]]:
		check(g.crossing_gain(pair[0])==pair[1],"Diminishing salvage at %d"%pair[0])
	g._place(Vector2.ZERO,"mortar")
	var tower:Dictionary=g.towers.back()
	tower.level=3
	tower.branch=0
	for key in ["r","c","h","X"]:
		for direct in [true,false]:
			var e:=unit(g,key,10.)
			var splash:bool=not direct and key!="r"
			e.jammed=true
			g._hit(tower,e,100,direct)
			check(5000-e.hp==(115 if splash else 135),"Direct and splash have separate jam rates")
			check(is_equal_approx(e.slow,.4 if splash else 1.),"Heavy stagger ends early only on collateral hits")
	g=G.new(1)
	var rake:=unit(g,"X",g.map.merge-8.5)
	g._boss(rake)
	check(rake.warning==2.5 and rake.warning_seconds==2.5 and not g.dust,"Two-grade telegraph before dust")
	for i in 150:g._boss(rake)
	check(g.dust and not rake.rush and rake.rest>0,"Chalk replaces Toll collector rush")
	for outcome in ["steal","crane","claimed","hook","spill","collect"]:
		g=G.new(2)
		g.start_wave()
		var jack:=unit(g,"X",9.)
		g._kill(unit(g,"h",8.))
		g._boss(jack)
		check(not jack.warning,"No grabs behind the jack")
		g._kill(unit(g,"h",13.))
		g._boss(jack)
		check(not jack.warning,"A distant load is out of reach")
		g._kill(unit(g,"h",11.53))
		var w:Dictionary=g.wrecks.back()
		g._boss(jack)
		check(jack.claim==w.id and jack.warning==2.5,"Locks the actual load before lifting")
		match outcome:
			"crane":check(g.rules.bank(g,w.id),"Crane beats grab")
			"claimed":w.owner=77
			"hook":w.hooked=true
			"spill":check(g.use_spill(Vector2(jack.x,jack.z)),"Cancel with water")
			"collect":check(g.collect(w.id),"Manual salvage beats grab")
		for i in 150:g._boss(jack)
		var lost:=int(outcome=="steal")
		check(jack.armor==8*lost and g.pickups.stolen==lost and not g.pickups.rebuilt,"One settlement for "+outcome)
		check(not jack.has("claim") and not jack.rush,"No dangling cable or ram")
	print("Final threats: %d checks, %d failed"%[checks,fails])
	quit(int(fails>0))
