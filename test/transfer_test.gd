extends SceneTree
## Keep the original Pass purchase orders, the same site indices except the outer apron and the usual
## active decisions. These pads occupy different ground in the quarry.
const Defense=preload("res://test/defense.gd")
const Game=preload("res://src/game.gd")
# Preserve the original v1.3 orders so we can track a quarry change
# independently of revisions to the Pass opening lines.
const LEGACY_PASS={
	"Tow":"w2 r4 v1 v3 u1 u3 v2 u2 r3 u4 u4 m9 u5 u5 w5 v6 u6 r14 u7",
	"Air":"r2 u2 v1 r3 u1 u2 u3 u3 m9 v4 m4 u5 u5 u4 r14 v6",
	"Glass":"f2 u2 v1 u2 u1 r4 u3 u3 r3 v4 u4 f9 u5 u5 a5 u6 u6 r14",
	"Yard":"w3 v1 r2 u3 u1 u3 r4 v4 u4 f9 u5 u5 v2 u2 r17 v6 u6",
}
var checks:=0
var failed:=0

func check(ok:bool,msg:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(msg)

func _initialize():
	quit(1)
	for name in LEGACY_PASS:
		var d:=Defense.new(LEGACY_PASS[name],true)
		if name=="Glass":d.field_orders=7
		# The quarry has no site 17. The legal receiving
		# apron for the late transfer is the scale exit, site 14.
		if "r17" in d.orders:d.orders[d.orders.find("r17")]="r14"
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
		# The Cut has a different set of blind spots. Pin both the
		# clearance and the traffic class rather than only the final score.
		match name:
			"Air":
				check(g.phase=="won" and d.logs.all(func(row):return row[5].is_empty()),"Air covers the return benches and western flights")
			"Tow":
				check(g.phase=="won" and g.water==13 and g.repairs==2 and d.logs[1][5].get("tipper")==1,"Tow loses the early lime load before the high line is ready")
			"Glass":
				check(g.phase=="won" and g.water<g.map.star_water and g.repairs==3 and d.logs.back()[5]=={"tipper":1,"buggy":2},"Glass needs every repair against the last chalk train")
			"Yard":
				check(g.phase=="lost" and g.wave==10 and d.logs[7][5].has("tipper") and d.logs.back()[5].get("hauler")==2,"Yard must move the late crews to catch both Bowsers")
	print("Transfer: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)
