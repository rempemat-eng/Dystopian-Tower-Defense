extends SceneTree
## Dispatch rules across a transfer, two grades, rail gates, tide and snow.
const Freight=preload("res://src/dry_freight.gd")
const Game=preload("res://src/game.gd")
const Quay=preload("res://test/frontier/dock/definition.gd")
const Mill=preload("res://test/frontier/mill/register.gd")
const Canal=preload("res://test/frontier/canal/definition.gd")
const Thaw=preload("res://test/frontier/thaw/register.gd")
var checks:=0
var failures:=0

func check(ok:bool,why:String):
	checks+=1
	if not ok:
		failures+=1
		push_error(why)

func watch(g:Game)->Game:
	Freight.apply(g)
	g.towers.clear()
	g.start_wave()
	g._cursor=g.dispatch().formation.length()
	return g

func add(g:Game,code:String,at:float,grade:=0)->Dictionary:
	var e:=g._make_enemy(g.convoy[code],g.convoy[code].hp,grade)
	e.distance=at
	g._position(e)
	g.enemies.sort_custom(g._ahead)
	return e

func buffer():
	for cause in ["push","wash","loss","split"]:
		var g:=watch(Game.new(1))
		var van:=add(g,"r",12.)
		var rear:=add(g,"z",12.-g._gap(g.convoy.r,g.convoy.z),int(cause=="split"))
		g._slow(van,.6,3.)
		g.step(40.*g.TICK)
		if cause=="split":
			check(rear.compression==0.,"A different grade cannot fire the buffer")
			continue
		check(rear.compression>.64 and not van.has("pulse"),"A visible compression precedes the shove")
		if cause=="wash":check(g.use_spill(Vector2(rear.x,rear.z)),"Use a real spill")
		elif cause=="loss":g._kill(van)
		g.step(20.*g.TICK)
		check(rear.spent and rear.compression==0. and van.has("pulse")==bool(cause=="push"),"Single stroke or cancellation by "+cause)
		if cause=="push":
			var start:float=van.distance
			g.step(.5)
			check(not van.has("pulse") and is_equal_approx(van.distance-start,.95+van.speed*.6*.5),"One metre of extra travel in total")

func relay():
	var lineup=[Game.new(2),Game.new(3),Canal.make(),Mill.make(),Quay.make(),Thaw.make()]
	for base in lineup:
		var g:=watch(base)
		var site:=g.map.id
		var side:=int(site=="dock")
		var at:float=g.map.lengths(side)[0]+7.1
		add(g,"h",at+3.84,side)
		var cab:=add(g,"o",at+1.815,side)
		var escort:=add(g,"z",at,side)
		g.step(1.95)
		check(cab.flag>0. and not escort.passing,site+" two-second stop signal")
		g.step(.42)
		check(cab.flag_used and escort.passing and absf(escort.weave)>.9,site+" rolling escort uses the outside shoulder")
		g.step(80.)
		check(g.phase=="build" and g.wave==2 and g.water==11,site+" all three reach the depot once with no lockup")
	for cause in ["loss","wash","occupied"]:
		var g:=watch(Thaw.make())
		add(g,"h",13.84)
		var cab:=add(g,"o",11.815)
		var escort:=add(g,"z",10.)
		g.step(1.93)
		match cause:
			"loss":g._kill(cab)
			"wash":check(g.use_spill(Vector2(cab.x,cab.z)),"Signal can be cancelled from the road")
			"occupied":add(g,"b",escort.distance-.5)
		g.step(.25)
		check(not escort.passing and escort.weave==0.,cause+" stops the shoulder order")

func _initialize():
	quit(1)
	var pass_game:=Game.new()
	Freight.apply(pass_game)
	check(not pass_game.convoy.has("z") and not Game.new(1).convoy.has("z"),"No crossover before issue")
	buffer()
	relay()
	print("Traffic orders: ",checks," checks, ",failures," failed")
	quit(int(failures>0))
