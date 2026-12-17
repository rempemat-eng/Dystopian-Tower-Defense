extends RefCounted
var release:=true
## One purchase order per stop and player, independent of mode.
const West=preload("res://test/frontier/line/west_matrix.gd")
const BASIC:=["m2 v1 r3 u2 w4 u1 u2","m1 u2 x5 u1 m2 u2"]
var orders
var used:=false

func prepare(g,good:bool):
	if not orders:
		var plan:String=West.ORDERS[g.stop] if good else BASIC[g.stop]
		if g.stop==0 and g.line_contract==0 and not good and g.has_method("field_stats"):
			plan="m2 r3 u2 w4 u2 v1 u2"
		if g.stop==0 and g.line_contract==0 and good:
			# Cover the crossing from its return side. Catch stragglers at the reservoir.
			plan="m4 v1 u2 u2 u1 w10 v3 u3 r6 v4 u4 m5 u5 u5 w3 v6 u6 r1 u7"
		if g.stop==1 and g.line_contract==0:
			# Keep the starter over the crossing, but cover the kiln return
			# with a second firing line. The four-post watch buys one
			# follow-up pit and leaves its sights on their default settings.
			plan="m9 u2 v1 u2 m13 u1 u3 u3 x5 u4 u4 p6 u5 u5 r4 v6 u6" if good else ("m1 u2 x5 u1 m6 u2 u2" if g.has_method("field_stats") else "m1 u2 x5 u1 m6 u2 u4")
		orders=West.Driver.new(plan,good)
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
