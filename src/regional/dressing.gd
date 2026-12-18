extends RefCounted
## Low ground dressing for the survey stops: loose stone, dry scrub, tufts,
## stains, ruts, cracks and small scrap. Placement comes from
## tools/dressing_survey.gd and tools/dressing_pack.py, so loading a stop
## only builds the geometry. Buildable ground only takes flat or very low
## pieces that a crew's footing covers. Nothing stands within 1.6 m of a
## road centreline or on a build plot.
const B=preload("res://src/fieldworks.gd")
const Data=preload("res://src/regional/dressing_data.gd")
const Geology=preload("res://src/geology.gd")
const Y:=Vector3.UP
enum {ROCK,PEBBLES,SCRUB,TUFT,STAIN,RUT,CRACK,PLANK,PIPE,TYRE,DRUM,SNOWROCK,OUTCROP,SNOWCROP,BUSHCROP,HEAP}
const STRIDE:=11
# The survey turns this off so it never mistakes dressing for scenery.
static var enabled:=true

static func lay(site:String)->MeshInstance3D:
	if not enabled or not Data.SITES.has(site):return null
	var data:PackedFloat32Array=Data.SITES[site]
	var b:=B.new()
	var stones:=Geology.new(hash(site)&0xffff)
	var rng:=RandomNumberGenerator.new()
	rng.seed=hash(site+"dressing")
	for i in range(0,data.size(),STRIDE):
		var kind:=int(data[i])
		var p:=Vector3(data[i+1],data[i+2],data[i+3])
		var a:float=data[i+4]
		var h:float=data[i+5]
		var yaw:float=data[i+6]
		var paint:=Color(data[i+7],data[i+8],data[i+9])
		var ground:=Color.from_rgba8(int(data[i+10])>>16&255,int(data[i+10])>>8&255,int(data[i+10])&255)
		var first:int=b.verts.size()
		match kind:
			ROCK,SNOWROCK:_rock(b,stones,p,a,h,yaw,paint,ground,kind==SNOWROCK)
			PEBBLES:_pebbles(b,rng,p,a,paint,ground)
			SCRUB:_scrub(b,rng,p,a,h,paint,ground)
			TUFT:_tuft(b,rng,p,a,h,paint)
			STAIN:_stain(b,rng,p,a,yaw,paint,ground)
			RUT:_rut(b,rng,p,a,h,yaw,paint,ground)
			CRACK:_crack(b,rng,p,a,yaw,paint)
			PLANK:_plank(b,p,a,yaw,paint,ground)
			PIPE:_pipe(b,p,a,h,yaw,paint,ground)
			TYRE:_tyre(b,p,a,paint,ground)
			DRUM:_drum(b,p,a,yaw,paint,ground)
			OUTCROP,SNOWCROP,BUSHCROP:_outcrop(b,stones,rng,p,a,h,yaw,paint,ground,kind)
			HEAP:_heap(b,rng,p,a,yaw,paint,ground)
		# The site finish reads alpha zero as ground and stone, painted as
		# laid. Alpha one is a built prop, weathered with splash at its foot.
		if kind in [ROCK,SNOWROCK,PEBBLES,STAIN,RUT,CRACK]:
			for k in range(first,b.verts.size()):b.colors[k].a=0.
	if b.verts.is_empty():return null
	var body:=b.finish("Ground dressing")
	return body

# A soft darker footing so a piece sits in the ground at every quality.
static func _contact(b,p:Vector3,rx:float,rz:float,yaw:float,ground:Color,depth:=.22):
	var ring:=PackedVector3Array()
	var dark:=ground.darkened(depth)
	var centre:=p+Y*.003
	for k in 10:
		var t:=TAU*k/10.
		ring.append(centre+Vector3(cos(t)*rx,0.,sin(t)*rz).rotated(Y,yaw))
	var edge:=ground.darkened(depth*.15)
	dark.a=0.
	edge.a=0.
	for k in 10:
		b.triangle(centre,ring[k],ring[(k+1)%10],dark)
		b.colors[-1]=edge
		b.colors[-2]=edge

