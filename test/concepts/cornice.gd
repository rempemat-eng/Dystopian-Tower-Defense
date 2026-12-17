extends "res://test/concepts/road_kit.gd"
## A snow-shed carrier. Three separate hinged avalanche fences protect
## one heating-oil tank. Each panel folds at its scrap shear pin.
const TITLE:="Cornice"
const KIND:="vehicle"
const PEER:="hauler"
const RULE:="Each snow fence catches one lob, then folds flat over the oil tank."
const STOP:="thaw"
const POST:="mortar"
const TARGET:=Vector3(0.,0.,-2.51)
const WIDTH:=7.6
const STILL:=0.
const S=preload("res://src/yard_steel.gd")
const Thaw=preload("res://src/regional/thaw/stock.gd")
const Raid=preload("res://src/haul_trim.gd")
const K=preload("res://src/fieldworks.gd")
const NAVY=Color("374955")
const CRUST=Color("dae4dc")
const SAFETY=Color("dc9b24")
const RED=Color("9b4229")
const GREY=Color("58656b")
const SHEET=Color("819195")
const STOPS:=[1.25,3.04,4.82]
const FLIGHT:=.69
var frame_rails:=Node3D.new()
var fences:=[]
var roof_hand:MeshInstance3D
var shell:MeshInstance3D
var chips:=[]
var spray:=[]
var hot:MeshInstance3D

func _init(_branch:int=-1):
	add_child(frame_rails)
	frame_rails.name="Cradle"
	var bed:=K.new()
	# Split steering frame. The outriggers and deflector ride with the
	# sprung body while all eight chained tyres stay on the road.
	frame(bed,1.288,.425,.472,NAVY)
	for x:float in [-1.042,-.544,.457,.98]:
		bed.pipe(X*x+Y*.236-Z*.406,X*x+Y*.236+Z*.406,.077,IRON)
		bed.pipe(X*x+Y*.211,X*x+Y*.489,.118,TAR,10)
		for s:float in SIDES:
			Thaw._chain(self,Vector3(x,.237,s*.427),.23,.189,RED if x>0. else SAFETY)
			var tyre:=get_child(-1)
			tyre.set_meta("wheel",.23)
			wheels.append(tyre)
			var wing:=Vector3(x,.499,s*.43)
			bed.block(wing,Vector3(.447,.053,.208),.014,IRON)
			bed.block(wing+Y*.035,Vector3(.419,.026,.196),.037,SHEET)
			for i in 4:
				var step:=wing+Z*.097*s+X*(i-1.5)*.109
				bed.block(step,Vector3(.09,.047,.019),.009,NAVY)
	_tank(bed)
	_cab(bed)
	_nose(bed)
	for i in 3:_gate(i,bed)
	assemble(bed,"Hauler",Vector3.ZERO,frame_rails)
	var lookout:=Raid.new()
	lookout._watch(Vector3.ZERO,.97,false)
	roof_hand=assemble(lookout.lookout,"Leeward",Vector3(.651,1.109,-.106),frame_rails)
	Enamel.dress(self,"cornice",STOP)
	Thaw.shade(self,Vector2(1.784,.747))
	_missile()
	pose(0.,TARGET+Y*.78)

