extends SceneTree
const Game=preload("res://src/game.gd")
var passed:=0
var failed:=0
func check(ok:bool,why:String):
	if ok:passed+=1
	else:
		push_error(why)
		failed+=1

func _initialize():
	quit(1)
	var g:=Game.new()
	g._place(Vector2.ZERO,"winch")
	g.start_wave()
	g._spawn_in=100.
	var t:=g.tower_at(2)
	g._kill(g._make_enemy(Game.CONVOY.h,1))
	var w:=g.wrecks[0]
	w.x=t.range
	w.z=0.
	g.step(3)
	check(not g.ledger.salvage and not g.toggle_reel(1),"Reel is an opt-in winch order")
	check(g.toggle_reel(2),"Winch accepts reel order")
	g.step(2.2)
	check(w.reeling==2 and not t.salvage,"Wait for a full pull at the boundary")
	g.toggle_reel(2)
	check(w.reeling==-1 and w.wound==0,"Disengage returns cable")
	g.toggle_reel(2)
	w.x+=.001
	g.step(3)
	check(not g.ledger.salvage,"Out of reach")
	w.x=1.
	g.step(1.)
	var picker:=g._make_enemy(Game.CONVOY.s,999)
	g._start_hook(picker,w)
	for i in 180:g._reel()
	check(w.owner==picker.id and w.reeling==-1 and not t.salvage,"Picker beats the reel")
	g._kill(picker)
	w.x=1.
	w.z=0.
	g.step(2.)
	check(not t.salvage,"Recovery needs fresh wind")
	g.step(.25)
	check(t.salvage==18 and g.ledger.salvage==18 and not g.collect(w.id),"Exactly one deposit")
	for i in 2:
		g._kill(g._make_enemy(Game.CONVOY.h,1))
		g.wrecks[-1].x=0.
		g.wrecks[-1].z=1.
	g.step(2.3)
	check(g.wrecks.size()==1 and t.salvage==36,"One load per line")
	g.step(1.)
	g.sell(2)
	g.step(3.)
	check(g.wrecks.size()==1 and g.wrecks[0].reeling==-1,"Selling releases the reel")
	var traffic:String=Game.WAVES[8].formation
	check(traffic.count("k")==8 and not "kkk" in traffic and "cc" in traffic,"Dust ceiling mixes eight Gliders with moving ground traffic")
	check(not "kkk" in Game.WAVES[7].formation,"No four-wing cluster on the previous dispatch")
	var flights:=0
	for pack in traffic.split(" "):
		if "k" in pack:flights+=1
		check(pack.count("k")<=2,"No train in Dust ceiling contains a third Glider")
	check(flights>=5,"The ridge flights overlap at least five separate ground trains")
	var finish:String=Game.WAVES[9].formation
	var tail:String=finish.split(" ")[-1]
	check(finish.count("X")==1 and "X" not in tail and tail.count("kk")==3 and not "kkk" in tail,
		"Three staggered pairs follow the collector")
	check("h" in tail and "r" in tail and "b" in tail,"The last ridge launch has a ground escort")
	print("Reels: %d checks, %d failed"%[passed+failed,failed])
	quit(1 if failed else 0)
