extends "res://test/frontier/line/crew_fire_test.gd"
## Release payloads at each paid fitting, including the working cable
## rather than only its bench drawing. Never rewrite gameplay positions.
const Effects=preload("res://src/fx.gd")
const Depot=preload("res://src/depots.gd")
const Map=preload("res://src/map.gd")
const Pool=preload("res://src/effect_pool.gd")
const Rope=preload("res://src/haul_lines.gd")
const Nest=preload("res://src/regional/line/watch_model.gd")
var surveyed:={}

class Winches extends RefCounted:
	var sun:=DirectionalLight3D.new()
	var instances:={}
	var lead:Vector3
	func travelling_eye(_id:int)->Vector3:return lead
	func working_tip(_fx:Dictionary)->Vector3:return lead

func _initialize():
	fleet=Game.CONVOY.duplicate(true)
	_audit_roster()
	_twin()
	_transfer()
	_trail()
	expect(released==Book.ISSUE.size()*9,"all contact poses")
	print("Release points | %d poses | %d assemblies | %d checks | %d failures"%[released,surveyed.size(),checks,failed])
	quit(int(failed>0))

func _matrix(g,post:Dictionary):
	var t:=_fresh(g,post)
	var code:="k" if t.type=="flak" else ("b" if t.type in ["capstan","grit"] else "h")
	var e:=_cab(g,t,code)
	e.sightline=.11
	var expected:=Map.anchor(e)
	_release(g,t)
	var cue:={}
	for shot in g.events:
		if shot.kind in ["shot","act"] and shot.target_id==e.id:
			cue=shot.duplicate()
			break
	expect(not cue.is_empty(),"live shot or mechanism event")
	if not cue:return
	expect(cue.tower_id==t.id and cue.type==t.type,"correct emitter")
	expect(Vector2(cue.x,cue.z).is_equal_approx(Vector2(t.x,t.z)),"post footing")
	Pool.place_on_cab(cue)
	if t.type=="mortar":
		var found:=false
		for hit in g.events:
			if hit.kind=="impact" and hit.type=="mortar":
				found=Vector2(cue.tx,cue.tz).is_equal_approx(Vector2(hit.x,hit.z))
		expect(found,"landing marker stays on the plotted road point")
	else:
		expect(Vector2(cue.tx,cue.tz).is_equal_approx(expected),"lateral contact")
	if t.type=="pitch":
		var arc:=.62 if t.branch==0 else (.235 if t.branch==1 else .41)
		expect(is_equal_approx(cue.spread,arc),"Swept jet matches purchased angle")
		e.jammed=true
		t.practice={"sweep":1.10,"packed":true}
		g.events.clear()
		g._pitch(t,e)
		expect(is_equal_approx(g.events[0].spread,arc*1.10*1.15),"Spray includes both practice and queue bonuses")
	if t.type in ["gang","capstan","winch"]:_line(g,t,e,cue,1)
	if t.type=="sight":_sweep(t)
	var key:String=t.type+str(t.level)+str(t.branch)
	if not surveyed.has(key):
		surveyed[key]=true
		if t.type in ["sight","repeater","flak","mortar","pitch","rack","standpipe","watch","winch"]:_casting(t)
		if t.type=="nest":_hands(t,cue)
	_fresh(g,post)
	released+=1

# Survey a release point against the real vertices, in the head's
# unrotated local frame. A hole has a radius, hence distance to its rim.
func _casting(t:Dictionary):
	var variant:int=0 if t.level==1 else t.level-1+2*maxi(0,t.branch)
	var assembly:Dictionary=Depot.LIBRARY.get_meta("assemblies")[t.type+str(variant)]
	var pivot:Vector3=assembly.Head.at.rotated(Vector3.UP,Depot.SETTING)
	if t.type=="repeater":pivot.y+=Depot.LIFT
	var point:=Depot.origin(t.type,t.level,t.branch,0.)
	for angle in [-1.53,1.57,PI]:
		var moved:=Depot.origin(t.type,t.level,t.branch,angle)
		var target:=point if t.type=="winch" else pivot+(point-pivot).rotated(Vector3.UP,-angle)
		expect(moved.is_equal_approx(target),"pivot stays on head through traverse")
	var part:Dictionary=assembly.Head
	var local:=point-pivot
	if t.type=="winch":
		part=assembly.Plinth
		local=(Rope.exit_at(t,false)-Vector3(t.x,0,t.z)).rotated(Vector3.UP,-Depot.SETTING)-part.at
	if t.type=="repeater" and variant==2:
		part=assembly.Drum
		local-=part.at-assembly.Head.at
	for mesh in [part.full,part.small]:
		var vertices:PackedVector3Array=mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var distance:=INF
		for v in vertices:distance=minf(distance,local.distance_squared_to(v))
		expect(sqrt(distance)<.06,"outlet to rim %.3f"%sqrt(distance))

