extends RefCounted
## Continuous exposed beds, broken ledges and washed aggregate.
## Each site supplies colours in its own batch's colour space.
const Batch := preload("res://src/props.gd")
const Y := Vector3.UP
var dice := RandomNumberGenerator.new()
var field := FastNoiseLite.new()

func _init(seed_value:int):
	dice.seed=seed_value
	field.seed=seed_value
	field.frequency=1.
	field.fractal_octaves=3

func _j(r:float)->float:
	return dice.randf_range(-r,r)

func _grain(p:Vector3,scale:float)->float:
	return field.get_noise_2d(p.x*scale+.34*p.y,p.z*scale-.79*p.y)

# Retain the face plane along sharp breaks and soften the weathered
# transitions. Each vertex receives pigment and a partially worn normal.
static func _face(b:Batch,a:Vector3,q:Vector3,c:Vector3,ca:Color,cq:Color,cc:Color,
		na:Vector3,nq:Vector3,nc:Vector3,blend:float,scree:=false):
	var plane:=(c-a).cross(q-a)
	if plane.length_squared()<1.e-14:return
	var normal:=plane.normalized()
	b.verts.append(a)
	b.verts.append(q)
	b.verts.append(c)
	# The site batch is opaque. Alpha zero tags rock for the bedding
	# pass without changing the projections on nearby concrete or sand.
	ca.a=0.
	cq.a=0.
	cc.a=0.
	b.colors.append(ca)
	b.colors.append(cq)
	b.colors.append(cc)
	# The site shader projects along the dominant normal axis. Keep the
	# projection consistent within each triangle, even on a rounded edge.
	var projection:=normal.abs().max_axis_index()
	for target:Vector3 in [na,nq,nc]:
		if scree:
			# Fine soil across adjacent rock ribs carries a continuous
			# ground projection, even where the buried faces are steep.
			b.normals.append((Y+target*.61).normalized())
			continue
		var tilt:=smoothstep(.13,.75,normal.dot(target))
		var worn:=normal.lerp(target,blend*tilt).normalized()
		if worn.abs().max_axis_index()!=projection:
			worn[projection]=signf(normal[projection])*(worn.abs()[worn.abs().max_axis_index()]+.002)
			worn=worn.normalized()
		b.normals.append(worn)

