extends RefCounted
## Board workwear. Local full-size dimensions, -X forward. Optional contact
## points are supplied in donor coordinates in order of near hand last.
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const S=[-1.,1.]
const SOOT=Color("282524")
const OIL=Color("484439")
const HIDE=Color("744731")
const DUCK=Color("cbb28c")
const BLUE=Color("3e4745")
const LENS=Color("172529")
const SCARF=Color("a04a29")
const BRASS=Color("ac8753")
var b
var origin:Vector3
var unit:float
var coat:Color
var pose:String

static func fit(builder,hip:Vector3,job:String,jacket:Color,scale:=1.,grips:=[],boots:=[]):
	var w:=new()
	w.b=builder
	w.origin=hip
	w.unit=scale
	w.coat=jacket
	w.pose=job
	w.fit_body(grips,boots)

func _at(v:Vector3)->Vector3:return origin+v*unit
func _line(a:Vector3,c:Vector3,r:float,tint:Color,n:=8):
	b.pipe(_at(a),_at(c),r*unit,tint,n)
func _strap(a:Vector3,c:Vector3,w:float,d:float,tint:Color):
	b.beam(_at(a),_at(c),w*unit,d*unit,tint)
func _stud(v:Vector3,sz:Vector3,tint:Color):
	b.box(_at(v),sz*unit,tint,unit*.008)

# A turned seam and a pinched cuff catch much less light than an exposed
# metal edge. Interpolate normals only around each sewn ring.
func _join(a:PackedVector3Array,c:PackedVector3Array,paint:Color):
	var norms:=PackedVector3Array()
	var n:=a.size()
	for i in n:
		var t:=(a[(i+1)%n]-a[i-1])+(c[(i+1)%n]-c[i-1])
		norms.append((c[i]-a[i]).cross(t).normalized())
	for i in n:
		var j:=(i+1)%n
		for k:int in [i,j,j+n,j+n,i+n,i]:
			b.p.verts.append(_at(c[k%n] if k>=n else a[k]))
			b.p.colors.append(paint)
			b.p.normals.append(norms[k%n])

func _coat(hip:Vector3,shoulder:Vector3):
	var last:=PackedVector3Array()
	var seam:=[]
	var lining:=coat.darkened(.285)
	for q in [[-.102,.134,.163,lining],[.035,.155,.191,coat],[.102,.129,.168,coat],
			[.158,.13,.164,SOOT],[.189,.147,.189,lining],[.427,.155,.209,coat],
			[.51,.131,.217,coat],[.571,.109,.169,lining],[.602,.086,.096,lining]]:
		var c:=hip.lerp(shoulder,q[0]/.517)
		var loop:=PackedVector3Array()
		for i in 14:
			var f:=i*TAU/14
			loop.append(c+Vector3(-cos(f)*q[1],.016*sin(f),sin(f)*q[2]))
		if last.size():_join(last,loop,q[3])
		last=loop
		seam.append(loop[0]-X*.004)
	for i in range(1,seam.size()):_line(seam[i-1],seam[i],.006,SOOT,6)
	# Shoulder straps wrap over the collar and back to the belt.
	for s:float in S:
		var q:=shoulder+Vector3(-.104,.006,.124*s)
		var belt:=hip.lerp(shoulder,.24)+Vector3(-.093,0,.127*s)
		var top:=shoulder+Vector3(0,.068,.126*s)
		var rear:=shoulder+Vector3(.098,.024,.123*s)
		_strap(belt,q,.042,.024,HIDE)
		_strap(q,top,.036,.031,HIDE)
		_strap(top,rear,.036,.032,HIDE)
		_strap(rear,belt+X*.194,.038,.021,HIDE)
		_stud(q.lerp(belt,.287),Vector3(.033,.044,.055),BRASS)
		var pocket:=hip.lerp(shoulder,.422)+Vector3(-.016,0,s*.182)
		_stud(pocket,Vector3(.138,.166,.048),lining)
		_stud(pocket+Y*.063+Z*s*.027,Vector3(.138,.041,.015),coat.lightened(.098))
		_line(pocket+Y*.06,pocket+Y*.06+Z*s*.043,.012,BRASS)
	# Short split placket and two cuffed folds where the jacket gathers.
	_strap(seam[3],seam[4],.042,.029,BRASS)
	_line(seam[5]+Z*.018,seam[5]+Z*.107+X*.023,.012,DUCK)

