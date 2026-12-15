extends "res://test/dry_road/bowser.gd"
## Salvaged factory stock, measured in workshop metres. On the road the
## length setting scales the whole assembly, including joints and crew.
const Operator=preload("res://test/dry_road/worker.gd")
const SAND:=Color("c4a169")
const SOOT:=Color("372e28")
const CHALK:=Color("b9b8a2")
const COPPER:=Color("aa673e")
const RAIL:=Color("526267")
const OXIDE:=Color("753e2a")
const PETROL:=Color("31595a")
const SIGNAL:=Color("d48d3c")
const BLACK:=Color("242322")
const SALT:=Color("d6cfb1")
const SEAM:=Color("61574d")
const GUM:=Color("342d27")
const FLARE:=Color("d69649")

# Narrow radiused shoulder, the curve of a pressed panel or a ship's
# chine. Successive rows need not share a centre, size or camber.
func rim(o:Vector3,a:float,b:float,rounding:=.17,steps:=5)->PackedVector3Array:
	var ring:=PackedVector3Array()
	for corner in 4:
		var phi:=(corner+.5)*PI*.5
		var v:=Vector3(signf(cos(phi))*(a-rounding),0.,signf(sin(phi))*(b-rounding))
		for j in steps+1:
			var t:=(corner+j/float(steps))*PI*.5
			ring.append(o+v+Vector3(cos(t),0,sin(t))*rounding)
	return ring

func bead(points:PackedVector3Array,r:float,paint:Color):
	for i in points.size():
		pipe(points[i-1],points[i],r,paint,6)

func nut(q:Vector3,n:Vector3,r:=.032,paint:=STEEL):
	pipe(q,q+n*r*.67,r*1.3,SOOT,7)
	pipe(q+n*r*.52,q+n*r*1.11,r,paint,6)

func bruise(q:Vector3,u:Vector3,v:Vector3,n:Vector3):
	var a:=q+n*.004
	p.quad(a-u,a-u*.16+v*.69,a+u,a+u*.44-v*.71,OXIDE)
	p.triangle(a-u*.994+n*.003,a+u*.39-v*.13+n*.003,a-u*.21+v*.599+n*.003,STEEL)
	p.triangle(a+u*.18-v*.87,a+u*.74-v*.62,a+u*.57-v*1.54,RUST)

func stave(a:Vector3,b:Vector3,n:Vector3,h:=.82,posts:=4,tint:=STEEL):
	for j in posts+1:
		var o:=a.lerp(b,j/float(posts))
		pipe(o-Y*.069,o+Y*h,.032,IRON,7)
		pipe(o-Y*.042,o+Y*.102,.061,OXIDE,8)
	pipe(a+Y*h,b+Y*h,.035,tint,8)
	pipe(a+Y*h*.51,b+Y*h*.51,.022,IRON,7)
	beam(a+Y*.072+n*.026,b+Y*.072+n*.026,.041,.129,tint)

func stair(a:Vector3,n:Vector3,h:float,steps:int):
	var lr:=n.cross(Y)
	for s:float in S:
		var pt:=a+lr*.285*s
		pipe(pt,pt+Y*(h+.62),.031,STEEL,8)
		hose([pt+Y*(h+.62),pt+Y*(h+.71)-n*.072,pt+Y*(h+.71)-n*.228,pt+Y*h-n*.259],.03,SAND)
		for k in 2:
			var foot:=pt+Y*(.17+k*(h-.219))
			pipe(foot,foot-n*.377,.029,IRON,6)
	for j in steps:
		var pt:=a+Y*(.092+j*(h-.094)/steps)
		pipe(pt-lr*.284,pt+lr*.284,.027,STEEL,7)

func grid(o:Vector3,wide:Vector3,up:Vector3,n:Vector3,count:int,c:Color):
	var x:=wide.normalized()
	var y:=up.normalized()
	p.quad(o-wide-up,o-wide+up,o+wide+up,o+wide-up,INK)
	for j in count:
		var mid:=o+up*(2.*(j+.5)/count-1.)
		var lip:=mid+n*.042+y*.014
		p.quad(mid-wide,lip-wide,lip+wide,mid+wide,c)
		pipe(lip-wide,lip+wide,.013,c.lightened(.138),6)
	for s:float in S:
		pipe(o+s*wide-up,o+s*wide+up,.024,IRON,6)
		for k:float in S:nut(o+x*(wide.length()-.025)*s+up*k,n,.019)

func hoop(o:Vector3,n:Vector3,r:float,width:float,c:Color,count:=18):
	var u:=n.cross(Y if absf(n.y)<.93 else X).normalized()
	var last:=o+u*r
	for i in range(1,count+1):
		var pt:=o+u.rotated(n,TAU*i/count)*r
		pipe(last,pt,width,c,7)
		last=pt

