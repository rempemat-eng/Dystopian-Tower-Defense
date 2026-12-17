extends SceneTree
## All eight stops accept free aim on the road, without a hidden snap
## bonus at a particular station. Neither mode adds a board of road lights.
const Game=preload("res://src/game.gd")
const Commission=preload("res://src/regional/line/commission.gd")
const Desks=preload("res://test/frontier/relief/order.gd").DESKS
# Probe former grate positions as well as ordinary lengths of lane.
const STATIONS:=[190,202,299,108,126,144,126,95]
var checks:=0
var failed:=0

func check(ok:bool,note:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(note)

func _initialize():
	call_deferred("run")

func run():
	var book:=Commission.Book.new(false)
	for i in 8:
		var id:String=book.IDS[i]
		var g:Game=Game.new(i) if i<4 else Desks[id].make(1)
		check(Commission.issue(g,book,i),id+" dispatch")
		g.scrap=2*g.spill_cost()
		check(not g.spill_ready() and g.start_wave() and g.spill_ready(),id+" opens on dispatch")
		check(not g.use_spill(Vector2(0,55)) and g.spill_ready() and g.scrap==2*g.spill_cost(),id+" off-road aim is free")
		for index:int in [STATIONS[i],STATIONS[i]+18]:
			var p:Vector2=g.map.road[index]
			var normal:=p.direction_to(g.map.road[index+1]).orthogonal()
			var target:=p+normal*.41
			var scrap:=g.scrap
			var water:=g.water
			check(g.use_spill(target) and g.spell_cooldown("spill")>0.,id+" release starts cooldown")
			check(g.scrap==scrap-g.spill_cost() and g.water==water,id+" road release spends only scrap")
			check(Vector2(g.spill.x,g.spill.z).is_equal_approx(target),id+" release stays under the cursor")
			check(g.spill.radius==g.spill_radius() and g.spill.duration==g.spill_seconds(),id+" uniform pool size and time")
			check(not g.use_spill(target),id+" cannot spend a charge twice")
			g.spell_timers.erase("spill")
			g.charged=true
		check(not g.spill_ready() and g.scrap==0,id+" empty scrap wallet locks Spillway")
		g.scrap=g.spill_cost()
		g.water=1
		check(g.spill_ready(),id+" last unit remains safe at full scrap cost")
		book.results[id]={"Standard":Vector2i(2,12)}
	var rigs:=preload("res://src/rigs.gd").new()
	root.add_child(rigs)
	var game:=Game.new()
	rigs.sync(game,0.)
	var aprons:=rigs.pass_world.get_node("GliderAprons")
	Commission.issue(game,book,0)
	rigs.sun.shadow_enabled=false
	rigs.set_quality(0)
	rigs.sync(game,0.)
	var plate:=rigs.plate
	game.start_wave()
	rigs.sync(game,0.)
	check(not rigs.world.find_child("SpillwayReady",true,false) and plate!=null and rigs.plate==plate,"No lights over the road")
	check(game.use_spill(game.map.road[STATIONS[0]]),"Free aim in the live board")
	rigs.sync(game,.02)
	check(plate==rigs.plate,"Release leaves the retained terrain alone")
	rigs.sync(Game.new(),0.)
	check(rigs.pass_world.get_node("GliderAprons")==aprons,"Glider aprons remain in both modes")
	rigs.free()
	print("Spillway: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