func _limb(a:Vector3,c:Vector3,r0:float,r1:float,fabric:Color):
	var axis:=(c-a).normalized()
	if axis.is_zero_approx():return
	var u:=axis.cross(Z if absf(axis.z)<.95 else X).normalized()
	var v:=u.cross(axis)
	var last:=PackedVector3Array()
	for row in [[-.03,.78],[.07,.99],[.43,1.047],[.744,.945],[.83,1.018],[.98,.919],[1.035,.657]]:
		var radius:=lerpf(r0,r1,row[0])*float(row[1])
		var loop:=PackedVector3Array()
		for i in 10:
			var f:=i*TAU/10.
			loop.append(a.lerp(c,row[0])+u*radius*cos(f)+v*radius*.935*sin(f))
		if last.size():_join(last,loop,fabric.darkened(.137 if row[0]==.83 else 0.))
		last=loop

func _glove(v:Vector3,forearm:Vector3,s:float):
	var axis:=(v-forearm).normalized()
	_line(v-axis*.112,v-axis*.064,.061,HIDE)
	_line(v-axis*.113,v-axis*.099,.064,SOOT)
	b._round(_at(v),Vector3(.058,.051,.062)*unit,OIL)
	for j in 4:
		var q:=v+Vector3(-.037,.008,(j-1.5)*.021)
		_line(q-Y*.029,q+Y*.024-X*.012,.013,HIDE,6)
	_line(v+Z*.042*s+Y*.011,v-X*.052+Z*s*.044,.022,OIL)

func _limbs(shoulder:Vector3,grips:Array,boots:Array):
	var ride:=pose=="rider"
	var seated:=ride or pose in ["driver","pilot"]
	for i in 2:
		var s:float=S[i]
		var thigh:=Vector3(.0,-.023,.098*s)
		var ankle:=Vector3(.034+.074*s,-.807,s*.159)
		if seated:ankle=Vector3(-.392,-.48,.169*s)
		if boots.size():ankle=(boots[i]-origin)/unit
		var knee:=thigh.lerp(ankle,.496)+Vector3(-.063,.021,.03*s)
		if ride:knee=Vector3(-.403,-.179,.23*s)
		elif seated:knee=Vector3(-.397,-.091,.164*s)
		_limb(thigh,knee,.105,.084,BLUE)
		_limb(knee,ankle+Y*.103,.081,.066,BLUE)
		b._round(_at(knee),Vector3(.089,.089,.081)*unit,OIL)
		_line(ankle,ankle+Y*.186,.066,HIDE)
		_line(ankle+Y*.163,ankle+Y*.194,.076,SOOT)
		b.box(_at(ankle-X*.059),Vector3(.243,.124,.157)*unit,HIDE,.034*unit)
		_stud(ankle-X*.058-Y*.047,Vector3(.245,.029,.158),SOOT)
		_line(ankle-Y*.013-X*.091-Z*.041,ankle+Y*.046-X*.077+Z*.041,.013,DUCK)
		var start:=shoulder+Vector3(.006,-.012,.177*s)
		var hand:=Vector3(-.49 if seated else -.39,.36 if seated else .31,.205*s)
		if grips.size():hand=(grips[i]-origin)/unit
		# Two-link reach. The elbows flare as the driver pulls in close.
		var along:=(hand-start).normalized()
		var out:=Vector3(.0,-1.,s*.502)
		var bend:=(out-along*along.dot(out)).normalized()
		var extension:=maxf(.0,.294*.294-start.distance_squared_to(hand)*.25)
		var elbow:=start.lerp(hand,.508)+bend*sqrt(extension)
		_limb(start,elbow,.091,.068,coat)
		b._round(_at(start),Vector3(.093,.087,.081)*unit,coat)
		b._round(_at(elbow),Vector3(.075,.074,.071)*unit,coat.darkened(.201))
		_limb(elbow,hand,.072,.046,coat)
		_line(start.lerp(elbow,.325),start.lerp(elbow,.431),.094,DUCK if i else coat.darkened(.165))
		_glove(hand,elbow,s)