func _cab(b:K):
	# Split driver's cab, extended radiator snout and one insulated
	# flue. Open side glazing makes the driver visible under the peak.
	var p:=Vector3(.731,.547,.056)
	cab(b,p,SAFETY,NAVY,true,false)
	for part in [head,get_node("Driver")]:part.reparent(frame_rails,false)
	b.block(p+Y*.517-X*.057,Vector3(.602,.025,.667),.051,CRUST,-.018)
	b.block(Vector3(1.113,.646,.018),Vector3(.334,.267,.711),.047,RED)
	for j in 6:
		var at:=Vector3(1.28,.55+.035*j,.018)
		b.beam(at-Z*.286,at+Z*.286,.021,.028,TAR)
	for j in 4:
		var at:=Vector3(.489+.091*j,.618,.424)
		b.pipe(at,at+Z*.013,.011,IRON,6)
	var hood:=Vector3(1.123,.789,0.)
	b.block(hood,Vector3(.327,.042,.746),.035,RED)
	b.block(hood+Y*.023,Vector3(.309,.014,.69),.029,CRUST,-.036)
	for s:float in SIDES:
		var wing:=Vector3(1.198,.669,s*.435)
		b.block(wing,Vector3(.19,.166,.148),.034,IRON)
		lamp(b,wing+X*.08,X,.059,Color("f4cc71"))
		var side:=Vector3(.773,.869,.391*s+.045)
		b.beam(side-X*.232,side+X*.181,.018,.024,GREY)
		b.beam(side-X*.233-Y*.039,side+X*.208-Y*.039,.018,.024,IRON)
		b.beam(side+X*.171-Y*.116,side+X*.087+Y*.151,.024,.042,SAFETY)
	# Steps in the gap between the bogies.
	for j in 3:
		var rung:=Vector3(.036,.158+.123*j,.524)
		b.beam(rung-X*.182,rung+X*.151,.063,.023,SHEET)
	for x:float in [-.147,.189]:
		b.pipe(Vector3(x,.148,.501),Vector3(x,.511,.501),.018,RED)
	var stack:=Vector3(.436,.542,-.407)
	exhaust(b,stack,.904)
	for j in 10:b.pipe(stack+Y*(.11+j*.041),stack+Y*(.129+j*.041),.055,HEMP,12)
	b.beam(stack+Y*.434,stack+Y*.434+Z*.162,.047,.037,IRON)

func _tank(b:K):
	# An insulated oil bowser, held by two bands and a short rear pump
	# cage. The blue-grey faces belong to the bearer, yellow to the screens.
	var centre:=Vector3(-.49,.839,0.)
	S._turn(b,centre,X,[[-.86,.15],[-.811,.263],[-.724,.313],[.732,.313],[.828,.265],[.86,.14]],[IRON,RED,NAVY,RED,IRON],25)
	for x:float in [-.591,.472]:
		var rail:=centre+X*x
		b.pipe(rail,rail+X*.072,.328,IRON,26)
		b.pipe(rail+X*.008,rail+X*.019,.333,TIN,26)
		for s:float in SIDES:
			var clamp_at:=rail+Vector3(.023,-.271,.298*s)
			b.beam(clamp_at,clamp_at+Vector3(0,.153,.011*s),.072,.021,GREY)
			b.pipe(clamp_at,clamp_at+Z*s*.049,.021,TIN,7)
	b.block(centre+Vector3(-.116,-.013,.321),Vector3(.422,.164,.023),.014,RED)
	tally(b,centre+Vector3(-.153,-.004,.335),1.,1.16)
	hose(b,[Vector3(-1.337,.834,.0),Vector3(-1.413,.816,.058),Vector3(-1.402,.712,.337),Vector3(-1.22,.649,.41),Vector3(-.885,.596,.421),Vector3(-.695,.717,.392),Vector3(-.683,.814,.283)],.037,TAR)
	for j in 3:
		var eye:=Vector3(-1.303,.743,.314-j*.278)
		b.beam(eye-Y*.196,eye+Y*.226,.039,.043,GREY)
	for y in [.592,.902]:
		b.beam(Vector3(-1.312,y,.397),Vector3(-1.312,y,-.397),.044,.046,IRON)
	for s:float in SIDES:
		var corner:=Vector3(-1.268,.638,.388*s)
		b.block(corner,Vector3(.052,.115,.108),.01,TAR)
		lamp(b,corner-X*.027,-X,.043,Color("ab3d24"))
		# Diagonal braces transmit the force into both frame rails.
		for j in 3:
			var base:=Vector3(-1.11+j*.561,.552,s*.365)
			b.beam(base,base+Vector3(.121,.632,.091*s),.071,.052,GREY)
			b.beam(base+X*.246,base+Vector3(.124,.568,.098*s),.046,.041,IRON)
			b.pipe(base+Vector3(.116,.494,.077*s),base+Vector3(.116,.494,.121*s),.021,BRASS,7)
		b.beam(Vector3(-1.303,1.188,.456*s),Vector3(.349,1.188,.456*s),.083,.075,RED)

