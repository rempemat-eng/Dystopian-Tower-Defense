extends SceneTree
const Paint=preload("res://src/gate_paint.gd")
const Map=Paint.Map
const Cam=preload("res://src/surveyor.gd")
var checks:=0
var failures:=0
func check(value:bool,label:String):
	checks+=1
	if not value:
		push_error(label)
		failures+=1

func _initialize():
	var count:=0
	for stop in 4:
		var m:=Map.new(stop)
		for grade in (2 if m.merge>=0 else 1):
			count+=1
			var d:=Paint.entry(m,grade)
			var a:=Paint.at(m,grade,d)
			var b:=Paint.at(m,grade,d+.5)
			check(absf(absf(a.x)-24.)<.001 and absf(a.x)>absf(b.x),m.id+" inward traffic at the first gate")
			check(Paint.at(m,grade,m.lengths(grade).back()).is_equal_approx(m.DEPOT),m.id+" ends at the tank")
			for tilt in 3:
				var cam:=Cam.new()
				cam.tilt(tilt,true)
				cam.reset()
				var point:=Paint.project(m,grade,d)
				check(Paint.FIELD.has_point(point),m.id+" visible entry")
				check(Map.ground(point).distance_to(a)<.001,m.id+" snapped to the pavement")
				check(is_equal_approx(Paint.approach(m,grade),d),m.id+" name sits at the physical gate at Fit")
				cam.play_view(stop,true)
				if stop==3:
					var shown:=Paint.approach(m,grade)
					check(shown>d and shown<d+12.,"Gate tug uses the visible inlet, never the tank return")
					var anchor:=Paint.project(m,grade,shown)
					check(anchor.x>=57. and anchor.x<58. and anchor.y<210.,"Gate tug name clears the left clip at Play")
					cam.goto(m.DEPOT,3.)
					for tick in 12:cam.advance(.15)
					check(not is_finite(Paint.approach(m,grade)),"No false entrance label while inspecting the depot")
				cam.goto(a,Cam.PLAY_ZOOM)
				for tick in 12:cam.advance(.15)
				check(Rect2(0,42,1280,616).has_point(Paint.project(m,grade,d)),m.id+" accessible by pan")
				cam.reset()
		if stop==3:
			var deck:float=m.distances[preload("res://src/bank_span.gd").TOE+52]
			check(Paint.project(m,0,deck).y<Map.screen(Paint.at(m,0,deck)).y-24.,"Return marks sit on the deck")
	check(count==5,"All five incoming lanes")
	print("Gate paint: %d checks, %d failed"%[checks,failures])
	quit(int(failures!=0))
