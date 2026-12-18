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
# Optional filter for shoulder deposits, given a ground point. Survey sites
# set it while laying a road so grit stops where it runs onto another road.
static var keep:=Callable()
static var field := FastNoiseLite.new()

func _init(srgb_batch:=false):
	if not srgb_batch:
		tar = tar.srgb_to_linear()
		rubber = rubber.srgb_to_linear()
		oil = oil.srgb_to_linear()
		slick = slick.srgb_to_linear()
		repair = repair.srgb_to_linear()

# Sample the same wear field at both sides of each joint, even at merges.
# The opaque site shader reserves alpha zero for rock and one for the
# rest of the site. Between .54 and .94 carry the actual surveyed distance
# from the lane centre, including irregularities on each shoulder.
static func _tone(at:Vector3, base:Color, offset:=-1.) -> Color:
	var fleck := field.get_noise_2d(at.x*309.,at.z*269.)
	var rub := field.get_noise_2d(at.x*73.,at.z*58.)
	var tint:=base.darkened(.17*rub+.058*fleck)
	if offset>=0.:tint.a=.54+.25*minf(1.6,offset)
	return tint

static func _paving(v:Vector3, centre:Vector3, base:Color)->Color:
	return _tone(v,base,Vector2(v.x-centre.x,v.z-centre.z).length())

static func panel(batch:Batch,prev:Array,row:Array,index:int,base:Color,reverse:=false):
	var centre:=row.size()>>1
	var f:=index+int(reverse)
	var t:=index+int(not reverse)
	var a:Vector3=prev[f]
	var z:Vector3=row[f]
	var q:Vector3=row[t]
	var p:Vector3=prev[t]
	var start:Vector3=prev[centre]
	var end:Vector3=row[centre]
	# Cast retaining walls at Salt share the cross-section, but are
	# exposed to runoff instead of wheel wear.
	if maxf(absf(z.y-end.y),absf(q.y-end.y))>.08:
		batch.quad(a,z,q,p,base)
		return
	batch.quad(a,z,q,p,_paving(a,start,base))
	batch.colors[-5] = _paving(z,end,base)
	batch.colors[-4] = _paving(q,end,base)
	batch.colors[-3] = batch.colors[-4]
	batch.colors[-2] = _paving(p,start,base)

# One continuous paint film. The old stochastic quad per chip cut every
# seam to a different width on each side, including otherwise straight
# dashes. Sample wear at the joint in world space, then share both edge
# positions and the tint across it. Leave genuine gaps where paint flaked.
static func _film(at:Vector3)->Vector3:
	var high:=field.get_noise_2d(at.x*173.,at.z*238.)
	var low:=field.get_noise_2d(71.+at.z*191.,at.x*245.)
	var grade:=field.get_noise_2d(at.x*104.,at.z*126.)
	return Vector3(.434+.098*high,.446+.113*low,.078+.11*grade)

