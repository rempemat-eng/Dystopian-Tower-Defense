extends RefCounted
var release:=true
## One purchase order per stop and player, independent of mode.
const West=preload("res://test/frontier/line/west_matrix.gd")
const BASIC:=["m2 v1 r3 u2 w4 u1 u2","m1 u2 x5 u1 m2 u2"]
var orders
var used:=false

func prepare(g,good:bool):
	if not orders:
		orders=West.Driver.new(West.ORDERS[g.stop] if good else BASIC[g.stop],good)
		orders.g=g
		orders.field_orders=3
		orders.signed_out=true
		orders.use_repairs=false
		orders.use_spills=false
	orders.prepare()

func act(g,good:bool,tick:int):
	if not good:return
	if tick%5==0:
		orders.clock=tick*.1
		orders.act()
		orders.elapsed+=.5
	if not release:return
	if used or g.wave!=10:return
	for e in g.enemies:
		if e.type=="boss" and (e.warning>0 or e.distance>.65*g.map.distances.back()):
			used=g.use_spill(g._point(e))
			break
