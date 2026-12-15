extends SceneTree
## Tipper flour uses one feathered ink mask. Its crossed eye reserves the
## switch house number at the same position as the inclined metal plate.
const Wind=preload("res://src/wind.gd")
const Map=preload("res://src/map.gd")
var wind:=Wind.new()
var failed:=0
var checks:=0

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(label)

func _initialize():
	var ink:=Wind.dust_ink()
	var clear:=true
	var smooth:=true
	for k in range(2,125):
		for p in [Vector2i(k,2),Vector2i(k,124),Vector2i(2,k),Vector2i(124,k)]:
			if ink.get_pixelv(p).a!=0.:clear=false
		if absf(ink.get_pixel(k,64).a-ink.get_pixel(k-1,64).a)>.07:smooth=false
	check(clear and smooth and ink.get_pixel(64,64).a>.7,"Feather reaches zero on all four sides")
	check(ink.get_pixel(126,126)==Color.WHITE,"Grit remains crisp")
	var n:=Wind.STRIDE
	for count:int in [1,17,17,3,12,1]:
		wind._prepare_deposits(count)
		for i in count:wind._cloud(i,Vector2(220+i*34,308),.5,1./(i+1))
		check(n==112 and wind._indices.size()==168*count and wind._points.size()==n*count,"Eleven motes and seventeen grit chips per deposit")
		var local:=true
		for i in wind._indices.size():
			if wind._indices[i]/n!=i/168:local=false
		check(local,"Each triangle stays inside its deposit")
		var start:=(count-1)*n
		check(wind._uvs[start]!=wind._uvs[start+2] and wind._uvs[start+44]==wind._uvs[start+46],"Only grit samples a solid colour")
		check(is_equal_approx(wind._colours[start].a,.30/count),"Overlaps share density")
	var opening:=wind._points.duplicate()
	wind._cloud(0,Vector2(220,308),1.,1.)
	check(wind._points!=opening and wind._colours[0].a==0.,"Deposit drifts and fades fully")
	wind._cloud(0,Vector2(220,308),.5,1.)
	check(wind._points==opening,"Same clock restores the exact contour")
	for a in Map.TILTS:
		Map.pitch=a
		for z in [1.,1.65,3.]:
			Map.magnification=z
			Map.translation=Vector2.ZERO
			Map.translation=Vector2(640.,427.)-Wind.service_plate().get_center()
			wind._lettering=Wind.service_plate()
			wind._screen[0]=wind._lettering.get_center()-Wind.ANCHORS[0]
			var eye:=wind._pin(0)
			check(eye.is_finite() and not wind._lettering.intersects(Rect2(eye-Vector2(14,14),Vector2(28,28))),"Visibility cue leaves LK 02 open")
	Map.pitch=Map.PITCH
	Map.magnification=1.
	Map.translation=Vector2.ZERO
	wind.free()
	print("Chalk batch: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
