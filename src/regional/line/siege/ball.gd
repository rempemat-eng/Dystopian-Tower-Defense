extends "res://src/regional/return/fleet/ball.gd"
## The survey shares the study's actual carriage and all nine fittings.
## Motion is driven by the current lock, recovery and contact time.
const Duty=preload("res://src/regional/line/siege/duty.gd")

func _init(branch:int=-1,stage:=0):
	super(branch,stage)
	# The department shield stays on the sill as the machinery moves.
	Hand.badge(self,"ball",preload("res://src/field_refits.gd").RIG[stage if stage else (1 if branch<0 else 6)])
	act({"angle":0.,"wind":0.,"cooldown":0.,"throw":REACH,"hit":false,"swing_side":1.},0.,0.)

func act(post:Dictionary,_dt:float,time:float):
	var winding:bool=post.wind>0.
	var recover:float=1./post.rate-Duty.SWING if post.cooldown>0. else 1.
	var after:float=recover-post.cooldown
	var wind:=smoothstep(0.,.71,1.-post.wind/Duty.SWING) if winding else 0.
	var lift:=1.-smoothstep(0.,.41,1.-post.wind/Duty.SWING) if winding else smoothstep(.02,.28,after)
	var lean:float=.97 if refit==1 else .7 if refit==0 else .88
	var swing:float=.30
	if winding:
		swing=lerpf(.30,lean,wind)*cos(.5*PI*smoothstep(.69,1.,1.-post.wind/Duty.SWING))
	elif post.cooldown>0.:
		var rebound:float=lean*.21*exp(-after*3.8)*sin(after*12.)
		swing=lerpf(rebound,.30,smoothstep(.15,.8,after))
	# Rotate a rigid jig. Never scale the truss or stretch individual links.
	swing*=post.swing_side
	rotation.y=-post.angle
	Hand.training(self,post)
	pivot.rotation.y=lift*post.swing_side*.64
	var reach:float=lerpf(post.throw,REACH,lift)
	var dy:=crown.y-.5-lift*.66
	var dx:=reach-crown.x
	var length:=Vector2(dx,dy).length()
	boom.rotation=Vector3(swing,0.,atan2(dx,dy))
	chain.position=-Y*length
	var run:=length-radius-.055
	for i in links.size():
		var link:=links[i]
		var y:=run-.061*i
		link.visible=y>=-.038
		link.position=-Y*y
		link.rotation.y=i%2*PI*.5+.27
	var spool:float=(crown.y-length)*7.+1.5*wind
	winch.rotation.z=spool
	pulley.rotation.z=spool*1.26
	var strike:=exp(-after*13.) if post.cooldown>0. else 0.
	operator.pose(strike*.69,wind*.8+sin(lift*PI)*.66,sin(time*3.))
	for i in sparks.size():
		var bit:=sparks[i]
		var u:=after-.006*(i%4)
		bit.visible=post.hit and post.cooldown>0. and u>=0. and u<.31
		if not bit.visible:continue
		var v:=Vector3(.7*sin(i*4.1),1.06+.25*(i%6),.55+.24*(i%5))
		bit.position=X*post.throw+Y*.5+Z*radius*post.swing_side+v*u-Y*(7.*u*u)
		bit.rotation=Vector3(u*7.,i*2.1+5.*u,i*1.1+7.*u)