static func _rock(b,stones,p:Vector3,r:float,h:float,yaw:float,paint:Color,ground:Color,snow:bool):
	_contact(b,p,r*1.45,r*1.15,yaw,ground)
	var face:=paint.darkened(.18)
	var crest:=Color("e7ecef") if snow else paint.lightened(.16)
	stones.stone(b,p-Y*.04,r,r*.78,h+.04,yaw,paint.darkened(.32),face,crest)

static func _pebbles(b,rng:RandomNumberGenerator,p:Vector3,spread:float,paint:Color,ground:Color):
	const Wear=preload("res://src/asphalt.gd")
	for k in rng.randi_range(4,9):
		var q:=p+Vector3(rng.randfn(0.,spread*.5),0.,rng.randfn(0.,spread*.5))
		var size:=rng.randf_range(.03,.075)
		var dx:=Vector3.RIGHT.rotated(Y,rng.randf_range(-PI,PI))*size
		var dz:=dx.cross(Y)*rng.randf_range(.55,.9)
		var tone:=paint.lerp(ground,rng.randf_range(.1,.5)).darkened(rng.randf_range(-.08,.12))
		Wear.stone(b,q-Y*.02,dx,dz,.02+size*rng.randf_range(.35,.7),tone,tone.darkened(.25))

# Dry brush: twigs from a buried crown, longest on the windward side.
static func _scrub(b,rng:RandomNumberGenerator,p:Vector3,r:float,h:float,paint:Color,ground:Color):
	_contact(b,p,r*1.2,r*1.05,0.,ground,.3)
	var crown:=p+Y*.01
	for k in rng.randi_range(18,26):
		var t:=rng.randf_range(0.,TAU)
		var reach:=r*rng.randf_range(.45,1.)
		var tip:=crown+Vector3(cos(t)*reach,h*rng.randf_range(.55,1.),sin(t)*reach)
		var bend:=crown.lerp(tip,.5)+Y*h*.2
		var tone:=paint.darkened(rng.randf_range(-.12,.24))
		b.line(crown,bend,.046,tone.darkened(.25))
		b.line(bend,tip,.034,tone)

static func _tuft(b,rng:RandomNumberGenerator,p:Vector3,r:float,h:float,paint:Color):
	for k in rng.randi_range(6,10):
		var t:=rng.randf_range(0.,TAU)
		var tip:=p+Vector3(cos(t)*r*rng.randf_range(.4,1.),h*rng.randf_range(.6,1.),sin(t)*r*rng.randf_range(.4,1.))
		b.line(p+Y*.004,tip,.024,paint.darkened(rng.randf_range(-.08,.2)))

static func _stain(b,rng:RandomNumberGenerator,p:Vector3,r:float,yaw:float,paint:Color,ground:Color):
	var centre:=p+Y*.004
	var n:=14
	var inner:=PackedVector3Array()
	var outer:=PackedVector3Array()
	for k in n:
		var t:=TAU*k/n
		var reach:=r*rng.randf_range(.66,1.)
		var dir:=Vector3(cos(t),0.,sin(t)*.74).rotated(Y,yaw)
		inner.append(centre+dir*reach*.5)
		outer.append(centre+dir*reach)
	var mid:=paint.lerp(ground,.25)
	for k in n:
		var j:=(k+1)%n
		b.triangle(centre,inner[k],inner[j],paint)
		b.colors[-2]=mid
		b.colors[-1]=mid
		b.quad(inner[k],outer[k],outer[j],inner[j],mid)
		b.colors[-5]=ground
		b.colors[-4]=ground
		b.colors[-3]=ground

