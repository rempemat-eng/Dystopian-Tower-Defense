extends RefCounted
## Torn asphalt, shoulder drifts and brake scars, baked once into the road mesh.
## Dimensions in metres. Keep below the wash and the crossing plate.
const Batch = preload("res://src/props.gd")
const UP := Vector3.UP
var b: Batch
var rng := RandomNumberGenerator.new()
var tar := Color("211f21")
var rubber := Color("272426")
var oil := Color("262629")
var slick := Color("393a3b")
var repair := Color("373536")

# The Pass builds directly in linear colour. QuarryMesh on the other
# three sites converts paint at the end of the complete scenery batch.
func _init(srgb_batch:=false):
	if not srgb_batch:
		tar = tar.srgb_to_linear()
		rubber = rubber.srgb_to_linear()
		oil = oil.srgb_to_linear()
		slick = slick.srgb_to_linear()
		repair = repair.srgb_to_linear()

func lay(batch:Batch, route:Array, height:float, drift:Color, grit:Color, seed_value:int, brakes:Array) -> void:
	b = batch
	rng.seed = seed_value
	var drift_at := rng.randf()
	var patch_at := rng.randf_range(2.,5.)
	var crack_at := rng.randf_range(1.,3.)
	var distance := 0.
	for i in range(1,route.size()-1):
		var p := Vector3(route[i].x,height,route[i].y)
		var step:Vector2 = route[i+1]-route[i-1]
		var d := Vector3(step.x,0,step.y).normalized()
		var n := d.cross(UP)
		distance += route[i].distance_to(route[i-1])
		# Aggregate exposed along the wheel paths. Keep the central paint clear.
		for side in [-1,1]:
			var pos: Vector3 = p+n*side*rng.randf_range(.27,.87)
			b.triangle(pos,pos+n*.031,pos+d*rng.randf_range(.032,.136),grit.darkened(.57) if i%3 else rubber)
		if distance>patch_at:
			patch_at += rng.randf_range(3.6,9.)
			var q := p+n*rng.randf_range(-.48,.48)
			if rng.randf()>.34:
				_patch(q,d,n)
			else:
				_pit(q,d,n,grit)
		if distance>crack_at:
			crack_at += rng.randf_range(1.85,4.9)
			_crack(p+UP*.006,d,n)
		if distance>drift_at:
			drift_at += rng.randf_range(.57,2.6)
			var side := n if rng.randf()>.5 else -n
			var q := p+side*1.04+UP*.009
			var depth := rng.randf_range(.09,.43)
			var length := rng.randf_range(.25,.78)
			# Slip faces intrude over the edge paint. The longer tail follows traffic.
			var ridge := q-side*depth
			b.triangle(q-d*length*.55,ridge,q+d*length,drift)
			b.triangle(q-d*length*.4,ridge+UP*.001,q+UP*.001,grit)
			for j in 4:
				var chip := ridge+d*rng.randf_range(-.16,.59)-side*rng.randf_range(.02,.13)
				b.triangle(chip-d*.051,chip+side*.062,chip+d*rng.randf_range(.04,.12),grit if j%2 else drift)
	for start in brakes:
		if start>=route.size()-1: continue
		var slide := rng.randf_range(-.19,.19)
		_oil(route[start],route[start+1],height+.004,slide)
		var prev:Vector3
		var axle:Vector3
		for i in range(start,mini(start+11,route.size()-1)):
			var v:Vector2 = route[i+1]-route[i-1]
			var n := Vector3(v.x,0,v.y).normalized().cross(UP)
			var t:float = (i-start)*.1
			var p := Vector3(route[i].x,height+.013,route[i].y)+n*slide*sin(t*PI)
			if i!=start:
				for track in [-1,1]:
					var a:Vector3 = prev+track*axle
					var z:Vector3 = p+track*n*.34
					b.line(a,z,.086,rubber)
					if t>.29 and t<.86:
						b.line(a+n*.095,z+n*.095,.04,rubber)
			prev = p
			axle = n*.34

# Engine oil pools between the wheel paths, then pulls into droplets.
func _oil(pos:Vector2,next:Vector2,h:float,offset:float):
	var ahead := (next-pos).normalized()
	var d := Vector3(ahead.x,0,ahead.y)
	var n := d.cross(UP)
	var start := Vector3(pos.x,h,pos.y)+n*offset
	for j in 7:
		var q := start+d*(.18*j)+n*rng.randf_range(-.12,.12)
		var r := rng.randf_range(.14,.27)/(1.+j*.7)
		b.cap(b.ring(q.x,h,q.z,r,r*.7,6),oil)
		if j<3:
			b.triangle(q-d*r,q+n*r*.4,q+UP*.003+d*r,slick)

func _patch(q:Vector3,d:Vector3,n:Vector3) -> void:
	var x := d*rng.randf_range(.23,.59)
	var y := n*rng.randf_range(.14,.31)
	# Square saw cut, dark seal and partly chipped corner.
	b.quad(q-x-y,q+x-y,q+x+y,q-x+y,tar)
	q += UP*.002
	b.quad(q-x*.91-y*.83,q+x*.93-y*.86,q+x*.88+y*.85,q-x*.86+y*.78,repair)
	b.triangle(q-x*.89+y*.45+UP*.002,q-x*.89+y*.81+UP*.002,q-x*.58+y*.8+UP*.002,tar)

func _pit(q:Vector3,d:Vector3,n:Vector3,grit:Color) -> void:
	var rim := PackedVector3Array()
	var inside := PackedVector3Array()
	for j in 8:
		var angle := j*PI*.25
		var rel := (d*.23*cos(angle)+n*.145*sin(angle))*rng.randf_range(.75,1.2)
		rim.append(q+rel)
		inside.append(q+rel*.84+UP*.002+d*.03)
	b.cap(rim,grit)
	b.cap(inside,tar)
	for j in 3:
		var chip := q+d*rng.randf_range(.23,.46)+n*rng.randf_range(-.18,.18)
		b.triangle(chip-d*.06,chip+n*.068,chip+d*.053,rubber)

func _crack(p:Vector3,d:Vector3,n:Vector3) -> void:
	var q := p-n*rng.randf_range(.44,.91)
	var tilt := rng.randf_range(-.13,.13)
	for j in rng.randi_range(5,9):
		var r := q+n*rng.randf_range(.11,.17)+d*(tilt+rng.randf_range(-.14,.14))
		b.line(q,r,.041 if j<5 else .029,tar)
		if j==2 or j==4:
			var fork := q+n*.11-d*.21
			b.line(q,fork,.031,tar)
			b.triangle(fork-n*.014,fork+n*.014,fork-d*.16-n*.06,tar)
		q = r
