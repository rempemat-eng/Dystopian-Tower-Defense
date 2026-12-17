extends "res://src/rigs.gd"
## Campaign deliveries use the same physical vehicles at the menu, on
## the ticket and in moving traffic. Trial orders stay on the trial path.
const Vehicle=preload("res://src/line_vehicle.gd")
class Delivery extends Rig:
	var van:Vehicle
	var plates_left:=-1
	var impulse:=.0
	var jolted:=-INF
	var wash_at:=-INF
	var wash_side:=0.
	var wash_force:=0.

func display_duty(code:String,host:Node,issue:=0)->Vehicle:
	var van:=Vehicle.new("collector" if code=="boss" else code,issue)
	host.add_child(van)
	van.exhibit()
	return van

func _rolling_portraits():
	for i in Game.CONVOY.size():
		var key:String=Game.CONVOY.values()[i].type
		_portrait(display_duty(key,portraits),Rect2((i+5)*100,0,100,100),-.4)
	_portrait(display_duty("tipper",portraits),Rect2(1200,0,100,100),-.54)
	var fan:=spawn("fan",portraits) as Kiln.Fan
	fan.advance(0,true,.55)
	_portrait(fan,Rect2(1300,0,100,100),-.86)
	_portrait(display_duty("flatbed",portraits),Rect2(1500,0,100,100),-.54)
	for i in Final.PORTRAITS.size():
		_portrait(display_duty(Final.PORTRAITS[i],portraits),Rect2(1600+i*100,0,100,100),-.57)

func animate(event:Dictionary,time:float):
	super.animate(event,time)
	if event.get("wet_push",0.)>.01:
		var bike=instances.get(event.target_id)
		if bike is Delivery and bike.van.key=="bike":
			# Lean away from the water on the actual side of the frame.
			# A blocked rear tyre or a plate never produces a false shove.
			bike.wash_side=Vector2(event.tx-event.x,event.tz-event.z).normalized().rotated(bike.rotation.y).y
			bike.wash_force=.63+.37*smoothstep(.04,.86,event.wet_push)
			bike.wash_at=time
	if event.kind=="shunt" and event.has("front"):
		var lead=instances.get(event.front)
		if lead is Delivery and time-lead.jolted>.38:lead.jolted=time
	if event.kind=="rush":
		for rig in instances.values():
			if rig is Delivery and rig.van.key in Vehicle.FINALS:
				rig.van.discharge=time

func _obtain(id:int,key:String,serial:int)->Delivery:
	var old:Rig=instances.get(id)
	if old:
		if old is Delivery and old.van.key==key:return old
		# A recovered Buggy inherits a truck's number on the same tick.
		old.hide()
		old.queue_free()
	var rig:=Delivery.new()
	rig.van=Vehicle.new(key,Regulars.pick(serial))
	rig.head=rig.van.bed.paint
	rig.add_child(rig.van)
	world.add_child(rig)
	instances[id]=rig
	rig.sprung=not key in Vehicle.FINALS and key!="crawler"
	if key=="kite":
		_sail(rig)
		rig.get_node("WingShadow").scale.z=rig.van.bed.limits.size.z*rig.van.unit/2.78
	_size(rig,id)
	return rig

# Resolve at draw time. Tilt and pan can change after sync, even on pause.
# Project in map space so the Fit depth correction is applied exactly once.
func socket_world(id:int,key:String)->Vector3:
	var rig:Rig=instances.get(id)
	var van:Trial.Drive
	if rig is Delivery and rig.van.key==key:van=rig.van
	elif rig and rig.trial and rig.trial.job==key:van=rig.trial
	if not van or not van.socket_part:return Vector3.INF
	return rig.transform*van.transform*van.beds[0].transform*van.socket_part.transform*van.socket_at

# Stay on the sprung panel or the rider's torso, including on the frame
# when the simulation pulls the wheels back along the lane.
func water_contact(id:int)->Vector3:
	var rig=instances.get(id)
	if rig is Delivery and rig.van.visible:
		var van:Vehicle=rig.van
		var point:=van.center+Vector3.UP*van.bed.limits.size.y*(.61 if van.key=="bike" else .43)
		return rig.transform*van.transform*van.bed.transform*van.bed.paint.transform*point
	return Vector3.INF

# A startled brace, compression and one rebound. Travel stops are applied
# with the ordinary suspension in Vehicle.drive. Never offset the wheels.
static func water_brace(age:float,side:float,amount:float)->Vector3:
	if age<0. or age>=.48 or amount<=0.:return Vector3.ZERO
	var shove:=smoothstep(0.,.062,age)*(1.-smoothstep(.108,.266,age))
	var recoil:=smoothstep(.188,.301,age)*(1.-smoothstep(.301,.48,age))
	var load:=(shove-.37*recoil)*amount
	return Vector3(.33*side*load,.014*absf(load),.059*load)

