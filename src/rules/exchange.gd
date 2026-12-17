extends "res://src/rules/road.gd"
## A road crew can use any free pad, including the retracted crane apron.
const Recovery=preload("res://src/rules/recovery.gd")
var closed:=Vector2.INF
var rebuilds:=0
var last_lift:=0

func setup(g)->void:
	if g.restriction=="pad":closed=g.map.sites[1]

func lift_contract()->void:
	closed=Vector2.INF

func snap(map,point:Vector2)->Vector2:
	if map.equipment.has("free_ground"):return point
	for pad in map.sites:
		if point.distance_squared_to(pad)<=1.44*1.44:return pad
	return point

func build_reason(map,point:Vector2)->String:
	if map.equipment.has("free_ground"):
		return preload("res://src/hardstanding.gd").salt(point,closed.is_finite())
	if point==closed:return "Pad 02 closed for maintenance"
	return "" if point in map.sites else "Choose an open concrete pad"

func tool_status(g)->String:
	return "SPENT" if last_lift==g.wave else ("READY" if g.phase=="wave" else "ON CALL")

func crane_value(g,w:Dictionary)->int:
	return g.scorched_price(g.WRECK_CAP) if w.get("scorched",false) else g.WRECK_CAP

func bank(g,id:int)->bool:
	if g.phase!="wave" or g.wave==last_lift:return false
	var w:Dictionary=g._wreck(id)
	if w.is_empty() or w.owner>=0 or w.hooked or not can_collect(g,w):return false
	var old:int=w.value
	w.value=crane_value(g,w)
	if not g.collect(id,false):
		w.value=old
		return false
	last_lift=g.wave
	g._signal("crane",w,w.value)
	return true

func can_collect(g,w:Dictionary)->bool:
	return not Recovery.reserved(g,w)

func challenge_met(game)->bool:
	return rebuilds<=game.map.equipment.rebuild_limit

func encode(_g)->Dictionary:
	# The crane recharges at the bell.
	return {"rebuilds":rebuilds}

func decode(g,state:Dictionary)->bool:
	var n=state.get("rebuilds",0)
	if typeof(n) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(n) or n<0 or n!=g.pickups.rebuilt or n!=int(n):return false
	rebuilds=int(n)
	return true

func step(g)->void:
	g.map.traffic.tick(g)
	rebuilds+=Recovery.step(g)

func remove(g,e:Dictionary)->void:
	Recovery.remove(g,e)

func finish_wave(g)->void:
	g.map.traffic.reset()

# The short bridle can reach the forward end of one loose load. Never
# claim through a shut gate, over another truck or from under a Picker.
const REACH:=3.1
func liftable(g,e:Dictionary,w:Dictionary)->bool:
	if not w or w.owner>=0 or w.hooked or not g._shares_road(e,w):return false
	var gap:float=w.distance-e.distance
	if gap<1.65 or gap>REACH:return false
	for other in g.enemies:
		if other.type not in ["kite","bike"] and e.distance<other.distance and other.distance<w.distance:return false
	return true

func windup(g,e:Dictionary)->bool:
	var reach:=REACH
	e.erase("claim")
	if e.get("rack_full",false):return false
	for w in g.wrecks:
		var gap:float=w.distance-e.distance
		if gap<=reach and liftable(g,e,w):
			e.claim=w.id
			reach=gap
	return e.has("claim")

func resolve(g,e:Dictionary)->bool:
	if e.get("machine","")!="jack":return false
	var w:Dictionary=g._wreck(e.get("claim",-1))
	e.erase("claim")
	if not e.get("rack_full",false) and liftable(g,e,w):
		g.wrecks.erase(w)
		g.pickups.stolen+=1
		g._signal("theft",w,w.value)
		e.armor+=8
		e.fold_time=.65
		e.rack_full=true
	return true