# A two-wheel track on a gentle arc. Flat, so any crew can stand on it.
static func _rut(b,rng:RandomNumberGenerator,p:Vector3,length:float,bend:float,yaw:float,paint:Color,ground:Color):
	var d:=Vector3.RIGHT.rotated(Y,yaw)
	var n:=d.cross(Y)
	for side:float in [-.3,.3]:
		var last:=Vector3.INF
		for k in 25:
			var u:=k/24.-.5
			var q:=p+d*u*length+n*(side+bend*(1.-4.*u*u))+Y*.005
			if last.is_finite() and rng.randf()>.05:
				var fade:=smoothstep(.5,.36,absf(u))
				var tone:=ground.lerp(paint,fade).darkened(rng.randf_range(-.02,.05))
				b.line(last,q,.2,ground.lerp(tone,.55))
				b.line(last+Y*.001,q+Y*.001,.12,tone)
			last=q

static func _crack(b,rng:RandomNumberGenerator,p:Vector3,length:float,yaw:float,paint:Color):
	var a:=p+Y*.005
	var dir:=Vector3.RIGHT.rotated(Y,yaw)
	var steps:=int(clampf(length/.12,3,12))
	for k in steps:
		dir=dir.rotated(Y,rng.randf_range(-.6,.6))
		var end:=a+dir*length/steps
		b.line(a,end,.036,paint)
		if rng.randf()<.3:
			var spur:=dir.rotated(Y,rng.randf_range(.7,1.3)*(1 if rng.randf()<.5 else -1))
			b.line(end,end+spur*length*.22,.026,paint)
		a=end

# A boulder group like the ones on the first stop, so the later ground
# casts the same depth. The map keeps crews 1.32 m from its centre.
static func _outcrop(b,stones,rng:RandomNumberGenerator,p:Vector3,r:float,snag:float,yaw:float,paint:Color,ground:Color,kind:int):
	const Wear=preload("res://src/asphalt.gd")
	var first:int=b.verts.size()
	_contact(b,p,r*1.25,r*1.05,yaw,ground,.34)
	var snow:=kind==SNOWCROP
	var base:=paint.darkened(.34)
	var crest:=Color("e9eef1") if snow else paint.lightened(.22)
	var lean:=Vector3.RIGHT.rotated(Y,yaw)
	var stone_from:int=b.verts.size()
	for k in range(first,stone_from):b.colors[k].a=0.
	# Three or four bedded stones, the first the tallest, so the group
	# throws a shadow that reads at play zoom.
	var big:=rng.randi_range(3,4)
	for k in big:
		var at:=p if k==0 else p+lean.rotated(Y,TAU*k/big+rng.randf_range(-.35,.35))*r*rng.randf_range(.34,.6)
		var size:=r*(rng.randf_range(.5,.6) if k==0 else rng.randf_range(.3,.44))
		var tall:=minf(.78,size*rng.randf_range(1.,1.4) if k==0 else size*rng.randf_range(.7,1.1))
		stones.stone(b,at-Y*.06,size,size*rng.randf_range(.7,.86),tall+.06,rng.randf_range(-PI,PI),
			base,paint.darkened(rng.randf_range(0.,.14)),crest)
	for k in rng.randi_range(5,8):
		var at:=p+lean.rotated(Y,rng.randf_range(-PI,PI))*r*rng.randf_range(.6,1.)
		var size:=rng.randf_range(.08,.18)
		stones.stone(b,at-Y*.03,size,size*.8,size*rng.randf_range(.55,.95)+.03,rng.randf_range(-PI,PI),
			base,paint.darkened(rng.randf_range(.04,.18)),crest)
	var loose_from:int=b.verts.size()
	for k in rng.randi_range(8,13):
		var at:=p+lean.rotated(Y,rng.randf_range(-PI,PI))*r*rng.randf_range(.7,1.2)
		var size:=rng.randf_range(.03,.07)
		var dx:=Vector3.RIGHT.rotated(Y,rng.randf_range(-PI,PI))*size
		var tone:=paint.lerp(ground,rng.randf_range(.2,.5))
		Wear.stone(b,at-Y*.02,dx,dx.cross(Y)*rng.randf_range(.55,.9),.02+size*.6,tone,tone.darkened(.25))
	for k in range(loose_from,b.verts.size()):b.colors[k].a=0.
	if kind==BUSHCROP:
		for k in rng.randi_range(3,5):
			var at:=p+lean.rotated(Y,rng.randf_range(-PI,PI))*r*rng.randf_range(.5,1.)
			var size:=rng.randf_range(.18,.32)
			_dome(b,at,size,size*rng.randf_range(.8,1.),size*rng.randf_range(.8,1.1),Color("4d6a2f").darkened(rng.randf_range(-.1,.18)),ground)
	elif snag>0.:
		_snag(b,rng,p+lean.rotated(Y,2.3)*r*.62,snag,rng.randf_range(-PI,PI),snow)

