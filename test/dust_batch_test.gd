extends SceneTree
## Preserve the hand-painted polygon coverage and order when chalk trails
## grow, overlap, shrink and leave room for the next Tipper.
const Wind=preload("res://src/wind.gd")
var wind:=Wind.new()
var failed:=0
var checks:=0

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(label)

func area(start:int,length:int) -> float:
	var total:=0.
	for i in range(start,start+length,3):
		var a:=wind._points[wind._indices[i]]
		var b:=wind._points[wind._indices[i+1]]
		var c:=wind._points[wind._indices[i+2]]
		total+=absf((b-a).cross(c-a))*.5
	return total

func _initialize():
	for count:int in [1,17,17,3,12,1]:
		wind._prepare_deposits(count)
		for i in count:
			wind._cloud(i,Vector2(220+i*34,308),.5,1./(i+1))
		check(wind._indices.size()==465*count and wind._points.size()==255*count,"Eleven puffs and seventeen grit chips per deposit")
		var local:=true
		for i in wind._indices.size():
			if wind._indices[i]/255!=i/465:local=false
		check(local,"Each triangle stays inside its deposit")
		var offset:=(count-1)*465
		var stretch:=14.*14.*.8
		check(absf(area(offset,9)-1.7998*stretch)<.01 and absf(area(offset+9,15)-2.651*stretch)<.01,"Cast shadow and chalk body keep their area")
		check(absf(area(offset+24,9)-.48105*stretch)<.01 and area(offset+33,12)==8.,"Concave highlight and both grit chips stay intact")
		check(is_equal_approx(wind._colours[(count-1)*255].a,.19*.8/count),"Density weighting still applies to each puff")
	var opening:=wind._points.duplicate()
	wind._cloud(0,Vector2(220,308),1.,1.)
	check(wind._points!=opening and wind._colours[0].a<.06,"Deposit drifts and fades")
	wind._cloud(0,Vector2(220,308),.5,1.)
	check(wind._points==opening,"Same clock restores the exact contour")
	wind.free()
	print("Chalk batch: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