# Adjacent dashes share the road normal at the seam. If each chord supplies
# its own normal the paint opens into hairline triangles on the outer bend.
static func stripe(batch:Batch,a:Vector3,z:Vector3,width:float,paint:Color,
		enter:=Vector3.ZERO,leave:=Vector3.ZERO):
	var d:=a.direction_to(z)
	var size:=a.distance_to(z)
	if size<.012:return
	var normal:=d.cross(UP).normalized()
	if normal.is_zero_approx():return
	if enter==Vector3.ZERO:enter=normal
	if leave==Vector3.ZERO:leave=normal
	var layers:=ceili(size/.14)
	var left:=Vector3.ZERO
	var right:=Vector3.ZERO
	var color:=paint
	for i in layers+1:
		var t:=i/float(layers)
		var tip:=a.lerp(z,t) if i<layers else z
		var ink:=_film(tip)
		var n:=enter.lerp(leave,t).normalized()*width
		var outer:=tip-n*ink.x
		var inner:=tip+n*ink.y
		var next:=paint.darkened(ink.z)
		var chip:=posmod(hash(tip),97)
		if chip>0 and chip<=4:
			if chip%2:inner=outer.lerp(inner,.71)
			else:outer=outer.lerp(inner,.29)
		if chip and i:
			batch.quad(left,outer,inner,right,color)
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
			var prev_axis:=Vector2.ZERO
			var prev_tint:=soil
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
				var tint:=soil.lerp(ink,depth*(.54 if run else .685))
				if prev!=Vector3.ZERO and at>skip_to and depth>.052 and q.distance_to(prev)>.03:
					var f := prev.direction_to(q)
					var n := f.cross(UP)
					# Take a cut perpendicular to the curve at each sample and
					# reuse it, including its width and shade, on the next span.
					var a:=Vector3(-prev_axis.y,0,prev_axis.x)*prev_w
					var z:=Vector3(-axis.y,0,axis.x)*w
					if as_skid:
						# Keep the sand and asphalt grain through the soft ends
						# of the tread instead of leaving black bars on the lane.
						var middle:=soil.lerp(ink,.19)
						var left_tint:=middle.lerp(prev_tint,.59)
						var right_tint:=middle.lerp(tint,.59)
						left_tint.a=.68
						right_tint.a=.68
						var rim:=soil
						rim.a=.68
						_rub(batch,prev,q,a,z,left_tint,right_tint,rim)
					else:
						batch.quad(prev-a,q-z,q+z,prev+a,tint)
					if dice.randf()<depth*.88:
						var shift_n:Vector3 = n*w*.69*side+UP*.001
						if as_skid:
							var scuff:=prev.lerp(q,.21)+shift_n
							batch.line(scuff,scuff+(q-prev)*.604,w*.31,Color(ink.lerp(tint,.89),.68))
						else:batch.line(prev+shift_n,q+shift_n,w*.44,soil.lightened(.059))
					if not as_skid and dice.randf()<depth*.52:
						var pit := prev.lerp(q,.49)+UP*.0016
						batch.line(pit-n*w*.92,pit+n*w*.75+f*w*.73,w*.48,tint.lerp(ink,.26))
				prev_axis=axis
				prev_tint=tint
				prev = q
				prev_w = w
				at += dice.randf_range(.102,.213) if as_skid else dice.randf_range(.071,.146)

# A tyre leaves its strongest transfer beneath the tread. The dirty
# shoulders lose pressure toward the outside instead of stamping tiles.
static func _rub(batch:Batch,a:Vector3,z:Vector3,u:Vector3,v:Vector3,near:Color,far:Color,soil:Color):
	var left:=soil.lerp(near,.16)
	var right:=soil.lerp(far,.16)
	batch.quad(a-u,z-v,z,a,left)
	batch.colors[-5]=right
	batch.colors[-4]=far
	batch.colors[-3]=far
	batch.colors[-2]=near
	batch.quad(a,z,z+v,a+u,near)
	batch.colors[-5]=far
	batch.colors[-4]=right
	batch.colors[-3]=right
	batch.colors[-2]=left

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
				var tint:=grit.darkened(.58) if j%3 else rubber
				var mid:=pos+run*.52
				b.quad(pos,mid-n*.005,mid+n*.015,pos+n*.009,tint.lerp(repair,.28))
				b.quad(mid-n*.005,pos+run,pos+run+n*.006,mid+n*.015,tint.lerp(repair,.31))
		if distance>patch_at:
			patch_at += rng.randf_range(2.4,7.)
			var q := p+n*rng.randf_range(-.48,.48)
			repairs.append(q)
			var first:=b.verts.size()
			if rng.randf()>.42: _patch(q,d,n)
			else: _pit(q,d,n,grit,not _braking_zone(q,route,brakes))
			# A repair is still pavement. Carry the surveyed tyre and dust
			# channel through it, otherwise the site shader treats it as a prop.
			for k in range(first,b.verts.size()):
				b.colors[k].a=.54+.25*minf(1.6,absf((b.verts[k]-p).dot(n)))
		if distance>crack_at:
			crack_at += rng.randf_range(1.1,3.7)
			_crack(p+UP*.006,d,n)
		if distance>drift_at:
			drift_at += rng.randf_range(.27,1.38)
			var side := n if rng.randf()>.5 else -n
			# The shoulder drops away outside the painted line. Keep the
			# deposit on the crown, with two blunt, offset ends in the grit.
			var q := p+side*.825-UP*.007
			var depth := rng.randf_range(.038,.145)
			var dropped:bool=keep.is_valid() and not keep.call(Vector2(q.x,q.z))
			for j in rng.randi_range(5,16):
				var start := q+d*rng.randfn(0,.145)-side*depth*rng.randf_range(-.077,1.04)
				var run := d*rng.randf_range(.05,.152)+side*rng.randf_range(-.031,.024)
				var lip := n*rng.randf_range(.014,.031)
				var tint := drift.lerp(grit,rng.randf()).darkened(rng.randf_range(.1,.36))
				# A low, feathered deposit. A displaced opaque quad here
				# used to cut a sharp diagonal across the side stripe.
				var bend := start+run*.48+side*.004
				var core:=tint.lerp(repair,.43)
				var toe:=tint.lerp(repair,.97)
				if not dropped:
					_rub(b,start,bend,lip*.52,lip,toe,core,repair)
					_rub(b,bend,start+run,lip,lip*.67,core,toe,repair)
				if j%3: continue
				var chip := start+side*rng.randf_range(-.084,.016)
				if not dropped:_spall(chip-UP*.005,d*.036,side*.018,grit.lerp(repair,.66))
	for start in brakes:
		if start>=route.size()-1: continue
		_oil(route[start],route[start+1],height+.004,rng.randf_range(-.256,.304),repairs)
		tracks(batch,route.slice(start,start+rng.randi_range(7,16)),height+.011,repair,rubber,start+seed_value,true)