# A dead tree in a crack of the rock, the same build as the first stop's.
static func _snag(b,rng:RandomNumberGenerator,base:Vector3,h:float,angle:float,snow:bool):
	var wood:=Color("5f5248") if snow else Color("70533b")
	var pale:=Color("8d8379") if snow else Color("997759")
	for i in 6:
		var outward:=Vector3.RIGHT.rotated(Y,angle+i*.98+rng.randf_range(-.19,.27))*h
		var root:=base+outward*rng.randf_range(.096,.184)+Y*.087
		b.pipe(base+Y*h*.171,root,.058,wood,6,.041)
		b.pipe(root,base+outward.rotated(Y,.23)*rng.randf_range(.243,.357),.041,wood,6,.012)
	for i in 8:
		var run:=Vector3.RIGHT.rotated(Y,angle+i*.771+rng.randf_range(-.56,.933))
		var tip:=base+Y*h*rng.randf_range(.082,.154)+run*rng.randf_range(.018,.055)
		var r:=h*(.069-.0067*i)
		b.pipe(base-Y*.012,tip,r,wood.lerp(pale,rng.randf()*.51),8,r*.79)
		if i and i<7:
			var side:=run.rotated(Y,rng.randf_range(-1.45,1.27))
			var spread:=h*rng.randf_range(.022,.051)
			for j in rng.randi_range(2,5):
				var q:=tip+side*spread+Y*h*rng.randf_range(.008,.148)
				b.pipe(tip,q,.039-.007*j,pale if j==3 else wood,6,.027-.006*j)
	# The trunk proper: lean, fork and two thin crowns.
	var top:=base+Vector3.RIGHT.rotated(Y,angle)*h*.12+Y*h*.62
	b.pipe(base,top,h*.052,wood,8,h*.032)
	for k in 3:
		var tip:=top+Vector3.RIGHT.rotated(Y,angle+k*2.1+rng.randf_range(-.4,.4))*h*rng.randf_range(.16,.3)+Y*h*rng.randf_range(.22,.38)
		b.pipe(top,tip,h*.03,wood.lerp(pale,.3),6,h*.008)

# A low shrub: three rings stepping in to a cap, darker underneath.
static func _dome(b,p:Vector3,rx:float,rz:float,h:float,paint:Color,ground:Color):
	_contact(b,p,rx*1.15,rz*1.15,0.,ground,.32)
	var rings:=[]
	for step in [[0.,.82],[.38,1.],[.74,.78],[.95,.34]]:
		rings.append(b.ring(p.x,p.y+h*step[0],p.z,rx*step[1],rz*step[1],7,.3))
	for k in 3:
		b.band(rings[k],rings[k+1],paint.darkened(.24-.1*k))
	b.cap(rings[3],paint.lightened(.08))

