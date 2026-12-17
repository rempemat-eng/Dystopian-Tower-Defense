extends Node3D
## The crane is geared for a single impact pass. Return over the
## bonnet with the suspended ball hoisted, then lower it after traffic.
signal cue(name:String)
const TITLE:="Wrecking ball"
const KIND:="crew"
const PEER:="blade"
const RULE:="A slow sweep shoves a queue back, even a heavy cab. Misses aircraft."
const REACH:=1.7
const WIDTH:=6.8
const STOP:="limekiln"
const B=preload("res://src/quarry_mesh.gd")
const Hand=preload("res://src/shift_hands.gd")
const Finish=preload("res://src/district_finish.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const STEEL:=Color("444841")
const SHADE:=Color("272922")
const LIGHT:=Color("aaa18b")
const RUST:=Color("8b4f2f")
const PINE:=Color("795e43")
const GALV:=Color("87897a")
const OCHRE:=Color("aa7535")
# Same salvage primer as the saw crew, exposed iron on the bearing faces.
const GREEN:=Color("48573b")
const PRIMER:=Color("64563f")
const CORD:=Color("302d28")
const CANVAS:=Color("d4c69b")
const SIDE:=[-1.,1.]
const TOP:=Vector3(-.18,1.49,0.)
const WIND:=Vector3(-.417,.762,0.)
const HIT:=34./12.
var refit:int
var boom:Node3D
var pivot:Node3D
var winch:Node3D
var pulley:Node3D
var operator:=Hand.new()
var chain:Node3D
var links:Array[Node3D]=[]
var radius:=.297
var crown:Vector3
var sparks:Array[MeshInstance3D]=[]
var before:=-.01

func _node(parent:Node3D,p:Vector3)->Node3D:
	var n:=Node3D.new()
	parent.add_child(n)
	n.position=p
	return n

func _metal(parent:Node3D,b:B,id:String):
	return Hand.piece(parent,b,"Arcade"+id+str(refit))

func _init(branch:int=-1,stage:int=0):
	refit=branch
	if not stage:stage=1 if branch<0 else 6
	if refit==0:radius=.318
	crown=Vector3(REACH,2.19 if refit==1 else 1.84,0.)
	pivot=_node(self,Vector3.ZERO)
	_base()
	_boom()
	_weight(stage)
	if stage>1:_tackle(stage)
	Finish.dress(self,PEER,"",true)
	for i in 16:
		var bits:=B.new()
		if i%3:
			bits.pipe(Vector3.ZERO,.054*X,.009,Color("ffb34b"),5,.002)
		else:
			bits.block(Vector3.ZERO,Vector3(.046,.032,.025),.01,RUST if i%2 else STEEL)
		var piece:=bits.finish("Scale",i%3!=0)
		add_child(piece)
		sparks.append(piece)
	pose(0.,Vector3(REACH,.52,0.))

func _tackle(stage:int):
	# Bolt the auxiliary hoist and its oil reservoir to the rotating
	# counterweight, away from the operator's ladder and the chain path.
	var b:=B.new()
	var axle:=Vector3(-.601,.676,.629)
	b.block(axle-Z*.107,Vector3(.237,.345,.044),.015,GREEN)
	b.pipe(axle-Z*.105,axle+.066*Z,.118,SHADE,18)
	for end:float in [-.074,.067]:
		b.pipe(axle+Z*end,axle+Z*(end+.015),.147,GALV,20)
	for i in 7:
		var p:=axle+Z*(i*.017-.051)
		b.pipe(p,p+.013*Z,.124,STEEL if i!=5 else RUST,18)
	b.pipe(axle+Z*.078,axle+Z*.094,.096,STEEL,20)
	for j in 4:
		var spoke:=X.rotated(Z,j*PI*.5+.25)
		b.beam(axle+Z*.095,axle+Z*.095+spoke*.086,.021,.02,OCHRE)
	b.pipe(axle+Z*.095,axle+Z*.126,.039,LIGHT,7)
	b.beam(axle-.13*Y,axle-Y*.204-Z*.121,.047,.052,STEEL)
	if stage>=3:
		var sole:=Vector3(-.856,.45,.204)
		b.block(sole,Vector3(.306,.077,.335),.016,GALV)
		for d:float in SIDE:
			var stay:=sole+Z*d*.125
			b.beam(stay-X*.112,stay+X*.136+Y*.177,.042,.035,STEEL)
		preload("res://src/regional/line/refit_shapes.gd").flask(b,sole+Y*.039,.521,.112,GREEN)
		var port:=sole+Y*.537+Z*.084
		b.pipe(port,port+Z*.17,.022,SHADE,8)
		b.pipe(port+Z*.17,axle-Z*.083+Y*.077,.022,STEEL,8)
	if stage>=5:
		var heel:=Vector3(.264,.57,0.)
		var axis:=heel.direction_to(crown)
		var normal:=Vector3(-axis.y,axis.x,0.)
		for s:float in SIDE:
			if refit==0:
				# Hydraulic brake and ram rod lie outboard of the lattice.
				var p:=heel.lerp(crown,.28)+Z*.169*s
				b.pipe(p,p+axis*.54,.073,GREEN,12)
				for collar:float in [.068,.416]:
					b.pipe(p+axis*collar,p+axis*(collar+.024),.076,PRIMER,14)
				var bleed:=p+axis*.044+Z*.066*s
				var elbow:=bleed+Z*.033*s
				b.pipe(bleed,elbow,.018,OCHRE)
				b.pipe(elbow,elbow-axis*.171,.012,CORD)
				b.pipe(elbow-axis*.171,heel+Z*.149*s,.012,CORD)
				b.pipe(p+axis*.512,p+axis*.572,.078,STEEL,12)
				b.pipe(p+axis*.57,p+axis*.824,.031,LIGHT,10)
				for tip:Vector3 in [p,p+axis*.827]:
					b.pipe(tip+Z*.055*s,tip-Z*.118*s,.051,GALV,8)
					b.beam(tip-Z*.078*s,tip-Z*.078*s+normal*.108,.047,.053,STEEL)
			else:
				# External guys spread the longer jib's load to both cheeks.
				var hanger:=crown+Z*.291*s-axis*.513
				var anchor:=heel+X*.242+Z*.346*s-Y*.14
				b.pipe(anchor,hanger,.028,GALV,10)
				var lift:=anchor.direction_to(hanger)
				b.pipe(anchor,anchor+lift*.68,.064,GREEN,12)
				b.pipe(anchor+lift*.585,anchor+lift*.683,.067,STEEL,14)
				b.pipe(anchor+lift*.669,anchor+lift*.699,.056,PRIMER,14)
				b.pipe(anchor,anchor-Y*.052,.073,STEEL,10)
				b.beam(hanger,crown-axis*.513,.066,.077,STEEL)
				b.pipe(hanger-Z*.065,hanger+Z*.065,.071,OCHRE,10)
	if stage==6:
		for s:float in SIDE:
			if refit==0:
				# Keep the brakes outboard of the swinging chain. Bolt
				# each one to a fixed cheek outside the turning sheave.
				var p:=crown+Z*.231*s
				b.pipe(crown+Z*.115*s,p,.043,STEEL,14)
				b.pipe(p,p+.092*Z*s,.141,GALV,18)
				b.pipe(p+.092*Z*s,p+.116*Z*s,.115,GREEN,18)
				b.pipe(p+.116*Z*s,p+.146*Z*s,.049,OCHRE,8)
			else:
				var top:=TOP+Y*.236+Z*.122*s
				b.beam(TOP+Z*.122*s,top,.058,.044,GREEN)
				b.beam(top,crown+Z*.130*s,.031,.036,GALV)
				b.beam(top,Vector3(-.644,.916,.122*s),.039,.044,STEEL)
				b.pipe(top-Z*.046,top+Z*.046,.084,PRIMER,12)
				b.pipe(top+Z*.046*s,top+Z*.061*s,.061,OCHRE,12)
				b.pipe(top+Z*.061*s,top+Z*.07*s,.031,STEEL,6)
	_metal(pivot,b,"CableTackle"+str(stage))

func _base():
	var b:=B.new()
	# Through bolts and twin rail sleepers take the overturning load.
	for s:float in SIDE:
		var rail:=s*Z*.492
		b.block(rail+Y*.055,Vector3(1.58,.116,.294),.032,PINE)
		b.block(rail+Y*.144,Vector3(1.44,.065,.18),.012,STEEL)
		for x:float in SIDE:
			var foot:=rail+X*.638*x
			b.block(foot+.154*Y,Vector3(.185,.097,.244),.018,GALV)
			for dz:float in SIDE:
				var stud:=foot+Z*dz*.07
				b.pipe(stud+Y*.2,stud+Y*.238,.028,SHADE,6)
		b.beam(rail+Y*.12-X*.24,-rail+Y*.12+X*.24,.073,.1,STEEL)
	b.pipe(Y*.145,Y*.246,.56,STEEL,32)
	b.pipe(Y*.23,Y*.26,.569,GALV,32)
	b.pipe(Y*.25,Y*.327,.495,SHADE,32)
	for j in 22:
		var at:=X.rotated(Y,j*TAU/22.)*.53
		b.pipe(at+Y*.26,at+Y*.283,.017,RUST if j%5==0 else STEEL,6)
	_metal(self,b,"Footings")
	b=B.new()
	b.block(Y*.37,Vector3(1.414,.126,1.035),.069,GALV)
	b.block(Y*.38,Vector3(1.425,.056,1.043),.068,GREEN)
	# Ballast slabs clamped behind the gearbox. E needs another leaf.
	var leaves:=4 if refit==1 else 3
	for i in leaves:
		var at:=Vector3(-.612-i*.012,.477+i*.119,0)
		b.block(at,Vector3(.237,.115,1.011),.038,[STEEL,GALV,STEEL,PRIMER][i])
		# The winch clears the counterweight tie rods at full slew.
		if i==leaves-1:
			for k:float in [-.313,.313]:
				var toe:=at+Z*k
				b.block(toe+Y*.058,Vector3(.214,.009,.086),.003,GREEN)
				for a:float in [-.064,.064]:
					b.pipe(toe+Y*.054+X*a,toe+Y*.078+X*a,.022,STEEL,6)
		for s:float in SIDE:
			b.block(at+Z*.289*s-X*.12,Vector3(.033,.12,.065),.009,SHADE)
	b.block(Vector3(-.14,.574,-.351),Vector3(.662,.311,.306),.021,STEEL)
	b.block(Vector3(-.15,.748,-.355),Vector3(.661,.066,.328),.022,GREEN)
	for v in 6:
		b.block(Vector3(-.378+.072*v,.565,-.504),Vector3(.035,.154,.014),.005,SHADE)
	var exhaust:=Vector3(-.334,.77,-.405)
	b.pipe(exhaust,exhaust+Y*.29,.033,SHADE)
	b.pipe(exhaust+Y*.29,exhaust+Y*.346-X*.069,.034,STEEL)
	b.pipe(exhaust+Y*.066,exhaust+Y*.22,.049,RUST,12)
	for h:float in [.074,.205]:b.pipe(exhaust+h*Y,exhaust+(h+.016)*Y,.052,GALV,12)
	# Return line from the gearbox down to the slew drive.
	var intake:=Vector3(.141,.646,-.487)
	var corner:=Vector3(.234,.615,-.546)
	var return_end:=Vector3(.414,.399,-.501)
	b.pipe(intake,intake-Z*.047,.033,OCHRE,8)
	b.pipe(intake-Z*.047,corner,.023,CORD,9)
	b.pipe(corner,return_end-Z*.045,.023,CORD,9)
	b.pipe(return_end-Z*.047,return_end,.033,STEEL,8)
	# Wear strips on the service platform and engine hatch.
	for k in 5:
		b.block(Vector3(.29+k*.066,.435,-.291),Vector3(.017,.011,.315),.003,PRIMER if k%2 else STEEL)
	for k:float in [-.392,.101]:
		b.block(Vector3(k,.783,-.347),Vector3(.026,.014,.309),.005,GALV)
	# Near side operator position. Toe plate, slotted brake levers and
	# ladder share the rotating base. Leave the outside face open.
	var foot:=Vector3(-.078,.437,.341)
	b.block(foot-X*.031+.127*Y,Vector3(.114,.028,.18),.011,PINE)
	b.pipe(foot,foot+.132*Y,.041,SHADE)
	b.block(foot-X*.109+.231*Y,Vector3(.035,.158,.173),.01,PINE)
	for x in [-.336,.343]:
		for z in [.185,.487]:
			b.beam(Vector3(x,.42,z),Vector3(x-.041,1.115,z),.03,.033,STEEL)
	b.block(Vector3(-.021,1.127,.344),Vector3(.804,.045,.405),.038,GALV)
	b.block(Vector3(-.021,1.115,.548),Vector3(.728,.056,.018),.007,GREEN)
	for i in 7:
		var x:float=-.32+i*.099
		b.block(Vector3(x,1.156,.338),Vector3(.018,.018,.348),.006,STEEL)
		for z:float in [.191,.481]:
			b.pipe(Vector3(x,1.158,z),Vector3(x,1.171,z),.014,PRIMER if i%3 else RUST,7)
	# A reclaimed patch bridges a split in the back edge of the canopy.
	b.block(Vector3(-.171,1.152,.22),Vector3(.081,.01,.097),.009,PRIMER,.03)
	for x:float in [-.196,-.146]:
		b.pipe(Vector3(x,1.157,.226),Vector3(x,1.166,.226),.012,LIGHT,6)
	for x in [-.203,.05]:
		b.pipe(Vector3(x,.041,.604),Vector3(x,.459,.498),.017,STEEL)
	for i in 4:
		var p:=Vector3(-.207,.098+.102*i,.591-.026*i)
		b.pipe(p,p+X*.257,.012,LIGHT)
	var plate:=Vector3(.431,.481,.528)
	b.block(plate,Vector3(.286,.253,.032),.014,STEEL)
	b.block(plate+Z*.017,Vector3(.259,.224,.01),.014,GREEN)
	b.pipe(plate+Y*.085+X*.04+Z*.025,plate+Z*.025-Y*.023-X*.026,.013,CANVAS)
	b.pipe(plate+Z*.023-Vector3(.029,.041,0),plate+.029*Z-Vector3(.029,.041,0),.047,CANVAS,10)
	for i in refit+1:
		var band:=plate+Vector3(.1-i*.032,-.051,.024)
		b.pipe(band,band+Y*.115,.009,CANVAS)
	_metal(pivot,b,"Cab")
	pivot.add_child(operator)
	operator.task="blade"
	operator.person(operator,foot)

func _drum(at:Vector3,r:float,width:float,id:String)->Node3D:
	var node:=_node(pivot,at)
	var d:=B.new()
	d.pipe(-Z*width,Z*width,r*.75,STEEL,20)
	# Leave a groove in the centre of the sheave for the running line.
	for i in 9:
		var w:float=(width-.032)/4.5
		var z:float=(i-4.5)*w
		d.pipe(Z*z,Z*(z+w*.92),r*(.78 if i==4 else .82),CORD if i%3 else STEEL,20)
	for s:float in SIDE:
		var p:=Z*width*s
		d.pipe(p,p-Z*.031*s,r,GALV,18)
		d.pipe(p,p+Z*.006*s,r*.72,SHADE,18)
		for i in 5:
			d.beam(p,p+X.rotated(Z,i*TAU/5.)*r*.9,.022,.019,OCHRE)
	d.pipe(-Z*(width+.034),Z*(width+.034),r*.24,STEEL,10)
	_metal(node,d,id)
	return node

func _boom():
	var b:=B.new()
	var heel:=Vector3(.264,.57,0)
	var axis:=heel.direction_to(crown)
	var normal:=Vector3(-axis.y,axis.x,0.)
	var bays:=7 if refit==1 else 6
	for s:float in SIDE:
		var z:=Z*s*.122
		var pin:=heel+z
		b.beam(pin,Vector3(.138,.417,z.z),.083,.078,STEEL)
		b.beam(pin,Vector3(.405,.417,z.z),.083,.078,STEEL)
		b.pipe(pin-Z*.083*s,pin+Z*.024*s,.082,STEEL,16)
		b.pipe(pin,pin+Z*.054*s,.039,OCHRE,10)
		# A-frame with a pair of guy straps fixed to the head of the jib.
		b.beam(WIND+z,TOP+z,.046,.046,STEEL)
		b.beam(heel+z,TOP+z,.048,.05,GALV)
		b.pipe(TOP+z,crown+z,.017,STEEL)
		var stay:=(TOP+z).direction_to(crown+z)
		for a:float in [.035,.18]:
			b.pipe(TOP+z+stay*a,TOP+z+stay*(a+.054),.026,RUST if a>.1 else GALV,9)
		b.beam(crown+z*.65,crown+z,.052,.056,STEEL)
		b.pipe(WIND+z,Vector3(-.39,.4,z.z),.044,STEEL)
		b.beam(TOP+z,Vector3(-.658,.5,z.z),.03,.036,GALV)
		for n:float in SIDE:
			var a:=pin+n*.105*normal
			var tip:=crown+z*.65+n*.078*normal
			b.beam(a,tip,.048,.043,OCHRE if n>0. else STEEL)
			b.beam(a.lerp(tip,.17),a.lerp(tip,.36),.05,.045,GREEN)
			if refit==1:
				b.beam(a.lerp(tip,.67),a.lerp(tip,.81),.06,.066,GREEN)
		for i in bays:
			var p:=heel.lerp(crown,float(i)/bays)+z*(1.-i*.35/bays)
			var q:=heel.lerp(crown,float(i+1)/bays)+z*(1.-(i+1)*.35/bays)
			var off:=normal*(.096 if i%2==0 else -.096)
			b.beam(p+off,q-off,.026,.027,GALV)
			var joint:=p+off+Z*.032*s
			b.pipe(p+off,joint,.024,STEEL,7)
			b.pipe(joint,joint+Z*.011*s,.013,LIGHT if i%3 else RUST,6)
			if i in [0,bays-1]:
				b.beam(p-off,p+off,.033,.034,PRIMER)
				if s>0.:b.pipe(p+off-2.*z*(1.-i*.35/bays),p+off,.015,STEEL)
		b.pipe(crown+z*.64,crown+z*.85,.068,STEEL,16)
	b.pipe(TOP-Z*.15,TOP+Z*.15,.041,GALV)
	var haul:=WIND.direction_to(crown)
	var tangent:=Vector3(-haul.y,haul.x,0.)
	var line:=WIND+tangent*.121
	var end:=crown+tangent*.098
	b.pipe(line,end,.019,CORD,10)
	b.pipe(line+tangent*.015,end+tangent*.015,.006,GALV,7)
	_metal(pivot,b,"Truss")
	winch=_drum(WIND,.138,.117,"Hoist")
	pulley=_drum(crown,.112,.075,"Snatch")
	boom=_node(pivot,crown)
	# The centre of each link stays one pitch below its predecessor.
	# Links feed through the head as the drum winds in, never stretch.
	# Allow the right-hand reach and the last 13 cm of nose contact.
	# The drum takes up the unused links on every shorter strike.
	for i in (37 if refit==1 else 31):
		var k:=B.new()
		for j in 12:
			var a:=TAU*j/12.
			var c:=TAU*(j+1)/12.
			k.pipe(X*.025*cos(a)+Y*.043*sin(a),X*.025*cos(c)+Y*.043*sin(c),.0135,STEEL if j>6 else GALV,7)
		links.append(_metal(boom,k,"Link"))

func _weight(stage:int):
	chain=_node(boom,Vector3.ZERO)
	var b:=B.new()
	var r:=radius
	# Built-up drop weight, two cast hemispheres welded at the equator.
	# Raised ribs follow the casting rather than a painted target decal.
	for j in 16:
		var a:=PI*(j/16.-.5)
		var c:=PI*((j+1)/16.-.5)
		var low:=r*cos(a)
		var high:=r*cos(c)
		var paint:=Color("534c43").lightened(.022*cos(j*2.71)+.033*j/16.)
		b.band(b.ring(0.,r*sin(a),0.,low,low,28),b.ring(0.,r*sin(c),0.,high,high,28),paint)
	for h in [-.085,.073]:
		var belt:=sqrt(r*r-h*h)
		b.pipe(Y*(h-.016),Y*(h+.016),belt+.006,STEEL,28,belt+.004)
		# Light catches the machined lip of the upper weld.
		if h>0.:
			b.pipe(Y*(h+.012),Y*(h+.021),belt+.005,GALV,28,belt+.001)
	for j in (10 if refit==0 else 7):
		var at:=X.rotated(Y,j*TAU/(10 if refit==0 else 7))
		b.pipe(at*(r-.016),at*(r+.021),.041,RUST,7,.032)
		if refit==0:
			for s:float in [-1.,0.,1.]:
				var axis:=at.rotated(at.cross(Y),.46*s)
				b.pipe(axis*(r-.017),axis*(r+.032),.061,STEEL,7)
				b.pipe(axis*(r+.027),axis*(r+.092),.045,LIGHT,6,.021)
	b.pipe(Y*(r-.016),Y*(r+.031),.118,GALV,16,.077)
	b.pipe(Y*(r+.026),Y*(r+.034),.068,PRIMER,12,.057)
	# The clevis straddles the lowest link. Its pin and cotter rotate
	# with the casting instead of hanging in the air on the return stroke.
	var axle:=Y*(r+.066)
	var thru:=Z.rotated(Y,.27)
	for s:float in SIDE:
		b.pipe(axle+thru*.044*s-Y*.052,axle+thru*.044*s,.017,STEEL,8)
	b.pipe(axle-thru*.074,axle+thru*.074,.015,GALV,10)
	b.pipe(axle+thru*.065,axle+thru*.081,.022,OCHRE,6)
	# On Split seam, two shrink-fitted wedge rims score parallel lines.
	# Keep the tooth tips on the same contact radius as Tooth drum.
	if stage==6 and refit==0:
		for side:float in SIDE:
			var shoulder:=Y*side*.078
			var heel:=sqrt(r*r-.078*.078)-.012
			b.pipe(shoulder-.037*Y,shoulder+.037*Y,.354,STEEL,28)
			for s:float in SIDE:
				b.pipe(shoulder+Y*.052*s,shoulder+Y*.032*s,heel,GALV,28,.354)
				b.pipe(shoulder+Y*.031*s,shoulder+Y*.008*s,.354,RUST,32,.385)
			b.pipe(shoulder-Y*.009,shoulder+Y*.009,.388,LIGHT,32)
			for k in 10:
				var radial:=X.rotated(Y,(k+.5)*TAU/10.)
				var at:=shoulder+radial*.332+Y*.035*side
				b.pipe(at,at+Y*.021*side,.018,STEEL,6)
	_metal(chain,b,"Cast"+str(stage) if refit==0 else "Cast")

# Compatible with the cut runner. Contact at frame 34, a short backward
# displacement on impact, then the tanker gathers speed again.
func offset(t:float)->float:
	# The 2 m Bowser is centred on its axle pair. Hit the bumper, not
	# the centre of its tank. The hit spends the swing on contact.
	var nose:=.968+radius+(.078 if refit==0 else 0.)
	var recoil:=.43 if refit==0 else .55
	if t<HIT:return nose+(HIT-t)*.67
	var lean:=1.-pow(1.-clampf((t-HIT)/.32,0.,1.),2.)
	var drive:=maxf(0.,t-3.33)
	return nose+recoil*lean-drive*2.65*smoothstep(0.,.78,drive)

func pose(seconds:float,_target:Vector3):
	var t:=seconds
	var wind:=smoothstep(.17,1.72,t)
	var settle:=smoothstep(4.19,6.,t)
	var reach:=1.07 if refit==1 else .68 if refit==0 else .93
	var swing:float
	if t<2.01:swing=lerpf(.32,reach,wind)
	elif t<HIT:swing=reach*cos(.5*PI*(t-2.01)/(HIT-2.01))
	else:
		var after:=t-HIT
		var rebound:float=reach*.28*exp(-after*1.18)*sin(after*4.5)
		swing=lerpf(rebound,.32,settle)
	# A passing Bowser is taller than the reeved position. Slew over the
	# verge before it picks up speed. Return only once the tail is clear.
	var parked:=1.28 if refit==1 else 1.2
	var recover:=smoothstep(3.02,3.76,t)-smoothstep(5.18 if refit==1 else 5.35,6.,t)
	var length:=crown.y-.49-.68*recover
	pivot.rotation.y=.18*swing+parked*recover
	boom.rotation.x=swing
	chain.position=-Y*length
	var run:=length-radius-.055
	for i in links.size():
		var link:=links[i]
		var y:=run-.061*i
		link.visible=y>=-.038
		link.position=-Y*y
		link.rotation.y=i%2*PI*.5+.27
	var spool:=recover*7.+1.5*wind-1.5*smoothstep(2.,3.5,t)
	winch.rotation.z=spool
	pulley.rotation.z=spool*1.26
	var dt:=t-HIT
	var strike:=exp(-maxf(dt,0.)*13.) if dt>=0. else 0.
	operator.pose(strike*.69,(wind-smoothstep(1.94,2.25,t))*.8+recover*.66,sin(t*3.))
	for i in sparks.size():
		var bit:=sparks[i]
		var u:=dt-.008*(i%4)
		bit.visible=u>=0. and u<.35
		if not bit.visible:continue
		var v:=Vector3(.7*sin(i*4.1),1.06+.25*(i%6),.55+.24*(i%5))
		bit.position=X*REACH+Y*.5+Z*radius+v*u-Y*(7.*u*u)
		bit.rotation=Vector3(u*7.,i*2.1+5.*u,i*1.1+7.*u)
	if before<.24 and t>=.24:cue.emit("winch")
	if before<HIT and t>=HIT:
		cue.emit("impact")
		cue.emit("shunt")
	if before<3.68 and t>=3.68:cue.emit("tow")
	before=t
