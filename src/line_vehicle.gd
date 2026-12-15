extends "res://src/trial_fleet.gd".Drive
## Signed campaign stock. Workshop axes stay on the mesh, while every
## attachment, wheel and panel shares the same sprung or unsprung frame.
const Stock=preload("res://src/trial_fleet.gd")
const EXTRA="res://art/line_fleet.res"
static var _extra:Dictionary
const SHARED:={"bike":"runner","scrapper":"picker","hauler":"bowser","crawler":"auger"}
const LOCALS:=["buggy","kite","tipper","flatbed","tender"]
const FINALS:=["collector","rake","jack","tug"]
const LENGTHS:={"bike":1.2,"hauler":2.,"scrapper":1.4,"crawler":2.}
var key:String
var bed:Stock.Bed
var hinge:Stock.Joint
var socket_part:MeshInstance3D
var socket_at:Vector3
var axle:Vector3
var center:Vector3
var deployment:=0.
var lift:=0.
var sweep:=0.
var turns:=0.
var discharge:=-INF
var rolled_at:=-INF
var free_run:=.0
var spill_station:=0.
var transfer_axis:=Vector2.ZERO
var issued:=0
var _parts:Dictionary={}

static func duty(e:Dictionary)->String:
	if e.type!="boss":return e.type
	return e.machine if e.get("machine","") in FINALS else "collector"

func _init(code:String,version:int=0):
	key=code
	issued=version
	name=code.capitalize()
	job=SHARED.get(code,code)
	var item:Dictionary
	if code in SHARED:
		if Stock._stock.is_empty():Stock._stock=load(Stock.BOOK).get_meta("fleet")
		item=Stock._stock[job]
	else:
		if _extra.is_empty():_extra=load(EXTRA).get_meta("fleet")
		item=_extra[job]
	unit=LENGTHS.get(code,item.length)/item.bounds.size.x
	bed=Stock.Bed.new()
	beds.append(bed)
	bed.assemble(item.parts[0])
	bed.enamel.set_shader_parameter("issue",version)
	bed.enamel.set_shader_parameter("wing",key=="kite")
	add_child(bed)
	center=bed.limits.get_center()
	center.y=bed.limits.position.y
	var frame:=Stock.FACE.scaled(Vector3.ONE*unit)
	axle=center+Vector3.UP*bed.limits.size.y*.21
	bed.transform=Transform3D(frame,-(frame*center))
	for j in bed.joints:
		if not _parts.has(j.kind):_parts[j.kind]=[]
		_parts[j.kind].append(j)
		if j.kind=="boom":hinge=j
		if j.kind in ["ash","coil","lens","embers","plate"]:j.hide()
		if code=="kite":j.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# In the unscaled workshop frame, before yaw, suspension or deck pitch.
	# The rig keeps all the original mesh coordinates when it splits joints.
	match key:
		"jack":
			var coil:Stock.Joint=parts("coil")[0]
			socket_part=coil
			socket_at=coil.pivot-Vector3.UP*(3.187-.177) # ring on the magnet sole
		"scrapper":
			var hook:Stock.Joint=parts("hook")[0]
			socket_part=hook
			socket_at=hook.pivot+Vector3(.057,-2.302,0.) # inside the crook
		"flatbed":
			socket_part=bed.paint
			socket_at=Vector3(.811,1.169+1.43,.812) # starboard work light

func parts(label:String)->Array:
	return _parts.get(label,[])

func exhibit():
	# Cards and the title use a parked pose, independent of the game clock.
	for j in parts("plate"):
		j.visible=true
		j.swing(Basis(j.axis,-1.2))
	for j in parts("brakelid"):
		j.swing(Basis.IDENTITY)

func _lift(target:float,dt:float,value:float,rate:=4.2)->float:
	return move_toward(value,target,dt*rate)

