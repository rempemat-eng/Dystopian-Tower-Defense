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
	var first:=stock.rolling("carrier")
	var second:=stock.rolling("carrier")
	for instance in [first,second]:
		verify(instance.has_node("BoardIron/WatchPlatform"),"Felt lookout survives reuse")
		verify(instance.has_node("BoardIron/StackHeat"),"Felt exhaust survives reuse")
	if not fails:
		verify(first.get_node("BoardIron/StackHeat").material_override!=second.get_node("BoardIron/StackHeat").material_override,"A queued carrier does not inherit another cab’s acceleration")
	first.free()
	second.free()
	var watched:=0
	var piped:=0
	for region in FLEET:
		for k in region:
			var truck:=stock.rolling(k)
			if k in ["bike","buggy","breaker"]:
				clear_arch(truck,k)
				var bed=truck.beds[0]
				var front:=0.
				var rear:=0.
				for j in bed.joints:
					if j.kind!="wheel":continue
					var radius:float=truck.unit*j.radius
					var hub:Vector3=bed.transform*j.pivot
					verify(absf(hub.y-radius)<.001,k+" tread meets the road")
					if j.steer:front=radius
					else:rear=radius
				verify(front>0. and rear>front,k+" unequal tyre radii")
				verify(truck.rake.basis.x.y>.04,k+" cab rises towards rear")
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
			Trim.ride(truck,pose,.14)
			verify(truck.get_meta("boost",0.)==0.,k+" cut flare immediately on stopping")
			Trim.ride(truck,pose,1.1)
			verify(truck.get_meta("boost",0.)<.01,k+" no boost in a queue")
			truck.free()
	verify(piped>=15 and watched>=6,"Check stacks and raised watches")
	print("Convoy motion ",piped," vents, ",watched," watches, ",checks," checks, ",fails," failed")
	quit(int(fails>0))

# Sweep each tyre through a full turn in the body frame. Three tracks sample
# the centre tread and both rounded shoulders. Keep the hub and brake disc
# out of the test, as these must meet the unsprung axle.
func clear_arch(truck,key:String):
	var bed=truck.beds[0]
	var iron:Node3D=bed.paint.get_node("BoardIron")
	for skin in [bed.paint,iron]:
		var outer:TriangleMesh=skin.mesh.generate_triangle_mesh()
		var inverse:Transform3D=bed.paint.transform.affine_inverse()
		if skin==iron:inverse=iron.transform.affine_inverse()*inverse
		for j in bed.joints:
			if j.kind!="wheel":continue
			var width:float=j.mesh.get_aabb().size.z
			if key=="bike" and j.steer:width=.122 # rim, not the protruding axle
			var lock:=.062 if key=="bike" else .238
			var angles:=[-lock,0.,lock] if j.steer else [0.]
			for yaw:float in angles:
				var orient:=Basis(Vector3.UP,yaw)
				for band:float in [-.4,.0,.4]:
					var hits:=0
					for n in 48:
						var delta:=Vector3(cos(TAU*n/48.),sin(TAU*n/48.),0.)*float(j.radius)
						var side:=Vector3.BACK*band*width
						var a:Vector3=inverse*(j.pivot+orient*(side+delta*.61))
						var b:Vector3=inverse*(j.pivot+orient*(side+delta*.975))
						if outer.intersect_segment(a,b) or outer.intersect_segment(b,a):
							hits+=1
					verify(hits==0,"%s %s wheel %s, band %.1f yaw %.3f meets metal at %d points" % [key,skin.name,j.pivot,band,yaw,hits])
