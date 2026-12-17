extends SceneTree
## Keep the motion tied to combat time, even on an elevated or reversed lane.
const Kit=preload("res://src/spell_fx.gd")
const Trail=preload("res://src/drill_trail.gd")
var count:=0
var failed:=0
func check(ok:bool,label:String):
	count+=1
	if not ok:
		failed+=1
		push_error(label)

func _initialize():
	for bearing in [0.,1.2,PI,-2.5]:
		var a:={"x":4.1,"z":-2.3,"angle":bearing,"height":1.75,"duration":1.2,"time":1.2}
		var road:=Kit._seat(a)
		var launch:=Kit.flight(a)
		var side:=Vector3(-sin(bearing),0.,cos(bearing))
		check((launch.origin-road).dot(side)>1.2,"Packet leaves the verge")
		a.time-=Kit.THROW*.5
		check(Kit.flight(a).origin.y>launch.origin.y+.7,"Clear lob before contact")
		var ignition:=Kit.fuse(a)
		a.time=.02
		check(Kit.flight(a).origin.is_equal_approx(road),"Bundle lands on the selected deck")
		check(Kit.fuse(a).length()<ignition.length()*.3,"Fuse shrinks towards the detonator")
		a.duration=5.
		a.time=5.
		a.strength=16.
		a.maximum=16.
		check(absf((Kit.haul(a).origin-road).dot(side))>1.25,"Blockade begins off the road")
		a.time-=Kit.DRAG
		var seated:=Kit.haul(a)
		check(seated.origin.is_equal_approx(road),"Intact chassis stops across the selected lane")
		check(Kit.haul(a).is_equal_approx(seated),"Pausing holds the chassis still")
		a.strength=1.
		check(Kit.haul(a).basis.y.length()<seated.basis.y.length(),"Impact collapses a damaged chassis")
	var d:={"burrowed":true,"dig_time":2.,"distance":5.,"dig_end":10.}
	check(Trail.depth(d,0.,.1,false)==0.,"The cutter starts on the surface")
	check(Trail.forecast(d)==10.,"Predict the exit")
	d.dig_time=.4
	d.distance=6.
	check(Trail.forecast(d)==7.,"A stopped drill has less road left at the timeout")
	check(Trail.depth(d,0.,0.,true)==1.,"Camera joins recover the buried pose")
	d.burrowed=false
	check(Trail.depth(d,1.,.05,false)>0.,"Cutter resurfaces over several frames")
	var trail:=Trail.new()
	var site:={"map":preload("res://src/map.gd").new(1),"enemies":[]}
	trail.runs[1]={"grade":0,"start":4.,"tip":7.,"at":1.,"height":0.}
	trail.sync(site,1.1,false)
	check(trail.visible and trail.mesh.get_surface_count()==1,"Raised asphalt uses one batch")
	var peak:=trail.mesh.get_aabb().end.y
	trail.sync(site,2.6,false)
	var middle:=trail.mesh.get_aabb().end.y
	check(trail.visible and middle<peak and middle>.09,"Loose slabs settle over several seconds")
	trail.sync(site,2.6,false)
	check(is_equal_approx(trail.mesh.get_aabb().end.y,middle),"Paused slabs stay in place")
	trail.sync(site,1.+Trail.SETTLE-.001,false)
	check(not trail.visible and not trail.mesh.get_surface_count(),"Hide fully settled plates before expiring their run")
	trail.sync(site,1.+Trail.SETTLE,false)
	check(trail.runs.is_empty(),"Forget the last furrow")
	trail.free()
	print("Road motion: %d checks, %d failed"%[count,failed])
	quit(int(failed>0))
