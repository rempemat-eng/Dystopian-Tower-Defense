extends "res://src/rules/road.gd"
## Flood the salvage apron beside one road, never the road itself.
## Clocks, recovery claims and wash state belong to this instance alone.
const Salt=preload("res://src/rules/exchange.gd")
const Recovery=preload("res://src/rules/recovery.gd")
const WALLS:=[Rect2(-17.9,-8.27,23.48,3.91),Rect2(-17.9,4.26,22.38,3.96),
	Rect2(.1,-6.6,6.4,12.79),Rect2(5.33,-5.85,4.45,9.49),Rect2(8.,-2.13,3.3,4.6)]
const DURATION:=5.5
const FIRST:=11.
const PERIOD:=14.
var clock:=0.
var next:=FIRST
var until:=0.
var bank:=-1
var side:=0
# The Salt yard has a single approach. On the beds, a cab on the
# opposite bank must never interrupt a lift on this bank.
class Jack extends Salt:
	func liftable(g,e:Dictionary,w:Dictionary)->bool:
		if not w or w.owner>=0 or w.hooked or not g._shares_road(e,w):return false
		var gap:float=w.distance-e.distance
		if gap<1.65 or gap>REACH:return false
		for other in g.enemies:
			if g.airborne(other) or other.type=="bike" or not g._shares_road(e,other):continue
			if e.distance<other.distance and other.distance<w.distance:return false
		return true

var lift:=Jack.new()
var following:=false

func build_reason(_m,p:Vector2)->String:
	for wall:Rect2 in WALLS:
		if wall.grow(-.98).has_point(p):return ""
	return "Build on a concrete wall"

func commission_cycle(g):
	if not g.challenge:return
	# A heavy truck is promised even on the short courier runs. Keep the
	# grade, headway and number of vehicles in the Challenge unchanged.
	for w in g.waves:
		var traffic:String=w.formation
		if "h" in traffic or "d" in traffic or "z" in traffic or "j" in traffic:continue
		var at:=traffic.find("r")
		if at<0:continue
		traffic[at]="h"
		w.formation=traffic
	g.waves[0].brief="The first heavy on each run floods its own bank. Collect before it arrives."

func step(g):
	clock+=g.TICK
	Recovery.step(g)
	if bank>=0 and clock+.000001>=until:bank=-1
	if g.challenge and not following:
		for e in g.enemies:
			if e.type not in ["hauler","boss","flatbed","breaker"]:continue
			following=true
			side=e.grade
			next=clock+7.4
			break
		if not following:return
	if clock+.000001>=next:
		bank=side
		side=1-side
		next+=PERIOD
		until=clock+DURATION

func remove(g,e:Dictionary):Recovery.remove(g,e)
func windup(g,e:Dictionary)->bool:return lift.windup(g,e)
func resolve(g,e:Dictionary)->bool:return lift.resolve(g,e)

func flooded(g,w:Dictionary)->bool:
	# A wave clear reopens both recovery aprons, including mid-release.
	return bank>=0 and w.get("grade",0)==bank and w.distance<g.map.merge and (not g.enemies.is_empty() or g._cursor<g.dispatch().formation.length())

func can_collect(g,w:Dictionary)->bool:
	return not flooded(g,w) and not Recovery.reserved(g,w)

func finish_wave(_g):
	side=0
	bank=-1
	clock=0.
	until=0.
	next=FIRST
	following=false

func tool_status(g)->String:
	if g.challenge and not following:return "First heavy starts the wash"
	if bank>=0:return "%s apron shut · %.1f s"%["Sand" if bank else "Silt",maxf(.0,until-clock)]
	return "%s apron floods in %.1f s"%["Sand" if side else "Silt",maxf(.0,next-clock)]
