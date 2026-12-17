extends Node3D
## Snow gallery • the Union has bolted a slide patrol's compressed-air
## projector to railway sleepers. Both the recoil cradle and the lever
## platform traverse on the same roller ring. No campaign registrations.
const TITLE:="Bore gun"
const KIND:="crew"
const PEER:="sight"
const RULE:="A shaft passes through ground traffic in one straight line."
const REACH:=3.56
const PAIR:=2.16
const CAB:="buggy"
const STOP:="thaw"
const STILL:=0.
signal cue(name:String)

const B=preload("res://src/fieldworks.gd")
const S=preload("res://src/yard_steel.gd")
const Thaw=preload("res://src/regional/thaw/stock.gd")
const Person=preload("res://src/shift_hands.gd")
const Paint=preload("res://src/district_finish.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const STEEL:=Color("525a5e")
const GUN:=Color("2a3136")
const PAINT:=Color("993a26")
const SNOW:=Color("c6d2cd")
const HIDE:=Color("685344")
const LINEN:=Color("d7c9a4")
const BRASS:=Color("cb934d")
const LIP:=Color("adaf9f")
const BASE:=Vector3(0,.735,0)
const T0:=1.13
const PERIOD:=2.73
var seat:=Node3D.new()
var slide:=Node3D.new()
var hand:=Person.new()
var branch:int
var rank:int
var rails:=[]
var length:float
var previous:=-1.

func _init(refit:int=-1,stage:int=0):
	rank=stage if stage>0 else 1 if refit<0 else 6
	branch=refit if rank>=4 else -1
	length=1.128 if branch==0 else .901
	_footing()
	add_child(seat)
	seat.position=BASE
	seat.add_child(slide)
	_mount()
	if rank>=2:_service()
	if branch==1:
		_tube(-.188)
		_tube(.188)
	else:_tube(0.)
	Paint.dress(self,"rack",STOP,true)
	Thaw.shade(self,Vector2(.937,.829))
	for track in rails:_shot(track)
	pose(0.,X*REACH+Y*.52)

func _footing():
	var b:=B.new()
	for j in 9:
		var p:=Vector3((j-4)*.139,.107,0.)
		b.block(p,Vector3(.134,.086,1.04),.008,HIDE.lightened(.08*(j%4)))
		for s in [-1.,1.]:
			var end:Vector3=p+Z*s*.451
			b.pipe(end,end+Y*.046,.011,GUN,7)
			b.beam(end-X*.063,end-X*.05+Y*.043,.008,.019,LIP)
	for s:float in [-1.,1.]:
		b.block(Z*s*.388+Y*.046,Vector3(1.32,.092,.141),.006,HIDE)
		b.block(Z*s*.493+Y*.157,Vector3(1.249,.046,.046),.008,STEEL)
		for t:float in [-1.,1.]:
			var axis:=Vector3(.747*t,0,.692*s)
			b.beam(Y*.247,axis+Y*.152,.103,.1,STEEL)
			b.beam(axis*.69+Y*.22,axis*.928+Y*.193,.081,.05,PAINT)
			b.pipe(axis,axis+Y*.05,.134,LIP,8)
			b.pipe(axis+Y*.043,axis+Y*.25,.038,GUN)
			for i in 5:b.pipe(axis+Y*(.063+.017*i),axis+Y*(.071+.017*i),.043,LIP)
			b.pipe(axis+Y*.217-X*.083,axis+Y*.217+X*.089,.014,BRASS)
			b.block(axis+Y*.191,Vector3(.142,.015,.121),.022,SNOW)
	S._turn(b,Y*.138,Y,[[0.,.304],[.057,.297],[.115,.182],[.154,.182],[.161,.311],[.2,.311],[.231,.26]],[STEEL,LIP,GUN,HIDE,STEEL,LIP],28)
	for j in 18:
		var v:Vector3=X.rotated(Y,TAU*j/18.)*.259
		b.pipe(Y*.332+v,Y*.355+v,.015,GUN,6)
	var plate:=Vector3(-.278,.166,.542)
	b.block(plate,Vector3(.427,.203,.046),.012,PAINT)
	S._stamp(b,plate+Z*.024+X*.036,X*.046,Y*.043,"24")
	# A white bolt threading two broken bars. The serial number and
	# tier marks occupy the other half of the department plate.
	var mark:=plate-X*.105+Z*.026
	b.block(mark,Vector3(.127,.017,.004),0.,LINEN)
	for direction:float in [-1.,1.]:
		b.beam(mark+X*.034,mark+Y*.034*direction+X*.025,.013,.014,LINEN)
		for slot:float in [-.047,-.012]:
			b.block(mark+X*slot+Y*.044*direction,Vector3(.014,.049,.004),0.,LINEN)
	for i in rank:
		var cut:=plate+Vector3(.111+.029*(i%3),.042-.086*floori(i/3.),.026)
		b.block(cut,Vector3(.017,.055,.004),.001,LINEN)
	# Overlapping snow on the far beam, weighted towards the north heel.
	for i in 11:
		var root:=Vector3(-.535+i*.078,.187,-.507)
		b.block(root,Vector3(.112,.021+.013*sin(i),.074+.017*cos(.7*i)),.012,SNOW)
	Thaw.mount(self,b,"Outriggers",Vector3.ZERO)

func _mount():
	var b:=B.new()
	var spread:=.317 if branch==1 else .154
	b.pipe(-Y*.385,-Y*.328,.245,STEEL,24)
	for s:float in [-1.,1.]:
		var pivot:=Z*s*spread
		b.beam(Vector3(-.156,-.34,.104*s),pivot,.082,.069,STEEL)
		b.beam(Vector3(.155,-.341,.114*s),pivot,.069,.056,LIP)
		b.pipe(pivot-.057*Z*s,pivot+.034*Z*s,.071,GUN,16)
		b.pipe(pivot+.034*Z*s,pivot+.048*Z*s,.04,BRASS,8)
		b.pipe(pivot-X*.346-Y*.125,pivot+X*.39-Y*.125,.023,LIP,10)
	b.beam(-Y*.32-Z*.224,-Y*.32+Z*.561,.097,.074,STEEL)
	# The operator stands outside the recoil rails, on the rotating walk.
	var deck:=Vector3(-.093,-.37,.518)
	b.block(deck,Vector3(.663,.05,.416),.021,STEEL)
	for j in 10:b.block(deck+Vector3(-.283+.063*j,.023,0),Vector3(.048,.016,.389),.005,LIP)
	b.block(deck+Z*.211,Vector3(.635,.062,.027),.005,PAINT)
	b.beam(Vector3(-.408,-.355,.424),Vector3(-.408,-.188,.424),.029,.029,GUN)
	b.beam(Vector3(-.408,-.191,.424),Vector3(-.408,-.191,.672),.024,.024,STEEL)
	b.beam(Vector3(-.408,-.19,.659),Vector3(-.408,-.36,.659),.024,.025,STEEL)
	# Tank bands, non-return line, and a high pressure reservoir on Q.
	var depot:=Vector3(-.133,-.184,-.374)
	if branch==0:depot.y=.045
	b.beam(-Y*.311,depot,.085,.097,STEEL)
	b.beam(-X*.17-Y*.317,depot-X*.17,.062,.081,STEEL)
	var r:=.124 if branch==0 else .078
	S._turn(b,depot,X,[[-.356,.049],[-.295,r],[.158,r],[.22,.047],[.24,.041]],[STEEL,PAINT,LIP,BRASS],19)
	for d in [-.241,.097]:
		var at:Vector3=depot+X*d
		b.pipe(at,at+X*.034,r+.005,GUN,19)
		b.beam(at,at-Y*(depot.y+.311),.033,.038,STEEL)
		b.beam(at-Y*(depot.y+.311),X*d-Y*.31,.04,.043,STEEL)
	S._wire(b,[depot+X*.221,depot+Vector3(.32,.006,.029),Vector3(.218,-.153,-.208),-Y*.27],.018,GUN)
	if branch==0:
		var face:=depot+Y*.184
		b.pipe(depot,face,.018,BRASS)
		b.pipe(face-Z*.034,face+Z*.024,.069,GUN,15)
		b.pipe(face+Z*.024,face+Z*.026,.054,LINEN,15)
		b.beam(face+Z*.029,face+Vector3(.024,.029,.029),.007,.009,PAINT)
	Thaw.mount(seat,b,"Bearing",Vector3.ZERO)
	seat.add_child(hand)
	hand.task="flak"
	hand.person(seat,deck+Vector3(-.154,.026,.042),false,false)

func _tube(lane:float):
	var b:=B.new()
	var r:=.097 if branch==0 else .071
	var tip:=length
	# Dark open slot between the two long polished rails, deep recoil
	# spring, short air jacket and a broad split bearing at the mouth.
	S._turn(b,Vector3.ZERO,X,[[-.431,.041],[-.411,r*1.31],[-.28,r*1.31],[-.256,r*1.58],[.142,r*1.58],[.193,r],[.436,r],[.441,r*.68],[tip-.139,r*.68]],[GUN,STEEL,BRASS,STEEL,HIDE,LIP,STEEL,GUN],19)
	for x in [-.382,-.224,.028,.372]:
		var rr:=r*(1.65 if x>-.25 and x<.1 else 1.39)
		b.pipe(X*x,X*(x+.042),rr,PAINT if x<0 else GUN,20)
		for j in 8:
			var lug:Vector3=X*(x+.019)+Y.rotated(X,TAU*j/8)*rr
			b.pipe(lug,lug+lug.y*Y*.096+lug.z*Z*.096,.009,LIP,6)
	for sign_z:float in [-1.,1.]:
		var bar:=Z*r*.88*sign_z+Y*.046
		b.beam(bar+X*.31,bar+X*(tip-.019),.03,.045,LIP)
		b.beam(bar+X*.43,bar+X*(tip-.11),.031,.014,BRASS)
		b.beam(Z*r*sign_z-X*.378-Y*.038,Z*r*sign_z+X*.239-Y*.038,.021,.037,GUN)
	S._turn(b,X*tip,-X,[[-.001,r*.62],[.001,r*1.23],[.047,r*1.23],[.065,r*.967],[.163,r*.967],[.171,r*.61]],[LIP,BRASS,STEEL,PAINT,GUN],16)
	b.pipe(X*(tip-.012),X*(tip+.003),r*.774,GUN,15)
	for j in 6:
		var base:=X*(.235+.019*j)
		b.pipe(base,base+X*.007,r+.007,HIDE,14)
	b.block(Vector3(-.042,r*1.853,0),Vector3(.238,.064,.098),.009,GUN)
	if branch!=1 or rank<6:
		b.pipe(Vector3(-.17,r*2.16,0),Vector3(.09,r*2.16,0),.043,STEEL,16)
		b.pipe(Vector3(.05,r*2.16,0),Vector3(.101,r*2.16,0),.038,BRASS,12)
		b.pipe(Vector3(.101,r*2.16,0),Vector3(.103,r*2.16,0),.03,Color("2b4955"),12)
	b.pipe(-X*.23-Y*.171,X*.334-Y*.171,.041,LIP)
	b.pipe(-X*.405-Y*.171,-X*.089-Y*.171,.063,STEEL,12)
	b.block(Vector3(-.273,-.115,0),Vector3(.081,.129,.071),.007,GUN)
	b.block(Vector3(.219,-.115,0),Vector3(.077,.133,.062),.008,STEEL)
	if rank>=5:_brace(b,tip,lane)
	Thaw.mount(slide,b,"Projector",Z*lane)
	rails.append({"z":lane})

func _shot(rail:Dictionary):
	var b:=B.new()
	b.pipe(-X*.32,X*.026,.015,LINEN,8)
	b.pipe(-X*.073,X*.059,.036,BRASS,9,.012)
	b.pipe(-X*.286,-X*.228,.036,PAINT,10,.013)
	rail.shot=Thaw.mount(self,b,"Pile",Vector3.ZERO)
	var gas:=B.new()
	for i in 6:
		var drift:=Y.rotated(X,i*1.82)*.028
		gas.pipe(drift,drift*3.+X*(.12+.028*i),.044,Color("d5c4a5",.35),9,.066)
	rail.vent=gas.finish("Vapour",true)
	add_child(rail.vent)
	rail.sparks=[]
	for i in 13:
		var grit:=B.new()
		grit.pipe(Vector3.ZERO,X*.102,.012,Color("ffb658"),5,.003)
		var fleck:=grit.finish("Swarf",true)
		add_child(fleck)
		rail.sparks.append(fleck)

func offset(seconds:float)->float:
	return .63*(2.8-seconds)

func pose(seconds:float,target:Vector3):
	var phase:=fposmod(seconds-T0,PERIOD)
	var when:=seconds-phase
	var kick:float=(1.-smoothstep(.033,.41,phase))*smoothstep(0.,.048,phase)
	var pull:float=smoothstep(.44,.85,phase)*(1.-smoothstep(.85,1.37,phase))
	var aim:=target-BASE
	if get_meta("action",false):aim.z=offset(seconds+.237)
	seat.rotation.y=-atan2(aim.z,aim.x)
	slide.rotation.z=atan2(aim.y,Vector2(aim.x,aim.z).length())
	slide.position=-slide.transform.basis.x*kick*.154
	hand.pose(.53*kick,pull,sin(seconds*2.7))
	if previous>=0. and when>previous and when>=0.:cue.emit("sight")
	if previous>=0. and previous<when+.183 and seconds>=when+.183:cue.emit("plate")
	previous=seconds
	var forward:=(Vector3(REACH,target.y,offset(when+.237))-BASE).normalized()
	for rail in rails:
		var foot:=BASE+forward.cross(Y).normalized()*float(rail.z)
		rail.vent.visible=phase<.25
		rail.vent.position=foot+forward*(length+.16*phase)
		rail.vent.scale=Vector3.ONE*(.43+phase*4.)*(1.-smoothstep(.105,.25,phase)*.99)
		rail.shot.visible=phase<.395
		rail.shot.position=foot+forward*(length+phase*8.8)
		rail.shot.basis=Basis(Quaternion(X,forward))
		for i in rail.sparks.size():
			var flake:MeshInstance3D=rail.sparks[i]
			var along:=((PAIR if i%2==0 else REACH)-foot.x)/forward.x
			var age:float=phase-(along-length)/8.8
			flake.visible=age>0. and age<.27
			if not flake.visible:continue
			var v:=Vector3((i%4-1)*.81,.69+i*.129,sin(i*5.4)*1.16)
			flake.position=foot+forward*along+v*age-Y*(age*age*5.)
			flake.basis=Basis(Quaternion(X,(v-Y*age*10.).normalized()))

func _service():
	# II • The loading tray moves with the operator's deck. The front
	# edge clears the widest pair of recoil slides even at full travel.
	var b:=B.new()
	var foot:=Vector3(.395,-.351,.534)
	b.block(foot,Vector3(.382,.074,.251),.014,STEEL)
	b.beam(foot-X*.045,Vector3(.114,-.317,.139),.043,.069,GUN)
	for j in 3:
		b.block(foot+Vector3(.112*(j-1),.041,0),Vector3(.104,.021,.235),.007,HIDE)
	b.block(foot+Y*.132,Vector3(.318,.159,.224),.019,Color("45605d"))
	for d:float in [-.099,.099]:
		var tongue:=foot+X*d
		b.block(tongue+Y*.13,Vector3(.032,.163,.231),.006,GUN)
		b.block(tongue+Y*.174+Z*.118,Vector3(.034,.045,.015),.004,BRASS)
	b.block(foot+Y*.207,Vector3(.344,.046,.247),.009,LIP)
	b.beam(foot+Y*.151+Z*.113-X*.052,foot+Y*.151+Z*.113+X*.052,.008,.017,SNOW)
	# III • Three steel clearing shafts racked on a slight forward rake.
	if rank>=3:
		for j in 3:
			var heel:=foot+X*((j-1)*.103)+Y*.229
			var tip:=heel+Vector3(.046,.342,.018)
			b.pipe(heel,tip,.033,LIP,12)
			b.pipe(tip,tip+Y*.073,.033,GUN,12,.007)
			b.pipe(heel,heel+Y*.093,.042,BRASS,12)
			b.pipe(tip-Y*.064,tip-Y*.023,.037,PAINT,12)
		for v:float in [-.151,.151]:
			b.beam(foot+Y*.218+X*v,foot+Y*.436+X*(v+.029),.027,.036,GUN)
		for strip:float in [-.033,.057]:
			b.block(foot+Y*.423+X*.025+Z*strip,Vector3(.35,.054,.021),.007,STEEL)
	if rank==6 and branch==0:
		# Deep seam • a second receiver bottle, above the first one,
		# on a pair of angled bearers with a common return manifold.
		var upper:=Vector3(-.14,.306,-.57)
		S._turn(b,upper,X,[[-.332,.04],[-.29,.109],[.184,.109],[.244,.052],[.269,.036]],[STEEL,Color("506461"),LIP,BRASS],18)
		for d:float in [-.214,.115]:
			var at:=upper+X*d
			b.pipe(at,at+X*.042,.116,GUN,16)
			var link:=Vector3(at.x,.045,-.374)
			b.beam(at,link,.048,.054,STEEL)
			b.beam(at,Vector3(at.x,-.247,-.364),.036,.036,LIP)
			b.block(at+Y*.113,Vector3(.056,.026,.079),.006,SNOW)
		S._wire(b,[upper+X*.248,upper+X*.322,Vector3(.162,.082,-.479),Vector3(.089,.051,-.374)],.021,BRASS)
	Thaw.mount(seat,b,"LoadingTray",Vector3.ZERO)

func _brace(b,tip:float,lane:float):
	if branch==0:
		# Long throw • a deep recoil-buffer sleeve over the forward rail.
		var centre:=X*(tip-.363)
		S._turn(b,centre,X,[[-.206,.075],[-.173,.131],[.132,.131],[.168,.094]],[LIP,STEEL,GUN],16)
		for d:float in [-.153,.079]:
			b.pipe(centre+X*d,centre+X*(d+.049),.141,PAINT,16)
		for j in 8:
			var rib:=centre+Y.rotated(X,j*TAU/8.)*.13
			b.beam(rib-X*.134,rib+X*.112,.021,.018,BRASS)
	else:
		# Double track • split bearing, clamped from the outside. Both
		# tubes move on one slide, including the shared slide equaliser.
		var side:=signf(lane)
		var yoke:=Vector3(.513,0,side*.098)
		b.block(yoke,Vector3(.188,.223,.071),.018,Color("859288"))
		b.pipe(yoke,yoke+Z*side*.078,.072,PAINT,12)
		b.pipe(yoke+Z*side*.069,yoke+Z*side*.088,.034,BRASS,8)
		b.beam(yoke,Y*.152+X*.581,.049,.038,STEEL)
		b.beam(Y*.152+X*.581,Y*.165+X*.582-Z*lane,.056,.051,LIP)
		if rank==6:
			# Crosscut • twin elevated sights kept parallel by a crossbar.
			var optic:=Vector3(-.046,.312,0)
			for k:float in [-.097,.088]:
				b.beam(optic+X*k,optic+X*k-Y*.169,.025,.029,BRASS)
			S._turn(b,optic,X,[[-.19,.072],[-.148,.053],[.088,.053],[.137,.084],[.169,.084]],[GUN,STEEL,LIP,PAINT],14)
			b.pipe(optic+X*.169,optic+X*.174,.067,Color("284b53"),16)
			b.beam(optic,optic-Z*lane,.067,.052,GUN)
