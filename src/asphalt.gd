extends RefCounted
## Static wear on the four roads. Work in the local sRGB or linear batch.
const Batch = preload("res://src/props.gd")
const UP := Vector3.UP
var b: Batch
var rng := RandomNumberGenerator.new()
var tar := Color("211f21")
var rubber := Color("282422")
var oil := Color("242325")
var slick := Color("393a3b")
var repair := Color("393635")
static var field := FastNoiseLite.new()

func _init(srgb_batch:=false):
	if not srgb_batch:
		tar = tar.srgb_to_linear()
		rubber = rubber.srgb_to_linear()
		oil = oil.srgb_to_linear()
		slick = slick.srgb_to_linear()
		repair = repair.srgb_to_linear()

# Sample the same wear field at both sides of each joint, even at merges.
static func _tone(at:Vector3, base:Color) -> Color:
	var fleck := field.get_noise_2d(at.x*309.,at.z*269.)
	var rub := field.get_noise_2d(at.x*73.,at.z*58.)
	return base.darkened(.22*rub+.105*fleck)

static func panel(batch:Batch,a:Vector3,z:Vector3,q:Vector3,p:Vector3,base:Color):
	var tint := _tone(a,base)
	batch.quad(a,z,q,p,tint)
	batch.colors[-5] = _tone(z,base)
	batch.colors[-4] = _tone(q,base)
	batch.colors[-3] = batch.colors[-4]
	batch.colors[-2] = _tone(p,base)

# One continuous paint film. The old stochastic quad per chip cut every
# seam to a different width on each side, including otherwise straight
# dashes. Sample wear at the joint in world space, then share both edge
# positions and the tint across it. Leave genuine gaps where paint flaked.
static func _film(at:Vector3)->Vector3:
	var high:=field.get_noise_2d(at.x*173.,at.z*238.)
	var low:=field.get_noise_2d(71.+at.z*191.,at.x*245.)
	var grade:=field.get_noise_2d(at.x*104.,at.z*126.)
	return Vector3(.434+.098*high,.446+.113*low,.078+.11*grade)

static func stripe(batch:Batch,a:Vector3,z:Vector3,width:float,paint:Color):
	var d:=a.direction_to(z)
	var size:=a.distance_to(z)
	if size<.012:return
	var n:=d.cross(UP).normalized()*width
	if n.is_zero_approx():return
	var layers:=ceili(size/.14)
	var stock:=_film(a)
	var left:=a-n*stock.x
	var right:=a+n*stock.y
	var color:=paint.darkened(stock.z)
	for i in layers:
		var tip:=a.lerp(z,(i+1.)/layers) if i<layers-1 else z
		var ink:=_film(tip)
		var outer:=tip-n*ink.x
		var inner:=tip+n*ink.y
		var next:=paint.darkened(ink.z)
		var chip:=posmod(hash(tip),97)
		if chip:
			# A worn stripe ends in a blunt flake, never a needle point.
			var left_a:=left
			var left_z:=outer
			var right_z:=inner
			var right_a:=right
			if chip<=4:
				if chip%2:
					right_z=outer.lerp(inner,.71)
					right_a=left.lerp(right,.82)
				else:
					left_a=left.lerp(right,.29)
					left_z=outer.lerp(inner,.18)
			batch.quad(left_a,left_z,right_z,right_a,color)
			batch.colors[-5]=next
			batch.colors[-4]=next
			batch.colors[-3]=next
		left=outer
		right=inner
		color=next