func _puddle(center:Vector3,d:Vector3,n:Vector3,paint:Color,visible:=true):
	var prev := center+d
	for i in range(1,13):
		var t := TAU*i/12.
		var q := center+d if i==12 else center+(d*cos(t)+n*sin(t))*rng.randf_range(.76,1.16)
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
		_puddle(q,d*r*.66,n*r*rng.randf_range(.77,1.35),oil.lerp(repair,.94),clear and j==0)
		if j<2:
			_puddle(q+n*r*.108+UP*.001,d*r*.48,n*r*.41,slick,clear)

func _patch(q:Vector3,d:Vector3,n:Vector3) -> void:
	# Ragged edges on a flush tar patch. No outline, inset, highlights
	# or extra random draws that could shift the next crack or skid.
	var x := d*rng.randf_range(.23,.59)
	var y := n*rng.randf_range(.14,.31)
	var corners:=[-x*.95-y*.64,-x*.68-y*.98,x*.87-y*.83,x+y*.46,
		x*.79+y*.93,-x*.53+y*.84,-x+y*.48]
	var seam:=repair.lerp(tar,.32)
	for i in corners.size():
		var a:Vector3=q+corners[i-1]
		var z:Vector3=q+corners[i]
		b.triangle(q,a,z,seam)
		b.colors[-2]=_tone(a,repair)
		b.colors[-1]=_tone(z,repair)

# Brake ribbons run up to sixteen samples. Keep compact, round damage
# out of their path on the way in and at the tips, including the other
# arm of a crossing. Use physical distance so a hairpin still works.
static func _braking_zone(q:Vector3,route:Array,brakes:Array)->bool:
	var point:=Vector2(q.x,q.z)
	for start in brakes:
		if start<0:continue
		for step in range(start,mini(route.size()-1,start+15)):
			var nearest:=Geometry2D.get_closest_point_to_segment(point,route[step],route[step+1])
			if nearest.distance_squared_to(point)<.91*.91:return true
	return false

func _pit(q:Vector3,d:Vector3,n:Vector3,grit:Color,visible:=true) -> void:
	_puddle(q,d*.248,n*.134,repair.lerp(grit,.22),visible)
	_puddle(q+UP*.002,d*.204,n*.102,tar.lerp(repair,.61),visible)
	for j in 3:
		var chip := q+d*rng.randf_range(.23,.46)+n*rng.randf_range(-.18,.18)
		if visible:_spall(chip-UP*.014,d*.042,n*.031,rubber.lerp(repair,.64))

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
