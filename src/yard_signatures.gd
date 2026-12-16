extends RefCounted
## Silhouette fittings on the actual yard machines. +Z is the service face.
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const CAST=Color("373437")
const INK=Color("262428")
const ZINC=Color("a69c85")
const CHALK=Color("e2d2a8")
const SIGNAL=Color("d19739")
const OX=Color("a4442b")
const GREEN=Color("336862")
const GLASS=Color("689f9a")

static func _bend(b,points:Array,r:float,paint:Color):
	for i in range(1,points.size()):b.pipe(points[i-1],points[i],r,paint,10)
	for p in [points[0],points.back()]:
		var v:Vector3=p.direction_to(points[1] if p==points[0] else points[-2])
		b.pipe(p,p+v*r*1.42,r*1.23,ZINC,10)

static func _hoop(b,hub:Vector3,r:float,width:float,c:Color,patches:Dictionary={}):
	for n in 20:
		var a:=X.rotated(Z,n*TAU/20)
		var v:=X.rotated(Z,(n+1)*TAU/20)
		b.beam(hub+a*r,hub+v*r,width,width,patches.get(n,c))
		if not n%5:b.pipe(hub+a*r,hub+a*r+Z*width*.78,width*.35,ZINC,7)

static func mount(b,job:String,level:int,branch:int):
	var band:=preload("res://src/union_mark.gd").tint(job).lerp(Color("88664e"),.33)
	var q:=level>1 and branch==0
	var e:=level>1 and branch==1
	var last:=level==3
	match job:
		"gang","grit","sorter":
			if level==1:return
			# The spare reel, canvas collector and salt chute all sit on
			# the service side, opposite the operator's walkboard.
			var root:=Vector3(-.476,.19,-.434)
			var height:float={"gang":1.98,"sorter":1.41,"grit":1.16}[job]
			var top:=root+Y*height*(1. if last else .84)
			for s in [-1.,1.]:
				var foot:Vector3=root+X*(s*.154)
				b.beam(foot-Y*.168,top+X*(s*.126),.074,.075,ZINC)
				b.beam(foot-Y*.116+Z*.312,foot+Y*.365,.051,.062,CAST)
			if q:
				if job=="gang":
					b.beam(top-X*.246,top+Vector3(.975,.235,0),.096,.083,SIGNAL)
					b.beam(top-Y*.477,top+Vector3(.634,.162,0),.053,.061,CAST)
					b.pipe(top+Vector3(.918,.221,-.074),top+Vector3(.918,.221,.073),.153,CAST,14)
					_bend(b,[top-Y*.3,top+Vector3(.93,.275,0),top+Vector3(.93,-.19,0)],.019,INK)
				elif job=="sorter":
					for j in 3:
						var arm:=top-Y*.201*j
						b.pipe(arm-X*.24,arm+X*.67,.107,[ZINC,OX,CHALK][j],18)
						b.pipe(arm-X*.268,arm-X*.233,.126,INK,16)
				else:
					b.beam(top-X*.21,top+X*.139,.295,.224,CAST)
					b.beam(top+X*.11,top+Vector3(.923,-.427,-.19),.331,.19,SIGNAL)
					b.beam(top+X*.226-Y*.141,top+Vector3(.875,-.467,-.197),.279,.162,INK)
			else:
				var axis:=X if job=="gang" else Z
				var hub:=top-Y*.15
				b.pipe(hub-axis*.22,hub+axis*.22,.294,CAST,20)
				for j in 7:
					var pt:=hub+axis*(.062*j-.198)
					b.pipe(pt,pt+axis*.049,.323,band if j%2 else ZINC,20)
				for s in [-1.,1.]:
					b.pipe(hub+axis*(.211*s),hub+axis*(.259*s),.356,CAST,20)
					b.pipe(hub+axis*(.258*s),hub+axis*(.278*s),.137,SIGNAL,16)
		"mortar":
			# A repurposed quarry loading screen, stepped down on the crew side.
			for i in 5:
				var mid:=Vector3(-.464+i*.219,.13,-.55+absf(i-2)*.066)
				var top:=mid+Vector3(0,.404+(.44 if q else .165)*sin(.4+i*.59),-.094)
				# Five reclaimed sheets with a single broken witness stripe.
				var plate:Color=[Color("777970"),Color("908577"),Color("78766c"),Color("858782"),Color("706958")][i]
				b.beam(mid,top,.213,.085,plate)
				var shoulder:=top.lerp(mid,.28)
				var toe:=shoulder.lerp(mid,.161)
				b.beam(shoulder,toe,.215,.088,band if i!=1 else OX)
				for nick in [Vector3(.047,-.031,.0),Vector3(-.077,-.016,0.)]:
					var pit:Vector3=shoulder+nick+Z*.046
					b.block(pit,Vector3(.018+.002*i,.009,.004),.001,plate)
				b.beam(mid.lerp(top,.11),mid.lerp(top,.21),.215,.088,Color("755440"))
				b.beam(top-X*.098,top+X*.098,.058,.052,CHALK)
				for dx in [-.069,.069]:
					var bolt:Vector3=top-Y*.089+X*dx
					b.pipe(bolt,bolt+Z*.065,.014,ZINC,6)
				if q and (last or i%2==0):b.beam(top-Y*.29+Z*.043,top-Y*.086+Z*.057,.061,.032,SIGNAL)
			if e:
				var head:=Vector3(-.441,1.328 if last else 1.111,.054)
				b.pipe(head-Y*(head.y-.16),head,.046,CAST)
				b.pipe(head-X*.228,head+X*.228,.097,GREEN,12)
				b.pipe(head+X*.216,head+X*.255,.108,CHALK,12)
		"decant":
			# Measured draw. Twin necks and a calibrated header have different skylines.
			for i in (2 if q else 1):
				var foot:=Vector3(-.464+.421*i,.162,-.28)
				var top:=foot+Y*(1.33 if i==0 else 1.12)
				b.pipe(foot,top,.191,band,18)
				b.pipe(top,top+Y*.123,.191,ZINC,16,.089)
				for h in [.11,.791,.982]:
					var ring:=foot.lerp(top,h)
					b.pipe(ring,ring+Y*.047,.206,SIGNAL,16)
				b.block(foot+Vector3(0,.569,.195),Vector3(.105,.689,.043),.011,GLASS)
				for j in 6:b.beam(foot+Vector3(-.061,.297+j*.105,.224),foot+Vector3(.016,.297+j*.105,.224),.016,.015,CHALK)
				_bend(b,[top+Y*.081,top+Y*.262,top+Vector3(.228,.314,.01),Vector3(.422,.92,-.053)],.051,INK)
				for k in 8:
					var spoke:=X.rotated(Y,TAU*k/8.)
					var pin:=top-Y*.027+spoke*.181
					b.pipe(pin,pin+Y*.056,.011,CHALK,6)
				for k in [1,3,6]:
					var port:Vector3=foot+X*.135+Z*.122+Y*(.199+.127*k)
					b.pipe(port,port+Z*.043,.023,OX,8)
					b.pipe(port+Z*.043,port+Z*.046,.012,INK,8)
			var gauge:=Vector3(-.428,1.243,.041)
			_bend(b,[gauge-Z*.128,gauge-Y*.063,gauge+X*.273-Y*.065],.035,CAST)
			b.pipe(gauge-Z*.091,gauge,.131,CAST,18)
			b.pipe(gauge,gauge+Z*.019,.11,CHALK,16)
			b.beam(gauge+Z*.026,gauge+Z*.026+Vector3(.067,.056,0.),.015,.015,OX)
			for i in 6:
				var tip:=gauge+Z*.023+X.rotated(Z,.35+.502*i)*.086
				b.pipe(tip,tip+Z*.011,.008,INK,6)
			if e:
				# Square measuring chest below the cross-feed. A recessed
				# sight glass lines up with the marks on the main vessel.
				var chest:=Vector3(.177,1.513 if last else 1.236,-.251)
				b.block(chest,Vector3(.842,.41,.372),.054,Color("665338"))
				b.block(chest+Y*.198,Vector3(.882,.066,.415),.035,Color("67715d"))
				for s:float in [-1.,1.]:
					var brace:=chest+X*.321*s
					b.beam(brace,brace-Y*.674,.064,.071,CAST)
					b.block(brace,Vector3(.051,.43,.397),.009,Color("4f4940"))
					for dy:float in [-.156,.134]:
						var lug:=brace+Y*dy+Z*.196
						b.pipe(lug,lug+Z*.018,.021,ZINC,7)
				var face:=chest+Z*.187
				b.block(face,Vector3(.435,.266,.027),.021,INK)
				b.block(face+Z*.017-Y*.051,Vector3(.384,.112,.019),.006,GLASS.darkened(.31))
				for j in 7:
					var mark:=face+X*(j-3)*.054+Y*.098+Z*.03
					b.beam(mark,mark-Y*(.084 if j%3 else .145),.014,.016,ZINC)
		"capstan":
			# The dock's leaning steel sheer legs carry a single hanging block.
			var head:=Vector3(.471 if e else .245,1.919 if e else 1.528,.252)
			for s in [-1.,1.]:
				var foot:=Vector3(s*.531,.167,-.266)
				b.beam(foot,head,.117,.099,band)
				b.beam(foot.lerp(head,.48),foot.lerp(head,.58),.128,.107,INK)
				b.pipe(foot+Z*.544,head,.029,CAST)
			var block:=head+Z*.113
			if e and last:
				# A larger grooved sheave on a through pin. The fall leaves
				# the right rim in line with the hook below it.
				b.pipe(head-Z*.18,block+Z*.057,.181,CAST,24)
				for dz:float in [-.083,.078]:
					var cheek:=head+Z*dz
					b.pipe(cheek,cheek+Z*.033,.246,Color("58605b"),24)
				_hoop(b,block,.217,.043,Color("877454"))
				for i in 6:
					var spoke:=X.rotated(Z,TAU*i/6.)
					b.beam(block+Z*.019,block+Z*.019+spoke*.21,.034,.035,ZINC.darkened(.2))
				b.pipe(block+Z*.046,block+Z*.105,.091,Color("916b3f"),12)
				b.pipe(block+Z*.102,block+Z*.123,.055,CAST,6)
			else:
				b.pipe(head-Z*.142,block,.175,CAST,16)
				b.pipe(block,block+Z*.043,.104,OX,14)
			for i in (2 if q else 1):
				var hook:=block+X*(.18-i*.367)
				b.pipe(hook,hook-Y*.554,.023,INK)
				b.pipe(hook-Y*.387,hook-Y*.584,.081,SIGNAL,9,.052)
				_bend(b,[hook-Y*.562,hook-Y*.664,hook-Y*.693+X*.084,hook-Y*.598+X*.137],.023,ZINC)
			if q:
				for dx in [-.482,.477]:
					var bit:=Vector3(dx,.624,-.335)
					b.pipe(bit,bit+Y*(.91 if last else .66),.141,GREEN,14)
					b.pipe(bit+Y*(.842 if last else .595),bit+Y*(.934 if last else .68),.179,ZINC,14)
		"bell":
			# Unequal steam whistles share the bell's supply manifold.
			var foot:=Vector3(-.028,2.17,.166)
			var tier:=foot+Y*(.77 if e else .546)
			b.pipe(foot-Y*.434,tier,.069,CAST)
			for i in (4 if e and last else 2):
				var p:=tier-Y*(.093*i)
				var base:=p+Vector3((1 if i%2 else -1)*(.53 if i<2 else .841),.0,.09*i)
				b.pipe(p,base,.05,CAST,12)
				b.pipe(base-Y*.054,base+Y*.104,.085,ZINC,14)
				b.pipe(base+Y*.061,base+Y*.116,.113,CAST,14)
				b.pipe(base+Y*.116,base+Y*.165,.043,INK,12)
				var lid:=base+Y*(.59-i*.072)
				b.pipe(base+Y*.161,lid,.098,Color("a38350"),16)
				b.pipe(lid-Y*.031,lid+Y*.021,.109,ZINC,16)
				b.pipe(lid,lid+Y*.062,.041,CAST,10)
			if q:
				b.beam(tier,tier+Y*.391,.062,.074,CAST)
				for s in [-1.,1.]:
					var mid:=tier+Y*.331
					var end:=mid+Vector3(s*(1.069 if last else .782),.117*s,0)
					b.beam(mid,end,.071,.183,Color("635e55"))
					b.beam(mid+Y*.09,end+Y*.09,.079,.017,ZINC)
					if s>0.:b.beam(mid.lerp(end,.67),mid.lerp(end,.81),.079,.19,Color("b2925c"))
					for t:float in [.1,.9]:
						var bolt:=mid.lerp(end,t)+Z*.035
						b.pipe(bolt,bolt+Z*.016,.025,CAST,7)
		"scale":
			# A port balance arm, full size sling jaws and a sliding iron poise.
			var knee:=Vector3(.41,1.463,-.127)
			var heel:=knee+Vector3(.552,.196,0)
			var tip:=knee+Vector3(-1.151,.591 if not e else .912,0.)
			b.beam(knee-Y*1.31,heel.lerp(tip,.326),.132,.152,CAST)
			b.beam(heel,tip,.152,.194,Color("737a6e"))
			for dy in [-.085,.085]:b.beam(heel+Y*dy,tip+Y*dy,.034,.233,ZINC)
			for i in 8:
				var station:=heel.lerp(tip,.04+.92*i/7.)
				for d in [-1.,1.]:
					b.pipe(station+Z*d*.081,station+Z*d*.125,.021,CAST,7)
			b.block(heel-Y*.19,Vector3(.279,.454 if q else .305,.337),.023,GREEN)
			for i in (2 if e else 1):
				var lip:=tip.lerp(heel,.291*i)
				var jaw:=lip-Y*(.64 if i==0 else .428)
				b.pipe(lip,jaw,.026,INK)
				for side in [-1.,1.]:
					var knuckle:=jaw+Vector3(side*.172,-.145,0)
					b.beam(jaw,knuckle,.087,.068,CAST)
					b.beam(knuckle,jaw+Vector3(.066*side,-.313,0),.061,.052,Color("807160"))
					b.pipe(knuckle-Z*.056,knuckle+Z*.056,.052,ZINC,10)
			if q:
				var bar:=heel+Y*.499
				b.beam(bar,bar-X*(1.469 if last else .935),.094,.091,GREEN)
				b.beam(heel,bar,.075,.072,CAST)
				for i in (7 if last else 4):b.block(bar-X*(.063+i*.183),Vector3(.102,.224,.149),.016,SIGNAL)
		"condenser":
			# Wet return stacks on the backwash side, deep canted collection
			# shutters on the tray side. The front extraction fan moves separately.
			if q:
				for i in 2:
					var pot:=Vector3(.55-i*1.065,1.34,-.149)
					var end:=pot+Y*(1.264-i*.218+(.183 if last else 0.))
					b.pipe(pot,end,.182,GREEN,16)
					for j in 6:
						var p:=end-Y*j*.112
						b.pipe(p,p+Y*.044,.199,SIGNAL,16)
					b.pipe(end,end+Y*.123,.227,ZINC,18,.172)
					b.pipe(end+Y*.123,end+Y*.129,.144,INK,16)
			elif e:
				for i in (5 if last else 3):
					var root:=Vector3(.576,1.08+i*.196,-.376)
					var end:=root+Vector3(.475,.251,.0)
					b.beam(root,end,.736,.057,GREEN if i%2 else ZINC)
					b.beam(end,end+Z*.778,.041,.063,CAST)
			var p:=Vector3(-.056,1.297,.642)
			b.pipe(p-Z*.269,p,.47,CAST,24)
			for j in 3:
				var foot:=p+X*(.467-.46*j)-Y*1.247
				b.block(foot,Vector3(.12,.123,.391),.018,INK)
				b.beam(foot,foot+Y*.709-Z*.166,.079,.073,OX if j==1 else CAST)
			for side in [-1.,1.]:
				var pivot:Vector3=p+X*.472*side
				_bend(b,[pivot-Y*.353,pivot-Z*.231+Y*.312,pivot-Z*.46+Y*.409],.051,Color("735438"))
			for i in 18:
				var ray:=X.rotated(Z,i*TAU/18.)
				var stud:=p+ray*.454+Z*.085
				b.pipe(stud-Z*.092,stud+Z*.054,.019,SIGNAL if i%4==0 else ZINC,6)
				if i%3==0:b.pipe(stud+Z*.038,stud+Z*.066,.016,INK,6)
			# A patched intake shroud with exposed return coils on the west.
			var back:=Vector3(-.528,1.608,.39)
			for i in 5:
				var bend:=back-Y*(.12*i)
				_bend(b,[bend+X*.182,bend-X*.102,bend-X*.139-Z*.086,bend-X*.139-Z*.321,bend+X*.029-Z*.359],.027,OX if i==1 else ZINC)
			for i in [-.102,-.296]:
				var brace:Vector3=back-X*.145+Z*i
				b.beam(brace+Y*.052,brace-Y*.567,.034,.051,CAST)
			# The split guard drains through the bottom seam. Oxide collects
			# under the bolts, with a little of the old blue enamel left.
			var lip:=p+Z*.094
			var rust:=Color("85482c")
			var worn:=band.darkened(.53)
			_hoop(b,lip,.458,.087,Color("484b47"),{1:rust,4:rust,7:rust,11:worn,13:worn,16:worn,18:worn})
			for i in 6:b.pipe(p+Z*.122,p+Z*.12+X.rotated(Z,i*TAU/6)*.47,.014,INK)
			b.pipe(p+Z*.093,p+Z*.153,.102,ZINC,14)
			b.pipe(p+Z*.151,p+Z*.182,.058,CAST,6)
