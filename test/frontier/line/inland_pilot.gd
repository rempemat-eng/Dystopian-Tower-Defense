extends RefCounted
var release:=true
## Apply exactly the same orders in all three modes. The issued crew on
## site zero counts towards four. WEAK only shops between dispatches.
## GOOD follows the existing regional order and reinvests every 12 s.
const Orders=preload("res://test/frontier/line/east_runs.gd")
# A small watch around the transfer table, or guns on the two mill approaches.
const LIGHT:={
	"canal":[[1,"gang"],[6,"repeater"],[2,"sight"],[0,0],[1,1],[0,0],[6,1]],
	"mill":[[3,"repeater"],[8,"repeater"],[7,"repeater"],[8,1],[8,1],[7,0],[0,0]]}
var refits:=preload("res://test/frontier/line/refit_order.gd").new()
var cursor:=0
var spilt:=false

func buy(g,good:bool):
	var plan:Array=Orders.LOCAL[g.map.id] if good else LIGHT[g.map.id]
	if g.map.id=="mill" and g.challenge and good:plan=Orders.MILL_NIGHT
	if good and g.line_contract>=0 and "bell" not in g.tower_types() and g.map.id=="mill":
		plan=plan.duplicate(true)
		for step in plan:
			if step[1] is String and step[1]=="bell":step[1]="nest"
		if not g.challenge:
			# Cover both returns before finishing a single gallery.
			plan.insert(19,[8,"repeater"])
	if good and g.line_contract==1 and g.map.id=="canal":
		# Aircraft follow the upper approach. Bring that Ratchet in
		# before any more ground fittings on the crowded last two waves.
		plan=plan.slice(0,15)+[[11,"repeater"],[11,1],[11,1],[3,1],[3,1]]
	if g.map.id=="canal" and g.line_contract==0 and good:
		plan=plan.duplicate(true)
		# Cover the first elbow with a rifle and place the saw near the
		# plate queue, clear of the transfer and both table rails.
		plan[2]=[3,"sight"]
		for i in plan.size():
			if plan[i][0]==9 and plan[i][1] is String:plan[i]=[9,"decant"]
		if "block" not in g.tower_types():
			# Buy the saw and a light post on the return before
			# committing to the expensive last two rifle fittings.
			plan[15]=[5,"blade"]
			plan[16]=[5,0]
			plan[17]=[7,"repeater"]
			plan.insert(22,[7,1])
		else:plan.append_array([[7,"repeater"],[7,0],[7,0]])
	while cursor<plan.size():
		var step:Array=plan[cursor]
		var site:Vector2=g.map.sites[step[0]]
		# Cover the balloon's lee at the east bend, away from the old
		# prescribed site by the rollers. This is a free-ground order.
		if good and g.line_contract==0 and g.map.id=="mill" and step[0]==2:
			site=Vector2(11.8,-3.5)
		# Cover the cart approach with the rifle. Save the lower
		# bracing point for a verge crew when the carts get heavier.
		if good and g.line_contract==0 and g.map.id=="canal" and step[0] in [1,3,5]:
			site=g.map.sites[{1:1,3:5,5:3}[step[0]]]
		if step[1] is String:
			if not g.build(site,step[1]):return
		else:
			var bought:=false
			for t in g.towers:
				if g._point(t).is_equal_approx(site):
					bought=refits.fit(g,t.id,step[1],good)
					break
			if not bought:return
		cursor+=1

func prepare(g,good:bool):
	if good:g.clear_yard()
	refits.visit()
	buy(g,good)

# The capstan and blinds are automatic on the signed campaign. Only
# the archived drill uses manual controls to replay its old orders.
func act(g,good:bool,tick:int):
	if not good:return
	if refits.ready(tick,g.wave>=3 and tick>0 and tick%120==0):buy(g,true)
	if g.map.id=="canal":
		if g.line_contract<0 and g.rules.prize(g):g.rules.wind(g)
		for w in g.wrecks.duplicate():g.collect(w.id)
	else:
		if g.line_contract<0 and not g.rules.lock:
			var score:=[0,0]
			for e in g.enemies:
				if e.x>6. or e.x<(-25. if e.type=="press" else -16.) or e.z>5.:continue
				if e.type=="press":score[e.grade]+=9
				if e.type=="dray":score[e.grade]+=2
				score[e.grade]+=1
			if score[1-g.rules.open]>score[g.rules.open]:g.rules.transfer()
		for w in g.wrecks.duplicate():
			if w.value>=26 or w.get("owner",-1)>=0 or g.contested(w):g.collect(w.id)
	if not release:return
	if not spilt and g.wave==10 and g.charged:
		for e in g.enemies:
			if e.type in ["press","boss"] and e.x>=-10. and g.use_spill(g._point(e)):
				spilt=true
				return