# One vehicle passage. Separate contact pressure, slips and intermittent
# shoulder ridges on both wheels share the driver's broad steering movement.
# A second pass diverges through the first imprint before fading out.
func tracks(batch:Batch,route:Array,height:float,soil:Color,ink:Color,stamp:int,as_skid:=false):
	if route.size()<2: return
	var curve := Curve2D.new()
	curve.bake_interval = .066
	for v in route: curve.add_point(v)
	var length := curve.get_baked_length()
	if length<.35: return
	var dice := RandomNumberGenerator.new()
	dice.seed = stamp
	var axis := Vector2.RIGHT
	var ribbon := dice.randf_range(.224,.292)
	var drift := dice.randf_range(.22,.37)*(-1. if stamp%2 else 1.)
	for run in 2:
		var shift := float(stamp%151)+29.*run
		var left := dice.randf_range(.04,.24) if run else 0.
		var right := dice.randf_range(.63,.99) if run else 1.
		var width := dice.randf_range(.037,.054) if as_skid else dice.randf_range(.033,.063)
		for side in [-1.,1.]:
			var at := left*length
			var prev := Vector3.ZERO
			var prev_w := 0.
			var skip_to := -1.
			while at<length*right:
				var t := at/length
				var p := curve.sample_baked(at)
				var ahead := curve.sample_baked(minf(length,at+.183))
				var back := curve.sample_baked(maxf(0.,at-.164))
				if back!=ahead: axis = back.direction_to(ahead)
				var yaw := field.get_noise_2d(shift*51.,at*69.)*.156
				var jitter := field.get_noise_2d(at*218.,shift*71.+side*17.)*.016
				var pressure := field.get_noise_2d(shift*93.+side*19.,at*149.)
				var fade := smoothstep(left,left+.163,t)*(1.-smoothstep(right-.215,right,t))
				var depth := clampf(.61+.57*pressure+dice.randf_range(-.164,.16),.085,.96)*fade
				var delta := drift*(2.2*t-.91) if run else 0.
				var offset:float = side*(ribbon-run*.026)+yaw+jitter+delta
				var current := p+axis.orthogonal()*offset
				var q := Vector3(current.x,height+.003*run+.0007*side,current.y)
				var w := width*(.48+depth)*dice.randf_range(.71,1.26)
				if at>skip_to and dice.randf()<.045: skip_to=at+dice.randf_range(.114,.61)
				if prev!=Vector3.ZERO and at>skip_to and depth>.052 and q.distance_to(prev)>.03:
					var f := prev.direction_to(q)
					var n := f.cross(UP)
					var tint := soil.lerp(ink,depth*(.54 if run else .685))
					batch.quad(prev-n*prev_w,q-n*w,q+n*w,prev+n*prev_w,tint)
					if dice.randf()<depth*.88:
						var shift_n:Vector3 = n*w*.69*side+UP*.001
						batch.line(prev+shift_n,q+shift_n,w*.44,ink.lerp(tint,.63) if as_skid else soil.lightened(.059))
					if not as_skid and dice.randf()<depth*.52:
						var pit := prev.lerp(q,.49)+UP*.0016
						batch.line(pit-n*w*.92,pit+n*w*.75+f*w*.73,w*.48,tint.lerp(ink,.26))
				prev = q
				prev_w = w
				at += dice.randf_range(.102,.213) if as_skid else dice.randf_range(.071,.146)

func lay(batch:Batch, route:Array, height:float, drift:Color, grit:Color, seed_value:int, brakes:Array) -> void:
	b = batch
	rng.seed = seed_value
	var drift_at := rng.randf()
	var patch_at := rng.randf_range(2.,5.)
	var crack_at := rng.randf_range(1.,2.)
	var distance := 0.
	var repairs := PackedVector3Array()
	for i in range(1,route.size()-1):
		var p := Vector3(route[i].x,height,route[i].y)
		var step:Vector2 = route[i+1]-route[i-1]
		var d := Vector3(step.x,0,step.y).normalized()
		var n := d.cross(UP)
		distance += route[i].distance_to(route[i-1])
		# Aggregate and oil spots cluster around loose sections.
		if rng.randf()<.42:
			var q := p+n*rng.randf_range(-.88,.88)
			for j in rng.randi_range(1,6):
				var pos := q+d*rng.randfn(0,.105)+n*rng.randfn(0,.044)
				var run := d*rng.randf_range(.023,.055)
				b.quad(pos,pos+run,pos+run*.74+n*.019,pos+n*.013,grit.darkened(.58) if j%3 else rubber)
		if distance>patch_at:
			patch_at += rng.randf_range(2.4,7.)
			var q := p+n*rng.randf_range(-.48,.48)
			repairs.append(q)
			if rng.randf()>.42: _patch(q,d,n)
			else: _pit(q,d,n,grit)
		if distance>crack_at:
			crack_at += rng.randf_range(1.1,3.7)
			_crack(p+UP*.006,d,n)
		if distance>drift_at:
			drift_at += rng.randf_range(.27,1.38)
			var side := n if rng.randf()>.5 else -n
			# The shoulder drops away outside the painted line. Keep the
			# deposit on the crown, with two blunt, offset ends in the grit.
			var q := p+side*.937+UP*.009
			var depth := rng.randf_range(.042,.235)
			for j in rng.randi_range(5,16):
				var start := q+d*rng.randfn(0,.145)-side*depth*rng.randf_range(-.077,1.04)
				var run := d*rng.randf_range(.05,.152)+side*rng.randf_range(-.031,.024)
				var lip := n*rng.randf_range(.014,.031)
				var tint := drift.lerp(grit,rng.randf()).darkened(rng.randf_range(.1,.36))
				# Weather the two ends into the crown instead of laying
				# opaque brown blades along the kerb.
				var tip := tint.lerp(repair,.77)
				tint=tint.lerp(repair,.32)
				var bend := start+run*.48+side*.007
				b.quad(start-lip*.84,bend-lip,bend+lip,start+lip*.71+run*.035,tint)
				b.colors[-6]=tip
				b.colors[-2]=tip
				b.colors[-1]=tip
				b.quad(bend-lip,start+run-lip*.71,start+run*.93+lip*.82,bend+lip,tint)
				b.colors[-5]=tip
				b.colors[-4]=tip
				b.colors[-3]=tip
				if j%3: continue
				var chip := start+side*rng.randf_range(-.084,.016)
				_spall(chip-UP*.018,d*.041,side*.023,grit.lerp(repair,.42))
	for start in brakes:
		if start>=route.size()-1: continue
		_oil(route[start],route[start+1],height+.004,rng.randf_range(-.256,.304),repairs)
		tracks(batch,route.slice(start,start+rng.randi_range(7,16)),height+.011,repair,rubber,start+seed_value,true)