func _vehicle(e:Dictionary,time:float,dt:float):
	var rig:=_obtain(e.id,Vehicle.duty(e),e.id)
	var anchor:=Map.anchor(e)
	var fresh:=rig.seen==0
	rig.seen=_frame
	var hit:=_hits.has(e.id)
	var lost:=maxi(0,rig.hp-e.hp)
	var plates:int=e.get("armor",0)
	if hit or lost or plates<rig.plates_left:
		rig.struck=_hits.get(e.id,time)
		if not hit:rig.hit_axis=Vector2.ZERO
		rig.impulse=1. if plates<rig.plates_left else .29+.71*smoothstep(0.,51.,lost)
		rig.van.strike_from(rig.hit_axis.rotated(-e.angle))
	rig.hp=e.hp
	rig.plates_left=plates
	var age:=time-rig.struck
	var flash:=(1.-smoothstep(.011,.121,age))*rig.impulse
	# The bumper centres and the contact ellipse use the physical tangent.
	var heading:float=-e.angle
	var yaw:=heading if fresh else lerp_angle(rig.rotation.y,heading,1.-exp(-dt*24.))
	if e.type=="crawler":yaw=heading # Track shoes stay aligned with the road.
	var h:=Trial.SEAT+float(e.get("height",0.))+float(e.get("axle_rise",0.))
	var pitch:float=e.get("incline",0.)
	var roll:=0.
	var ride:=Vector3.ZERO
	if e.type=="kite":
		var f:float=e.get("flight",1.)
		var drift:float=time*1.83+e.id*1.71
		var breeze:float=time*2.97+e.id*.93
		var bank:=clampf(.133*sin(drift)+.049*sin(breeze)-angle_difference(yaw,heading)*3.,-.28,.28)
		roll=clampf(lerpf(rig.rotation.x,bank,1.-exp(-dt*8.)),-.28*f,.28*f)
		pitch=(.022*cos(drift)+.016*sin(breeze))*f
		ride=rig.van.check_load(age,rig.impulse)*f
		# Start at the simulated route, just like shots and the navigation cue.
		# Deck rise is a visual offset for elevated landing aprons.
		h=e.height+Map.glider_height(f)+(.118*cos(drift)+.035*sin(breeze)-flash*.09)*f+e.get("deck_rise",0.)
	else:
		var phase:float=e.distance*5.7+e.id*1.77
		ride=_ride(rig,e,dt,0.,phase)+rig.van.check_load(age,rig.impulse)
		# Only the sprung cab pitches forward and settles. Contact patches
		# and collision gaps continue to use the simulated road positions.
		var jolted:=Vehicle.check_curve(time-rig.jolted)
		ride.z+=.092*jolted
		ride.y+=.016*absf(jolted)
		# A shoulder run and the push behind a stopped cab should read on
		# the sprung body alone. Never shift the tyre contact or hit point.
		if e.type=="bike":
			ride.x+=.116*rig.travel*sin(e.distance*1.58+e.id)
			ride+=water_brace(time-rig.wash_at,rig.wash_side,rig.wash_force)
		elif e.type=="buggy":
			ride.x-=.047*rig.travel*sin(e.distance*2.02+e.id)
			ride.z-=.043 if e.get("pushing",false) else 0.
		elif e.type=="boss" and e.get("rush",0.)>0.:
			ride.z+=.044*rig.travel
		var buried:bool=e.burrowed
		if e.type=="crawler":
			rig.submerged=DrillTrail.depth(e,rig.submerged,dt,fresh)
			h-=.88*smoothstep(0.,1.,rig.submerged)
			pitch+=DrillTrail.angle(rig.submerged,buried or e.get("cut_shield",false))
			rig.van.visible=rig.submerged<1.
			rig.van.submerged=rig.submerged
		var span:=rig.van.bed.limits.size*rig.van.unit
		_ground(rig,anchor.x,anchor.y,yaw,span.x*.546,span.z*.60,h+.028,pitch)
		rig.shade.visible=not buried and rig.submerged==0. and not e.get("afloat",false)
	rig.position=Vector3(anchor.x,h,anchor.y)
	rig.rotation=Vector3(roll,yaw,pitch)
	if fresh:rig.van.resume_duty(e)
	rig.van.drive(e,time,dt,_quality,flash,ride,rig.steering,rig.travel)

func _wreck(w:Dictionary,key:int,time:float,joining:bool):
	var rig:=_obtain(key,"hauler",w.id)
	var p:=Map.anchor(w)
	var slope:float=w.get("incline",0.)
	var floor_y:=Trial.SEAT+float(w.get("height",0.))+float(w.get("axle_rise",0.))
	rig.position=Vector3(p.x,floor_y,p.y)
	rig.rotation=Vector3(0.,-w.angle,slope)
	if not is_finite(rig.van.rolled_at):
		var donor:Rig=instances.get(w.id)
		if donor and not joining:rig.van.free_run=donor.travel
	rig.van.fallen(w,time,joining,_quality)
	_ground(rig,p.x,p.y,-w.angle,.969,.66,floor_y+.028,slope)
	rig.seen=_frame
