extends "res://src/rules/road.gd"
## Clearance from the sea wall includes the exposed corners of a footing.
const SHORE:=[Vector2(-16.65,-10.46),Vector2(-10.32,-11.6),Vector2(-4.4,-11.89),
	Vector2(6.61,-10.32),Vector2(10.,-11.51),Vector2(26.,-11.4),Vector2(26.,11.33),
	Vector2(8.8,11.39),Vector2(4.25,12.14),Vector2(-1.,11.45),Vector2(-4.5,9.81),
	Vector2(-12.33,9.75),Vector2(-21.,11.2),Vector2(-21.,5.84),Vector2(-7.1,2.64),
	Vector2(-4.11,1.9),Vector2(.2,3.1),Vector2(1.25,1.46),Vector2(1.07,.14),
	Vector2(-2.81,-1.39),Vector2(-7.5,-3.73),Vector2(-10.77,-4.63),Vector2(-16.65,-4.52)]
const FIRST:=[-16.5,-20.89]
var lifted:=0
var last_cut:={}
func build_reason(_m,p:Vector2)->String:
	if not Geometry2D.is_point_in_polygon(p,SHORE):return "Open water"
	for i in SHORE.size():
		if Geometry2D.get_closest_point_to_segment(p,SHORE[i],SHORE[i-1]).distance_squared_to(p)<1.23:return "Quay edge"
	if p.x<FIRST[int(p.y>0.)]+3.94:return "Ferry ramp"
	return ""

func step(g)->void:
	for e in g.enemies:
		if e.type=="raft":
			e.shielded=not e.moored and e.grade==1 and e.distance<g.map.distances.back()-4.
		if e.type=="chain" and not e.has("belt"):
			e.belt=true
			e.armor=2

func can_target(_g,t:Dictionary,e:Dictionary)->bool:
	if t.type!="gang":return true
	return e.type=="chain" and e.carts>0

func fire(g,t:Dictionary,e:Dictionary)->void:
	_cut(g,t,e)
	if t.branch==1:
		for other in g.enemies:
			if other.id!=e.id and other.get("carts",0)>0 and g._valid(t,other):
				_cut(g,t,other)
				break

func _cut(g,t:Dictionary,e:Dictionary):
	if not can_target(g,t,e):return
	var at:float=e.distance-1.18
	e.carts=0
	e.damage=maxi(1,e.damage-2)
	e.armor=0
	e.length=2.68
	e.distance+=.565
	g._position(e)
	lifted+=1
	last_cut={"post":t.id,"age":e.age,"id":e.id}
	var hull:Dictionary={"distance":maxf(at,g.map.lengths(e.grade)[0]),"grade":e.grade,"segment":0}
	g._position(hull)
	t.marks+=1
	g._earn("salvage",8)
	g._credit_salvage(t,8)
	g._signal("salvage",hull,8)
	if t.branch==0:g._slow(e,0. if t.level==3 else .31,1.72,t)

func tool_status(g)->String:
	for e in g.enemies:
		if e.type=="chain" and e.carts:
			return "Line boat on %s slip   /   guard the bend"%["inner" if e.grade else "outer"]
	return "Two slips    /    One diesel berth"
