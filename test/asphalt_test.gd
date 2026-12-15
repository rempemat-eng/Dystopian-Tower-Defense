extends SceneTree
## Numerical close-up checks for seams on inclined paint, spalls, oil and tar.
const Asphalt = preload("res://src/asphalt.gd")
var failures:=0
var checks:=0

func _check(ok:bool,what:String):
	checks+=1
	if not ok:
		failures+=1
		push_error(what)

func _paint(end:Vector3):
	var b:=Asphalt.Batch.new()
	Asphalt.stripe(b,Vector3.ZERO,end,.093,Color.WHEAT)
	var again:=Asphalt.Batch.new()
	Asphalt.stripe(again,Vector3.ZERO,end,.093,Color.WHEAT)
	_check(b.verts==again.verts and b.colors==again.colors,"Wear stays fixed on replay")
	var seen:={}
	var slices:={}
	var coherent:=true
	var valid:=true
	var completed:=0
	var axis:=end.normalized()
	var normal:=axis.cross(Vector3.UP).normalized()
	for i in b.verts.size():
		var p:=b.verts[i]
		if seen.has(p):
			if not seen[p].is_equal_approx(b.colors[i]):coherent=false
			completed+=1
		seen[p]=b.colors[i]
		var t:=roundi(p.dot(axis)*100.)
		var offset:=normal.dot(p)
		# Fragments attached inside a stripe don't define the outside edge.
		if absf(offset)>.031:
			var key:=Vector2i(t,signi(signf(offset)))
			if slices.has(key) and absf(offset-slices[key])>.00001:coherent=false
			slices[key]=offset
		if b.normals[i].y<.92:valid=false
	_check(completed>130 and seen.size()>90 and slices.size()>90,"Long strip retains chipped edges and shared joins")
	_check(coherent,"Joined paint cuts share width and colour")
	_check(valid,"Only visible, correctly wound paint facets")

func _initialize():
	_paint(Vector3(12.11,.1,7.234))
	_paint(Vector3(-7.35,.92,-12.66))
	var wear:=Asphalt.new()
	wear.b=Asphalt.Batch.new()
	wear.rng.seed=1786
	wear._puddle(Vector3.ZERO,Vector3.RIGHT,Vector3.BACK*.62,Color.BLACK)
	var all_match:=true
	for i in 12:
		var at:=i*3
		if wear.b.colors[at]!=Color.BLACK or wear.b.colors[at+1]!=wear.b.colors[at-1]:all_match=false
	_check(all_match,"The centre and perimeter have no pie slices")
	wear.b=Asphalt.Batch.new()
	for flank:float in [-1.,1.]:
		wear._spall(Vector3.ZERO,Vector3.RIGHT*.056,Vector3.BACK*.029*flank,Color.SLATE_GRAY)
	var faces_up:=true
	var height:=0.
	for i in wear.b.verts.size():
		height=maxf(height,wear.b.verts[i].y)
		if wear.b.normals[i].y<=0.:faces_up=false
	_check(faces_up and height>.009 and height<.018,"Both shoulders have visible raised broken edges")
	wear.b=Asphalt.Batch.new()
	for i in 24:wear._crack(Vector3(i*3.,0,0),Vector3.RIGHT,Vector3.BACK)
	var clear:=true
	for n in wear.b.normals:
		if n.y<.999:clear=false
	_check(clear and wear.b.verts.size()>800,"Narrow sealant cuts never fold through their own corners")
	print("Asphalt: %d checks, %d failed"%[checks,failures])
	quit(1 if failures else 0)