func _nose(b:K):
	# Reversible wear shoes and replaceable quarry teeth below a V plough.
	var root:=Vector3(1.687,.096,0.)
	for s:float in SIDES:
		var toe:=Vector3(-.283,0,.562*s)
		var heel:=Vector3(-.17,.421,0)
		var centre:=root+toe*.5+heel*.5
		b.beam(centre-X*.339,centre,.112,.094,IRON)
		b.quad(root,root+toe,root+toe+heel,root+heel,NAVY if s>0 else RED)
		for i in 5:
			var foot:=root+toe*(i+.14)*.2
			var h:=heel*(.99-i*.029)
			b.beam(foot,foot+h,.031,.029,GREY)
			b.beam(foot+X*.016,foot+X*.016+toe*.175,.063,.051,TIN)
			b.pipe(foot+h*.66,foot+h*.66+X*.029,.012,TIN,6)
			b.pipe(foot+h,foot+h+Vector3(.041,.095+.032*(i%2),0.),.033,IRON,5,.003)
		b.beam(root+heel,root+toe+heel,.041,.045,SAFETY)
	b.pipe(root-X*.017,root-X*.016+Y*.172,.047,GREY,9)
	b.beam(root+Vector3(-.17,.421,0),root,.044,.032,IRON)

func _gate(i:int,b:K):
	var pivot:=Vector3(-.985+.543*i,1.201,.44)
	var height:float=[.95,1.129,.886][i]
	var panel:=K.new()
	b.pipe(pivot-X*.251,pivot+X*.251,.054,IRON,14)
	for s:float in SIDES:
		var rivet:=pivot+X*s*.248
		b.pipe(rivet-X*.029,rivet+X*.029,.059,BRASS,16)
		var arm:=X*.21*s
		panel.beam(arm,arm-Z*height,.051,.044,IRON)
		panel.beam(arm+Y*.019,arm-Z*height+Y*.019,.026,.05,SAFETY)
		var toe:=arm-Z*height
		panel.pipe(toe,toe-Z*(.097+i*.025),.038,TIN,6,.003)
	for j in 7:
		var crossbar:=-Z*(height*(.099+.14*j))
		var plank:Color=[NAVY,SAFETY,SAFETY,SHEET,RED][(i*2+j)%5]
		var c:=crossbar+Y*.018
		panel.beam(c-X*.254,c+X*.254,.086,.038,plank)
		if j%3==0:
			panel.beam(c+Y*.027-X*.242,c+Y*.027+X*.212,.049,.012,CRUST)
		for s:float in SIDES:
			var stud:=c+X*.21*s
			panel.pipe(stud,stud+.031*Y,.014,TIN,7)
	panel.beam(-X*.208-Y*.024,X*.211-Z*height-Y*.024,.038,.039,IRON)
	# Broad notched edge. A missing tooth and different bar lengths
	# distinguish the collapsed sections, even viewed from the valley.
	for j in 3:
		var tip:=X*(j-1)*.124-Z*(height-.072)
		var end:=tip+Vector3(.03*sin(i+j),0.,-.133-.073*((j+i)%3))
		panel.pipe(tip,end,.052,SAFETY if j==i else GREY,5,.002)
	for j in 3:
		var hanger:=X*(.19-.151*j)-Z*.081
		panel.pipe(hanger,hanger-Y*(.046+.036*((j+i)%3)),.017,CRUST,6,.003)
	var sheet:=assemble(panel,"SnowFence",pivot,frame_rails)
	var rod:=K.new()
	rod.pipe(Vector3.ZERO,X*.562,.028,RED,10)
	rod.pipe(X*.5,X,.018,TIN,12)
	var prop:=assemble(rod,"Breakaway",pivot-Z*.89,frame_rails)
	fences.append([sheet,prop])

