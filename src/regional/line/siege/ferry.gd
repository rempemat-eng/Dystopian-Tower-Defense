extends "res://src/regional/return/fleet/ferry.gd"
## Seat the trestles on the working quay. Use the same shore fittings at
## the measured berth centres. Shots and crossings use simulation time.
const SCALE:=.84
const ORIGIN:=Vector3(.52,0,0)

func _init(branch:int=-1,stage:=0):
	super(branch,stage)
	var carriage:=_node(self,ORIGIN)
	for child in get_children():
		if child!=carriage:child.reparent(carriage,false)
	carriage.scale=Vector3(SCALE,1.,SCALE)
	# The department shield stays on the sill as the machinery moves.
	Hand.badge(self,"ferry_hand",preload("res://src/field_refits.gd").RIG[stage if stage else (1 if branch<0 else 6)])
	act({"yaw":0.,"side":1,"haul":0.,"cross_time":1.,"landing_age":10.,
		"aim_at":Vector3(1.31,.52,2.65),"since_shot":10.},0.,0.)

func act(post:Dictionary,_dt:float,time:float):
	rotation.y=post.yaw
	Hand.training(self,post)
	var target:Vector3=(post.aim_at-ORIGIN)/Vector3(SCALE,1.,SCALE)
	var crossing:=clampf(1.-post.haul/post.cross_time,0.,1.) if post.haul>0. else 0.
	var progress:=smoothstep(0.,1.,crossing)
	if post.side<0:progress=1.-progress
	car.position.z=TRAVEL*(1.-2.*progress)
	for wheel in wheels:wheel.rotation.x=car.position.z/.059
	winch.rotation.x=-car.position.z/.148
	var pendulum:float=sin(crossing*TAU)*.095*post.side+sin(time*3.)*.012
	if not post.haul:pendulum-=post.side*sin(post.landing_age*9.)*.076*exp(-3.3*post.landing_age)
	cage.rotation.x=pendulum
	var shoulder:=car.position+cage.position+cage.basis*aim.position
	var line:=target-shoulder
	var lock:=1.-smoothstep(0.,.2,crossing) if post.haul>0. else 1.
	var offset:=asin(clampf(.157/maxf(.16,Vector2(line.x,line.z).length()),0.,1.))
	aim.rotation.y=(-atan2(line.z,line.x)+offset)*lock
	var age:float=post.since_shot
	var kick:float=exp(-10.*age)
	var feed:=smoothstep(.073,.26,age)-smoothstep(.31,.44,age)
	rider.pose(kick,.27*feed,sin(time*3.))
	if refit==1:
		brake.crank=progress*TAU*3.
		brake.pose(.31*kick,sin(progress*TAU),sin(time*4.))
	gun.position=Vector3(.004-.037*kick,.435+.012*kick-.007*feed,.163)
	gun.rotation.z=.075*kick-.049*feed
	flash.visible=age<.069
	var origin:=shoulder+cage.basis*aim.basis*(rider.worker.transform*gun.transform*muzzle.position)
	# Each stroke is short. Fan out as the column crosses the lane.
	for i in pellets.size():
		var streak:=pellets[i]
		var u:=age*9.-i*.016
		streak.visible=u>=0. and u<1.
		if not streak.visible:continue
		var endpt:=target+Vector3(sin(i*3.7),cos(i*4.1),sin(i))*.144
		var axis:=origin.direction_to(endpt)
		streak.basis=Basis(Quaternion(X,axis))
		streak.position=origin.lerp(endpt,u)
	cartridge.visible=age<.32 and age>.046
	# Clear the receiver and carry handle on the ejector side.
	cartridge.position=Vector3(.207-age*.479,.44+age*1.13-age*age*6.5,.232+age*.723)
	cartridge.rotation.z=age*17.
