extends "res://test/concepts/boss_frame.gd"
## A clinic breacher made from an articulated demolition carrier. Each
## catch screen rotates about its own trunnion. A hit dumps the hinge.
const TITLE:="Ward breaker"
const KIND:="vehicle"
const PEER:="rake"
const RULE:="Each catch net eats one hit. Drop both with a fast gun before the heavy shot."
const STILL:=1.62
const WIDTH:=7.35
const STOP:="limekiln"
const TARGET:=Vector3(1.,0.,-2.7)
const POST:="repeater"
const SHELL=Color("775442")
const GLASS=Color("5e7a76")
const OLIVE=Color("747452")
var screens:Array=[]
var ash:Array=[]
var hull:Node3D

func _init(branch:int=-1):
	super(branch)
	hull=part_at(self,Vector3.ZERO,"DemolitionKeel")
	var b=B.new()
	frame(b,-1.64,1.41,.49,.81,IRON)
	axles(self,b,[-1.23,-.53],.302,.463,OLIVE)
	axles(self,b,[.98],.265,.456,GLASS)
	# A low, angled nose with a sight slit. The ice boxes ride above the
	# transfer axle behind it, under a second-hand lift cage.
	panel(b,Vector3(.48,.691,0.),Vector3(.74,.43,.83),SHELL)
	windows(b,Vector3(.49,.895,0.),.816,.69,.216,OLIVE,.135)
	panel(b,Vector3(1.12,.636,0.),Vector3(.626,.245,.716),OLIVE)
	for j in 9:
		var p:=Vector3(1.446,.636,(j-4)*.067)
		b.beam(p+Y*.092,p-Y*.09,.045,.052,IRON if j%3 else DARK)
	for j in 6:
		var p:=Vector3(.918+.072*j,.768,0.)
		b.beam(p-Z*.22,p+Z*.22,.038,.026,DARK)
	for s:float in SIDES:
		var kerb:=Vector3(.465,.707,s*.427)
		panel(b,kerb,Vector3(.552,.293,.035),GLASS if s>0. else CLAY)
		bolts(b,kerb-X*.224+Y*.109+Z*s*.019,kerb+X*.225+Y*.109+Z*s*.019,Z*s,6)
		tally(b,kerb+Z*s*.016-Y*.093,s,.163)
		b.beam(kerb+Y*.098-X*.286,kerb+X*.293-Y*.094,.032,.025,IRON)
		b.beam(kerb+X*.199+Y*.156,kerb+X*.102+Y*.378,.025,.035,IRON)
		panel(b,Vector3(1.286,.398,.364*s),Vector3(.48,.14,.146),DARK)
		b.beam(Vector3(1.18,.338,.452*s),Vector3(1.605,.298,.429*s),.099,.093,EDGE)
		marker(b,Vector3(1.41,.657,.328*s),X,.049)
		stack(b,Vector3(.048,.57,.373*s),.77 if s>0 else .684,s,IRON)
		# Welded cab visor and sights over the ram blade.
		b.beam(Vector3(.75,1.11,0.),Vector3(.75,1.11,s*.46),.18,.046,SHELL)
		b.beam(Vector3(.775,.97,0.),Vector3(.775,.97,s*.388),.056,.06,IRON)
		var n:=Vector3(1.788,.092,0.)
		var lip:=Vector3(-.183,.028,s*.632)
		var rise:=Vector3(-.098,.416,0.)
		b.quad(n,n+lip,n+lip+rise,n+rise,Color("544844") if s>0. else IRON)
		b.beam(n,n+lip,.047,.046,EDGE)
		b.beam(n+rise,n+rise+lip,.082,.05,DARK)
		b.beam(n+X*.009+rise*.74,n+X*.009+rise*.74+lip,.031,.056,CLAY)
		for k in 4:
			var tooth:=n+lip*(k+.36)/4.
			b.beam(tooth+X*.08-Y*.017,tooth+rise+Y*.009,.062,.041,EDGE if k%2 else SHELL)
			b.pipe(tooth+rise*.63,tooth+rise*.63+X*.055,.023,EDGE,6)
		b.beam(n+lip+rise*.84,n+lip+Vector3(-.453,.26,-.164*s),.059,.091,IRON)
	hand_at(hull,Vector3(.337,1.183,.073))
	_crates(b)
	for j in 2:
		var p:=Vector3(-1.472+j*.839,1.185,0.)
		for s:float in SIDES:
			var hinge:=p+Z*s*.457
			b.pipe(hinge-Z*.08,hinge+Z*.08,.055,IRON,12)
			b.pipe(hinge+Z*s*.081,hinge+Z*s*.096,.038,EDGE,8)
			b.beam(hinge,hinge-Y*.571,.05,.059,IRON)
			b.beam(hinge,hinge+X*.355-Y*.366,.041,.033,OLIVE)
		screens.append(mount(hull,_net(j),"CatchNet",p))
		var flash:=B.new()
		for k in 13:
			var ray:=Y.rotated(Z,k*.488)*(.086+.072*(k%3))
			flash.pipe(ray*.31,ray,.008,Color("ffb759") if k%2 else CHALK,5,.002)
		ash.append(mount(hull,flash,"CableStrike",p+Y*.497-X*.113-Z*.435))
	mount(hull,b,"PiercingBow")
	pose(0.,TARGET)