func final_duty(e:Dictionary,clock:float,dt:float):
	var active:bool=e.get("rush",0.)>0 or clock-discharge<.68
	var warn:bool=e.get("warning",0.)>0.
	var plates:int=e.get("armor",0)
	for j in parts("plate"):
		var folded:bool=job=="collector" and not e.get("doors_spent",false) and not plates
		j.visible=folded or j.radius<plates
		var target:=0. if folded else -1.2
		var angle:=move_toward(j.get_meta("angle",target),target,dt*7.2)
		j.set_meta("angle",angle)
		j.swing(Basis(j.axis,angle))
	match job:
		"collector","rake":
			var rake:=job=="rake"
			var name_:="bucket" if rake else "plough"
			var target:=(-.058 if rake else -.08) if active else ((.25 if rake else .18) if warn else 0.)
			lift=_lift(target,dt,lift,3.9 if active else 1.4)
			for j in parts(name_):
				j.swing(Basis(j.axis,lift))
				j.position.x+=.68*maxf(0.,lift)
			for j in parts("embers"):j.visible=active or warn
			for j in parts("ash"):
				j.visible=active or warn
				var t:=fposmod(clock*3.2+j.axis.z*.12,1.)
				j.position=(Vector3.UP+j.axis)*t*(.58 if active else .15)
		"jack":
			lift=_lift(.19 if active else (-.11 if warn else 0.),dt,lift,1.66 if active else .79)
			hinge.swing(Basis(hinge.axis,lift))
			for j in parts("magnet"):j.position=hinge.transform*j.pivot-j.pivot
			for j in parts("coil"):
				j.visible=active or warn
				j.position=hinge.transform*j.pivot-j.pivot
			deployment=_lift(float(warn),dt,deployment)
			for j in parts("stabiliser"):j.position=(.275*j.axis-Vector3.UP*.28)*deployment
		"tug":
			var search:=1.25*sin(clock*6.7) if warn else .56*sin(clock*1.4)
			sweep=lerpf(sweep,0. if active else search,1.-exp(-dt*19.))
			var turn:=Basis(Vector3.UP,sweep)*Basis(Vector3.BACK,.09 if active else -.09)
			for j in parts("lantern"):j.swing(turn)
			for j in parts("lens"):
				j.visible=active or warn
				j.swing(turn)
			turns=fmod(turns+dt*(13.8 if active else (2.3 if warn else 0.)),TAU)
			for j in parts("capstan"):j.swing(Basis(j.axis,turns))

func _duty(e:Dictionary,clock:float,dt:float):
	match key:
		"buggy":
			var left:float=e.get("chute",0.)
			var lift_lid:=smoothstep(0.,.194,1.5-left)*smoothstep(0.,.164,left)
			for j in parts("brakelid"):j.swing(Basis(j.axis,-1.42*lift_lid))
		"kite":
			for j in parts("prop"):j.swing(Basis(j.axis,clock*9.))
		"flatbed":
			deployment=_lift(float(e.get("working",false)),dt,deployment,2.85)
			for j in parts("ramp"):j.swing(Basis(j.axis,-.25*smoothstep(0.,1.,deployment)))
		"tipper":
			lift=_lift((-.168+.023*sin(e.distance*2.7))*travel,dt,lift,.42)
			for j in parts("hopper"):j.swing(Basis(j.axis,lift))
		"tender":
			deployment=_lift(float(e.get("afloat",false)),dt,deployment,3.42)
			var t:=smoothstep(0.,1.,deployment)
			turns=fmod(turns+dt*12.*t,TAU)
			for j in parts("screw"):j.swing(Basis(j.axis,turns))
			for j in parts("float"):
				j.position=Vector3(0.,-.61*smoothstep(.19,1.,t),.34*signf(j.pivot.z)*smoothstep(0.,.4,t))
			for j in parts("wheel"):j.position.y+=.14*t
			var swell:=sin(3.64*clock+e.id)
			position.y=(-.08+.017*swell)*t
			rotation.z=(.032+.018*swell)*t
			rotation.x=.036*sin(clock*3.1)*t
		"collector","rake","jack","tug":final_duty(e,clock,dt)

# An already working vehicle may be instantiated while the game clock is
# frozen, e.g. when showing a restored crossing. Seat the mechanism exactly
# once. Do not wind the wheels or advance a capstan to fake elapsed time.
func resume_duty(e:Dictionary):
	match key:
		"flatbed":deployment=float(e.get("working",false))
		"tender":deployment=float(e.get("afloat",false))
		"jack":
			deployment=float(e.warning>0.)
			lift=.19 if e.rush>0. else -.11*deployment
		"rake","collector":
			if e.warning>0.:lift=.25 if key=="rake" else .18
			elif e.rush>0.:lift=-.058 if key=="rake" else -.08

# Wheel travel in donor coordinates. The rear tray on the Picker and
# battery on the Runner have different gaps to the tyre crown. Limit the
# combined load from leaning, braking and a strike, preserving direction.
static func travel_stop(code:String,ride:Vector3,metres_per_unit:float)->Vector3:
	if code!="scrapper" and code!="bike":return ride
	var bike:=code=="bike"
	var room:=.113 if bike else .027
	ride.y=maxf(ride.y,(.008-room)*metres_per_unit)
	var drop:=absf(ride.x)*(.26 if bike else 1.48)+absf(ride.z)*(1.29 if bike else 3.34)
	var allowance:=room+ride.y/metres_per_unit
	if drop>allowance:
		var ratio:=allowance/drop
		ride.x*=ratio
		ride.z*=ratio
	return ride

