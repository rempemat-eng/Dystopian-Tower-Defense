extends SceneTree
## Enamel ID plates are smaller than one person, fixed to the shell on
## two saddles. A floating icon or literal billboard fails the depth test.
const Yard=preload("res://src/yard_steel.gd")
const Batch=preload("res://src/fieldworks.gd")
var checks:=0
var failed:=0

func check(valid:bool,reason:String):
	checks+=1
	if not valid:
		push_error(reason)
		failed+=1

func _initialize():
	for title:String in ["06","P04","P02","07","G2","C3","K2","LK"]:
		for width:float in [.188,.23,.297,.41]:
			var body:=Batch.new()
			Yard.plant_plate(body,Vector3.ZERO,title,Yard.PETROL,width)
			var size:=AABB()
			for vertex in body.verts:size=size.expand(vertex)
			check(size.size.x<=.6 and size.size.y<=.18,"Crew-scale dimensions "+title)
			check(size.size.z>.044 and size.size.z<.05,"Back sheet, embossing and enamel "+title)
			check(body.verts.size()>300 and body.verts.size()==body.normals.size(),"Integral stamped mesh "+title)
	for radius:float in [.942,1.048,1.034,1.057]:
		var tank:=Batch.new()
		Yard.tank_plate(tank,Vector3.ZERO,radius,Yard.PETROL)
		var front:float=tank.verts[0].z
		for side:float in [-1.,1.]:
			var in_shell:=false
			var in_plate:=false
			for v in tank.verts.slice(0,24):
				if v.x*side<0:continue
				in_shell=in_shell or v.length()<radius
				in_plate=in_plate or v.z>radius+.031
			check(in_shell and in_plate,"Saddle links shell and back sheet")
		for v in tank.verts.slice(24):
			front=maxf(front,v.z)
		check(front>radius+.05 and front<radius+.09,"No large panel stands off the vessel")
	print("Enamel plates: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
