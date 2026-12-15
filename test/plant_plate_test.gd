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
	# Exercise the actual gate position too. The same tiny glyph
	# vertices can round differently far from the centre of the map.
	for code:String in ["A1","R3","G2","P1","S4"]:
		var sheet:=Batch.new()
		Yard.plant_plate(sheet,Vector3(-5.14,0,-10.96)+Vector3(-.211,.611,1.064),code,Yard.PETROL)
		var valid:=true
		for i in range(0,sheet.verts.size(),3):
			var area:=(sheet.verts[i+1]-sheet.verts[i]).cross(sheet.verts[i+2]-sheet.verts[i])
			if not area.is_finite() or area.length_squared()<1e-15:valid=false
		check(valid,"Positive contact face on every translated stroke of "+code)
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