# Yard scrap: broken slab, rebar, a tyre stack, drums and a sheet of roofing.
static func _heap(b,rng:RandomNumberGenerator,p:Vector3,r:float,yaw:float,paint:Color,ground:Color):
	_contact(b,p,r*1.2,r*1.,yaw,ground,.32)
	var lean:=Vector3.RIGHT.rotated(Y,yaw)
	var side:=lean.cross(Y)
	var concrete:=Color("9d988c")
	for k in rng.randi_range(4,6):
		var at:=p+lean.rotated(Y,rng.randf_range(-PI,PI))*r*rng.randf_range(0.,.55)
		var size:=Vector3(rng.randf_range(.22,.42),rng.randf_range(.08,.15),rng.randf_range(.16,.3))
		b.block(at+Y*(size.y*.5-.02+(.06 if k>2 else 0.)),size,.03,concrete.darkened(rng.randf_range(0.,.22)),rng.randf_range(-PI,PI))
		if rng.randf()<.6:
			var root:=at+Y*.08
			b.pipe(root,root+Vector3(rng.randf_range(-.12,.12),rng.randf_range(.14,.26),rng.randf_range(-.12,.12)),.009,Color("6e4129"),5)
	var stack:=p+side*r*.55
	for k in rng.randi_range(1,3):
		var y:=k*.062
		b.pipe(stack+Y*y,stack+Y*(y+.058),.15,Color("2b2826").darkened(rng.randf_range(0.,.1)),12)
		b.cap(b.ring(stack.x,stack.y+y+.06,stack.z,.075,.075,10),Color("1d1b1a"))
	var drum:=p-side*r*.5+lean*r*.2
	b.pipe(drum,drum+Y*.23,.088,paint,10)
	b.cap(b.ring(drum.x,drum.y+.232,drum.z,.088,.088,10,.3),paint.lightened(.1))
	for band_y in [.06,.17]:
		b.pipe(drum+Y*band_y,drum+Y*(band_y+.012),.091,paint.darkened(.22),10)
	if rng.randf()<.7:
		_drum(b,p-lean*r*.55,.088,yaw+rng.randf_range(-.6,.6),Color("41595a") if paint.r>.4 else Color("74452f"),ground)
	var foot:=p+lean*r*.6
	b.beam(foot-side*.18,foot-side*.18+Vector3(-.12,.24,0.).rotated(Y,yaw),.38,.012,Color("8a5233"))
	for k in 2:
		b.box(p+lean.rotated(Y,rng.randf_range(-PI,PI))*r*rng.randf_range(.5,.85),Vector3(rng.randf_range(.4,.6),.022,.085),
			Color("6b5541").darkened(rng.randf_range(0.,.2)),rng.randf_range(-PI,PI))

static func _plank(b,p:Vector3,length:float,yaw:float,paint:Color,ground:Color):
	_contact(b,p,length*.55,.09,yaw,ground,.16)
	b.box(p+Y*.004,Vector3(length,.022,.085),paint,yaw)

static func _pipe(b,p:Vector3,length:float,r:float,yaw:float,paint:Color,ground:Color):
	var d:=Vector3.RIGHT.rotated(Y,yaw)*length*.5
	_contact(b,p,length*.55,r*1.6,yaw,ground,.18)
	b.pipe(p-d+Y*r,p+d+Y*r,r,paint,8)

static func _tyre(b,p:Vector3,r:float,paint:Color,ground:Color):
	_contact(b,p,r*1.2,r*1.2,0.,ground,.2)
	b.pipe(p,p+Y*.06,r,paint,12)
	var hub:PackedVector3Array=b.ring(p.x,p.y+.062,p.z,r*.52,r*.52,10)
	b.cap(hub,paint.lightened(.12))

static func _drum(b,p:Vector3,r:float,yaw:float,paint:Color,ground:Color):
	var d:=Vector3.RIGHT.rotated(Y,yaw)*.17
	_contact(b,p,.24,r*1.5,yaw,ground,.2)
	b.pipe(p-d+Y*r,p+d+Y*r,r,paint,10)
	b.pipe(p-d*.62+Y*r,p-d*.55+Y*r,r*1.04,paint.darkened(.2),10)
	b.pipe(p+d*.55+Y*r,p+d*.62+Y*r,r*1.04,paint.darkened(.2),10)
