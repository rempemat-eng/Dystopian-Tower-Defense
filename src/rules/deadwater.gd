extends "res://src/rules/road.gd"


const Service:=preload("res://src/pass_service.gd")
var _prior_runout:=false


func challenge_met(game) -> bool:
	return game.pickups.saved >= game.map.goal


func build_reason(map, point:Vector2)->String:
	if map.BASIN == Vector2.ZERO:return ""
	return Service.reserve(point,map.LAKE,_prior_runout)

# The deck corners of a fully built crew overhang the stock base. Check
# exposed fence ends, the workshop's east eave and the two rock toes.
func footing_reason(map,p:Vector2)->String:
	if map.BASIN==Vector2.ZERO:return ""
	if Service.near(p,Service.YARD_RETURN,1.01):return "Crew fence"
	for i in [0,1,4]:
		var rail:Array=Service.RAILS[i]
		var foot:=Geometry2D.get_closest_point_to_segment(p,rail[0],rail[1])
		if p.distance_squared_to(foot)<1.01*1.01:return "Crew fence"
	var yard:Array=map.SCENERY[0]
	var local:Vector2=(p-yard[1]).rotated(yard[3])
	if local.x>0. and (local.abs()-yard[2]).max(Vector2.ZERO).length()<1.07:return "Workshop eave"
	if p.distance_to(Vector2(26.56,-8.1))<.97:return "Too close to the rocks"
	# The repair bay extends north of the apron. A rubble toe lies east.
	if Service.HARD[1].grow_individual(0.,.19,0.,0.).grow(.8).has_point(p):return "Works apron"
	if p.distance_to(Vector2(-2.01,8.2))<1.:return "Too close to the rocks"
	return ""

# Only the landing mat grew. Read the entire ticket against its original
# survey first, including the old deck and all later crew orders. A corrupt
# or overlapping order must never get a free move by claiming an old date.
func restore_approach(game,data:Dictionary,restore:Callable,reports:Array):
	_prior_runout=true
	var restored=restore.call(game,data)
	_prior_runout=false
	if not restored:return null
	var moved:=[]
	var roster:Array=game.towers.duplicate()
	for post in roster:
		if Service.MAT.grow(.92).has_point(Vector2(post.x,post.z)):
			moved.append(post)
			game.towers.erase(post)
	if not moved:return game
	# Keep every other order in place. Try both verges along the last
	# approach, nearest first. Check line of sight again for a Road comb.
	var candidates:=[]
	for post in moved:
		var was:=Vector2(post.x,post.z)
		var sites:Array[Vector2]=[]
		for x in range(-103,-48):
			for z in range(15,47):
				var p:=Vector2(x,z)*.25
				if not game.legal_site(p,post.type) or game.map.distance_to_road(p)>3.6:continue
				sites.append(p)
		sites.sort_custom(func(a,b):return was.distance_squared_to(a)<was.distance_squared_to(b))
		candidates.append(sites)
	if not _assign(game,moved,candidates,0):
		reports.append("Glider strip extended. No clear verge. Original shift preserved.")
		return null
	game.towers.assign(roster)
	reports.append("Glider strip extended. Affected crews moved to the depot road.")
	return game


# At most two posts fit on the old shoulder. If the closest spot for one
# blocks another, try the next before giving up. No costs or IDs change.
func _assign(game,moved:Array,sites:Array,i:int)->bool:
	if i==moved.size():return true
	var post:Dictionary=moved[i]
	for p:Vector2 in sites[i]:
		var free:=true
		for j in i:
			if p.distance_to(Vector2(moved[j].x,moved[j].z))<game.TOWER_SPACING:
				free=false
				break
		if not free:continue
		post.x=p.x
		post.z=p.y
		if _assign(game,moved,sites,i+1):
			game.Crews.prepare(game,post)
			return true
	return false