func _crates(b):
	panel(b,Vector3(-.787,.662,0.),Vector3(1.532,.119,.946),IRON)
	for tier in 2:
		for j in 3:
			var at:=Vector3(-1.279+.489*j,.84+.238*tier,.003)
			var finish:Color=[Color("b4a586"),GLASS,Color("947b58")][(tier+j)%3]
			panel(b,at,Vector3(.46,.209,.763),finish)
			panel(b,at+Y*.085,Vector3(.468,.049,.778),finish.lightened(.17))
			for s:float in SIDES:
				var p:=at+Z*s*.397
				b.beam(p-X*.059,p+X*.059,.025,.017,IRON)
				for side:float in SIDES:
					var strap:=p+X*.159*side
					panel(b,strap,Vector3(.023,.2,.021),DARK)
					panel(b,strap+Y*.113-Z*s*.397,Vector3(.027,.012,.803),DARK)
				panel(b,p-Y*.046,Vector3(.168,.036,.016),CHALK)
	for side:float in SIDES:
		for k in 3:
			var bar:=Vector3(-1.543,.737+.214*k,.434*side)
			b.beam(bar,bar+X*1.572,.034,.037,SHELL)
		for j in 4:
			var p:=Vector3(-1.542+j*.523,.724,.438*side)
			b.beam(p,p+Y*.471,.034,.038,IRON)
			b.pipe(p+Y*.439,p+Y*.439+Z*side*.023,.012,EDGE,6)
		b.beam(Vector3(-1.567,.685,.475*side),Vector3(-1.567,1.187,-.475*side),.045,.03,SHELL)

func _net(j:int):
	var b=B.new()
	for s:float in SIDES:
		var rail:=Z*s*.477
		b.pipe(rail,rail+Y*.581,.026,OLIVE if j else SHELL,9)
		b.pipe(rail+Y*.065,rail+Y*.224,.042,IRON,9)
		b.pipe(rail+Y*.218,rail+Y*.263,.042,EDGE,10)
		b.pipe(rail+Y*.58,rail+Y*.641-Z*s*.169,.03,EDGE,9)
		b.pipe(rail+Y*.641-Z*s*.169,Y*.64,.031,CLAY if j else GLASS)
		b.beam(rail+Y*.531,rail+Y*.531-Z*s*.117,.029,.021,CHALK)
	# Diamond-knotted steel net. Both sets of cable end on the rim.
	for y in [.028,.571]:b.pipe(Vector3(0,y,-.476),Vector3(0,y,.476),.019,EDGE)
	for d:float in SIDES:
		for i in range(-5,9):
			var z:=i*.128-.45
			var low:=maxf(0.,-.474-z)
			var top:=minf(.543,.474-z)
			if top<=low:continue
			b.pipe(Vector3(0,.028+low,(z+low)*d),Vector3(0,.028+top,(z+top)*d),.0062,EDGE if d>0 else IRON,6)
	return b

func pose(t:float,target:Vector3):
	roll(t-3.,t)
	hull.rotation.z=.006*sin(t*8.)
	for i in 2:
		var hit:=3.78-i*1.68
		var age:=t-hit
		var rise:=smoothstep(.28+.27*i,1.27+.15*i,t)
		var brake:=smoothstep(0.,.38,age)
		screens[i].rotation.z=lerpf(-1.485,.22,rise*(1.-brake))+.092*exp(-maxf(0.,age)*6.)*sin(maxf(0.,age)*32.)
		ash[i].visible=age>0. and age<.14
		ash[i].scale=Vector3.ONE*clampf(.21+age*6.,.1,1.)
		tracer(hit-.2,t,target,hull.transform*ash[i].position)
		sound_once(str(i),hit,t,"plate")
