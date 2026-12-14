extends SceneTree
## Keep Pass purchase orders, exactly the same site indices and the usual
## active decisions. These pads occupy different ground in the quarry.
const Defense=preload("res://test/defense.gd")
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
	for name in ["Tow","Air","Glass","Yard"]:
		var d:=Defense.new(name,true)
		d.g=Game.new(1)
		var g:=d.g
		# Check every intended position, even the ones the run cannot afford.
		var pads:=[g.map.start_site]
		for op in d.orders:
			if op[0] not in Defense.TYPES: continue
			var pad:Vector2=g.map.sites[int(op.substr(1))]
			check(g.map.buildable(pad) and pads.all(func(p):return p.distance_to(pad)>=Game.TOWER_SPACING),name+" all intended transfers legal")
			pads.append(pad)
		d.run()
		print(name," ",d.logs," ",g.phase," ",g.ledger," spills ",d.spills)
		check(d.spills>0 and g.ledger.salvage>0,name+" remains active")
		# The paired benches now reward the same sky and blast coverage
		# that spans the Pass crossing. The salvage orders survive on
		# repairs, but lose enough to tippers to forfeit the water star.
		match name:
			"Air":
				check(g.phase=="won" and d.logs.all(func(row):return row[5].is_empty()),"Air covers the return benches and western flights")
			"Tow","Yard":
				check(g.phase=="won" and g.water<g.map.star_water and g.repairs>0,name+" needs repairs and still misses the water star")
				check(d.logs.any(func(row):return row[5].has("tipper")),name+" lets lime tippers past the merge")
			"Glass":
				check(g.phase=="lost" and g.wave in [8,9,10] and d.logs.back()[5].has("tipper"),"Glass must reposition against the chalk trains")
	print("Transfer: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)
