extends "res://src/regional/site.gd"
const B=preload("res://src/fieldworks.gd")
const Y:=Vector3.UP
const X:=Vector3.RIGHT
const Z:=Vector3.BACK
func light(sun,camera):
	sun.position=Vector3(-14.,8.,6.)
	sun.light_color=Color("ffc996")
	sun.light_energy=.92
	camera.environment.ambient_light_color=Color("a4b4d1")
	camera.environment.ambient_light_energy=.53
func stock_pin()->Vector3:return Vector3(.04,2.8,1.78)
func build_site(m):
	var b:=B.new()
	b.box(-Y*.146,Vector3(92.,.18,63.),Color("695c58"))
	for site in m.SCENERY:
		var at:=Vector3(site[1].x,0.,site[1].y)
		if site[0]=="gravity":b.pipe(at,at+Y*2.85,2.27,Color("47645e"),30)
		else:b.box(at+Y*.54,Vector3(site[2].x*2.,1.13,site[2].y*2.),Color("675653"))
	fixed_surface.add_child(b.finish("Taps"))