func stone(b:Batch,p:Vector3,w:float,d:float,h:float,yaw:float,base:Color,face:Color,
		crest:Color,loose:=false,waterline:float=-100.) -> void:
	# A long cleavage plane and a shorter cross fracture. The top shears
	# toward one end; fines slump further than compact stone.
	var coarse:=maxf(w,d)
	var n:=6 if coarse<.341 else (8 if coarse<.85 else 12)
	var rot:=Vector3.RIGHT.rotated(Y,yaw)
	var side:=rot.cross(Y)
	var offset:=rot*_j(.31)*w+side*_j(.26)*d
	var slope:=Vector2(_j(.32),_j(.28))
	var phase:=dice.randf_range(0,TAU)
	var line:=dice.randf_range(.39,.721)
	var section: Array
	if coarse<.152:
		# Single soft crest on fines. Lean it along the fracture, and
		# avoid generating a whole lower course buried in the floor.
		var peak:=p+offset+Y*h
		var prev:=p+rot*w
		for i in range(1,6):
			var a:=TAU*i/5.
			var q:=p+(rot*w*cos(a)+side*d*sin(a))*(1.+_j(.17)) if i<5 else p+rot*w
			_face(b,prev,q,peak,base.lerp(face,.46),base.lerp(face,.46),crest,
				(prev-p).normalized(),(q-p).normalized(),Y,.81)
			prev=q
		return
	if loose:
		section=[[-.132,1.06],[.14,.893],[.38,.65],[.69,.431],[.89,.294],[.98,.131]]
	elif coarse<.272:
		section=[[-.18,1.],[.7,.684]]
	elif coarse<.478:
		section=[[-.16,1.02],[line,.931],[.88,.587]]
	elif coarse<.88:
		section=[[-.14,1.02],[line*.72,.968],[.729,.824],[.938,.577]]
	else:
		section=[[-.14,1.06],[.22,.984],[line,.87],[line+.066,.905],[.843,.818],[.923,.69],[.97,.48]]
	var prev: Array = []
	for layer in section:
		var t:float=layer[0]
		var s:float=layer[1]
		var row: Array = []
		for i in n:
			var a:=TAU*(i+_j(.069))/n
			var x:=cos(a)
			var z:=sin(a)
			var lobes:=1.0+.127*cos(3.*a+phase)+.080*sin(5.*a-phase)+.114*field.get_noise_2d(i*.47+phase,t*.84)
			var radius:=s*lobes*(1.+_j(.069))
			var relief:=radius*(x*slope.x+z*slope.y)
			var y:=h*(t+relief+.052*_j(1.))
			if t<0.:y=minf(-h*.14,y)
			var q:=p+(rot*x*w+side*z*d)*radius+offset*t+Y*y
			var up:=smoothstep(.17,.965,t)
			var normal:=(rot*x*d+side*z*w+Y*coarse*(up*1.61+.16 if loose else up*1.46)).normalized()
			var tint:=base.lerp(face,smoothstep(-.28,.55,t)).lerp(crest,up*.82)
			if waterline>-50.:
				tint=tint.lerp(base,.82*(1.-smoothstep(waterline-.035,waterline+.27,q.y)))
				tint=tint.lerp(Color("64694e"),.48*(1.-smoothstep(.014,.091,absf(q.y-waterline-.079))))
			tint=tint.darkened(.12*_grain(q,3.46)+_j(.057))
			row.append([q,normal,tint])
		if prev:
			for i in n:
				var a:Array=prev[i-1]
				var z:Array=prev[i]
				var u:Array=row[i]
				var v:Array=row[i-1]
				_face(b,a[0],z[0],u[0],a[2],z[2],u[2],a[1],z[1],u[1],.844)
				_face(b,u[0],v[0],a[0],u[2],v[2],a[2],u[1],v[1],a[1],.844)
		prev=row
	var peak:=p+offset+Y*h*(1.02+_j(.058))
	for i in n:
		var a:Array=prev[i-1]
		var z:Array=prev[i]
		_face(b,a[0],z[0],peak,a[2],z[2],crest,a[1],z[1],Y,.811)