func _head(neck:Vector3):
	var head:=neck+Vector3(-.047,.126,0.)
	var cover:=DUCK if pose in ["rider","deck"] else coat.lightened(.091)
	if pose=="pilot":cover=Color("eed9a1")
	var scarf:=SCARF if coat.g>coat.r*.53 else BLUE
	_line(neck-Y*.083,neck+Y*.074,.089,SOOT)
	b._round(_at(neck-Y*.037),Vector3(.151,.09,.162)*unit,scarf)
	b._round(_at(neck-Y*.009-X*.029),Vector3(.136,.071,.139)*unit,scarf.lightened(.076))
	if pose=="rider":
		var last:=neck+Vector3(.053,.049,-.078)
		var hem:=last-Y*.094
		for i in 9:
			var t:=(i+1.)/9.
			var next:=neck+Vector3(.053+.564*t,.048+.064*sin(4.2*t)+.056*t,-.078-.087*t)
			var low:=next-Y*(.094-.044*t)
			b.p.quad(_at(last),_at(next),_at(low),_at(hem),SCARF if i<7 else DUCK)
			hem=low
			last=next
	var start:int=b.p.verts.size()
	b._round(_at(head),Vector3(.102,.135,.094)*unit,Color("9d6745"))
	# Close-fitting helmet with a rolled lip, retaining strap and seams.
	b._round(_at(head+Y*.074),Vector3(.115,.1,.112)*unit,cover)
	_line(head+Y*.043,head+Y*.071,.119,HIDE,14)
	_line(head+Y*.066,head+Y*.079,.122,cover,16)
	b._round(_at(head+Vector3(-.076,.069,0)),Vector3(.094,.017,.114)*unit,cover)
	for i in 8:
		var a:=i*PI/8.
		var c:=(i+1)*PI/8.
		var r:=head+Y*.079
		_line(r+Vector3(cos(a)*.112,sin(a)*.092,.0),r+Vector3(cos(c)*.112,sin(c)*.092,.0),.005,cover.darkened(.31),6)
	# Goggles with inset smoked lenses. Dust mask pleats taper to the chin.
	for s:float in S:
		var ear:=head+Z*.092*s
		_line(ear-X*.05,ear+X*.062,.023,SOOT)
		_line(ear,ear+Z*.019*s,.044,HIDE,12)
		var g:=head+Vector3(-.093,.015,.043*s)
		_line(g+X*.042,g-X*.015,.053,SOOT,14)
		_line(g-X*.011,g-X*.023,.046,BRASS,14)
		_line(g-X*.024,g-X*.028,.038,LENS,14)
		_line(g-X*.03+Y*.019-Z*.02,g-X*.03+Y*.023+Z*.008,.004,DUCK,6)
		var mask:=head+Vector3(-.108,-.058,0.)
		b.p.quad(_at(mask-Y*.052+X*.011),_at(mask-X*.03+Y*.041),
			_at(ear-Y*.028),_at(ear-Y*.098),OIL)
		_line(mask+Vector3(-.006,-.01,.035*s),ear-Y*.066,.008,BLUE)
		_line(mask+Z*.058*s,mask+Z*.073*s,.027,SOOT,10)
	b.joint(start,"look",_at(neck),0.,Y)

func fit_body(grips:Array,boots:Array):
	var lean:float={"driver":.145,"pilot":.172,"rider":.304,"watch":.083,"rigger":.106,"deck":.117}.get(pose,.098)
	var shoulder:=Vector3(-lean,.453 if pose=="rider" else .544,0.)
	_coat(Vector3.ZERO,shoulder)
	_limbs(shoulder,grips,boots)
	var neck:=shoulder+Vector3(-.107 if pose=="rider" else -.026,.059 if pose=="rider" else .096,.0)
	_head(neck)
