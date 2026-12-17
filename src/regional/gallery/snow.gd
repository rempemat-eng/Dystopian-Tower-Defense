extends "res://src/rules/road.gd"
## Once a plough reaches its discharge marks the next riders queue.
## An already passing bike can always finish its manoeuvre.
const BANK_SECONDS:=10.5
const SHIFT_SNOW:=1.35
var challenge:=false
var bank_time:=0.
var burn_time:=0.
var closure:=""
var throwing:=""
var upper:float
var lower:float

func setup(g)->void:
	challenge=g.challenge
	upper=g.map.distances[6*18]
	lower=g.map.distances[17*18]

func commission_cycle(g)->void:challenge=g.challenge
func lift_contract()->void:challenge=false
func build_reason(map,p:Vector2)->String:
	if ((p.x>16.74 and p.y<.3) or (p.x< -18.79 and p.y>1.49)) and map.distance_to_road(p)<2.45:return "Keep the plough turn clear"
	if challenge and p.x>6. and p.y<.9:return "Upper turnout closed"
	return ""

func under_deck(_g,e:Dictionary)->bool:
	return absf(e.x+2.)<8.41 and absf(e.z+.47+.165*e.x)<1.66

func shoulder_clear(_g,bike:Dictionary)->bool:
	if bank_time<=0. or absf(bike.get("weave",0.))>.58:return true
	var centre:=upper if closure=="Upper" else lower
	return bike.distance<centre-7. or bike.distance>centre+9.

func rider_lane(g,bike:Dictionary)->float:
	return g.map.shoulder if bike.type!="bike" or shoulder_clear(g,bike) else 0.

func _plough(g,e:Dictionary)->void:
	if not e.has("tip_at"):
		# Main plate and cutting lip protect the cab from small arms.
		e.armor+=g.convoy.q.armor
		var top:bool=g.wave==14 or g.wave%2==1
		e.tip_at=upper if top else lower
		e.turnout="Upper" if top else "Lower"
	var before:float=e.tip_at-e.distance
	if before>4. or before< -SHIFT_SNOW:
		e.banking=0.
		return
	if before>0.:throwing=e.turnout
	e.banking=smoothstep(0.,4.,4.-before)*(1.-smoothstep(0.,SHIFT_SNOW,-before))
	if before>0. or e.get("tipped",false):return
	closure=e.turnout
	bank_time=BANK_SECONDS
	e.tipped=true

func step(g)->void:
	bank_time=maxf(0.,bank_time-g.TICK)
	burn_time=maxf(0.,burn_time-g.TICK)
	throwing=""
	for e in g.enemies:
		if e.type=="clearing":_plough(g,e)
		if e.type in ["boiler","flush"] and not e.get("used",false) and e.distance>=upper-6.:
			e.used=true
			burn_time=8. if e.type=="boiler" else 4.75
	for e in g.enemies:
		if e.type=="bike" and not shoulder_clear(g,e):e.lane_lock=maxf(e.get("lane_lock",-INF),e.distance+.12)
		if e.type=="sled":
			var free:bool=not e.gritted and not g._wet(e)
			e.speed=3.63 if e.gritted else (7.2 if burn_time>0. and free else 5.42)

func finish_wave(_g)->void:
	closure=""
	throwing=""
	bank_time=0.
	burn_time=0.

func tool_status(_g)->String:
	if throwing:return throwing+" shoulder closing"
	if bank_time>0.:return "%s bank · %d s"%[closure,ceili(bank_time)]
	if burn_time>0.:return "Fast skis · %d s"%ceili(burn_time)
	return "Turnouts clear"
