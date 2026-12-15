extends RefCounted
## Full-scale workshop metres. -X is the nose, +Z is the near sill.
const P=preload("res://src/props.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const S=[-1.,1.]
const INK=Color("1a1917")
const TYRE=Color("342f29")
const STEEL=Color("867966")
const BRIGHT=Color("cbbca2")
const RUST=Color("9a522d")
const IRON=Color("494238")
const GOLD=Color("bc813a")
const TEAL=Color("4f8581")
const IVORY=Color("d7c8a8")
const GLASS=Color("202b2c")
var p:=P.new()
# Mark rigid groups without changing the cast vertex order. The stock
# importer uses these half-open intervals to split the baked triangles.
var joints:Array[Dictionary]=[]
func joint(start:int,kind:String,at:Vector3,r:=0.,axis:=Z):
	joints.append({"start":start,"end":p.verts.size(),"kind":kind,"at":at,"radius":r,"axis":axis})

func build():pass

func box(center:Vector3,size:Vector3,paint:Color,bevel:=.016):
	var r:=minf(bevel,size[size.min_axis_index()]*.37)
	if r<.001:
		p.box(center,size,paint)
		return
	var u:=size.x*.5
	var v:=size.z*.5
	var h:=size.y*.5
	var prev:=PackedVector3Array()
	for k in 4:
		var a:=r*.64 if k==0 or k==3 else 0.
		var y:float=[-h,-h+r,h-r,h][k]
		var points:=PackedVector3Array()
		for row in [[-u+r,-v+a],[u-r,-v+a],[u-a,-v+r],[u-a,v-r],[u-r,v-a],[-u+r,v-a],[-u+a,v-r],[-u+a,-v+r]]:
			points.append(center+Vector3(row[0],y,row[1]))
		if k:p.band(prev,points,[paint,paint.darkened(.36),paint,paint.lightened(.12)][k])
		else:
			var bottom:=points.duplicate()
			bottom.reverse()
			p.cap(bottom,paint.darkened(.5))
		prev=points
	p.cap(prev,paint)

func pipe(a:Vector3,b:Vector3,radius:float,color:Color,sides:=12,end_radius:=-1.):
	var axis:=(b-a).normalized()
	if axis.is_zero_approx():return
	var u:=axis.cross(Y if absf(axis.y)<.93 else Z).normalized()
	var v:=u.cross(axis)
	var r:=radius if end_radius<0 else end_radius
	var low:=PackedVector3Array()
	var high:=PackedVector3Array()
	for i in sides:
		var t:=TAU*i/sides
		var d:=u*cos(t)+v*sin(t)
		low.append(a+d*radius)
		high.append(b+d*r)
	p.band(low,high,color)
	low.reverse()
	p.cap(low,color)
	p.cap(high,color)

func beam(a:Vector3,b:Vector3,width:float,height:float,color:Color):
	var d:=(b-a).normalized()
	if d.is_zero_approx():return
	var u:=d.cross(Y if absf(d.y)<.99 else Z).normalized()*width*.5
	var v:=u.normalized().cross(d)*height*.5
	var aa:=PackedVector3Array([a-u-v,a+u-v,a+u+v,a-u+v])
	var bb:=PackedVector3Array([b-u-v,b+u-v,b+u+v,b-u+v])
	p.band(aa,bb,color)
	aa.reverse()
	p.cap(aa,color)
	p.cap(bb,color)

func hose(points:Array,radius:float,color:Color):
	for i in range(1,points.size()):
		var v:Vector3=(points[i]-points[i-1]).normalized()*radius*.32
		pipe(points[i-1]-v,points[i]+v,radius,color,9)

func wheel(center:Vector3,radius:float,width:float,side:float,rimcolor:Color,big_treads:=true):
	var first:=p.verts.size()
	var r:=radius
	var d:=Z*side
	var cap:=center+d*width*.5
	var inner:=center-d*width*.5
	var c:=TYRE
	var k:=.88 if big_treads else .947
	pipe(inner+d*width*.13,cap-d*width*.13,k*r,c,36)
	for a:float in S:
		var wall:=center+Z*a*width*.5
		pipe(wall-Z*a*width*.13,wall,k*r,c,36,r*(k-.145))
		pipe(wall,wall+Z*a*.008,(k-.169)*r,c.lightened(.04),36)
		pipe(wall+Z*a*.009,wall+Z*a*.016,(k-.22)*r,c,36)
	var n:=19 if big_treads else 35
	for i in n:
		for j:float in S:
			var t:=TAU*(i+.23*j)/n
			var u:=Vector3(cos(t),sin(t),0)
			var v:=Vector3(-sin(t),cos(t),0)
			var rr:=r*(k+.119 if big_treads else .998)
			var e:=center+rr*u
			var ds:=v*(.134 if big_treads else .034)*r
			var end:=e+Z*j*width*.445-u*r*.035+ds
			var start:=e+Z*j*width*.012-ds*.27
			var a:=v*r*(.074 if big_treads else .049)
			var b:=u*r*(.16 if big_treads else .073)
			var bright:=c.lightened(.067 if i%3 else .097)
			p.quad(start-a,end-a,end+a,start+a,bright)
			for g:float in S:p.quad(start+a*g,end+a*g,end+a*g-b,start+a*g-b,c)
			p.quad(end-a,end+a,end+a-b,end-a-b,c.lightened(.028))
	for row in [[.54,.019,INK],[.496,.039,rimcolor],[.431,.043,IRON],[.365,.058,rimcolor.darkened(.21)],[.23,.07,IRON],[.165,.14,rimcolor],[.121,.163,STEEL]]:
		pipe(cap,cap+d*row[1]*r,r*row[0],row[2],28)
	for j in 9:
		var angle:=TAU*j/9.
		var v:=Vector3(cos(angle),sin(angle),0.)*r
		pipe(cap+v*.31,cap+v*.31+d*.065*r,.046*r,INK,8)
		pipe(cap+v*.195,cap+v*.195+d*.089*r,.023*r,BRIGHT,6)

	joint(first,"wheel",center,radius)

func tally(center:Vector3,width:float,height:float,side:=1.):
	for j in 3:
		var o:=center+X*(j-1)*width*.32+Y*(j%2)*height*.05
		var v:=(Y-X*.38)*height*(.48+j*.021)
		p.quad(o-v-X*.044*width,o+v-X*.085*width,o+v+X*.072*width,o-v+X*.057*width,IVORY)

func lamp(center:Vector3,radius:float):
	for light in [[1.,.32,IRON],[.914,.41,BRIGHT],[.818,.45,INK],[.755,.49,Color("eaba71")],[.564,.534,Color("ffe6aa")]]:
		pipe(center+X*radius*.91,center-X*radius*light[1],radius*light[0],light[2],16)
	for i:float in [-1.,0.,1.]:
		var o:=center-X*radius*.57+Z*radius*.436*i
		pipe(o-Y*radius*.76,o+Y*radius*.76,radius*.061,IRON,6)

func _round(c:Vector3,d:Vector3,paint:Color):
	var prev:=PackedVector3Array()
	for j in range(9):
		var a:=PI*(j*.125-.5)
		var ring:=p.ring(c.x,c.y+d.y*sin(a),c.z,d.x*cos(a),d.z*cos(a),12)
		if j in [1,8]:
			for i in 12:
				if j==1:p.triangle(c-Y*d.y,ring[(i+1)%12],ring[i],paint)
				else:p.triangle(prev[i],prev[(i+1)%12],c+Y*d.y,paint)
		elif j:p.band(prev,ring,paint)
		prev=ring

func hand(hip:Vector3,seated:=true,coat:=Color("795237"),scale:=1.):
	var skin:=Color("9b6849")
	var h:=hip+(Y*.58-X*(.155 if seated else .05))*scale
	pipe(hip,h,.166*scale,coat,12,.196*scale)
	_round(h-Y*.042*scale,Vector3(.165,.155,.244)*scale,coat)
	pipe(hip,hip+Y*.073*scale,.182*scale,IRON,12)
	var top:=h+Y*.207*scale-X*.064*scale
	_round(top,Vector3(.123,.147,.111)*scale,skin)
	_round(top+Y*.064*scale,Vector3(.137,.118,.133)*scale,coat.lightened(.09))
	pipe(top+Y*.06*scale,top+Y*.099*scale,.142*scale,IRON)
	pipe(top-Y*.108*scale,top-Y*.03*scale,.129*scale,IRON)
	for s:float in S:
		var eye:=top-X*.109*scale+Z*s*.052*scale
		pipe(eye+X*.025*scale,eye-X*.03*scale,.051*scale,INK)
		var b:=hip+Z*.115*s*scale
		var knee:=b+Vector3(-.452 if seated else -.103,-.106 if seated else -.419,s*.056)*scale
		var boot:=knee+Vector3(.054 if seated else .042,-.394,s*.023)*scale
		pipe(b,knee,.112*scale,IRON,10,.082*scale)
		pipe(knee,boot,.086*scale,IRON.darkened(.18),9,.063*scale)
		pipe(boot,boot+Y*.188*scale,.081*scale,TYRE,9)
		box(boot-X*.049*scale,Vector3(.237,.123,.132)*scale,TYRE,.035)
		var arm:=h+Z*.189*s*scale
		var elbow:=arm+Vector3(.025,-.262,s*.063)*scale
		var glove:=arm+Vector3(-.307,-.193,s*.027)*scale
		pipe(arm,elbow,.087*scale,coat,10,.07*scale)
		pipe(elbow,glove,.064*scale,skin,9,.047*scale)
		_round(glove,Vector3(.077,.071,.061)*scale,IRON)
