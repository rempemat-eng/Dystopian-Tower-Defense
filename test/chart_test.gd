extends SceneTree
## Read the actual vertex colours sent to CanvasItem, even without a GPU.
const Route=preload("res://src/route.gd")
const Profile=preload("res://src/profile.gd")
const FONT=preload("res://art/fonts/barlow-condensed.ttf")

class SkySampler:
	var shades:={}
	var corners:={}
	var continuous:=true
	var area:=0.
	func draw_polygon(points,colors):
		for i in points.size():
			var at:Vector2=points[i]
			if corners.has(at) and not corners[at].is_equal_approx(colors[i]): continuous=false
			corners[at]=colors[i]
		var start:Vector2=points[0]
		var end:Vector2=points[2]
		area+=Rect2(start,end-start).get_area()
		if end.y!=74: return
		for i in Route.JOINTS.size():
			var x:float=Route.JOINTS[i].x
			if x>=start.x and x<end.x:
				shades[i]=colors[3].lerp(colors[2],inverse_lerp(start.x,end.x,x))

var checks:=0
var failed:=0

func check(ok:bool,why:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(why)

func _initialize():
	quit(1)
	var route:=Route.new()
	var sky:=SkySampler.new()
	route.h=sky
	route._sky()
	route.h=null
	check(sky.continuous,"Adjoining strips share light at each corner")
	check(is_equal_approx(sky.area,1280.*594.),"The panorama includes bleed for every UI scale")
	check(sky.shades.size()==4,"Each pipeline joint has a painted sky")
	if sky.shades.size()==4:
		var ochre:Color=sky.shades[0]
		var dusk:Color=sky.shades[1]
		var dawn:Color=sky.shades[2]
		var squall:Color=sky.shades[3]
		check(ochre.r>ochre.g and ochre.g>ochre.b,"Pass keeps its warm ochre light")
		check(dusk.b>2*dusk.r and dusk.b>dusk.g,"Kilns glow against blue hour")
		check(dawn.r>dawn.b and dawn.b>dawn.g and dawn.r>.9,"Pink dawn over the salt flats")
		check(squall.r<squall.g and squall.g<squall.b and squall.b<.5,"Cool muted light on the coast")
	var profile:=Profile.new("")
	var blank:=profile.best_for(0)
	check(Route._best_water(blank)=="NO CLEAR" and Route._hardest(blank)=="","No implied clear for a fresh run")
	profile._load_progress({"records":[[{},{"wins":2,"best_water":18,"stars":3},{"wins":1,"best_water":12,"stars":2}]]},Profile.LEGACY_STOPS)
	var best:=profile.best_for(0)
	check(Route._best_water(best)=="BEST WATER   18","Site plate reports the highest water separately")
	check(Route._hardest(best).ends_with("DROUGHT"),"Difficulty shows the hardest clear")
	for i in Route.MODES.size():
		best.mode=i
		check(FONT.get_string_size(Route._hardest(best),HORIZONTAL_ALIGNMENT_LEFT,-1,16).x<=300,"Difficulty summary fits at 115%")
	check(FONT.get_string_size(Route._best_water(best),HORIZONTAL_ALIGNMENT_LEFT,-1,15).x<=126,"Water stamp fits its plate")
	print("Chart: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
