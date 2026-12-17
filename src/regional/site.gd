extends Node3D
## Survey board only. The road centreline and working widths come from the
## current game. Each stop supplies its own terrain under the asphalt.
const _FDWear=preload("res://src/asphalt.gd")
const _FDBatch=preload("res://src/fieldworks.gd")
var fixed_surface:MeshInstance3D

func _init(map):
	var batch:=_FDBatch.new()
	if map.lower.size():
		var end:int=map.lower_distances.bsearch(map.merge)
		_fd_pave(batch,map.lower.slice(0,end+1),.002)
	_fd_pave(batch,map.road,0.)
	for index in map.SPILL_SITES:
		preload("res://src/soft_ground.gd").grate(batch,map,index)
	fixed_surface=batch.finish("HaulRoad")
	add_child(fixed_surface)
	build_site(map)

# Sample by metres travelled. Fast, sub-segment ripples alias to teeth
# where the spline spans lengthen. The asphalt and driveable width stay put.
static func verge(travel:float,s:float)->float:
	return .046*sin(.739*travel+2.7*s)+.034*sin(1.94*travel-1.6*s)+.011*cos(4.02*travel+s)

func _fd_pave(batch,path:Array,layer:float):
	if path.size()<2:return
	var edges:=[-1.29,-1.07,-.934,-.719,-.399,0.,.399,.719,.934,1.07,1.29]
	var shades:=[Color("776657"),Color("554e45"),Color("454346"),Color("363636"),Color("44403f")]
	var old:Array=[]
	var travel:=0.
	for i in path.size():
		var p:Vector2=path[i]
		var axis:Vector2=path[maxi(0,i-1)].direction_to(path[mini(path.size()-1,i+1)])
		var n:=axis.orthogonal()
		var row:Array=[]
		if i>0:travel+=p.distance_to(path[i-1])
		for s:float in edges:
			var edge:=absf(s)>1.
			var at:=p+n*(s+(verge(travel,s) if edge else 0.))
			row.append(Vector3(at.x,(.008 if edge else .018)+layer,at.y))
		if i:
			for j in 10:
				var tint:Color=shades[mini(j,9-j)]
				_FDWear.panel(batch,old,row,j,tint)
			var rise:=Vector3.UP*.011
			if fmod(travel,1.79)<.72:_FDWear.stripe(batch,old[5]+rise,row[5]+rise,.076,Color("c6a461"))
			for k in [2,8]:
				_FDWear.stripe(batch,old[k]+rise,row[k]+rise,.046,Color("a79677"))
		old=row
	_fd_finish(batch,path,layer)

func _fd_finish(batch,path:Array,layer:float):
	var marks:=[]
	for i in range(50,path.size()-24,126):marks.append(i)
	_FDWear.new(true).lay(batch,path,.032+layer,Color("80705c"),Color("a78d6e"),972,marks)

func light(sun,camera):
	sun.position=Vector3(-13.,12.,6.)
	sun.light_color=Color("ffdfbc")
	sun.light_energy=1.12
	camera.environment.ambient_light_energy=.42
	camera.environment.ambient_light_color=Color("c0ccd4")

# Detached level-one kit for the survey. Only stations that follow the
# road need to override the bearing of a new post.
func post_yaw(_map,_foot:Vector2)->float:return 0.

func marked_foot(point:Vector2)->Vector2:return point

# A Spillway draw shifts the gauge, but is no cause for a raid alarm.
# A leak on the same tick must still trip the lamp.
func raided(g,previous_stock:int)->bool:
	if previous_stock<=g.water:return false
	for ev in g.events:
		if ev.kind=="spill":previous_stock-=ev.value
	return previous_stock>g.water

func wreck_view(w:Dictionary)->Dictionary:return w

func set_quality(_tier:int):pass
func build_site(_map):pass
func sync_local(_g,_time:float):pass
func advance(_time:float):pass

# A service crew clears only the occupied skid. Retain free placements
# and old saves even when loose yard stock has been added since the save.
var _skids:=[]

func _yard_stock(fixed:_FDBatch,draw:Callable):
	var parts:=[]
	var store:=func():
		var load_mesh:=_FDBatch.new()
		load_mesh.fixed_upright=true
		parts.append(load_mesh)
		return load_mesh
	draw.call(fixed,store)
	for batch in parts:
		var node:MeshInstance3D=batch.finish("YardStock")
		fixed_surface.add_child(node)
		var box:=node.get_aabb()
		_skids.append([node,Rect2(box.position.x,box.position.z,box.size.x,box.size.z)])

func _clear_stock(towers:Array):
	for slot:Array in _skids:
		var footprint:Rect2=slot[1]
		var clear:=true
		for tower:Dictionary in towers:
			var here:=Vector2(tower.x,tower.z)
			if here.distance_squared_to(here.clamp(footprint.position,footprint.end))<1.:
				clear=false
				break
		slot[0].visible=clear
