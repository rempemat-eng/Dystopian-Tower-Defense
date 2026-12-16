extends SceneTree
## Probe actual road positions in bumper-to-bumper traffic at Play scale.
const Game=preload("res://src/game.gd")
const Ice=preload("res://src/regional/thaw/register.gd")
var samples:=0
var failed:=0

func queue(g,keys:String):
	g.start_wave()
	g.towers.clear()
	g._spawn_in=999.
	var at:=14.
	var lead:={}
	for key in keys:
		var row:Dictionary=g.convoy[key]
		var car:Dictionary=g._make_enemy(row,10000)
		if lead:at-=Game._gap(car,lead)
		car.distance=at
		g._position(car)
		lead=car
	g.enemies.sort_custom(g._ahead)
	for frame in 170:
		g.step(Game.TICK)
		for i in g.enemies.size():
			var a:Dictionary=g.enemies[i]
			for j in range(i+1,g.enemies.size()):
				var b:Dictionary=g.enemies[j]
				var gap:float=absf(a.distance-b.distance)
				if gap>3.:continue
				samples+=1
				var width:=.24 if a.type=="bike" and b.type=="bike" else .66
				var separation:float=absf(a.weave-b.weave)
				var clearance:float=gap-.5*(Game._span(a)+Game._span(b))
				if separation<width and clearance<.025:
					push_error("%s frame %d %s / %s clearance %.3f offset %.3f"%[g.map.id,frame,a.type,b.type,clearance,separation])
					failed+=1
					return

func _initialize():
	quit(1)
	queue(Game.new(0),"rhrbb")
	queue(Game.new(3),"tbrbb")
	queue(Ice.make(1),"vBbb")
	print("Play clearance: %d pairs, %d failed"%[samples,failed])
	quit(int(samples<500 or failed>0))
