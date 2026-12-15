extends SceneTree
## Pure event curves plus a live campaign impact, spill and tow.
const Board=preload("res://src/line_rigs.gd")
const Game=Board.Game
const Truck=Board.Vehicle
const Chip=preload("res://src/road_debris.gd")
var checks:=0
var failed:=0

func check(value:bool,why:String):
	checks+=1
	if not value:
		failed+=1
		push_error(why)

func _initialize():
	call_deferred("run")

func pieces():
	var seed:=Chip.seed_for(3.76,-2.89)
	for height:float in [.23,.41,.67,2.24]:
		for plate in [false,true]:
			for index in 7:
				var times:=Chip.flight(height,index,plate)
				var first:=times.x/Chip.LIFE
				var last:=times.y/Chip.LIFE
				check(0.<first and first<last and last<1.,"Both contacts settle inside the slot")
				var initial:=Chip.pose(seed,index,0.,height,plate,times)
				var land:=Chip.pose(seed,index,first,height,plate,times)
				var skip:=Chip.pose(seed,index,(first+last)*.5,height,plate,times)
				var settle:=Chip.pose(seed,index,last,height,plate,times)
				var rest:=Chip.pose(seed,index,1.,height,plate,times)
				check(Vector3(initial.x,initial.y,initial.z).is_equal_approx(Vector3.UP*height),"Origin, including glider support")
				check(land.y<.00001 and settle.y<.00001 and skip.y>0.,"Two contacts with the same support")
				check(skip.y<.22 and rest.y==0.,"Damped and on ground")
				var drift:=Vector2(rest.x-settle.x,rest.z-settle.z)
				check(drift.length()<.12 and drift.dot(Vector2(land.x,land.z))>0.,"No reversal during the slide")
				var p:=Vector2(3.76,-2.89)
				var travel:=Vector2(skip.x,skip.z)
				for zoom:float in [1.,1.65,3.]:
					Game.Map.magnification=zoom
					Game.Map.translation=Vector2(38.,-66.)*zoom
					var stage:=Game.Map.screen(p)+travel*Game.Map.pixels()
					check(Game.Map.ground(stage).distance_to(p+travel)<.0001,"Fragment remains at same station while panning")
	Game.Map.magnification=1.
	Game.Map.translation=Vector2.ZERO

func action():
	var g:=Game.new()
	var board:=Board.new()
	root.add_child(board)
	var road:=g.map.road.rfind(Vector2.ZERO)
	check(road>0,"Return grade")
	var cab:=g._make_enemy(g.convoy.h,500)
	cab.distance=g.map.distances[road]
	g._position(cab)
	board.sync(g,0.)
	board.sync(g,.2)
	var rig:Board.Delivery=board.instances[cab.id]
	var van:=rig.van
	var cue:={"kind":"shot","type":"sight","tower_id":1,"target_id":cab.id,"x":cab.x,"z":cab.z-4.,"tx":cab.x,"tz":cab.z}
	board.animate(cue,.25)
	cab.hp-=51
	board.sync(g,.25)
	var target:Vector3=van.bed.enamel.get_shader_parameter("hit_plane")
	var spring:=van.check_load(.046,1.)
	var echo:=van.check_load(.196,1.)
	check(absf(target.y)>.05 and absf(spring.x)>.033 and target.y*spring.x>0.,"Hit selects struck side")
	check(spring.x*echo.x<0. and absf(echo.x)<absf(spring.x),"Weight returns once")
	check(van.check_load(.376,1.)==Vector3.ZERO,"Impact doesn't keep rocking")
	check(van.bed.strike>.94,"Fresh hit")
	var wheel=van.parts("wheel")[0]
	var seated:Transform3D=wheel.transform
	board.sync(g,.29)
	check(wheel.transform.is_equal_approx(seated),"Wheel stays on road through weight transfer")
	var pose:=van.bed.paint.transform
	board.sync(g,.29)
	check(van.bed.paint.transform.is_equal_approx(pose),"Paused suspension")
	cue.z=cab.z+4.
	board.animate(cue,.36)
	cab.hp-=8
	board.sync(g,.36)
	var opposite:Vector3=van.bed.enamel.get_shader_parameter("hit_plane")
	check(target.y*opposite.y<0. and van.bed.strike<.5,"Other side responds to a lighter tap")
	board.sync(g,.8)
	check(van.bed.strike==0.,"Impact has expired")
	cab.hp-=3
	board.sync(g,.94)
	check(van.transfer_axis==Vector2.ZERO,"Indirect damage cannot replay an old direction")
	g._kill(cab)
	var w:Dictionary=g.wrecks[0]
	var serial:int=(1<<32)+cab.id
	var loose:Board.Delivery
	check(Truck.rock(.253)>1. and Truck.rock(.367)<1. and Truck.rock(.468)>1. and Truck.rock(.621)==1.,"Tip, rock and settle")
	for tick in 45:
		board.sync(g,1.+tick/60.)
		loose=board.instances[serial]
		var bed:=loose.van.bed
		var floor_y:=INF
		for yz in bed.profile:
			var p:Vector3=bed.transform*Vector3(loose.van.center.x,yz.x,yz.y)
			floor_y=minf(floor_y,p.y)
		check(absf(floor_y)<.0001,"Hull grounded at step "+str(tick))
	check(loose.van.bed.paint.mesh==van.bed.paint.mesh,"Wreck keeps donor body")
	var wheel_at_rest:Transform3D=loose.van.parts("wheel")[0].transform
	w.weave=.74
	w.distance+=2.
	w.hooked=true
	board.sync(g,2.)
	check(loose.van.parts("wheel")[0].transform.is_equal_approx(wheel_at_rest),"Tow cannot restart a loose wheel")
	var returned:=Truck.new("hauler")
	returned.fallen(w,.15,true,2)
	check(loose.van.bed.transform.is_equal_approx(returned.bed.transform),"Restore under tow skips roll")
	returned.free()
	board.queue_free()
	await process_frame

func run():
	var picker:=Truck.new("scrapper")
	var runner:=Truck.new("bike")
	for x in [-.148,.0,.148]:
		for z in [-.094,.0,.094]:
			for y in [-.046,.0,.012]:
				var pose:=Truck.travel_stop("scrapper",Vector3(x,y,z),picker.unit)
				var drop:=1.48*absf(pose.x)+3.34*absf(pose.z)
				check(drop<=.027001+pose.y/picker.unit,"Picker tray stays off both rear tyres")
				var lean:=Truck.travel_stop("bike",Vector3(x*2.,y,z),runner.unit)
				var sag:=.26*absf(lean.x)+1.29*absf(lean.z)
				check(sag<=.113001+lean.y/runner.unit,"Runner battery clears the tread")
	picker.free()
	runner.free()
	pieces()
	await action()
	print("Load motion: ",checks," checks, ",failed," failed")
	quit(int(failed>0))
