extends SceneTree
## Contact points and motion on the packed trial models. No driver consumes
## a random number or advances a clock of their own.
const Fleet=preload("res://src/trial_fleet.gd")
const POSTURES={"runner":1,"breaker":1,"picker":3,"auger":0,"bowser":2,"chief":0,"train":1}
const SIZE={"runner":1.2,"breaker":1.51,"picker":1.47,"auger":2.05,"bowser":2.05,"chief":1.8,"train":6.55}
var checks:=0
var misses:=0

func check(ok:bool,message:String):
	checks+=1
	if ok:return
	misses+=1
	push_error(message)

func _initialize():
	quit(1)
	for job in POSTURES:
		var drive:=Fleet.make(job)
		var data:Dictionary=Fleet._stock[job]
		check(is_equal_approx(data.bounds.size.x*drive.unit,SIZE[job]),"Road footprint changed on "+job)
		var crew:=0
		for bed in drive.beds:
			var before:={}
			var good:=true
			drive._wheels(bed,{"id":132},.19,.341,.116)
			for joint in bed.joints:
				if joint.kind=="look":
					crew+=1
					before[joint]=joint.transform
			for part:MeshInstance3D in bed.find_children("*","MeshInstance3D",false,false):
				var arrays:=part.mesh.surface_get_arrays(0)
				for n:Vector3 in arrays[Mesh.ARRAY_NORMAL]:
					if not n.is_finite() or absf(n.length()-1.)>.002:good=false
			check(good,"Face normals "+job)
			drive._wheels(bed,{"id":132},.19,1.186,.116)
			for joint:Fleet.Joint in before:
				var pose:=joint.transform
				check(not before[joint].is_equal_approx(pose),"Missing gaze "+job)
				check((pose*joint.pivot).distance_to(joint.pivot)<.00001,"Loose neck "+job)
				check(pose.basis.get_rotation_quaternion().get_angle()<.195,"Excess head turn "+job)
				before[joint]=pose
			drive._wheels(bed,{"id":132},.19,1.186,.116)
			for joint in before:
				check(before[joint].is_equal_approx(joint.transform),"Pause drift "+job)
		check(crew==POSTURES[job],"Visible crew count "+job)
		drive.free()
	check(Fleet.Drawbar.BOUNDS.is_equal_approx(Fleet._stock.train.bounds),"Drawbar changed")
	print("Cab fittings: ",checks," checks, ",misses," failed")
	quit(int(misses>0))
