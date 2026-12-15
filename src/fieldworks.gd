extends "res://src/quarry_mesh.gd"
## Fixed service infrastructure. Distances use the same scale as vehicles.
## Use an independent stream so scenery cannot change lanes or weather.
const Yard=preload("res://src/yard_trucks.gd")
const TAR := Color("29292b")
const RUST := Color("84402c")
const ZINC := Color("778886")
const PATINA := Color("375957")
const ENAMEL := Color("34736e")
const LINEN := Color("d5c8a8")
const PINE := Color("8a725c")
const TIMBER := Color("58453c")
const CAST := Color("423b37")
const BRASS := Color("b78144")
var wear:=RandomNumberGenerator.new()

func _init():
	wear.seed=38192

func park(at:Vector3,yaw:float,kit:int,paint:Color=Yard.SERVICE):
	Yard.park(self,at,yaw,kit,paint)

func _j(r:float)->float:
	return wear.randf_range(-r,r)

# Every bay is a separate length of roll-formed sheet. Bent lips, streaks
# in the valleys and a pulled fastener break up its silhouette at play zoom.
func roof(ridge:Vector3,fall:Vector3,width:float,stock:Array,cap_ridge:=true):
	var across:=Y.cross(fall).normalized()
	var normal:=fall.cross(across).normalized()
	var w:=width/stock.size()
	var channels:=maxi(2,roundi(w/.106))
	for sheet in stock.size():
		var start:=ridge+across*(w*sheet-width*.5)+normal*_j(.009)
		var base:Color=stock[sheet]
		var span:=fall*(1.+_j(.042))
		var bend:=wear.randf_range(.009,.072)
		var a:=start
		var b:=a+span*.77
		var c:=a+span+normal*bend
		for j in range(1,channels*2+1):
			var t:=j/(2.*channels)
			var rise:=.021 if j%2 else .0
			var u:=start+across*t*w+normal*rise
			var v:=u+span*.77-normal*.012
			var tip:=u+span*(1.+_j(.009))+normal*(bend*pow(1.-t,4.)+_j(.012))
			var zinc:=base.darkened(_j(.1))
			quad(a,u,v,b,zinc)
			quad(b,v,tip,c,zinc.darkened(.07))
			quad(c,tip,tip-Y*.034,c-Y*.034,RUST)
			if wear.randf()<.42:
				var drip:=wear.randf_range(.11,.83)
				var edge:=c+normal*.004
				triangle(edge,edge.lerp(b,drip),tip+normal*.004,RUST)
				triangle(edge,edge.lerp(b,drip*.48),edge.lerp(tip,.64),CAST)
			if j%6==1:
				var screw:=v+normal*.003
				pipe(screw-normal*.024,screw+normal*.016,.021,CAST,5)
			a=u
			b=v
			c=tip
	# A folded ridge cap seats over both top edges.
	if cap_ridge:
		beam(ridge-across*(width*.5+.024),ridge+across*(width*.5+.028),.089,.066,RUST)

# Plumb one end. The mids are held by saddles, never perfectly in line.
func supply(a:Vector3,end:Vector3,r:float,ground:float,paint:=ENAMEL):
	var dir:=a.direction_to(end)
	var normal:=dir.cross(Y).normalized()
	var n:=maxi(2,ceili(a.distance_to(end)/1.62))
	var prev:=a
	for i in range(1,n+1):
		var p:=end if i==n else a.lerp(end,(i+_j(.19))/n)+Y*_j(.046)+normal*_j(.049)
		var axis:=prev.direction_to(p)
		var shell:=paint.lerp(RUST,.65 if i==n-1 and n>3 else wear.randf_range(.01,.23))
		pipe(prev-axis*.026,p+axis*.026,r,shell,10)
		var joint:=prev+axis*.084
		pipe(joint-axis*.051,joint+axis*.052,r*1.32,CAST,10)
		pipe(joint-axis*.017,joint+axis*.022,r*1.35,ZINC,10)
		var foot:=joint-Y*r
		beam(Vector3(foot.x,ground-.041,foot.z),foot,.181,.236,TIMBER)
		var scar:=prev.lerp(p,.62+_j(.13))+Y*r*.962
		triangle(scar-axis*.119-normal*.039,scar+axis*.217,scar+normal*.046,RUST)
		if i==n-1:
			var sleeve:=prev.lerp(p,.37)
			pipe(sleeve-axis*.129,sleeve+axis*.136,r*1.08,LINEN,10)
			pipe(sleeve-axis*.095,sleeve+axis*.085,r*1.12,PATINA,10)
		prev=p

