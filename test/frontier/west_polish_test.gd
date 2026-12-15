extends SceneTree
## Exercise the service lanes separately from the public convoy and
## verify that the new southern basin never displaces a legal mill post.
const Mill=preload("res://test/frontier/mill/scenery.gd")
const Register=preload("res://test/frontier/mill/register.gd")
const Plant=preload("res://test/frontier/west_plant.gd")
var checks:=0
var failures:=0

func check(ok:bool,detail:String):
	checks+=1
	if not ok:
		push_error(detail)
		failures+=1

func _initialize():
	var g:=Register.make()
	var map=g.map
	var start:Vector2=Mill.DRAY_DRIVE.front()
	check(start.distance_to(Register.SHOPS[0][1]+Vector2.DOWN*Register.SHOPS[0][2].y)<.04,"Dray drive meets the loading door")
	check(map.distance_to_road(Mill.DRAY_DRIVE.back())<.41,"Dray drive enters the return")
	for lane in [Mill.YARD_FEED,Mill.HEAD_DRIVE]:
		check(map.distance_to_road(lane[0])<.41,"Service track meets asphalt")
	var distance:=INF
	for i in range(1,Mill.DRAY_DRIVE.size()):
		for row in [Register.SHOPS[7],Register.SHOPS[10]]:
			for j in 23:
				var point:Vector2=Mill.DRAY_DRIVE[i-1].lerp(Mill.DRAY_DRIVE[i],j/22.)
				var local:Vector2=(point-row[1]).abs()
				var room:=local.length()-1.27 if row[0]=="wash" else (local-Vector2(2.796,.782)).max(Vector2.ZERO).length()
				distance=minf(distance,room)
	check(distance>.775,"Loaded turn clear of tank and stock, gap %.3f"%distance)
	var court:=Mill.B.new()
	Plant.wash_return(court)
	var nearest:=INF
	for v in court.verts:
		nearest=minf(nearest,v.z-map.bounds.end.y)
	check(nearest>.775,"Service bridge and return stay south of crew line")
	for site in Register.SITES:
		check(map.buildable(site),"Absorbed suggested crew position at %s"%site)
	print("Western loading yards: %d checks, %d failed"%[checks,failures])
	quit(int(failures>0))
