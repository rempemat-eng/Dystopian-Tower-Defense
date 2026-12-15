extends RefCounted
## Launch and recovery surfaces are surveyed in the map files. A strip's
## long axis comes from the real flight path. No props above the wings
## between the boards, including the first and last metres on the ground.
const Batch=preload("res://src/fieldworks.gd")
const Ticket=preload("res://src/dispatch.gd")
const Y:=Vector3.UP
const TAR:=Color("38383b")
const WOOD:=Color("867263")
const OXIDE:=Color("944a33")
const STEEL:=Color("77716c")
const IVORY:=Color("e1d2ad")
const ORANGE:=Color("cc6437")
const CAB:=Color("496369")

static func strip(b:Batch,layout,launch:bool):
	var path:Array=layout.sky
	var pn:Vector2=path.front() if launch else path.back()
	var bearing:Vector2=pn.direction_to(path[4] if launch else path[-4])
	var t:=Vector3(bearing.x,0,bearing.y)
	var n:=t.cross(Y)
	var ground:float=layout.airfield.get("ground",0.)
	var level:float=layout.airfield.high if launch else .06+layout.airfield.get("landing_rise",0.)
	var origin:=Vector3(pn.x,level,pn.y)
	var a:=origin-t*.51
	var z:=origin+t*1.72
	var yaw:=-bearing.angle()
	# Short sleepers on the launch bench, fluted steel at the tow yard.
	var stock:=WOOD if launch and level>.1 else STEEL
	var mid:=a.lerp(z,.5)
	b.block(mid-Y*.094,Vector3(2.245,.164,1.247),.079,TAR,yaw)
	for i in 12:
		var slat:=a.lerp(z,(i+.5)/12.)
		b.beam(slat-n*.607,slat+n*.607,.174,.041,stock.darkened(.059*(i%3)))
		if i%4==0:b.line(slat+Y*.026-n*.46,slat+Y*.026+n*.46,.034,IVORY)
	for side:float in [-1.,1.]:
		var offset:=n*.491*side+Y*.027
		b.line(a+offset,z+offset,.044,IVORY)
		for i in 3:
			# The raised recovery board overhangs the flyover revetment.
			# Put the shoes inboard and cantilever the landing surface.
			var inset:=.188 if not launch and level>.4 else .548
			var head:=a.lerp(z,.026+.469*i)+n*inset*side-Y*.108
			var base:=Vector3(head.x,ground-.107,head.z)
			if level-ground>.19:
				b.beam(head,base,.118,.153,OXIDE)
				b.beam(base,head+t*(.481 if i<2 else -.493),.068,.068,TAR)
				b.block(base+Y*.127,Vector3(.332,.249,.31),.023,STEEL,yaw)
		if not launch and layout.airfield.get("piano_keys",false):
			# Hold short of the painted landing keys. At the scale house
			# the road runs alongside the deck and owns both turn arrows.
			for k in 3:
				var line:=a+t*.10+n*(.11+.133*k)*side+Y*.037
				b.line(line,line+t*.247,.068,IVORY)
			continue
		for i in 2:
			var point:=origin+t*(i*.5+.478)+Y*.037
			b.line(point,point+t*(-.212 if launch else .212)+n*.234*side,.081,IVORY)
	# The streamer is aft of the final wheel stop and clear of a 2.78 m sail.
	var pole:=origin-t*1.306+n*.555
	var base:=Vector3(pole.x,ground-.066,pole.z)
	var tip:=pole+Y*1.417
	b.block(base+Y*.096,Vector3(.392,.224,.334),.057,TAR,yaw)
	b.pipe(base,tip,.028,STEEL,6)
	for i in 3:
		var start:=tip-Y*.12+Vector3.RIGHT*i*.197
		var end:=start+Vector3(.203,-.046+.033*i,0.)
		var drop:=Y*(.12-.024*i)
		b.quad(start+drop,start-drop,end-drop*.8,end+drop*.8,OXIDE if i==0 else (ORANGE if i==2 else IVORY))
	if not launch:
		if level>.4:
			# The tide station deck sits above the guardrail. Use a ladder
			# inside the stopping end rather than a post under either wing.
			for side:float in [-1.,1.]:
				var foot:=a-t*.086+n*.229*side
				b.pipe(foot,foot-Y*level,.031,STEEL,6)
			for j in 7:
				var rung:=a-t*.086-Y*(j+.5)*(level/7.)
				b.beam(rung-n*.23,rung+n*.23,.032,.032,WOOD)
		return
	if layout.airfield.get("tow",false):
		_trailer(b,Vector3(pn.x,ground,pn.y)-t*1.219-n*.259,t,n,yaw)
	else:
		# The deck extends behind the glider, with a marshal in site whites.
		var step:=a-t*.591-n*.168
		b.block(step-Y*.119,Vector3(1.211,.206,.601),.044,WOOD,yaw)
		b.beam(step-Y*.17,a-Y*.54,.094,.111,TAR)
		for side:float in [-1.,1.]:
			var foot:=step+n*.071*side
			b.beam(foot-Y*.02,foot+Y*.234-t*.035,.061,.064,CAB)
			var glove:=foot+t*.149+Y*(.385+side*.126)
			b.beam(foot+Y*.391,glove,.052,.053,IVORY)
			b.block(glove,Vector3(.054,.072,.048),.01,TAR)
		b.block(step+Y*.303,Vector3(.126,.209,.174),.037,OXIDE,yaw)
		b.pipe(step+Y*.409,step+Y*.498,.055,WOOD,7)
		b.pipe(step+Y*.473,step+Y*.531,.071,IVORY,7,.046)

static func _trailer(b:Batch,p:Vector3,t:Vector3,n:Vector3,yaw:float):
	var bed:=p+Y*.233
	b.block(bed,Vector3(.867,.109,.558),.028,STEEL,yaw)
	for side:float in [-1.,1.]:
		var hub:=p+n*.275*side+Y*.145
		b.pipe(hub,hub+n*.102*side,.144,TAR,11)
		b.pipe(hub+n*.103*side,hub+n*.11*side,.079,WOOD,8)
		var support:=bed+n*.214*side
		b.beam(support,support+Y*.205,.047,.082,OXIDE)
		b.pipe(support+Y*.202,support+Y*.202+n*.038*side,.171,OXIDE,10)
		b.beam(bed-.397*t+n*.207*side,bed-.815*t,.054,.061,TAR)
		b.beam(bed+t*.381+n*.205*side,p+t*.381+n*.205*side,.062,.059,STEEL)
	b.pipe(bed+Y*.205-n*.214,bed+Y*.205+n*.214,.123,TAR,10)
	for i in 5:
		var reel:=bed+Y*.205+n*(i-2)*.067
		b.pipe(reel,reel+n*.046,.128,WOOD,10)
	Ticket.ticket(b,bed+t*.304+Y*.062,t*.106,n*.152,6)
