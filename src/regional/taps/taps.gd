extends "res://src/rules/road.gd"
## Both outlets draw from a common head of water. A manifold charges a
## single bypass. A second coupling cannot compound it or leave it armed
## on the next wave. A Tow hook can cut the charge before the hose seats.
const SETTLE:=2.2
const BERTH:=8.8
const Mill=preload("res://src/regional/mill/shutters.gd")
var balloon:=Mill.new()
var charged:=false
var duty:={}
var coupled:={}
var fallen:=0
var clock:=0.
var released:=0

# In Shift change a broken train calls two real east companies. Use
# manifest positions rather than hidden spawns so they count in forecasts.
func commission_cycle(g):
	if not g.challenge:return
	for row in g.waves:
		var at:int=row.formation.find("d ")
		if at<0:continue
		at+=2
		var next:int=row.formation.find(" ",at)+1
		var end:int=row.formation.find(" ",next)
		if next<=0 or end<0:continue
		row.escorts=[at,next]
		row.release=[INF,INF]
		row.grades=row.grades.left(at)+"1".repeat(end-at)+row.grades.substr(end)
		row.brief="Each lost trailer calls a fresh escort on the east road."

# A pair of recessed hose sockets line up with the pump body's inlets.
static func outlets(m,grade:int)->Array:
	var far:float=m.distances.back()-BERTH
	var line:Array=m.lengths(grade)
	var lane:Array=m.route(grade)
	var k:int=line.bsearch(far)
	var along:Vector2=lane[k-1].direction_to(lane[k])
	var foot:Vector2=lane[k-1]+along*(far-line[k-1])
	var sockets:=[]
	for side:float in [-1.,1.]:
		var v:=foot+Vector2(-.613-.308*side,1.417*side).rotated(along.angle())
		sockets.append(v)
	return sockets

func footing_reason(m,p:Vector2)->String:
	for grade in 2:
		for pad:Vector2 in outlets(m,grade):
			if pad.distance_squared_to(p)<1.20:return "Keep the bypass clear."
	return ""

func waiting(g,d:Dictionary)->bool:
	if g.overtime and g.wave>g.waves.size():return false
	if released>=d.escorts.size() or g._cursor!=d.escorts[released]:return false
	# Early releases still use the normal entry gap check on the market road.
	if fallen<=released and not duty.get("departed",false) and clock<d.release[released]:return true
	released+=1
	g._spawn_in=0.
	return false

func _record(g,e:Dictionary):
	if not duty:
		duty=e
		clock=0.
	var count:int=e.stage if e.has("stage") else 2-e.get("tanks",2)
	if count>fallen:
		g.map.traffic.breaks+=count-fallen
		fallen=count

func _release(e:Dictionary):
	e.working=e.link>0.
	e.spend=true
	coupled={}

func _seat(g,e:Dictionary):
	if e.get("spend",false):
		e.link=move_toward(e.link,0.,g.TICK*3.)
		e.working=e.link>0.
		return
	if e.distance<g.map.distances.back()-BERTH:
		if coupled and coupled.id==e.id:_release(e)
		return
	if charged or (coupled and e.id!=coupled.id):
		e.spend=true
		return
	if not coupled:
		coupled=e
		e.working=true
	for t in g.towers:
		if t.type=="winch" and t.get("latch",-1)==e.id:
			_release(e)
			return
	e.link=move_toward(e.link,1.,g.TICK/SETTLE)
	if e.link>=1.:
		charged=true
		g.map.traffic.links+=1
		_release(e)

func step(g)->void:
	if duty:clock+=g.TICK
	for e in g.enemies:
		match e.type:
			"service":balloon._repair(g,e)
			"manifold":_seat(g,e)
			"boss":
				if e.get("machine","") in ["mainhead","draw"]:_record(g,e)

func remove(g,e:Dictionary)->void:
	if e.type=="manifold" and coupled and coupled.id==e.id:_release(e)
	if e.type in ["service","hauler"]:balloon.remove(g,e)
	if e.type=="boss" and e.get("machine","") in ["mainhead","draw"]:
		_record(g,e)
		if e.hp<=0:
			g.map.traffic.breaks+=2-fallen
			fallen=2

func leak(_g,e:Dictionary)->void:
	if charged:
		e.damage+=1
		charged=false

func finish_wave(_g)->void:
	duty={}
	coupled={}
	charged=false
	fallen=0
	clock=0.
	released=0

func tool_status(g)->String:
	if charged:return "Both taps linked    /    Next raid takes 1 extra water"
	if coupled:return "Tow the Manifold truck    /    %.1f s"%((1.-coupled.link)*SETTLE)
	if duty and duty.get("machine","")=="mainhead":
		if duty.get("departed",false) or duty.hp<=0:return "Guard the remaining escort"
		if fallen>=2:return "Intake exposed    /    Hold both taps"
		if released==2:return "Both escorts out    /    Hold the west tap"
		return "East escort in %.0f s or on break"%maxf(0.,g.dispatch().get("release",[5.,10.])[released]-clock)
	return "Bathhouse west    /    Market east"
