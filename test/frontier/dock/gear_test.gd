extends SceneTree
## Use the packed figures and the moving deck. Check the installed
## poses as a loaded crossing changes into a bare, unguarded truck.
const Layout=preload("res://test/frontier/dock/definition.gd")
const Berth=preload("res://test/frontier/dock/scenery.gd")
const F=preload("res://test/frontier/dock/rules.gd")
const Map=preload("res://src/map.gd")
var checks:=0
var failures:=0
func check(ok:bool,what:String):
	checks+=1
	if not ok:
		failures+=1
		push_error(what)

func markings(g,pier):
	var prior:=Map.pitch
	for i in Berth.REAR_PLOTS:
		var at:Vector2=Layout.PLOTS[i]
		var face:Vector3=Vector3(at.x,0.,at.y)+Berth.REAR_PLOTS[i]
		if i==1:check(face.x+.395<at.x-.77,"Plate 02 clears the Checkweigher dial and platform")
		for side:float in [-1.,1.]:
			var edge:=Vector2(face.x+.397*side,face.z-.119)
			check(g.map.distance_to_road(edge)>1.38,"Kerb behind pad %d clear of the quay"%(i+1))
		for tilt in Map.TILTS:
			Map.pitch=tilt
			for zoom in [1.,Map.PLAY_ZOOM,3.]:
				var rail:=Map.projected_foot(Vector3(at.x,2.107,.812) if i==1 else Vector3(at.x,2.01,.786),zoom)
				var edge:=Map.projected_foot(face-Berth.RAKE,zoom)
				if i!=3:check(edge.y<rail.y,"Number reads over the rail from every inspection angle")
				for click in [face,face-Berth.RAKE,face+Berth.RAKE]:
					var pick:Vector2=pier.plate_at(Map.projected_foot(click,zoom),zoom)
					check(g.rules.snap(g.map,pick)==at,"Click the number for the matching footing")
				check(pier.plate_at(at,zoom)==at,"Original pad still picks the same site")
	Map.pitch=prior
	var rough:=0.
	for value:float in [-1.29,-1.07,1.07,1.29]:
		for i in 1200:
			rough=maxf(rough,absf(pier.verge(i*.1,value)-pier.verge((i+1)*.1,value)))
	check(rough<.015,"No abrupt teeth in the verge")

func examples():
	var g:=Layout.make()
	var pier:=Berth.new(g.map)
	markings(g,pier)
	pier.sync_local(g,0.)
	check(pier.fuel.scale.y==1. and not pier.alarm.visible,"Ready fuel gauge")
	check(is_equal_approx(pier.lift.position.y,F.RISE),"Upper deck")
	for branch in 2:
		var post:=Layout.make()
		post.scrap=850
		check(post.build(Layout.PLOTS[1],"scale"),"Purchase")
		var t:Dictionary=post.towers.back()
		for step in 3:
			if step:check(post.upgrade(t.id,branch),"Refit")
			t.stroke=.21
			pier.sync_local(post,0.)
			var frame:Berth.Actor=pier.hardware[-t.id]
			var tag:="scale1" if step==0 else "scale%d%d"%[step+1,branch]
			check(frame.key==tag,"Matching frame "+tag)
			check(frame.bed.limits.size.x*frame.unit<1.53 and frame.bed.limits.size.z*frame.unit<1.38,"Base on pad")
			var n:=0
			for j in frame.bed.joints:
				if j.kind in ["needle","beam"] and not j.basis.is_equal_approx(Basis.IDENTITY):n+=1
			check(n==1+int(step==2),"Working needle and late beam")
		post.sell(t.id)
		pier.sync_local(post,0.)
		check(not pier.hardware,"Retire sold crew")
	for letter in ["w","l"]:
		var e:Dictionary=g._make_enemy(g.convoy[letter],512,0)
		e.distance=g.rules.MID
		g.rules.occupant=e.id
		for fraction:float in [0.,.25,.5,.75,1.]:
			g.rules.fraction=fraction
			e.warning=1. if letter=="w" and fraction==.5 else 0.
			e.armor=12 if letter=="w" and fraction==1. else 0
			if letter=="l" and fraction>=.5:e.secured=false
			g._position(e)
			pier.set_quality(roundi(fraction*2))
			pier.sync_local(g,.43)
			var body:Berth.Actor=pier.hardware[e.id]
			check(is_equal_approx(body.position.y-pier.lift.position.y,.041),"Wheels on moving sill")
			check(is_equal_approx(body.position.x,pier.lift.position.x) and is_equal_approx(body.position.z,pier.lift.position.z),"Aligned to hoist")
			check(body.bed.limits.size.z*body.unit<1.64,"Moving guard clearance")
			check(absf(body.bed.limits.size.x*body.unit-e.length)<.001 and e.length<4.75,"Inside each lip")
			check(body.bed.low==(roundi(fraction*2)==0),"Low detail")
			var plates:=0
			var wheels:=0
			for j in body.bed.joints:
				if j.kind=="guard":check(j.visible==e.secured,"Slings stripped")
				if j.kind=="plate" and j.visible:plates+=1
				if j.kind=="wheel" and not j.basis.is_equal_approx(Basis.IDENTITY):wheels+=1
			check(plates==e.armor,"Visible workshop plates")
			check(wheels==(8 if letter=="w" else 4),"All wheels turn")
		g.enemies.clear()
		g.rules.occupant=-1
		pier.sync_local(g,1.)
		check(not pier.hardware,"No old vehicles")
	g.water=9
	pier.sync_local(g,3.)
	check(pier.alarm.visible and is_equal_approx(pier.fuel.scale.y,.45),"Nine units on gauge")
	pier.sync_local(g,4.)
	check(not pier.alarm.visible,"Lamp resets")
	pier.free()

func _initialize():
	examples()
	print("Dock fittings: %d checks, %d failed"%[checks,failures])
	quit(1 if failures else 0)
