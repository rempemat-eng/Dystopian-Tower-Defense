extends SceneTree
const Mill=preload("res://src/regional/mill/stock.gd")
const Thaw=preload("res://src/regional/thaw/stock.gd")
const Kit=preload("res://src/regional/return/mill_kit.gd")
var failed:=0
var checks:=0
func verify(ok:bool,what:String):
	checks+=1
	if not ok:
		push_error(what)
		failed+=1

func _initialize():
	for key in ["dray","press","carrier"]:
		var rig:Node3D=Kit.model(key,1,-1) if key=="carrier" else Mill.convoy(key,0)
		var pairs:=0
		var singles:=0
		for child in rig.get_children():
			if not child.has_meta("wheel"):continue
			if absf(child.position.z)<.001:singles+=1
			else:pairs+=1
		verify([singles,pairs]=={"dray":[1,2],"press":[1,4],"carrier":[0,6]}[key],key+" contact layout")
		if key=="press":verify(rig.has_node("Compactor"),"Rolling compactor")
		rig.free()
	var rig:=Thaw.vehicle(false,2)
	var count:=0
	for belt in rig.get_children():
		if not belt is Thaw.Crawler:continue
		count+=1
		var m:MultiMesh=belt.multimesh
		verify(m.instance_count==26,"Complete tread")
		var start:=Thaw.Crawler.link(0,0.)
		var contact:=Thaw.Crawler.link(13,0.)
		belt.roll(.1)
		verify(absf(Thaw.Crawler.link(13,.1).origin.x-contact.origin.x+.1)<.001,"No slip at contact")
		belt.roll(Thaw.Crawler.LOOP)
		verify(Thaw.Crawler.link(0,Thaw.Crawler.LOOP).is_equal_approx(start),"No snap across return")
	verify(count==2,"A crawler on each side")
	rig.free()
	print("Haul Board profiles: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