# Wind pushes the loop a little sideways. The sag varies by span and wire.
func lead(a:Vector3,end:Vector3,sag:float,r:=.014):
	var axis:=end-a
	var bow:=a.direction_to(end).cross(Y)*_j(.19)-Y*sag
	if axis.is_zero_approx():return
	# One continuous jacket, with a shared ring perpendicular to the true
	# tangent at each sample. Independent capped pipes left tiny gaps and
	# changed cross-section wherever the pipe helper changed its frame.
	var u:=axis.cross(bow).normalized()
	if u.is_zero_approx():u=axis.cross(Z if absf(axis.normalized().z)<.9 else X).normalized()
	var count:=clampi(ceili(27.*sqrt(bow.length())),9,42)
	var previous:=PackedVector3Array()
	var last:=PackedVector3Array()
	for k in count+1:
		var t:=float(k)/count
		var p:=a.lerp(end,t)+bow*4.*t*(1.-t)*(1.+.16*t)
		var tangent:=(axis+bow*4.*(1.-1.68*t-.48*t*t)).normalized()
		var v:=u.cross(tangent)
		var rim:=PackedVector3Array()
		var rays:=PackedVector3Array()
		for j in 6:
			var angle:=TAU*j/6.
			var ray:=u*cos(angle)+v*sin(angle)
			rays.append(ray)
			rim.append(p+ray*r)
		if previous:
			band(previous,rim,TAR)
			for j in 6:
				var start:=normals.size()-36+j*6
				var next:=(j+1)%6
				normals[start]=last[j]
				normals[start+1]=last[next]
				normals[start+2]=rays[next]
				normals[start+3]=rays[next]
				normals[start+4]=rays[j]
				normals[start+5]=last[j]
		else:
			var foot:=rim.duplicate()
			foot.reverse()
			cap(foot,TAR)
		previous=rim
		last=rays
	cap(previous,TAR)

# First terminal faces the customer. Turn the whole crossarm for a
# north–south run, including the paired through lines and service taps.
const PIN_SPACING:=.636
func feed(points:Array,crossarm:=Z)->PackedVector3Array:
	var pin:=crossarm*(PIN_SPACING*.5)
	var prev:=Vector3.ZERO
	var taps:=PackedVector3Array()
	for base:Vector3 in points:
		var top:=base+Vector3(_j(.109),2.586+_j(.097),_j(.088))
		pipe(base-Y*.153,top,.066,TIMBER,7,.046)
		pipe(base-Y*.106,base.lerp(top,.17),.099,CAST,7,.081)
		beam(top-crossarm*.449,top+crossarm*.449,.085,.075,PINE)
		for s in [-1.,1.]:
			var tip:Vector3=top+pin*s
			pipe(top-Y*.272,tip,.022,CAST,5)
			pipe(tip,tip+Y*.148,.048,PATINA,7)
			pipe(tip+Y*.069,tip+Y*.106,.061,LINEN,7)
			if prev!=Vector3.ZERO:
				lead(prev+pin*s+Y*.13,tip+Y*.13,.215+.023*prev.distance_to(top)+_j(.056),.017)
		prev=top
		taps.append(top-pin+Y*.13)
	return taps

# An enamel sleeve with a metal eye at the top of a grounded riser.
func service_eye(base:Vector3,top:Vector3)->Vector3:
	pipe(base,top-Y*.074,.036,CAST,8)
	pipe(top-Y*.137,top-Y*.013,.055,PATINA,9)
	pipe(top-Y*.088,top-Y*.064,.069,LINEN,9)
	pipe(top-Y*.034,top+Y*.034,.028,BRASS,8)
	return top

# A return at a corner shares the previous post and its actual leaning
# head. Two independently bent posts on one foot used to encroach on
# the next crew platform. Draw the panels through that single hinge.
var _posts:={}

# Knotted chain-link. Clip the two diagonals to each tilted, sagging panel.
func fence(a:Vector3,end:Vector3,count:int):
	var side:=a.direction_to(end).cross(Y).normalized()
	var prev:=a
	var high:=a
	for i in count+1:
		var p:=end if i==count else a.lerp(end,float(i)/count)
		if i>0 and i<count: p+=X*_j(.132)+Z*_j(.064)
		var h:=p+Vector3(_j(.072),.934+_j(.09),_j(.083))
		if i==count: h+=side*.124-Y*.174
		if _posts.has(p):
			h=_posts[p]
		else:
			_posts[p]=h
			pipe(p-Y*.082,h,.034,RUST,6)
			pipe(h-Y*.041,h+Y*.016,.046,ZINC,6)
		if i:
			beam(high-Y*.051,h-Y*.051,.039,.039,CAST)
			var bow:=wear.randf_range(.011,.112)
			for k in range(-3,9):
				var start:=k*.124
				for rev in [false,true]:
					var low:=maxf(0.,start)
					var top:=minf(1.,start+.49)
					if top-low<.025: continue
					var old:=Vector3.ZERO
					for j in 3:
						var t:=lerpf(low,top,j*.5)
						var v:=(t-start)/.49
						if rev: v=1.-v
						var knot:=prev.lerp(p,t).lerp(high.lerp(h,t),.091+.841*v)
						knot+=sin(PI*t)*v*(side*.081-Y*bow)
						if j>0:
							var delta:=X*.006
							quad(old-delta,old+delta,knot+delta,knot-delta,CAST)
						old=knot
		if i==1 or i==count: beam(prev, h-Y*.063,.026,.028,RUST)
		prev=p
		high=h

