extends SceneTree
## Compare the actual assembled shunter with its surveyed slot. All
## bodywork must fit around four round tyres in the original model space.
const L=preload("res://test/dry_road/road.gd").LENGTHS.breaker
const Game=preload("res://src/game.gd")
class Survey extends "res://test/dry_road/breaker.gd":
	var axles:=[]
	func wheel(center:Vector3,radius:float,width:float,side:float,rimcolor:Color,big_treads:=true):
		var first:=p.verts.size()
		super(center,radius,width,side,rimcolor,big_treads)
		axles.append([center,radius,width,first,p.verts.size()])

var failed:=false
var count:=0
func check(condition:bool,why:String):
	count+=1
	if not condition:
		failed=true
		push_error(why)

func _initialize():
	var car:=Survey.new()
	car.build()
	var vertices:=car.p.verts
	var bounds:=AABB(vertices[0],Vector3.ZERO)
	var sound:=vertices.size()%3==0
	for i in vertices.size():
		var v:=vertices[i]
		bounds=bounds.expand(v)
		if not v.is_finite() or not is_equal_approx(car.p.normals[i].length(),1.):sound=false
		if i%3==2 and (v-vertices[i-1]).cross(v-vertices[i-2]).length_squared()<1.e-16:sound=false
	check(sound,"Invalid triangle or normal")
	var dims:=bounds.size*(L/bounds.size.x)
	check(dims.z<.801 and dims.y<.475,"Stay inside the surveyed gate envelope")
	check(Game._gap(Game.CONVOY.r,Game.CONVOY.r)-L>.04,"Keep straight queue gap")
	check(bounds.size.x/bounds.size.y>3.5,"Long body measured against the roof")
	check(car.axles.size()==4,"Two axles, four tyres")
	check(car.REAR-car.FRONT>3.75,"Axle spread")
	check(car.REAR_R/car.FRONT_R<1.15,"No tractor rear wheel")
	for axle in car.axles:
		var center:Vector3=axle[0]
		var radius:float=axle[1]
		var width:float=axle[2]
		var foot:=INF
		var opening:=INF
		for i in vertices.size():
			var v:=vertices[i]
			if i>=axle[3] and i<axle[4]:
				foot=minf(foot,v.y)
			elif absf(v.z-center.z)<width*.445 and v.y>center.y+.25:
				# The upper shoulder of the tyre must fit under the guard.
				opening=minf(opening,Vector2(v.x-center.x,v.y-center.y).length()-radius)
		check(absf(foot-bounds.position.y)<.003,"Treads rest on one plane")
		check(2.*radius/bounds.size.y<.61,"Tyre dominates the roofline")
		check(opening>.018,"Tread under the guard at %s (%.3f m)"%[center,opening])
	print("Breaker ",dims," L/H/W, ",count," checks")
	quit(int(failed))
