extends SceneTree
## Run after tools/film/field.py in the detached tree. Use the real road,
## hull vertices, hitch transforms and gun controller, not screen boxes.
const Gate=preload("res://test/season/gate.gd")
const Quay=preload("res://src/regional/ferry/scenery.gd")
const Duty=preload("res://src/regional/line/siege/duty.gd")
const Runner=preload("res://src/regional/line/siege/ferry.gd")
const Boat=preload("res://test/concepts/lineboat.gd")
const King=preload("res://test/concepts/ballast.gd")
var failed:={}
var samples:=0

func check(ok:bool,where:String):
	if ok or where in failed:return
	failed[where]=true
	push_error(where)

func outline(hull:Node3D)->PackedVector2Array:
	var points:=PackedVector2Array()
	for mesh:MeshInstance3D in hull.find_children("*","MeshInstance3D",true,false):
		var pose:=mesh.transform
		var parent:=mesh.get_parent()
		while parent!=hull:
			pose=parent.transform*pose
			parent=parent.get_parent()
		for v:Vector3 in pose*mesh.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			points.append(Vector2(v.x,v.z))
	return Geometry2D.convex_hull(points)

func sweep(g,site,code:String,grade:int):
	var e:Dictionary=g._make_enemy(g.convoy[code],100,grade)
	var at:=0.
	var arms:=[]
	var ship=Boat.new() if code=="l" else King.new()
	if code=="l":
		site._rollers(ship)
		arms=[ship.tug,ship.float_cart]
	else:
		arms=[ship.body if code=="w" else ship.carts[grade]]
	var outlines:=[]
	for hull in arms:outlines.append(outline(hull))
	var route:Array=g.map.route(grade)
	var lengths:Array=g.map.lengths(grade)
	var count:=ceili((lengths.back()-lengths[0])/.04)
	var widest:=0.
	var shortest:=INF
	var yaw:=0.
	for step in count+1:
		e.distance=lerpf(lengths[0],lengths.back(),step/float(count))
		g._position(e)
		e.age=(e.distance-lengths[0])/e.speed
		samples+=1
		if code=="l":
			site._launch(ship,e)
			var tow:Transform3D=ship.bridle.transform
			check((tow*Vector3.ZERO).distance_to(ship.tug.transform*Boat.HOOK)<.0002,"Loose tug eye")
			check((tow*Vector3.RIGHT).distance_to(ship.float_cart.transform*Boat.BOW)<.0002,"Loose bow")
			shortest=minf(shortest,tow.basis.x.length())
			yaw=maxf(yaw,absf(ship.float_cart.rotation.y-ship.tug.rotation.y))
		else:
			site._ballast(ship,e)
			check(ship.body.visible==(code=="w"),"Wrong tractor")
			for i in 2:check(ship.carts[i].visible==(code=="d" and grade==i),"Duplicated carts")
		var pose:=Transform3D(Basis(Vector3.UP,-e.angle),Vector3(e.x,.025,e.z))
		for j in arms.size():
			var local:Transform3D=pose*arms[j].transform
			for pt:Vector2 in outlines[j]:
				var p:=local*Vector3(pt.x,0.,pt.y)
				if p.x<route.front().x or p.x>route.back().x:continue # straight ramp and berth apron
				var q:=Vector2(p.x,p.z)
				# The X coordinate is strictly increasing on each independent slip.
				at=INF
				var idx:=route.bsearch(Vector2(q.x,-INF))
				for i in range(maxi(1,idx-3),mini(route.size(),idx+4)):
					at=minf(at,q.distance_squared_to(Geometry2D.get_closest_point_to_segment(q,route[i-1],route[i])))
				widest=maxf(widest,sqrt(at))
	check(widest<.958,"Beyond outer edge of kerb paint: "+code)
	if code=="l":
		check(shortest>.188 and yaw>.065,"Unarticulated or overlapped tow")
		print("Shortest tow %.3f, peak articulation %.1f degrees"%[shortest,rad_to_deg(yaw)])
	print("Slip %d, %s, %d poses. Furthest hull point %.4f"%[grade,e.name,count+1,widest])
	ship.free()

func runner():
	for branch in [-1,0,1]:
		var g=Gate.issue("ferry")
		g.scrap=1800
		check(g.build(g.map.sites[2],"ferry_hand"),"Issue cradle")
		var t:Dictionary=g.towers.back()
		if branch>=0:
			for i in range(2,7):check(g.upgrade(t.id,branch if i>=4 else -1),"Fit cradle")
		var frame:=Runner.new(branch,t.stage)
		check(g.start_wave(),"No start")
		var cab:Dictionary=g._make_enemy(g.convoy.d,1000,0)
		var aim:=Vector2(sin(t.yaw),cos(t.yaw))
		var p:Vector2=g.map.sites[2]
		for side:int in [-1,1]:
			cab.x=p.x+aim.x*side*2.86
			cab.z=p.y+aim.y*side*2.86
			t.cooldown=0.
			var fired:=false
			for i in 130:
				var hp:int=cab.hp
				Duty.step(g,t)
				frame.act(t,g.TICK,i*g.TICK)
				if cab.hp<hp:
					fired=true
					check(t.haul==0. and t.side==side and absf(frame.car.position.z-side*frame.TRAVEL)<.001,"Fired in crossing")
					break
			check(fired,"Did not fire on arrival")
		frame.free()

func _initialize():
	var g=Gate.issue("ferry")
	var site:=Quay.new(g.map)
	for i in 2:
		sweep(g,site,"d",i)
		sweep(g,site,"l",i)
	sweep(g,site,"w",0)
	var crane:=site.dredger
	check(not site.fixed_surface.is_ancestor_of(crane),"Crane frozen in cached geometry")
	for i in 301:
		site.advance(i*crane.PERIOD/300.)
		for fall in crane.falls:
			check(absf((fall.transform*Vector3.DOWN).y-crane.hook.position.y)<.001,"Loose fall")
		var at:Vector3=crane.house.transform*crane.hook.position
		check(not Geometry2D.is_point_in_polygon(Vector2(at.x,at.z),site.Slip.SHORE),"Dredging dry ground")
	site.free()
	runner()
	print("Ferry sweep: ",samples," poses, ",failed.size()," failures.")
	quit(int(not failed.is_empty()))