func drive(e:Dictionary,clock:float,dt:float,quality:int,flash:float,ride:Vector3,steering:float,run:float):
	bed.finish(quality,flash,clampf(1.-float(e.hp)/e.max_hp,0.,1.))
	travel=run
	ride=travel_stop(key,ride,unit)
	dip=ride.z
	for j in bed.joints:
		if j.kind not in ["wheel","roller"]:j.transform=Transform3D.IDENTITY
	# FACE swaps X and Z, so yaw still has the sign of the road turn.
	_wheels(bed,e,e.distance,clock,clampf(steering,-.238,.238))
	_duty(e,clock,dt)
	# Return every actuator to its own local pivot before applying the
	# suspension. Never multiply a fresh pose onto yesterday's spring.
	var swing:=Basis(Vector3.RIGHT,-ride.x)*Basis(Vector3.BACK,-ride.z)
	var transfer:=Transform3D(swing,axle-swing*axle+Vector3.UP*(ride.y/unit))
	bed.paint.transform=transfer
	for j in bed.joints:
		if j.kind not in ["wheel","roller"]:
			j.transform=transfer*j.transform

# Project the incoming direction onto the paint in donor space. FACE
# reverses both horizontal axes, so the near panel has a positive dot.
# Undirected events such as heat and a delayed impact light the upper edge.
func strike_from(axis:Vector2):
	transfer_axis=axis
	var patch:=Vector2(axis.x/bed.limits.size.x,axis.y/bed.limits.size.z)
	var mid:=bed.limits.get_center()
	var intercept:=-patch.dot(Vector2(mid.x,mid.z))
	bed.enamel.set_shader_parameter("hit_plane",Vector3(patch.x,patch.y,intercept))

# One impulse, a smaller opposite stroke and a shallow seat. Neither
# axle moves. Both the shell and the working joints use the same frame.
static func check_curve(age:float)->float:
	if age<0. or age>=.375:return 0.
	var take:=smoothstep(0.,.045,age)*(1.-smoothstep(.045,.155,age))
	var spring:=smoothstep(.103,.196,age)*(1.-smoothstep(.196,.293,age))
	var settle:=smoothstep(.257,.305,age)*(1.-smoothstep(.305,.375,age))
	return take-.36*spring+.084*settle

func check_load(age:float,amount:float)->Vector3:
	if age>=.375 or amount<=0.:return Vector3.ZERO
	var scale_:float=.077
	match key:
		"bike","kite":scale_=.148
		"hauler","tipper","tender","flatbed":scale_=.047
		"collector","rake","jack","tug","crawler":scale_=.022
	var k:=check_curve(age)*scale_*amount
	var side:=transfer_axis.y*k
	var lean:=(-.51*transfer_axis.x+.142)*k
	return Vector3(side,-.115*absf(k),lean)

# The first quarter turn gathers speed. On the shoulder the tank checks
# against the side of the cage, then rocks back on its actual hull.
static func rock(age:float)->float:
	if age<=0.:return 0.
	if age<.253:
		var t:=age/.253
		return 1.057*t*(.61+.39*t)
	if age<.367:
		var t:=(.367-age)/.114
		return .907+.15*t*t
	if age<.468:
		var t:=(age-.367)/.101
		return .907+.116*t*t
	return 1.+.023*(1.-smoothstep(.468,.62,age))

func fallen(w:Dictionary,clock:float,joining:bool,tier:int):
	if not is_finite(rolled_at):
		rolled_at=clock-(.65 if joining else 0.)
		spill_station=w.get("distance",0.)
	var age:=clock-rolled_at
	var drag:=smoothstep(0.,.9,absf(w.get("weave",0.)))
	bed.transform=bed.rolled((1.39+.17*drag)*rock(age),unit)
	# Preserve the tread phase of the donor. Spin dies as the loose
	# wheel clears the ground, never as a side effect of towing.
	var t:=clampf(age/.57,0.,1.)
	var coast:=free_run*.37*(1.-pow(1.-t,3.))
	for j in parts("wheel"):
		var turn:=fposmod((spill_station+coast)/(unit*j.radius),TAU)
		j.swing(Basis(Vector3.BACK,turn))
	bed.finish(tier,0.,smoothstep(0.,.255,age))
