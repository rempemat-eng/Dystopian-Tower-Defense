extends SceneTree
## Sweep the actual filter bridges and rendered road hulls. The two rakes
## run independently of traffic, so use their entire swept discs, not a
## snapshot in which the arms happen to be parallel to the road.
const Gate=preload("res://test/season/gate.gd")
const Yard=preload("res://src/regional/beds/scenery.gd")
const Stock=preload("res://src/line_vehicle.gd")
const Trial=preload("res://src/trial_fleet.gd")
const Stop=preload("res://src/regional/beds/register.gd")
var faults:={}
var poses:=0
var finished:=false

func check(ok:bool,reason:String):
	if ok or reason in faults:return
	faults[reason]=true
	push_error(reason)

func rakes(g,site):
	# The two lower stiles and their rungs pass through the height of
	# the southern pump feed. Leave room for the fitter at the foot.
	for side:float in [-1.,1.]:
		var toe:=Yard.Kit.stile(1.764,Yard.LADDER_ANGLE,side)
		check(toe.x+Stop.WORKS[0][1].x-Yard.FEED_X>.381,"Pump feed blocks the bottom rung")
	var perimeters:=[]
	for m in site.rakes:
		var radius:=0.
		var low:=INF
		for p:Vector3 in m.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			radius=maxf(radius,Vector2(p.x,p.z).length())
			low=minf(low,p.y+m.position.y)
		check(low>-.058 and low<-.023,"The rake must dip below the water but stay clear of the bed")
		check(radius<3.876,"Shoe hits the basin wall")
		perimeters.append(radius)
		print("%s | sweep %.4f | bed clearance %.4f"%[m.name,radius,low+.058])
	check(site.rakes[0].position.distance_to(site.rakes[1].position)>perimeters[0]+perimeters[1],"Rakes intersect")
	var old:=[0.,0.]
	var turns:=[0.,0.]
	var opened:=[false,false]
	for tick in 60*95:
		g.rules.step(g)
		var t:=tick/60.
		site.advance(t)
		site.sync_local(g,t)
		for j in 2:
			var yaw:float=site.rakes[j].rotation.y
			if tick:turns[j]+=angle_difference(old[j],yaw)
			old[j]=yaw
			var gate:float=absf(site.gates[j].rotation.y)
			if gate>2.81:opened[j]=true
			check(gate<=.0001 or g.rules.bank==j,"Handle opened outside the flooded bank")
			var hub:Vector3=site.rakes[j].position
			for side:float in [-1.,1.]:
				var wheel:Vector3=site.rakes[j].transform*Vector3(3.54*side,-.15,.125)
				hub.y=wheel.y
				check(absf(wheel.distance_to(hub)-3.54)<.017,"Roller came off circular rail")
				check(absf(wheel.y-.105-.263)<.004,"Roller above rail")
	check(opened==[true,true] and turns[0]>TAU and turns[1]<-TAU,"Incomplete opposing sweeps")
	g.water=8
	site.sync_local(g,96.)
	check(site.red.visible and absf(site.fill.scale.y-.4)<.001,"Wrong intake level after loss")
	site.sync_local(g,97.)
	check(not site.red.visible,"Alarm did not reset")
	for slot in site._skids:
		var p:Vector2=slot[1].get_center()
		site.survey_foot(true,p)
		check(not slot[0].visible,"Preview standing on a spare screen")
		site.survey_foot(false,p)
		site._clear_stock([{"x":p.x,"z":p.y}])
		check(not slot[0].visible,"Footing standing on a spare screen")
		site._clear_stock([])
		check(slot[0].visible,"Vacated stock failed to return")

func outline(e:Dictionary)->PackedVector2Array:
	var result:=PackedVector2Array()
	var vehicle:Node3D
	if e.get("trial",""):
		vehicle=Trial.make(e.trial)
		var bed=vehicle.beds[0]
		var center:Vector3=bed.limits.get_center()
		center.y=bed.limits.position.y
		var axes:=Trial.FACE.scaled(Vector3.ONE*vehicle.unit)
		bed.transform=Transform3D(axes,-(axes*center))
	else:
		vehicle=Stock.new(Stock.duty(e))
		vehicle.scale.z=1.05
	for part:MeshInstance3D in vehicle.find_children("*","MeshInstance3D",true,false):
		if not part.visible:continue
		var pose:=part.transform
		var host:=part.get_parent()
		while host:
			pose=host.transform*pose
			host=host.get_parent()
		for q:Vector3 in pose*part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			result.append(Vector2(q.x,q.z))
	vehicle.free()
	return Geometry2D.convex_hull(result)

func traffic(g):
	var names:={}
	for wave in g.waves:
		for letter in wave.formation:
			if letter!=" " and letter not in names:names[letter]=true
	for letter in names:
		var e:Dictionary=g._make_enemy(g.convoy[letter],100,0)
		if g.airborne(e):continue
		var hull:=outline(e)
		check(hull.size()>3,"No hull for "+letter)
		var rail:=INF
		var face:=INF
		var gates:=INF
		for lane in 2:
			e.grade=lane
			var marks:Array=g.map.lengths(lane)
			var total:=ceili((marks.back()-marks.front())/.06)
			for offset:float in ([0.,g.map.shoulder] if e.type=="bike" else [0.]):
				e.weave=offset
				for index in total+1:
					e.distance=lerpf(marks.front(),marks.back(),index/float(total))
					g._position(e)
					poses+=1
					if e.x< -21. or (e.x> -15. and e.x<11.):continue
					var transform:=Transform2D(e.angle,Vector2(e.x,e.z))
					for q in transform*hull:
						if q.x>=13.826 and q.x<=17.84:
							rail=minf(rail,Yard.HALF_DECK-.0965-absf(q.y-.04))
						if q.x>=17.84:
							face=minf(face,q.distance_to(Stop.WORKS[0][1])-2.016)
						if q.x< -16.:
							var gap:=Vector2(absf(q.x+18.411)-.374,absf(absf(q.y)-5.89)-.409)
							gates=minf(gates,maxf(gap.x,gap.y))
		print("%s | bridge %.3f | tank %.3f | gates %.3f"%[e.get("name",e.type),rail,face,gates])
		check(rail>.08,e.get("name",e.type)+" bridge rail")
		check(face>.12,e.get("name",e.type)+" fill tank")
		check(gates>.12,e.get("name",e.type)+" spill gate")

	finished=true

func _initialize():
	var g=Gate.issue("beds")
	var site:=Yard.new(g.map)
	rakes(g,site)
	traffic(g)
	check(finished and poses>13100,"Survey aborted before the last truck")
	site.free()
	print("Filter beds sweep | %d poses | %d errors"%[poses,faults.size()])
	quit(int(not faults.is_empty()))
