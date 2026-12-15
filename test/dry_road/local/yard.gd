extends "res://test/dry_road/shop.gd"
## Common items in the Board's roadside workshops. Units are metres.
const Crew=preload("res://test/dry_road/worker.gd")
const TAR=Color("262322")
const BROWN=Color("724631")
const ENAMEL=Color("a34832")
const TAPE=Color("dcc794")
const INLET=Color("607a79")
const ASH=Color("b9b4a6")
const CORK=Color("916140")
const FOG=Color("afbaa9")
const TWINE=Color("977b56")
const ANVIL=Color("545049")
const COAL=Color("2b302e")

func rivet(o:Vector3,n:Vector3,r:=.016,c:=STEEL):
	pipe(o-n*.006,o+n*.009,r*1.28,TAR,8)
	pipe(o+n*.009,o+n*.017,r,c,6,r*.86)

# The normal of an exposed plate matters for the corner weathering pass.
func sheet(a:Vector3,b:Vector3,c:Vector3,d:Vector3,n:Vector3,paint:Color):
	if (c-a).cross(b-a).dot(n)>0:p.quad(a,b,c,d,paint)
	else:p.quad(a,d,c,b,paint)

func ring(o:Vector3,u:Vector3,v:Vector3,r:float,paint:Color,n:=18):
	var prev:=o+u
	for i in range(1,n+1):
		var theta:=TAU*i/n
		var at:=o+u*cos(theta)+v*sin(theta)
		var d:=prev.direction_to(at)*r*.28
		pipe(prev-d,at+d,r,paint,7)
		prev=at

func chip(o:Vector3,u:Vector3,v:Vector3,n:Vector3,tint:=BROWN):
	var q:=o+n*.002
	sheet(q-u,q+u*.36+v,q+u,q-u*.61-v*.29,n,tint)
	sheet(q-u*.85-v*.27,q-u*.35-v*.14,q+u*.74-v*.55,q+u*.23-v*.83,n,STEEL)
	sheet(q-u*.62+v*.73,q+v*1.36,q-u*.38+v*1.77,q-u*.74+v*1.22,n,tint.darkened(.2))

func cushion(hip:Vector3,s:=1.):
	var pan:=hip-Y*.118*s-X*.127*s
	box(pan,Vector3(.479,.097,.472)*s,TYRE,.03)
	box(pan-Y*.059*s,Vector3(.439,.033,.41)*s,ANVIL)
	var spine:=hip+X*.155*s
	beam(spine-Y*.122*s,spine+Y*.494*s+X*.02*s,.472*s,.085*s,TAR)
	beam(spine-Y*.12*s+X*.054*s,spine+Y*.452*s+X*.075*s,.39*s,.03*s,STEEL)
	for side:float in S:
		pipe(spine-Y*.14*s+Z*.179*s*side,pan-Y*.231*s+Z*.179*s*side,.031*s,IRON)

# Driver, column and wheel share the same two grip centres.
func driver(hip:Vector3,coat:Color,s:=1.):
	cushion(hip,s)
	var o:=hip+(-X*.49+Y*.36)*s
	var up:=(-X*.62+Y*.78)*.2*s
	var across:=Z*.205*s
	var col:=across.cross(up).normalized()
	pipe(o,o+col*.487*s,.037*s,IRON)
	pipe(o-col*.016*s,o+col*.062*s,.066*s,TAR)
	ring(o,across,up,.017*s,TYRE)
	for end:Vector3 in [across,-across,-up]:
		beam(o,o+end,.031*s,.024*s,STEEL)
	Crew.fit(self,hip,"driver",coat,s,[o-across,o+across])

func grip(a:Vector3,b:Vector3,n:Vector3,depth:=.071,paint:=BRIGHT):
	var c:=a+n*depth
	var d:=b+n*depth
	hose([a,c,d,b],.016,paint)
	rivet(a,n,.023)
	rivet(b,n,.023)

func drum(o:Vector3,r:float,height:float,c:Color):
	var tip:=o+Y*height
	pipe(o,tip,r,c,24)
	for f:float in [.02,.31,.69,.974]:
		var a:=o+Y*f*height
		pipe(a-Y*.011,a+Y*.008,r*1.036,c.darkened(.3),24)
	pipe(tip,tip+Y*.004,r*.86,c.darkened(.07),22)
	pipe(tip+X*r*.62,tip+X*r*.62+Y*.032,.042,IRON,10)
	pipe(tip+X*r*.62+Y*.032,tip+X*r*.62+Y*.04,.036,STEEL,6)
	for side:float in S:
		var u:=o+X*r*.52*side
		var top:=u+Y*(height+.018)
		beam(top-Z*r*.89,top+Z*r*.89,.032,.012,TAR)
		for edge:float in S:
			beam(top+Z*r*.89*edge,u+Z*r*.999*edge,.032,.013,TAR)
			box(u+Z*r*1.008*edge+Y*.21,Vector3(.052,.064,.024),STEEL,.005)

func axle(x:float,r:float,offset:float,width:float,rim:Color,offset_spring:=.43):
	var hub:=Vector3(x,r,0)
	pipe(hub-Z*offset,hub+Z*offset,.077,INK)
	_round(hub,Vector3(.153,.156,.203),ANVIL)
	for side:float in S:
		var wheel_at:=hub+Z*offset*side
		var spring:=hub+Z*offset_spring*side
		for j in 3:
			var unit:=spring+Y*(.086+.017*j)
			for k:float in S:
				beam(unit,unit+X*(.39+.071*j)*k+Y*.096,.057,.019,IRON)
		pipe(spring-Y*.016,spring-X*.108+Y*.36,.044,ANVIL)
		wheel(wheel_at,r,width,side,rim if side>0 else rim.darkened(.19))

func guard(x:float,r:float,offset:float,width:float,side:float,c:Color):
	var d:=Z*side
	var hub:=Vector3(x,r,0)
	var ex:=d*width*.5
	var a:=Vector3.ZERO
	for j in 17:
		var t:=.079*PI+.842*PI*j/16.
		var u:=X*cos(t)+Y*sin(t)
		var point:=hub+d*offset+u*(r+.126)
		if j>0:
			sheet(a-ex,a+ex,point+ex,point-ex,u,c)
			var skirt:=u*.056
			sheet(a+ex,a+ex-skirt,point+ex-skirt,point+ex,d,c.darkened(.19))
			beam(a+ex,point+ex,.018,.025,STEEL)
			if j%5==3:rivet(point+ex-u*.027,d,.012)
		if j==5 or j==11:
			beam(point-ex,point-d*offset*.58-Y*.09,.039,.053,IRON)
		a=point

func oil_bath(o:Vector3,height:float):
	var tip:=o+Y*height
	pipe(o,tip,.063,IRON)
	for i in 3:rivet(o+Y*height*(i+.21)/3.+Z*.061,Z,.011)
	pipe(tip-Y*.208,tip,.103,ANVIL,16)
	for j in 5:
		var q:=tip-Y*(.186-.032*j)
		pipe(q,q+Y*.014,.114,STEEL,16)
	pipe(tip-Y*.027,tip+Y*.024,.139,BROWN,14,.102)
	pipe(tip+Y*.024,tip+Y*.034,.097,CORK,14)
