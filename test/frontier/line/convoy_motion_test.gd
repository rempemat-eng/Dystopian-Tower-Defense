extends SceneTree
const Stock=preload("res://src/regional/line/portrait_stock.gd")
const Trim=preload("res://src/haul_trim.gd")
const FLEET=preload("res://test/frontier/line/roster_proof.gd").FLEET
var checks:=0
var fails:=0

func verify(value:bool,label:String):
	checks+=1
	if not value:
		push_error(label)
		fails+=1

func _initialize():
	var stock:=Stock.new()
	var watched:=0
	var piped:=0
	for region in FLEET:
		for k in region:
			var truck:=stock.rolling(k)
			var pose:={"distance":0.,"id":1,"hp":100,"max_hp":100,"velocity":0.}
			Trim.ride(truck,pose,0.)
			var fittings:Array=truck.get_meta("road_motion")
			for item in fittings:
				if item.name=="StackHeat":
					piped+=1
					verify(item.material_override.get_shader_parameter("engine").y==0.,k+" cold start")
				else:watched+=1
			pose.distance=.33
			pose.hp=57
			Trim.ride(truck,pose,.1)
			for item in fittings:
				if item.name=="StackHeat":
					var gas:Vector3=item.material_override.get_shader_parameter("engine")
					verify(gas.y>.97 and is_equal_approx(gas.z,.43),k+" acceleration and smoke")
				else:
					var p:Vector3=item.get_meta("hinge")
					verify((item.transform*p).distance_to(p)<.0001,k+" stays seated")
				var frozen:Transform3D=item.transform
				Trim.ride(truck,pose,.1)
				verify(frozen==item.transform,k+" pause is stationary")
			Trim.ride(truck,pose,1.1)
			verify(truck.get_meta("boost",0.)<.01,k+" no boost in a queue")
			truck.free()
	verify(piped>=15 and watched>=6,"Check stacks and raised watches")
	print("Convoy motion ",piped," vents, ",watched," watches, ",checks," checks, ",fails," failed")
	quit(int(fails>0))
