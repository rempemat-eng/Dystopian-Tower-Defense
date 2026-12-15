extends SceneTree
## Prototype, no wave or save mutation. Runs without the Blender bake.
const Map=preload("res://src/map.gd")
const Bar=preload("res://test/dry_road/drawbar.gd")
const Train=Bar.Train
const STEP:=.04
const PAVEMENT:=.81 # Surveyed inner asphalt, not the loose shoulder.
var bounds:AABB
var shells:Array[PackedVector2Array]=[]
var boxes:Array[Rect2]=[]
var failed:=false

func _require(ok:bool,msg:String):
	if not ok:
		failed=true
		push_error(msg)

func _measure(train:Train):
	_require(train.cuts[-1]==train.p.verts.size(),"Incomplete train")
	for k in 3:
		var start:=train.cuts[k]
		var end:=train.cuts[k+1]
		_require(start%3==0 and end>start,"Bad triangle cut")
		var edges:=PackedVector2Array()
		var rect:=Rect2()
		for i in range(start,end):
			var v:=train.p.verts[i]
			bounds=bounds.expand(v) if i else AABB(v,Vector3.ZERO)
			var q:=Vector2(v.x,v.z)
			rect=rect.expand(q) if i>start else Rect2(q,Vector2.ZERO)
			if i<train.shells[k].y:edges.append(q)
		shells.append(Geometry2D.convex_hull(edges))
		boxes.append(rect)
	print("Donor ",bounds,"  rectangles ",boxes,"  reduced at ",Train.LENGTH/bounds.size.x)

# A conservative bound. Test the full rectangular plan of a body including
# hoses, rungs, fenders and overhangs. Match each longitudinal slice to the
# corresponding station on its own route. Both sides and the road are linear
# between knots, so the worst error is at a knot or the end of the body.
func _width(bar:Bar,k:int,body:Transform3D)->float:
	var box:=boxes[k]
	var offset:float=(bar.station[k]-bar.station[k+1])/(Bar.ANCHOR[k+1]-Bar.ANCHOR[k])
	var start:float=bar.station[k]+offset*(Bar.ANCHOR[k]-box.end.x)
	var end:float=bar.station[k]+offset*(Bar.ANCHOR[k]-box.position.x)
	var front:=bar.point[k+1].direction_to(bar.point[k])
	var side:=front.orthogonal()
	var aft3:=body*Vector3(box.end.x,0.,0.)
	var aft:=Vector2(aft3.x,aft3.z)
	var speed:=bar.scale/offset
	var probe:=start
	var j:=bar.chain.bsearch(start)
	var worst:=0.
	while true:
		var segment:=(bar.road[j]-bar.road[j-1])/(bar.chain[j]-bar.chain[j-1])
		var center:=bar.road[j-1]+segment*(probe-bar.chain[j-1])
		var delta:=aft+front*((probe-start)*speed)-center
		var across:=absf(side.dot(delta))+maxf(-box.position.y,box.end.y)*bar.scale
		var along:=front.dot(delta)
		worst=maxf(worst,along*along+across*across)
		if probe>=end:break
		probe=minf(end,bar.chain[j])
		if probe<end:j+=1
	return sqrt(worst)

func _gap(k:int,a:Transform3D,b:Transform3D)->float:
	# A separating axis between the two actual hard shells. The eye, pin
	# and clevis are deliberately interlocked and outside these mesh cuts.
	var normal:=(a.basis.x+b.basis.x).normalized()
	var far:=-INF
	var near:=INF
	for p in shells[k]:far=maxf(far,normal.dot(a*Vector3(p.x,0.,p.y)))
	for p in shells[k+1]:near=minf(near,normal.dot(b*Vector3(p.x,0.,p.y)))
	return near-far

func _run(label:String,route:Array[Vector2],size:float):
	var bar:=Bar.new(route,bounds,size)
	var error:=0.
	var yaw:=0.
	var worst_at:=0.
	var gap:=INF
	var reach:=0.
	var entrance:=0.
	var exit:=0.
	var samples:=ceili((bar.length+size*1.2)/STEP)+1
	var prior:=bar.follow(-size*.1)
	var previous:=bar.station.duplicate()
	for i in samples:
		var t:=i*STEP-size*.1
		var current:=bar.follow(t)
		if current.size()!=3:
			_require(false,label+" incomplete turn")
			return
		for k in 3:
			var width:=_width(bar,k,current[k])
			reach=maxf(reach,width)
			if bar.station[k+1]<=1.:entrance=maxf(entrance,width)
			if bar.station[k]>=bar.length-1.:exit=maxf(exit,width)
			if bar.station[k+1]<previous[k+1]-.0001 or current[k].basis.x.angle_to(prior[k].basis.x)>.14:
				_require(false,label+" trailer jumped at "+str(t))
				return
			if k==2:continue
			var pin:=Vector3(Bar.ANCHOR[k+1],1.2,0.)
			error=maxf(error,(current[k]*pin).distance_to(current[k+1]*pin))
			var turn:=rad_to_deg(current[k].basis.x.angle_to(current[k+1].basis.x))
			if turn>yaw:
				worst_at=t
				yaw=turn
			gap=minf(gap,_gap(k,current[k],current[k+1]))
		previous=bar.station.duplicate()
		prior=current
	print("%s  %d poses  %.3f° at %.2f m (%s)  shell gap %.4f  reach %.4f  gates %.4f / %.4f  pin %.8f"%[label,samples,yaw,worst_at,bar.follow(worst_at)[1].origin,gap,reach,entrance,exit,error])
	_require(error<.00002,label+" hitch separation")
	_require(gap>.01,label+" frame strike")
	_require(reach<PAVEMENT,label+" leaves lane")
	_require(yaw<52.,label+" coupling limit")
	_require(bar.floor_y+bounds.end.y*bar.scale<2.53,label+" overhead clearance")
	var saved:=bar.follow(worst_at)
	bar.follow(0.)
	_require(bar.follow(worst_at)==saved,label+" restoration changed the pose")

func _initialize():
	var train:=Train.new()
	train.build()
	_measure(train)
	var size:=Train.LENGTH
	var args:=OS.get_cmdline_user_args()
	if not args.is_empty():size=args[0].to_float()
	for n in 3:
		var map:=Map.new(n)
		_run(map.title,map.road,size)
		if map.lower:_run(map.title+" second grade",map.lower,size)
	var bend:Array[Vector2]=[]
	for i in 181:bend.append(Vector2.from_angle(deg_to_rad(i))*2.6)
	_run("180 degree test bend",bend,size)
	quit(int(failed))
