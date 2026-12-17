extends Node3D
## Four study vehicles use the same scale, trim, working wheels, driver,
## enamel and fabric shaders as the road fleet. Nothing registers a job.
const B=preload("res://src/quarry_mesh.gd")
const Body=preload("res://src/coachwork.gd")
const Tailor=preload("res://src/tailor.gd")
const Enamel=preload("res://src/district_finish.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const TAR=Color("242426")
const IRON=Color("453e39")
const ASH=Color("938b75")
const OX=Color("7f3d26")
const DIRT=Color("734e3a")
const HEMP=Color("b5966a")
const TIN=Color("b6b5a6")
const BONE=Color("e2d6ad")
const FUEL=Color("a36d35")
const BRASS=Color("ca974f")
const OCEAN=Color("345c60")
const GLASS=Color("223336")
const SIDES:=[-1.,1.]
signal cue(name:String)
var wheels:Array[Node3D]=[]
var head:Node3D
var hand:Node3D
var previous:=-1.

func assemble(batch:B,tag:String,at:=Vector3.ZERO,host:Node3D=self)->MeshInstance3D:
	var mesh:=batch.finish(tag)
	mesh.position=at
	host.add_child(mesh)
	return mesh

func mount(tag:String,at:Vector3,host:Node3D=self)->Node3D:
	var n:=Node3D.new()
	n.name=tag
	n.position=at
	host.add_child(n)
	return n

func tell(t:float,at:float,sound:String):
	if previous>=0. and previous<at and t>=at:cue.emit(sound)

func roll(t:float,metres:float):
	for wh in wheels:wh.rotation.z=-metres/float(wh.get_meta("wheel"))
	if head:
		head.rotation.y=.19*sin(2.45*t)+.12*cos(5.4*t)
		head.position.y=Vector3(head.get_meta("seat")).y+.004*sin(8*t)
	previous=t

# Brake on the chalk line, lift away after stowing the load.
func travel(t:float)->float:
	return 2.2*(pow(maxf(0.,(t-4.84)/1.16),2.)-pow(maxf(0.,1.-t/1.16),2.))

func tally(b:B,at:Vector3,sign_:float,unit:=1.):
	for i in 3:
		var p:=at+X*(i-1)*.046*unit
		b.beam(p-Y*.055*unit,p+X*.018*unit+Y*(.053-.006*(i%2))*unit,.019*unit,.008*unit,BONE)
	b.beam(at-X*.081*unit+Z*.005*sign_,at+X*.095*unit+Y*.022*unit+Z*.005*sign_,.009*unit,.012*unit,BONE)

func lamp(b:B,at:Vector3,axis:Vector3,r:float,glass:=BONE):
	b.pipe(at-axis*.036,at+axis*.013,r*1.12,TAR,13)
	b.pipe(at+axis*.014,at+axis*.036,r,ASH,13,r*.91)
	b.pipe(at+axis*.035,at+axis*.042,r*.8,glass,13,r*.65)

func hose(b:B,points:Array,r:float,colour:=TAR):
	for i in range(1,points.size()):
		var a:Vector3=points[i-1]
		var c:Vector3=points[i]
		var u:=a.direction_to(c)*r*.26
		b.pipe(a-u,c+u,r,colour,9)

func exhaust(b:B,base:Vector3,height:float):
	var lip:=base+Y*height
	b.pipe(base,lip,.037,IRON,12)
	b.pipe(base+Y*.064,lip-Y*.161,.052,ASH,12)
	for frac:float in [.12,.59,.863]:
		var c:=base+Y*height*frac
		b.pipe(c-Y*.014,c+Y*.014,.055,TAR,12)
	b.pipe(lip,lip-X*.115+Y*.072,.04,OX,12)
	b.pipe(lip-X*.115+Y*.072,lip-X*.117+Y*.073,.031,TAR,12)

func wheel(b:B,axle:float,r:float,track:float,hub:Color,host:Node3D=self,tread:=true):
	var c:=Vector3(axle,r+.006,0)
	b.pipe(c-Z*track,c+Z*track,r*.28,TAR,10)
	for side:float in SIDES:
		var w:=preload("res://src/regional/return/fleet/press_fit.gd").new()
		var a:=Z*side
		var depth:=r*.39
		w.pipe(-a*depth,a*depth,r*.95,TAR,24)
		w.flange(a*depth,a*(depth+.016),r*.84,IRON,24,r*.72)
		w.flange(a*(depth+.016),a*(depth+.022),r*.69,TAR,20)
		w.flange(a*(depth+.022),a*(depth+.031),r*.55,hub,16,r*.42)
		w.flange(a*(depth+.031),a*(depth+.052),r*.21,ASH,10)
		for j in 18:
			var radial:=Y.rotated(Z,j*TAU/18)
			if tread:
				w.beam(radial*r*.956-a*depth,(radial.rotated(Z,.076))*r*.956+a*depth,.034,.019,Color("322e2c"))
			if j%3==0:
				var end:=radial*r*.301+a*(depth+.030)
				w.flange(end,end+a*.016,.009,TIN,6)
		var wh:=assemble(w,"Axle",c+a*track,host)
		wh.set_meta("wheel",r)
		wheels.append(wh)

func frame(b:B,length:float,width:float,height:float,paint:Color):
	for side:float in SIDES:
		var p:=Y*height+Z*(width-.15)*side
		b.beam(p-X*length,p+X*length,.062,.097,IRON)
		var rail:=Y*(height+.085)+Z*(width-.016)*side
		b.beam(rail-X*length,rail+X*length,.049,.081,paint)
		for j in 9:
			var stud:=rail+X*length*(j-4)*.238+Z*.026*side
			b.pipe(stud,stud+Z*side*.012,.012,ASH,6)
		b.block(rail-X*length,Vector3(.08,.12,.068),.013,OX)
		b.pipe(p-X*length,p-X*(length+.052),.05,TAR)
	b.block(Y*(height+.04),Vector3(length*2.,.045,width*2.),.025,TAR)
	b.block(X*(length+.033)+Y*height,Vector3(.132,.12,2.*width+.091),.025,IRON)
	b.block(X*(length+.1)+Y*(height+.04),Vector3(.016,.026,2.*width+.052),.008,ASH)
	for j in 5:
		b.beam(X*(length+.087)+Y*(height-.04)+Z*(j-2)*.142,
			X*(length+.136)+Y*(height+.056)+Z*(j-2)*.142,.024,.033,OX)

# Driver's shoulders and mask are visible through the slit on the near side.
# Both forearms meet the crossbar. The rear of the seat lies inside the cabin.
func driver(at:Vector3,coat:Color,hood:Color,style:String):
	var b:=B.new()
	Tailor.jacket(b,coat,OX,.96)
	b.pipe(Y*.175,Y*.208+X*.014,.054,HEMP,12,.048)
	b.block(Y*.079-X*.082,Vector3(.044,.20,.186),.016,IRON)
	b.pipe(Vector3(.183,.146,-.125),Vector3(.183,.146,.125),.012,TAR)
	b.pipe(Vector3(.183,.146,0),Vector3(.258,.046,0),.024,ASH)
	for side:float in SIDES:
		var a:=Vector3(.004,.163,.088*side)
		var elbow:=Vector3(.084,.07,.116*side)
		var fingers:=Vector3(.174,.147,.085*side)
		b.pipe(a,elbow,.038,coat,11,.034)
		b.pipe(a.lerp(elbow,.36),a.lerp(elbow,.44),.039,ASH,11)
		b.pipe(elbow,fingers,.034,coat,11,.022)
		b.pipe(elbow.lerp(fingers,.77),fingers,.029,DIRT,10,.021)
		var glove:=B.new()
		Tailor.glove(glove,side)
		preload("res://src/haul_trim.gd")._garment(b,glove,fingers,1.)
	assemble(b,"Driver",at)
	var face:=B.new()
	Tailor.face(face,Vector3.ZERO,X,Y,hood,style,1,true)
	head=assemble(face,"Goggles",at+Y*.26+X*.029)
	head.set_meta("seat",head.position)

func cab(b:B,base:Vector3,tint:Color,cloth:Color,raked:=true,visor:=false):
	var roof:=base+Y*.474
	var skew:=.091 if raked else .029
	b.block(base+Y*.083,Vector3(.597,.171,.681),.046,tint)
	b.block(base-X*.27+Y*.274,Vector3(.048,.412,.623),.014,IRON)
	b.block(base-X*.236+Y*.321,Vector3(.03,.235,.575),.005,GLASS)
	driver(base+Vector3(-.073,.12,.186),Color("655446"),cloth,"wrap" if raked else "hood")
	for side:float in SIDES:
		var hinge:=base+Z*.345*side
		b.block(hinge+Y*.084-X*.063,Vector3(.377,.141,.033),.01,tint.darkened(.10 if side>0 else .18))
		b.beam(hinge-X*.169+Y*.133,hinge-X*.096+Y*.133,.023,.019,ASH)
		var rail:=base+Z*.31*side
		for x:float in [-.244,.251]:
			var start:=rail+X*x+Y*.166
			b.beam(start,start+Y*.31-X*(skew if x>0. else 0.),.042,.038,tint)
		b.pipe(rail+X*.191+Y*.268,rail+X*.238+Y*.29+Z*.12*side,.012,IRON)
		b.block(rail+X*.245+Y*.281+Z*.127*side,Vector3(.03,.091,.048),.01,ASH)
		b.beam(hinge+Y*.192-X*.242,hinge+Y*.192+X*.272,.018,.022,TAR)
		tally(b,hinge+Y*.074+Z*.019*side,side,.74)
		lamp(b,base+X*.29+Y*.095+Z*.264*side,X,.039)
	b.beam(base+X*.24+Y*.166,base+X*(.24-skew)+Y*.49,.026,.035,IRON)
	b.block(roof-X*skew*.36,Vector3(.70-skew,.063,.747),.032,cloth)
	b.block(roof-Y*.031-X*skew*.36,Vector3(.718-skew,.019,.754),.024,TAR)
	for i in 4:
		var rib:=roof+Y*.035+Z*(i-1.5)*.161
		b.beam(rib-X*.227,rib+X*.217,.02,.016,tint.darkened(.15))
	if visor:
		for j in 3:
			var slat:=base+X*(.263-skew*.25-.018*j)+Y*(.208+j*.074)
			b.beam(slat-Z*.33,slat+Z*.33,.029,.022,IRON)
	for s:float in SIDES:
		var lamp_at:=roof+X*(.29-skew*.49)+Z*.284*s
		lamp(b,lamp_at,X,.024,BRASS)