func _puddle(center:Vector3,d:Vector3,n:Vector3,paint:Color,visible:=true):
	var prev := center+d
	for i in range(1,13):
		var t := TAU*i/12.
		var q := center+d if i==12 else center+(d*cos(t)+n*sin(t))*rng.randf_range(.61,1.19)
		# Oil pools and broken edges share a continuous dark centre.
		# Keep the per-spot random stream and avoid a visible triangle fan.
		var rim:=paint.darkened(rng.randf_range(-.065,.077))
		if not visible:continue
		b.triangle(center,prev,q,paint)
		b.colors[-2]=b.colors[-4] if i>1 else paint
		b.colors[-1]=rim if i<12 else paint
		prev=q

func _oil(pos:Vector2,next:Vector2,h:float,offset:float,repairs:PackedVector3Array):
	var ahead := (next-pos).normalized()
	var d := Vector3(ahead.x,0,ahead.y)
	var n := d.cross(UP)
	var start := Vector3(pos.x,h,pos.y)+n*offset
	# A dark spill crossing a pothole and its broken lip looked like
	# a figure in the lane. Keep brake tracks but let fresh repairs
	# cover the stain. Still sample each drop to preserve later wear.
	var clear:=true
	for patch in repairs:
		if start.distance_squared_to(patch)<.81:
			clear=false
			break
	for j in rng.randi_range(4,9):
		var q := start+d*rng.randf_range(.031,.091)*j+n*rng.randfn(0,.064)
		var r := rng.randf_range(.124,.233)/(1.+j*.85)
		_puddle(q,d*r*.66,n*r*rng.randf_range(.77,1.35),oil.lerp(repair,.49),clear)
		if j<2:
			_puddle(q+n*r*.108+UP*.001,d*r*.48,n*r*.41,slick,clear)

func _patch(q:Vector3,d:Vector3,n:Vector3) -> void:
	var x := d*rng.randf_range(.23,.59)
	var y := n*rng.randf_range(.14,.31)
	b.quad(q-x-y,q+x-y,q+x+y,q-x+y,tar)
	q += UP*.002
	panel(b,q-x*.91-y*.83,q+x*.93-y*.86,q+x*.88+y*.85,q-x*.86+y*.78,repair)
	q+=UP*.002
	b.quad(q-x*.89+y*.45,q-x*.63+y*.59,q-x*.58+y*.8,q-x*.89+y*.81,tar)

func _pit(q:Vector3,d:Vector3,n:Vector3,grit:Color) -> void:
	_puddle(q,d*.261,n*.144,repair.lerp(grit,.29))
	_puddle(q+UP*.002,d*.214,n*.115,tar)
	for j in 3:
		var chip := q+d*rng.randf_range(.23,.46)+n*rng.randf_range(-.18,.18)
		_spall(chip,d*.056,n*.039,rubber)

# A worn flat top and six broken flanks. The bottom can be buried
# to seat loose rock in the sand or set flush with the asphalt.
static func stone(batch:Batch,p:Vector3,d:Vector3,n:Vector3,rise:float,top:Color,edge:Color):
	if d.cross(UP).dot(n)<0:d=-d
	var foot:=PackedVector3Array([p-d*.93-n*.21,p-d*.26-n*.78,p+d*.53-n*.64,
			p+d*.86+n*.12,p+d*.31+n*.75,p-d*.53+n*.58])
	var cap:=PackedVector3Array()
	for i in foot.size():
		cap.append(p.lerp(foot[i],.53 if i%2 else .49)+UP*rise)
	batch.cap(cap,top)
	batch.band(foot,cap,edge)

func _spall(p:Vector3,d:Vector3,n:Vector3,paint:Color):
	# Wear sits above the crown. Extend the foot through the falling
	# verge so even an oblique camera never sees daylight underneath.
	const BED:=.058
	stone(b,p-UP*BED,d,n,BED+minf(.017,n.length()*.42),paint,paint.darkened(.22))

func _crack(p:Vector3,d:Vector3,n:Vector3) -> void:
	var q := p-n*rng.randf_range(.17,.915)
	var tilt := rng.randf_range(-.079,.079)
	# A shared cut through every corner keeps the seal continuous even
	# through abrupt kinks. Narrow the main crack into a hairline.
	var edge := -d*.012
	for j in rng.randi_range(4,11):
		var r := q+n*rng.randf_range(.078,.152)+d*(tilt+rng.randf_range(-.138,.138))
		if (r-p).dot(n)>.98: return
		var taper := -d*lerpf(.012,.006,minf(1.,(j+1.)/10.))
		b.quad(q-edge,r-taper,r+taper,q+edge,tar)
		edge=taper
		if rng.randf()<.285:
			var fork := q
			var t := 1. if rng.randf()<.52 else -1.
			var lip:=n*.009*t
			for k in rng.randi_range(2,6):
				var tip := fork+n*rng.randf_range(-.063,.072)+d*rng.randf_range(.06,.14)*t
				var point:=n*(.008-.00093*k)*t
				b.quad(fork-lip,tip-point,tip+point,fork+lip,tar)
				lip=point
				fork = tip
		q = r
