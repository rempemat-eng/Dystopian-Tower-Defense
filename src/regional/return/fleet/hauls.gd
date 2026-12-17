extends RefCounted
## Reuse the four upper-line machines. The first set is built at briefing,
## before the simulation clock starts. A retry rebinds plant by stock ID.
const MODELS:={
	"clearing":preload("res://src/regional/return/fleet/clearing.gd"),
	"cornice":preload("res://src/regional/return/fleet/cornice.gd"),
	"manifold":preload("res://src/regional/return/fleet/manifold.gd"),
	"mainhead":preload("res://src/regional/return/fleet/mainhead.gd")}
const Casting=preload("res://src/regional/line/repeated_castings.gd").Run
const Rigs=preload("res://src/rigs.gd")
const Livery=preload("res://src/regional/return/fleet/field_light.gd")
var fleet:={}
var pool:={}
var session:=-1
var site:Node3D
var shop:int
var groups:={}

# Same geometry, finish and shadow pass within one machine. Keep the
# original hinge and wheel transforms. Group only identical castings with
# the same winding, rim paint, tread, sleeve, or fragment dimensions.
func _gang(rig:Node3D,members:Array):
	if members.size()<2:return
	if not groups.has(rig):groups[rig]=[]
	groups[rig].append(Casting.new(rig,members))

func _gangs(rig,key:String):
	var w:Array=rig.wheels
	for s in 2:
		match key:
			"cornice":
				_gang(rig,[w[s],w[s+2]])
				_gang(rig,[w[s+4],w[s+6]])
			"clearing":
				_gang(rig,[w[s],w[s+10]])
				_gang(rig,[w[s+2],w[s+4],w[s+6],w[s+8]])
			"mainhead":
				# Each wagon must still cull when it breaks free.
				for row in [0,6,12]:
					_gang(rig,[w[row+s][0],w[row+s+2][0],w[row+s+4][0]])
			"manifold":
				var train:=[]
				for row in rig.runs:
					for i in 10:
						if (i in [1,8])==(s==1):train.append(row[i])
				_gang(rig,train)
				_gang(rig,[w[s],w[s+2]])
	if key=="cornice":
		_gang(rig,rig.spray)
		for k in 3:
			var flake:=[]
			var painted:=[]
			for i in range(k,rig.chips.size(),3):
				(painted if i%4==0 else flake).append(rig.chips[i])
			_gang(rig,flake)
			_gang(rig,painted)
	if key=="manifold":
		_gang(rig,rig.reels)
		for i in range(10,15):_gang(rig,[rig.runs[0][i],rig.runs[1][i]])

func _feet(parent:Node3D,half:float,width:float):
	var patch:=Rigs._shadow_mesh()
	patch.name="Wheelbase"
	patch.position.y=.036
	patch.scale=Vector3(half,1.,width)
	parent.add_child(patch)

func _build(key:String):
	var rig=MODELS[key].new()
	rig.set_meta("unit",key)
	rig.visible=false
	site.add_child(rig)
	Livery.finish(rig,shop,key)
	if key=="mainhead":
		for body in rig.trailers:_feet(body,1.45,.74)
	elif key=="manifold":
		rig.taps.visible=false
		_feet(rig,1.59,.55)
	elif key=="clearing":
		rig.batch()
		_feet(rig,2.21,.61)
	_gangs(rig,key)
	return rig

func _init_stock(world:Node3D,g):
	groups.clear()
	for rig in fleet.values():
		if is_instance_valid(rig):rig.free()
	for row in pool.values():
		for rig in row:
			if is_instance_valid(rig):rig.free()
	pool.clear()
	fleet.clear()
	session=g.get_instance_id()
	site=world
	shop=14 if g.map.id=="gallery" else 16
	for unit in g.convoy.values():
		var key:String=unit.get("machine",unit.type)
		if key not in MODELS or pool.has(key):continue
		var reserve:=[]
		for i in (1 if key in ["mainhead","cornice"] else 2):reserve.append(_build(key))
		pool[key]=reserve

func _put_back(id:int):
	var rig=fleet[id]
	fleet.erase(id)
	rig.visible=false
	pool[rig.get_meta("unit")].append(rig)

func sync(world:Node3D,g,_time:float,_dt:float):
	if session!=g.get_instance_id() or site!=world:_init_stock(world,g)
	var on_road:={}
	for e in g.enemies:
		var key:String=e.get("machine",e.type)
		if not pool.has(key):continue
		on_road[e.id]=true
		if fleet.has(e.id) and fleet[e.id].get_meta("unit")!=key:_put_back(e.id)
		if not fleet.has(e.id):
			fleet[e.id]=pool[key].pop_back() if pool[key] else _build(key)
		var rig=fleet[e.id]
		rig.visible=true
		var at:Vector2=g.map.anchor(e)
		rig.position=Vector3(at.x,.022+e.height,at.y)
		rig.rotation.y=-e.angle
		rig.run(e,g.map)
		if rig.is_inside_tree() and groups.has(rig):
			var local:Transform3D=rig.global_transform.affine_inverse()
			for run:Casting in groups[rig]:run.sync(local)
	for id in fleet.keys():
		if not on_road.has(id):_put_back(id)