func _hands(t:Dictionary,cue:Dictionary):
	var body:=Nest.new("nest",t.level,t.branch)
	body.position=Vector3(t.x,.014,t.z)
	body.act(t,.016,1.)
	for i in t.hands:
		cue.seat=i
		var measured:=body.muzzle(cue)+Vector3(t.x,0.,t.z)
		var expected:Vector3=body.transform*body.heads[i].transform*body.tools[i].transform*body.flashes[i].position
		expect(measured.distance_to(expected)<.005,"hand %d tracer at the working muzzle"%i)
	body.free()

func _line(g,t:Dictionary,e:Dictionary,cue:Dictionary,expected:int):
	var host:=Winches.new()
	host.lead=Vector3(t.x,1.41,t.z+.04)
	host.instances[-t.id]={"scale":Vector3.ONE}
	var wire:=Rope.new()
	wire.released(cue,1.)
	wire.sync(host,g,1.21)
	expect(wire.spans==expected,"cable count %d (actual %d)"%[expected,wire.spans])
	if t.type=="gang":expect(wire.origin.is_equal_approx(host.lead),"resolve the working sheave")
	if t.type!="winch":
		e.departed=true
		wire.sync(host,g,1.23)
		expect(wire.spans==expected-1,"release missing coupling")
		wire.sync(host,g,2.)
		expect(wire.spans==0 and wire.strokes.is_empty(),"recover both lines")
	wire.free()
	host.sun.free()

func _twin():
	context="Line gang twin stroke away from the transfer"
	var g=_lane()
	var t:=_rig(g,"gang",6,1)
	_cab(g,t,"h")
	_cab(g,t,"h",2.01)
	g.events.clear()
	_release(g,t)
	var calls:Array=g.events.filter(func(c):return c.kind=="act")
	expect(calls.size()==1 and calls[0].has("second_id"),"two contacts, one stroke")
	if calls:
		var struck:Dictionary=g.enemies[0] if g.enemies[0].id==calls[0].target_id else g.enemies[1]
		_line(g,t,struck,calls[0],2)

func _transfer():
	context="spray across offset vehicles"
	var g=_lane()
	var t:=_rig(g,"standpipe")
	var lead:=_cab(g,t,"h")
	var follower:=_cab(g,t,"b",1.73)
	lead.sightline=.13
	follower.sightline=-.16
	g._trace(t,follower,lead,"spray",0.)
	var cue:Dictionary=g.events.back()
	var copy:=cue.duplicate()
	Pool.place_on_cab(copy)
	expect(Vector2(copy.x,copy.z).is_equal_approx(Map.anchor(lead)),"start on primary body")
	expect(Vector2(copy.tx,copy.tz).is_equal_approx(Map.anchor(follower)),"end on follower")
	expect(Vector2(cue.x,cue.z).is_equal_approx(g._point(lead)),"contact never moves the order")

# Reproduce the second frame of a 20 fps proof, when the mortar tube
# is already lifting. The shell is independent of its parent's motion.
func _trail():
	context="trace after release"
	var host:=Winches.new()
	var old:=Map.magnification
	for job:String in ["mortar","flak","nest","repeater","rack","sight","pitch","standpipe","watch"]:
		var fx:={"type":job}
		host.lead=Vector3(.14,.95,.076)
		Map.magnification=3.
		var release:=Effects._emission(fx,host,Vector3.ZERO)
		expect(release==host.lead,job+" real origin")
		host.lead=Vector3(.12,.89,.06)
		Map.magnification=1.65
		var later:=Effects._emission(fx,host,Vector3.ZERO)
		var wanted:=release*(1. if job=="nest" else Map.tower_scale())
		if job in ["pitch","standpipe","watch"]:wanted=host.lead
		expect(later.is_equal_approx(wanted),job+" retains the right origin on recoil and zoom")
	host.sun.free()
	Map.magnification=old

# Test all nine Long sight purchases one degree at a time. Use the
# entire bounding box of every added fitting in its own moving frame,
# a stricter test than checking only the triangles visible on screen.
func _sweep(t:Dictionary):
	var yard:=Node3D.new()
	var post:=Depot.new().spawn("sight"+str(t.level),yard,t.branch)
	Depot.lay_out(post,"sight")
	preload("res://src/field_kit.gd").fit(post,"sight",t.stage,t.branch)
	var head:=post.get_node("Head") as MeshInstance3D
	var forward:=Depot.origin("sight",t.level,t.branch,0.)-head.position
	var fittings:Array=post.get_meta("fittings",[])
	expect(fittings.size()==(0 if t.stage==1 else (1 if t.stage<5 else 2)),"sight additions installed")
	for n in 360:
		var angle:=n*TAU/360.
		head.rotation.y=-angle
		var start:=head.transform*forward
		var clear:=true
		for zoom in [1.65,3.]:
			var end:=Vector3(1.36,.30*Map.vehicle_height(zoom),0.).rotated(Vector3.UP,-angle)/Map.tower_scale(zoom)
			for fit:MeshInstance3D in fittings:
				var loc:=fit.transform
				if fit.get_parent()==head:loc=head.transform*loc
				var inv:=loc.affine_inverse()
				if fit.get_aabb().intersects_segment(inv*start,inv*end)!=null:clear=false
		expect(clear,"sight clear at bearing %d"%n)
	yard.free()
