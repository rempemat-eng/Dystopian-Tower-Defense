extends RefCounted
var release:=true
## Same positions and spending across all three difficulties. Keep the
## sole Spillway charge for the final machine, where it can prevent a raid.
const West=preload("res://test/frontier/line/west_matrix.gd")
const BASIC:=["m3 u1 u2 x1 r4 u2","m1 u1 u2 x2 r6 u2"]
var orders
var used:=false
var counterfactual:bool

# Keep the bill and pad order, but give Stovepipe the listening set
# instead of a second pit and leave the Spillway closed.
func _init(without_counter:=false):
	counterfactual=without_counter

func prepare(g,good:bool):
	if not orders:
		var plan:String=West.ORDERS[g.stop] if good else BASIC[g.stop-2]
		# GOOD splits the guns around the western hairpin before refits.
		# WEAK keeps four positions and spends four between-wave
		# purchases on one branch and the first gun fitting.
		if g.stop==2 and g.line_contract==0:
			if good:
				# Aim from the outside of the lower bank. Clone the pilot
				# waypoints, never the terrain or its clearance rules.
				g.map.sites=g.map.sites.duplicate()
				g.map.sites[2]=Vector2(-9.91,3.86)
				assert(g.legal_site(g.map.sites[2],"repeater"))
				plan="m3 r2 u2 u2 v1 x1 v3 u3 u1 v4 u4 f10 v5 u5 w5 u6 u6 r4"
			else:plan="m3 u1 u2 x1 u2 r4 u2" if g.has_method("field_stats") else "m3 u1 u2 u2 u1 x1 r4"
		# At Low Tide let the tide sweep the first road. Stand the pit
		# by the quay elbow to cover both the bend and the return.
		if g.stop==3 and g.line_contract==0:
			plan="m8 u1 x2 u2 u2 u1 m1 u4 v3 u3 u4 r6 u5 u5 r7 v6 u6 r9 u7 u7" if good else ("m1 r6 u1 x2 u2 u2 u2" if g.has_method("field_stats") else "m1 r6 u1 x2 u2 u2 v3")
		if good and counterfactual:plan=plan.replace("u2 u2","v2 u2")
		orders=West.Driver.new(plan,good)
		orders.g=g
		orders.signed_out=true
		orders.field_orders=3
		orders.use_repairs=false
		orders.use_spills=false
	orders.prepare()

func act(g,good:bool,tick:int):
	if not good:return
	orders.clock=tick*.1
	orders.act()
	orders.elapsed+=.1
	if not release:return
	if not counterfactual and not used and g.wave==10:
		for e in g.enemies:
			if e.type=="boss" and (e.warning>0 or e.distance>(.18 if g.mode==0 else .6)*g.map.distances.back()):
				used=g.use_spill(g._point(e))
				break