func pump_motor(p:Vector3):
	block(p+Y*.073,Vector3(1.29,.154,.662),.044,TIMBER)
	var hub:=p+Y*.423
	pipe(hub-X*.524,hub+X*.519,.081,ZINC)
	pipe(hub-X*.526,hub+X*.041,.196,PATINA,12)
	for i in 6:
		var q:=hub+X*(.082*i-.49)
		pipe(q,q+X*.034,.227,ENAMEL,10)
	box(hub-X*.246+Y*.217,Vector3(.236,.088,.184),ZINC)
	pipe(hub+X*.18,hub+X*.438,.288,RUST,12)
	pipe(hub+X*.412,hub+X*.481,.301,CAST,12)
	pipe(hub+X*.471,hub+X*.515,.174,ZINC,10)
	var outlet:=hub+X*.321
	pipe(outlet,outlet+Z*.463,.081,RUST)
	pipe(outlet+Z*.342,outlet+Z*.411,.111,BRASS)
	pipe(outlet+Z*.436,outlet+Z*.447-Y*.477,.079,TAR)
	for x in [-.433,.289]:
		box(p+X*x+Y*.156,Vector3(.128,.162,.452),CAST)

# One watch bay on the disused end of a track. The sliding door is recessed,
# its top rail extends into the open repair stall. Crew stores under the eave.
func bay(p:Vector3,panels:Array):
	block(p+Y*.102,Vector3(3.904,.227,2.089),.079,TIMBER)
	for j in 10:
		var at:=p+Z*(j*.193-.86)+Y*.218
		beam(at-X*1.877,at+X*1.873,.189,.061,PINE.darkened(_j(.18)))
	block(p-X*1.113+Y*.784,Vector3(1.421,1.18,1.688),.051,TIMBER)
	for j in 9:
		var at:=p-X*1.731+X*.157*j+Y*.726+Z*.856
		box(at,Vector3(.149,.967,.073),PINE.darkened(_j(.174)))
	var door:=p-X*.939+Y*.757+Z*.956
	box(door,Vector3(.603,1.041,.069),PATINA)
	beam(door-X*.242-Y*.398+Z*.051,door+X*.247+Y*.39+Z*.051,.048,.069,ENAMEL)
	for h in [-.406,.432]: box(door+Z*.047+Y*h,Vector3(.589,.066,.052),ENAMEL)
	box(door+X*.217+Z*.066,Vector3(.046,.143,.064),ZINC)
	var light:=door-X*.578+Y*.071
	box(light,Vector3(.465,.381,.095),TAR)
	for s in [-1.,1.]:
		box(light+X*.108*s+Z*.052,Vector3(.183,.312,.026),Color("455b5e"))
	box(light-Y*.202+Z*.051,Vector3(.55,.052,.199),PINE)
	for j in 16:
		var q:=p+X*(j*.139-.373)-Z*.83+Y*.81
		box(q,Vector3(.133,1.192,.076),CAST.darkened(_j(.121)))
	for s in [-1.,1.]:
		var mid:Vector3=p+Z*s*.864
		for x in [-1.814,-.384,1.794]:
			var foot:Vector3=mid+X*x
			beam(foot,foot+Y*(1.458-s*.159),.098,.093,TIMBER)
			box(foot+Y*.277,Vector3(.119,.202,.125),CAST)
		var corner:Vector3=mid+Y*(1.392-s*.147)
		beam(corner-X*1.907,corner+X*1.906,.097,.134,PINE)
		beam(corner+X*1.794-Y*.377,corner+X*1.371,.079,.079,TIMBER)
	for x in [-1.767,-.424,.689,1.748]:
		beam(p+X*x-Z*.92+Y*1.581,p+X*x+Z*.994+Y*1.304,.102,.108,TIMBER)
	roof(p-Z*1.017+Y*1.708,Z*2.123-Y*.34,3.998,panels)
	pump_motor(p+X*.967+Y*.245+Z*.524)
	for i in 3:
		var crate:=p+X*(.932+i*.296)+Y*.446-Z*.546
		box(crate,Vector3(.291,.354,.437),PINE.darkened(_j(.13)))
		box(crate+Y*.177,Vector3(.291,.061,.446),TIMBER)
	for i in 2:
		var step:=door-Y*(.557+i*.091)+Z*(.263+.172*i)
		box(step,Vector3(.82,.142,.188),PINE,.024*i)
	var flue:=p-X*1.439-Z*.479
	pipe(flue+Y*1.396,flue+Y*2.086,.078,RUST)
	pipe(flue+Y*2.07,flue+Y*2.127,.111,CAST)
	pipe(flue+Y*2.164,flue+Y*2.248,.146,ZINC,8,.025)
	for s in [-1.,1.]: pipe(flue+Y*2.11+X*.064*s,flue+Y*2.192+X*.064*s,.012,CAST,5)
	lead(flue+Y*1.324+Z*1.496,door+X*2.724+Y*.506,.166)
