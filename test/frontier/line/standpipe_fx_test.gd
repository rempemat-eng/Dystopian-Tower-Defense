extends "res://test/frontier/line/crew_fire_test.gd"
## Resolve a full valve stroke against a live rider, including issued/Q/E
## offsets. Test the same mesh data submitted to RenderingServer on High.
const Fx=preload("res://src/fx.gd")
const Map=preload("res://src/map.gd")
const Stream=preload("res://src/pressure_stream.gd")
const Rigs=preload("res://src/line_rigs.gd")
const Depot=preload("res://src/depots.gd")

class Socket extends RefCounted:
	var lip:Vector3
	var rider:Vector3
	func working_tip(_cue:Dictionary)->Vector3:return lip
	func water_contact(_id:int)->Vector3:return rider

func _initialize():
	_flow()
	_bike()
	_rebound()
	print("Standpipe pressure | %d checks | %d failures"%[checks,failed])
	quit(int(failed>0))

func _flow():
	context="Monitor at full pressure"
	var stream:=Stream.new()
	var camera:=Map.magnification
	var tilt:=Map.pitch
	var socket:=Socket.new()
	var count:=Stream.BANDS.size()
	var cue:={"type":"standpipe"}
	for view:float in Map.TILTS:
		Map.pitch=view
		for zoom:float in [1.,1.65,3.]:
			Map.magnification=zoom
			var radius:=Stream.radius(.45,false)
			expect(radius*2.>.16*Map.pixels().x,"crowd load cannot thin the core to a trace")
			expect(Stream.radius(.45,true)>radius,"surge shows extra pressure")
			for pose in 9:
				var level:int=[1,1,1,2,2,3,2,2,3][pose]
				var branch:=-1 if pose<3 else (0 if pose<6 else 1)
				var yaw:=pose*TAU/9.
				socket.lip=Depot.origin("standpipe",level,branch,yaw)*Map.tower_scale()
				socket.rider=Vector3(2.1,.45,-1.).rotated(Vector3.UP,-yaw)
				var tip:=Fx._emission(cue,socket,Vector3.ZERO)
				expect(tip.is_equal_approx(socket.lip) and not cue.has("launch_offset"),"follow swivel, no stale launch offset")
				var p:=Map.screen(Map.projected_foot(tip))
				var q:=Stream.contact(cue,3,socket,null,"wet_stop",Vector2.ZERO)
				expect(q.distance_to(Map.screen(Map.projected_foot(socket.rider)))<.001,"follow actual rider at camera tilt")
				for i in 5:
					var t:=i*.12
					expect(stream.ribbon(p,q,t,1.,radius),"visible stream")
					var v:=stream.vertices
					expect(v[0].lerp(v[count-1],.5).distance_to(p)<.001,"full-bore mouth on coupling")
					expect(v[-count].lerp(v[-1],.5).distance_to(q)<.18,"tapered end on torso")
					expect(v[0].distance_to(v[count-1])>v[count*10].distance_to(v[count*11-1]),"sheet narrows toward breakup")
				expect(not stream.ribbon(p,q,.96,.1,radius),"valve exhausts before final spray falls")
				expect(not stream.ribbon(p,p,0.,1.,radius),"no degenerate triangles over a coincident projection")
	Map.pitch=tilt
	Map.magnification=camera

func _bike():
	context="Live throw"
	var g=_lane()
	var t:=_rig(g,"standpipe")
	var e:Dictionary=g._make_enemy(Game.CONVOY.r,1200)
	e.distance=19.5
	g._position(e)
	g.events.clear()
	var before:=Map.anchor(e)
	g.Crews.push(g,t,e,.9,"")
	var cue:Dictionary=g.events[0]
	expect(is_equal_approx(e.distance,18.6) and e.hp==1200-t.damage,"actual damage and distance unchanged")
	expect(is_equal_approx(float(cue.wet_push),.9),"reaction uses resolved travel")
	expect(before.distance_to(Map.anchor(e))>.6,"rider visibly displaced")
	var current:=Stream.contact(cue,e.id,null,g,"wet_stop",Vector2.ZERO)
	expect(current.distance_to(Map.actor(e)-Map.lift(.3*Map.vehicle_height()))<.001,"impact on displaced cab")
	e.distance+=.3
	g._position(e)
	var later:=Stream.contact(cue,e.id,null,g,"wet_stop",Vector2.ZERO)
	expect(later.distance_to(current)>2.,"follow moving cab during pressure stroke")
	g.enemies.clear()
	expect(Stream.contact(cue,e.id,null,g,"wet_stop",Vector2.ZERO)==later,"no jump back to pre-hit road after a kill")
	g.enemies.append(e)
	g.events.clear()
	e.armor=1
	var at:float=e.distance
	g.Crews.push(g,t,e,.9,"")
	expect(g.events[0].wet_push==0. and e.distance==at,"plate blocks both displacement and reaction")
	g.events.clear()
	e.delay=g.DELAY_LIMIT
	g.Crews.push(g,t,e,.9,"")
	expect(g.events[0].wet_push==0. and e.distance==at,"a spent delay budget cannot fake movement")

func _rebound():
	context="Rider suspension"
	for side:float in [1.,-1.]:
		expect(Rigs.water_brace(0.,side,1.)==Vector3.ZERO,"no pre-contact motion")
		var lean:=Rigs.water_brace(.089,side,1.)
		expect(lean.x*side>.29 and lean.z>.05,"rider braces away from the working side")
		expect(Rigs.water_brace(.29,side,1.).x*side<0.,"springs settle through neutral")
		expect(Rigs.water_brace(.48,side,1.)==Vector3.ZERO,"no idle drift")
		expect(Rigs.water_brace(.089,side,0.)==Vector3.ZERO,"no push, no extra recoil")
