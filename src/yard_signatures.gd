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

static func _hoop(b,hub:Vector3,r:float,width:float,c:Color):
	for n in 20:
		var a:=X.rotated(Z,n*TAU/20)
		var v:=X.rotated(Z,(n+1)*TAU/20)
		b.beam(hub+a*r,hub+v*r,width,width,c)
		if not n%5:b.pipe(hub+a*r,hub+a*r+Z*width*.78,width*.35,ZINC,7)

static func mount(b,job:String,level:int,branch:int):
	var q:=level>1 and branch==0
	var e:=level>1 and branch==1
	var last:=level==3
	match job:
		"mortar":
			# A repurposed quarry loading screen, stepped down on the crew side.
			for i in 5:
				var mid:=Vector3(-.464+i*.219,.13,-.55+absf(i-2)*.066)
				var top:=mid+Vector3(0,.404+(.44 if q else .165)*sin(.4+i*.59),-.094)
				b.beam(mid,top,.213,.085,GREEN if i!=1 else OX)
				b.beam(top-X*.098,top+X*.098,.058,.052,CHALK)
				for dx in [-.069,.069]:
					var bolt:Vector3=top-Y*.089+X*dx
					b.pipe(bolt,bolt+Z*.065,.014,ZINC,6)
				if q and (last or i%2==0):b.beam(top-Y*.29+Z*.043,top-Y*.086+Z*.057,.061,.032,SIGNAL)
			var reel:=Vector3(.467,.385,.31)
			b.beam(reel-Y*.289,reel,.097,.133,CAST)
			b.pipe(reel-Z*.262,reel,.141,INK,14)
			_hoop(b,reel,.192,.039,OX)
			for i in 3:b.pipe(reel,reel+X.rotated(Z,i*TAU/3)*.191,.015,ZINC)
			if e:
				var head:=Vector3(-.441,1.328 if last else 1.111,.054)
				b.pipe(head-Y*(head.y-.16),head,.046,CAST)
				b.pipe(head-X*.228,head+X*.228,.097,GREEN,12)
				b.pipe(head+X*.216,head+X*.255,.108,CHALK,12)
		"decant":
			# Measured draw. Twin necks and a cross-feed tank have different skylines.
			for i in (2 if q else 1):
				var foot:=Vector3(-.464+.421*i,.162,-.28)
				var top:=foot+Y*(1.33 if i==0 else 1.12)
				b.pipe(foot,top,.191,GREEN,18)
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
				var drum:=Vector3(.177,1.513 if last else 1.236,-.251)
				b.pipe(drum-X*.409,drum+X*.497,.237,OX,18)
				for dx in [-.257,.326]:
					var band:Vector3=drum+X*dx
					b.pipe(band,band+X*.054,.246,ZINC,16)
					b.beam(band,band-Y*.674,.058,.064,CAST)
		"capstan":
			# The dock's leaning steel sheer legs carry a single hanging block.
			var head:=Vector3(.471 if e else .245,1.919 if e else 1.528,.252)
			for s in [-1.,1.]:
				var foot:=Vector3(s*.531,.167,-.266)
				b.beam(foot,head,.117,.099,SIGNAL)
				b.beam(foot.lerp(head,.48),foot.lerp(head,.58),.128,.107,INK)
				b.pipe(foot+Z*.544,head,.029,CAST)
			var block:=head+Z*.113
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
			if e and last:
				b.pipe(head-X*.312,head+X*.268,.158,OX,16)
				for i in [-.224,.144]:
					var ring:Vector3=head+X*i
					b.pipe(ring,ring+X*.041,.171,ZINC,12)
		"bell":
			# Horn mouths sit outside the eaves. Keep the bell itself visible.
			var foot:=Vector3(-.028,2.17,.166)
			var tier:=foot+Y*(1.066 if e else .564)
			b.pipe(foot-Y*.434,tier,.065,CAST)
			for i in (4 if e and last else 2):
				var p:=tier-Y*(i*.239)
				var d:=Vector3(1. if i%2 else -1.,.134,.432)
				var lip:=p+d*(.81 if i>1 else 1.014)
				b.pipe(p,p.lerp(lip,.462),.069,CAST)
				b.pipe(p.lerp(lip,.435),lip,.072,OX if i%2 else SIGNAL,18,.242)
				b.pipe(lip,lip+d*.049,.243,CHALK,18)
				b.pipe(lip+d*.049,lip+d*.053,.205,INK,18)
				b.pipe(lip,lip+d*.081,.064,ZINC)
			if q:
				b.beam(tier,tier+Y*.391,.062,.074,CAST)
				for s in [-1.,1.]:
					var mid:=tier+Y*.331
					var end:=mid+Vector3(s*(1.069 if last else .782),.117*s,0)
					b.beam(mid,end,.071,.183,OX)
					b.beam(mid.lerp(end,.682),mid.lerp(end,.837),.081,.196,CHALK)
		"scale":
			# A port balance arm, full size sling jaws and a sliding iron poise.
			var knee:=Vector3(.41,1.463,-.127)
			var heel:=knee+Vector3(.552,.196,0)
			var tip:=knee+Vector3(-1.151,.591 if not e else .912,0.)
			b.beam(knee-Y*1.31,heel.lerp(tip,.326),.132,.152,CAST)
			b.beam(heel,tip,.102,.149,SIGNAL)
			for i in 7:
				var a:=heel.lerp(tip,i/7.)
				var c:=heel.lerp(tip,(i+1)/7.)
				b.beam(a,a.lerp(c,.52)+Y*.171,.039,.043,CAST)
				b.beam(a.lerp(c,.52)+Y*.171,c,.039,.043,CAST)
			b.beam(heel+Y*.172,tip+Y*.172,.056,.052,OX)
			b.beam(heel,heel+Y*.177,.046,.041,CAST)
			b.beam(tip,tip+Y*.177,.046,.041,CAST)
			b.block(heel-Y*.19,Vector3(.279,.454 if q else .305,.337),.023,GREEN)
			for i in (2 if e else 1):
				var lip:=tip.lerp(heel,.291*i)
				var jaw:=lip-Y*(.64 if i==0 else .428)
				b.pipe(lip,jaw,.026,INK)
				for side in [-1.,1.]:
					var knuckle:=jaw+Vector3(side*.172,-.145,0)
					b.beam(jaw,knuckle,.075,.061,OX)
					b.beam(knuckle,jaw+Vector3(.066*side,-.313,0),.053,.049,ZINC)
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
			_hoop(b,p+Z*.094,.458,.058,ZINC)
			for i in 6:b.pipe(p+Z*.122,p+Z*.12+X.rotated(Z,i*TAU/6)*.47,.014,INK)
			b.pipe(p+Z*.093,p+Z*.153,.102,SIGNAL,14)
