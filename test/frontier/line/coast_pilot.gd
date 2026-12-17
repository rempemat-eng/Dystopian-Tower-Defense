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
		# GOOD uses the west end of the bank to cover the hairpin.
		# WEAK finishes the two starting posts before buying basic
		# air and rear cover. Four between-wave refits in total.
		if g.stop==2 and g.line_contract==0:
			plan=West.ORDERS[2].replace("m3","m8") if good else "m3 u1 u2 u2 u1 x1 r4"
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
