extends SceneTree
## Study-only motion survey. Emit the same rigid triangles and local transforms
## as test/survey/people.gd for test/survey/crossings.cpp in operator mode.
const Model=preload("res://tools/crews/standpipe_study.gd")
const Fits=preload("res://src/field_refits.gd")
const BEARINGS:=72
const STROKES:=12
var failed:=0
var pairs:=0
var worst:=0.
var reach:=0.
var stream:FileAccess

func _initialize():call_deferred("run")

func run():
	var args:=OS.get_cmdline_user_args()
	if args.size()!=1:quit(2);return
	stream=FileAccess.open(args[0],FileAccess.WRITE)
	if not stream:quit(2);return
	for stage in [1,2,3,6]:
		for branch in ([-1] if stage<6 else [0,1]):
			var post:=Model.propose(root,Fits.RIG[stage],stage,branch)
			sample(post,Fits.tag(stage,branch))
			post.free()
	stream.store_32(0)
	stream.close()
	print("Grips %d, maximum separation %.8f, control travel %.4f"%[pairs,worst,reach])
	if pairs!=2*5*BEARINGS*STROKES or worst>.0001 or reach<.04:failed+=1
	print("Standpipe sweep: %d poses, %d failed"%[5*BEARINGS*STROKES,failed])
	quit(int(failed!=0))

func sample(post:Node3D,tag:String):
	var hands=post.get_node("Watch")
	var swivel:MeshInstance3D=post.get_node("Pattern/Swivel")
	var parts:=post.find_children("*","MeshInstance3D",true,false)
	var bottom:=INF
	var top:=-INF
	stream.store_pascal_string("standpipe/"+tag)
	stream.store_32(parts.size())
	stream.store_32(BEARINGS*STROKES)
	var local:=post.global_transform.affine_inverse()
	for part:MeshInstance3D in parts:
		var label:=str(part.get_meta("component",part.name))
		# The moving head counts as a separate body, so it is tested against
		# the complete base as well as both levers and the worker.
		var owner:=2 if part==swivel else 0
		var verts:=part.mesh.get_faces()
		if hands.worker.is_ancestor_of(part):
			owner=-1 if label in ["Lever","CrankStand"] else 1
			if owner==1:
				var tr:=local*part.global_transform
				for v:Vector3 in verts:
					var h:float=(tr*v).y
					bottom=minf(bottom,h)
					top=maxf(top,h)
		stream.store_pascal_string(label)
		stream.store_32(owner)
		stream.store_32(verts.size()/3)
		stream.store_buffer(verts.to_byte_array())
	# Height to crown of upper casting, excluding angled barrel and fittings.
	var height:=Model.HUB+Model.TRUNNION
	var ratio:=height/(top-bottom)
	print(tag," operator ",snappedf(top-bottom,.0001)," column ",height," ratio ",snappedf(ratio,.001))
	if ratio<1.43 or ratio>1.57:failed+=1
	var rest:=hands.wrists[1][3].global_position as Vector3
	for bearing in BEARINGS:
		var yaw:=TAU*bearing/BEARINGS
		for step in STROKES:
			var t:=float(step)/(STROKES-1)
			Model.turn(post,yaw,t,t+bearing)
			var direction:=Vector3(cos(yaw),0,-sin(yaw))
			if not swivel.basis.x.is_equal_approx(direction):failed+=1
			for arm in hands.wrists:
				var palm:Vector3=arm[3].global_position
				for part in [arm[2],arm[5]]:
					var grip:Vector3=part.global_transform*Vector3.RIGHT
					worst=maxf(worst,grip.distance_to(palm))
				pairs+=1
			reach=maxf(reach,rest.distance_to(hands.wrists[1][3].global_position))
			for part in parts:
				var tr:Transform3D=local*part.global_transform
				stream.store_32(int(part.is_visible_in_tree()))
				stream.store_buffer(PackedVector3Array([tr.basis.x,tr.basis.y,tr.basis.z,tr.origin]).to_byte_array())
