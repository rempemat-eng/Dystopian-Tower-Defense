extends Node3D
## Survey board only. The road centreline and working widths come from the
## current game. Each stop supplies its own terrain under the asphalt.
const _FDWear=preload("res://src/asphalt.gd")
const _FDBatch=preload("res://src/fieldworks.gd")
const _FDJoin=preload("res://src/regional/junctions.gd")
var fixed_surface:MeshInstance3D
var _fd_join

func _init(map):
	_fd_join=_FDJoin.new(_FDJoin.survey(map))
	var batch:=_FDBatch.new()
	if map.lower.size():
		var end:int=map.lower_distances.bsearch(map.merge)
		_fd_pave(batch,map.lower.slice(0,end+1),.002)
	_fd_pave(batch,map.road,0.)
	_fd_join.lay_fillets(batch)
	fixed_surface=batch.finish("HaulRoad")
	add_child(fixed_surface)
	build_site(map)
	var dressing:=preload("res://src/regional/dressing.gd").lay(map.id)
	if dressing:fixed_surface.add_child(dressing)

# Sample by metres travelled. Fast, sub-segment ripples alias to teeth
# where the spline spans lengthen. The asphalt and driveable width stay put.
static func verge(travel:float,s:float)->float:
	return .046*sin(.739*travel+2.7*s)+.034*sin(1.94*travel-1.6*s)+.011*cos(4.02*travel+s)

# Let an approach end its paint before a fork. Test both ends of each
# strip so neither approach leaves a short line in the other lane.
func _mark_road(_at:Vector3)->bool:return true

func _fd_pave(batch,path:Array,layer:float):
	if path.size()<2:return
	var edges:=[-1.29,-1.07,-.934,-.719,-.399,0.,.399,.719,.934,1.07,1.29]
	var shades:=[Color("776657"),Color("554e45"),Color("454346"),Color("363636"),Color("44403f")]
	var old:Array=[]
	var travel:=0.
	var own:int=_fd_join.owner(path) if _fd_join else -1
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
			if _fd_join:_fd_join.blend(batch,60,own)
			var rise:=Vector3.UP*.011
			if fmod(travel,1.79)<.72 and _fd_paint(old[5],row[5],own):_FDWear.stripe(batch,old[5]+rise,row[5]+rise,.076,Color("c6a461"))
			for k in [2,8]:
				if not _fd_paint(old[k],row[k],own):continue
				_FDWear.stripe(batch,old[k]+rise,row[k]+rise,.046,Color("a79677"))
		old=row
	# Shoulder grit stops where this road runs onto another one.
	if _fd_join:_FDWear.keep=func(q:Vector2)->bool:return _fd_join.weight(q,own)<.2
	_fd_finish(batch,path,layer)
	_FDWear.keep=Callable()

func _fd_paint(a:Vector3,b:Vector3,own:int)->bool:
	if not _mark_road(a) or not _mark_road(b):return false
	if not _fd_join:return true
	return _fd_join.clear(Vector2(a.x,a.z),own) and _fd_join.clear(Vector2(b.x,b.z),own)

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

# A skill payment is scrap. It must never mask a raid on the same tick.
func raided(g,previous_stock:int)->bool:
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
		# The fixed surface is baked once on shadowless presets. A skid
		# must be able to leave the yard when its spot is commissioned.
		add_child(node)
		var box:=node.get_aabb()
		_skids.append([node,Rect2(box.position.x,box.position.z,box.size.x,box.size.z)])

var _stock_preview:=false
var _stock_where:=Vector2.ZERO
var _stock_posts:Array=[]

func survey_foot(placing:bool,where:Vector2):
	if _stock_preview==placing and (not placing or _stock_where==where):return
	_stock_preview=placing
	_stock_where=where
	_clear_stock(_stock_posts)

func _clear_stock(towers:Array):
	_stock_posts=towers
	for slot:Array in _skids:
		var footprint:Rect2=slot[1]
		var clear:=not _stock_preview or _stock_where.distance_squared_to(_stock_where.clamp(footprint.position,footprint.end))>=1.
		for tower:Dictionary in towers:
			var here:=Vector2(tower.x,tower.z)
			if here.distance_squared_to(here.clamp(footprint.position,footprint.end))<1.:
				clear=false
				break
		slot[0].visible=clear