func _missile():
	var b:=B.new()
	b.pipe(-X*.089,X*.037,.046,GREY,10)
	b.pipe(X*.018,X*.084,.046,BRASS,9,.016)
	b.pipe(-X*.095,-X*.068,.049,RED,10)
	shell=assemble(b,"Mortar")
	var flash:=B.new()
	flash.pipe(Vector3.ZERO,Y*.184,.142,Color("fcaf4c"),12,.064)
	hot=flash.finish("Spall",true)
	add_child(hot)
	for i in 16:
		var part:=B.new()
		part.block(Vector3.ZERO,Vector3(.027,.017,.031+.026*(i%3)),.003,CRUST if i%4 else RED)
		chips.append(assemble(part,"Rime"))
		var sparks:=B.new()
		sparks.pipe(Vector3.ZERO,X*.141,.011,Color("f3ad54"),6,.001)
		var chip:=sparks.finish("Spark",true)
		add_child(chip)
		spray.append(chip)

func travel(seconds:float)->float:
	return (seconds-3.)*1.09

func pose(seconds:float,target:Vector3):
	var travel_x:=travel(seconds)
	var i:=0 if seconds<1.99 else 1 if seconds<3.78 else 2
	var step:float=seconds-STOPS[i]
	var kick:=smoothstep(0.,.06,step)*(1.-smoothstep(.06,.34,step))
	frame_rails.position.y=.006*sin(seconds*8.)-.028*kick
	frame_rails.rotation.x=.009*sin(seconds*5.3)+.039*kick
	roof_hand.rotation.y=.18*sin(4.*seconds)
	roof_hand.rotation.z=.027*sin(12.*seconds)-.096*kick
	for j in 3:
		var crease:float=seconds-STOPS[j]
		var fence:MeshInstance3D=fences[j][0]
		var rod:MeshInstance3D=fences[j][1]
		var raised:float=[.597,.842,.446][j]
		fence.rotation.x=lerpf(raised,.042,smoothstep(.009,.216,crease))+.107*sin(22.*maxf(crease-.216,0.))*exp(-9.*maxf(crease-.216,0.))
		var span:Vector3=fence.transform*Vector3(.0,0.,-.618)-rod.position
		rod.basis=Basis(Quaternion(X,span.normalized())).scaled_local(Vector3(span.length(),1.,1.))
	var shutter:MeshInstance3D=fences[i][0]
	var contact:Vector3=frame_rails.transform*shutter.transform*Vector3(0.,.063,-.504)
	shell.visible=step>=-FLIGHT and step<0.
	tell(seconds,STOPS[i]-FLIGHT,"mortar")
	tell(seconds,STOPS[i],"impact")
	if shell.visible:
		# Shooter is fixed in the world, the target moves. Predict where
		# the raised panel will be at impact, and lead the shell into it.
		var u:=1.+step/FLIGHT
		var end:=contact+X*(travel(STOPS[i])-travel_x)
		shell.position=target.lerp(end,u)+Y*(4.2*u*(1.-u))
		shell.basis=Basis(Quaternion(X,(end-target+Y*(4.2-8.4*u)).normalized()))
	hot.visible=step>=0. and step<.151
	hot.position=contact
	hot.scale=Vector3.ONE*(.22+1.23*sin(PI*clampf(step/.16,0.,1.)))
	for j in chips.size():
		var chip:MeshInstance3D=chips[j]
		var spark:MeshInstance3D=spray[j]
		chip.visible=step>=0. and step<.641
		spark.visible=step>=0. and step<.241
		if not chip.visible:continue
		var v:=Vector3(sin(j*3.21)*1.6,.948+j*.146,cos(j*2.14)*1.64)
		var origin:=contact+v*step-Y*(step*step*5.7)
		if origin.y<.035:
			chip.visible=false
			continue
		chip.position=origin
		chip.rotation=Vector3(4.*step,j*step,.78*j*step)
		spark.position=origin+v*step
		spark.basis=Basis(Quaternion(X,v.normalized()))
	roll(seconds,travel_x)