func booth(toe:Vector3,length:float,width:float,paint:Color,lid:Color,lean:=.16):
	# An old tram windscreen kept in its steel mullions. Side faces use
	# the same narrowed upper outline as the rain gutter and front glass.
	var a:=length*.5
	var b:=width*.5
	var window:=toe+Y*.935
	var crown:=toe+Y*1.89+X*lean
	var foot:=rim(toe,a-.045,b-.042,.158)
	var waist:=rim(toe+Y*.126,a,b,.161)
	var lower:=rim(window,a,b,.153)
	var upper:=rim(crown,a-.099,b-.081,.149)
	p.band(foot,waist,IRON)
	p.band(waist,lower,paint)
	p.cap(foot,paint.darkened(.36))
	bead(lower,.041,STEEL)
	var brow:=rim(crown-Y*.044-X*.044,a+.065,b+.049,.189)
	var head:=rim(crown+Y*.102-X*.018,a+.035,b+.044,.191)
	p.band(brow,head,lid.darkened(.154))
	p.band(head,rim(crown+Y*.142,a-.054,b-.066,.19),lid)
	p.cap(rim(crown+Y*.142,a-.054,b-.066,.19),lid)
	bead(brow,.021,IRON)
	for k in [0,5,6,11,12,17,18,23]:
		pipe(lower[k],upper[k],.048,paint,7)
	for s:float in S:
		var w:=Z*s
		var door:=toe+w*b+Y*.565
		box(door,Vector3(length*.633,.648,.058),paint.darkened(.081),.022)
		tally(door+w*.036-X*.103,.579,.474,s)
		var handle:=door+X*a*.42+Y*.217
		hose([handle-X*.087,handle-X*.088+w*.103,handle+X*.132+w*.103,handle+X*.121],.017,BRIGHT)
		for k in 2:
			var hinge:=door-X*a*.636+Y*(k-.5)*.445+w*.052
			pipe(hinge-Y*.066,hinge+Y*.066,.027,IRON,7)
		for x:float in [-.284,.56]:
			var u:=window+w*b+X*x*a
			var v:=crown+w*(b-.081)+X*x*(a-.099)
			beam(u,v,.065,.073,paint)
		var st:=window-X*a+w*b*.67
		var mt:=st-X*.222+w*(b*.33+.133)+Y*.49
		pipe(st,mt,.019,IRON,7)
		box(mt,Vector3(.076,.248,.149),STEEL,.021)
		# Wipers, clamped steel mesh and a narrow eyebrow.
		var front:=window-X*a
		var eave:=crown-X*(a-.099)
		if s<0:pipe(front,eave,.055,paint)
		pipe(front+w*b*.143,front.lerp(eave,.68)+w*b*.64,.017,BLACK,6)
		for i in 5:
			var x:=front+w*(b-.174)*(i+.47)*.2
			var end:=eave+w*(b-.253)*(i+.46)*.2
			pipe(x,end,.015,IRON,6)
		pipe(front.lerp(eave,.764),front.lerp(eave,.764)+w*(b-.193),.019,IRON,6)
		for j in 5:
			nut(door+X*(j-2)*length*.139-Y*.282+w*.029,w,.016)
		for j in 3:
			bruise(toe+Y*.292+w*(b+.031)+X*(j-1)*a*.254,X*.08,Y*.028,w)
		lamp(crown-X*(a+.097)+w*(b-.211)+Y*.023,.083)
	var seat:=toe+X*.276+Y*.577
	box(seat-Y*.094,Vector3(.529,.209,.62),SOOT)
	box(seat+X*.265+Y*.266,Vector3(.108,.668,.591),BLACK,.046)
	var wheel:=seat+Y*.392-X*.624
	hoop(wheel,Vector3(-.71,.704,0),.218,.017,IRON)
	pipe(wheel,toe-X*(a-.267)+Y*.878,.041,IRON)
	var hands:=[]
	for s:float in S:hands.append(wheel+Z*.194*s)
	Operator.fit(self,seat,"driver",COPPER,.985,hands)
	# The driver's seat is set in a recessed well.
	for s:float in S:
		var w:=Z*s
		var left:=window-X*a*.292+w*(b-.03)
		var right:=window+X*(a-.16)+w*(b-.03)
		var left_top:=crown-X*(a-.099)*.292+w*(b-.111)
		var right_top:=crown+X*(a-.25)+w*(b-.111)
		p.quad(left,left_top,right_top,right,GLASS)
		for x:float in S:
			var v:=window+X*(a-.16)*x+w*b
			var end:=crown+X*(a-.251)*x+w*(b-.081)
			beam(v,end,.089,.088,paint)
	p.quad(window+X*a-Z*(b-.16),window+X*a+Z*(b-.16),
		crown+X*(a-.099)+Z*(b-.241),crown+X*(a-.099)-Z*(b-.241),GLASS)

func guard_plates(datum:Vector3,half:float,paint:Color,number:=0):
	# Hinges face the shoulder. Four stripped gate doors lie inward over
	# the shoulders until a crush (or a local lift) sets them on edge.
	for i in 4:
		var s:float=S[i%2]
		var w:=Z*s
		var q:=datum+w*half+X*(.548 if i<2 else -.548)
		var back:=q-w*.443
		beam(q,back,.075,.083,IRON)
		beam(q-Y*.034,back-Y*.496,.069,.065,STEEL)
		pipe(q-X*.54,q+X*.54,.053,IRON,9)
		var begin:=p.verts.size()
		var door:=q-w*.259
		box(door,Vector3(1.057,.069,.498),paint if i!=1 else paint.darkened(.189),.034)
		box(door+Y*.038,Vector3(.88,.039,.364),paint.darkened(.148),.015)
		for j in 3:
			var o:=door+X*(j-1)*.149+Y*.061
			beam(o-w*.121-X*.062,o+w*.119+X*.062,.058,.01,SALT)
		for x:float in S:
			var mount:=q+X*x*.399
			pipe(mount-X*.069,mount+X*.069,.072,STEEL,9)
			for z:float in S:nut(door+X*.476*x+w*.195*z+Y*.032,Y,.022)
		bruise(door+Y*.059+X*.278,X*.119,Z*.037,Y)
		joint(begin,"plate",q,number+i,-s*X)