# Follow the long axis of the exposure, looking from the interior of the
# map. Taper into the floor at both ends, including the road cuts.
func escarpment(b:Batch,start:Vector3,end:Vector3,h:float,colors:Array,limestone:=false):
	var d:=start.direction_to(end)
	var out:=d.cross(Y)
	var length:=start.distance_to(end)
	var count:=ceili(length/(.371 if absf(d.z)>.7 else .276))
	var slope:=dice.randf_range(-.19,.197)
	# Distance back from the talus toe, fraction of height, stain.
	var rows:=[
		[-.435,-.151,.12],[.019,.036,.19],[.293,.104,.32],[.465,.184,.43],
		[.581,.293,.57],[.626,.327,.23],[.609,.349,.69],[.654,.389,.43],
		[.718,.539,.55],[.825,.598,.76],[1.029,.619,.39],[1.051,.724,.53],
		[1.163,.861,.63],[1.146,.897,.32],[1.171,.931,.67],[1.243,.955,.88],
		[1.412,.99,.71],[1.697,1.001,.84],[2.081,1.023,.79],[2.62,1.083,.87],
		[3.438,1.067,.798],[4.732,1.17,.66],[5.582,1.648,.56]]
	# South faces recede behind their own crest. Most of the front
	# wall there falls outside the camera's line of sight.
	if out.z>.7:
		rows=[rows[0],rows[3],rows[8],rows[10],rows[12],rows[13],rows[15],rows[16],rows[17],rows[18],rows[19],rows[20],rows[21],rows[22]]
	elif absf(out.x)>.7:
		for k in [21,19,14,11,7,4]:rows.remove_at(k)
	var prev:Array=[]
	var wall: Array=[]
	var seed_offset:=_j(64.)
	for i in count+1:
		var t:=clampf((i+_j(.203))/count,.0,1.)
		var at:=t*length
		var toe:=start.lerp(end,t)
		var erosion:=_grain(toe,.184)
		var large:=_grain(toe,.097)
		var talus:=_grain(toe,.89)
		var groove:=1.-smoothstep(.037,.29,absf(talus))
		var fade:=smoothstep(.0,maxf(1.381,h*1.81),minf(at,length-at))
		var relief:=clampf(1.+large*.617+erosion*.37+.156*talus,.416,1.57)
		var height:=h*relief*fade
		var depth:=.87*erosion+.372*talus+.319*groove
		var row:Array=[]
		for j in rows.size():
			var span:float=rows[j][0]
			var level:float=rows[j][1]
			var gap:=field.get_noise_2d(seed_offset+at*.857+level*.214,level*3.79)
			var crumble:=_grain(toe+out*span,2.17)
			var terrace:=.34 if limestone and span>=1.02 else 0.
			var shoulder:=smoothstep(1.2,3.3,span)
			var y:=height*(level+.045*gap+.031*crumble+shoulder*.176*talus)-.169*(1.-fade)
			if j==0:y=-.143
			var cleft:=1.-smoothstep(.046,.217,absf(field.get_noise_2d(seed_offset+at*.66+level*slope,.44)))
			var shift:=depth+span+terrace+gap*.23+crumble*.074+.181*cleft
			var v:=toe+out*shift+Y*y+d*(_j(.028)+.11*gap)
			var stain:float=rows[j][2]+erosion*.194+gap*.221+crumble*.167-cleft*.285
			var paint:=colors[0] as Color
			paint=paint.lerp(colors[1],smoothstep(.014,.565,stain))
			paint=paint.lerp(colors[2],smoothstep(.492,1.046,stain))
			var bloom:=smoothstep(.37,.722,_grain(v,1.2))
			row.append([v,paint.lerp(colors[3],bloom*.394),Y])
		# At 35 degrees the camera sees the back of the southern ridge.
		# Return the lip to the floor over a broken shelf and a scree fan.
		# Do not advance the placement RNG or move anything inside the site.
		if out.z>.7:
			var crest:Vector3=row.back()[0]
			var drift:=_grain(crest,.48)
			var bed:=_grain(crest,1.26)
			var width:=3.63+1.12*drift+.47*large
			for layer in [[.134,.963,.67],[.298,.57,.38],[.658,.225,.49],[1.,0.,.21]]:
				var run:float=layer[0]*width
				var v:=crest+out*(run+.104*bed)
				v.y=lerpf(toe.y-.16,crest.y,layer[1]*(1.+bed*.12))
				var paint:Color=colors[0].lerp(colors[2],layer[2]+_grain(v,.81)*.27+_grain(v,2.1)*.14)
				row.append([v,paint,Y])
		wall.append(row)
		# Talus erodes from the ravels under a joint. Keep patches open
		# between the fans. Chips thin towards the floor of the cut.
		if fade>.82 and dice.randf()<.086+.149*groove:
			var foot:=toe+out*(depth+.275)
			for k in dice.randi_range(2,5):
				var radius:=dice.randf_range(.237,.589) if k==0 else dice.randf_range(.046,.212)
				var center:=foot+d*_j(.414)-out*dice.randf_range(.01,.582)
				stone(b,center,radius,radius*dice.randf_range(.53,.88),radius*dice.randf_range(.61,1.48),
					_j(1.4),colors[0],colors[1],colors[2])
	# Neighbouring sections share normals across each eroded seam.
	for i in wall.size():
		var row:Array=wall[i]
		var left:Array=wall[maxi(0,i-1)]
		var right:Array=wall[mini(i+1,count)]
		for j in row.size():
			var axis:Vector3=right[j][0]-left[j][0]
			var rise:Vector3=row[mini(row.size()-1,j+1)][0]-row[maxi(j-1,0)][0]
			row[j][2]=rise.cross(axis).normalized()
			if not i or not j:continue
			var a:Array=prev[j-1]
			var z:Array=row[j-1]
			var u:Array=row[j]
			var v:Array=prev[j]
			var scree:=j>=rows.size()
			_face(b,a[0],z[0],u[0],a[1],z[1],u[1],a[2],z[2],u[2],.734,scree)
			_face(b,u[0],v[0],a[0],u[1],v[1],a[1],u[2],v[2],a[2],.734,scree)
		prev=row
