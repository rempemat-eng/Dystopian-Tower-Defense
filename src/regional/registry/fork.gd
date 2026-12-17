extends "res://src/rules/junction.gd"
## The approach is a real shared queue: a lorry can hold up a cab all the
## way to the windmill. At the fork the *untravelled* distance changes,
## never the position of the cab. Both routes have one chainage at the bore.
const LIGHT:=["bike","buggy","breaker","chief"]
const TURN:=3*18
var fork:float
var saving:float

func compile_approaches(map,data:Dictionary)->void:
	super.compile_approaches(map,data)
	fork=map.distances[TURN]
	saving=map.lower_distances[TURN]-fork

func grade(_train:Dictionary,_cursor:int)->int:
	return 0

func reinforce(train:Dictionary,at:int)->void:
	train.formation=train.formation.insert(at+1,train.formation[at])

func advance(g)->void:
	# Keep the first cab clear of a follower until it has entirely left the fork.
	var lead:={}
	for e in g.enemies:
		if e.grade==1 and e.distance<fork+saving+3. and e.type!="bike":lead=e
		if lead and e.grade==0 and e.distance<fork and not e.type in ["kite","bike"]:
			e.velocity=minf(e.velocity,maxf(0.,(lead.distance-saving-e.distance-Queue.gap(g,e,lead))/g.TICK))
			break
	Queue.advance(g,true)
	for e in g.enemies:
		if e.grade or e.distance<fork or e.type not in LIGHT:continue
		e.grade=1
		e.distance+=saving
		e.segment=TURN
		for key in ["prior","lane_lock","limit"]:
			if e.has(key):e[key]+=saving
		g._position(e)
	g.enemies.sort_custom(g._ahead)

func reverse_limit(map,distance:float)->float:
	if distance>=fork and distance<map.merge-Queue.THROAT:return fork+saving+.05
	return super.reverse_limit(map,distance)
