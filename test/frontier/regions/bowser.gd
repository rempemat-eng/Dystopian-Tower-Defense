extends "res://test/dry_road/regions/freight.gd"
## Same pump, wheelbase and two operators on both watches. Reuse the
## original three saddles and insulated skin, but fit moving running gear.
const Gear=preload("res://test/frontier/regions/gear.gd")
const CAB=Vector3(-3.23,1.862,.774)
const MOTOR=Vector3(-3.17,1.866,-.554)

func build():
	var kit:=Gear.new(p)
	var livery:=Gear.OXBLOOD if winter else Gear.KEEL
	# The narrow ladder frame runs between the tyres. Separate packers
	# raise the pump and cab floor above the swept tops of the guards.
	chassis(-4.21,4.21,1.13,1.32)
	for x:float in [-3.12,-1.24,1.53,3.31]:
		_runners(kit,x,livery)
	_front(kit,livery)
	for side:float in S:
		var bin:=Vector3(.143,1.067,side*1.344)
		box(bin,Vector3(.884,.751,.562),livery,.049)
		for j:float in S:
			box(bin+X*j*.316,Vector3(.068,.78,.589),IRON)
			beam(bin+X*j*.316,bin+X*j*.316-Z*side*.755,.08,.072,IRON)
		tally(bin+Z*.284*side,.446,.368,side)
	if winter:_lagged()
	else:_rack(kit)
	# Keep the rolling-stock driver's open window, down to the belt line.
	kit.finish(winter,{RED:livery,BODY:livery,BODY.darkened(.094):livery.darkened(.084),
		BODY.lightened(.05):livery.lightened(.12),SEA:Gear.BLUE if winter else Gear.OXBLOOD,
		Color("805a38"):Gear.BLUE if winter else Gear.OILSKIN})

func _runners(kit,x:float,c:Color):
	var e:=Vector3(x,.848,0.)
	pipe(e-Z*1.258,e+Z*1.258,.142,IRON)
	pipe(e-Z*.207,e+Z*.207,.307,BAR,16)
	for s:float in S:
		var hub:=e+Z*1.258*s
		wheel(hub,.848,.818,s,c if x>0. else STEEL)
		if winter and x>0.:kit.shod(self,hub,.848,.818)
		for j in 3:
			var at:=e+Vector3(0.,.1+j*.054,.535*s)
			beam(at-X*(.683-j*.103),at+X*(.683-j*.103),.115,.052,STEEL if j==0 else IRON)
		box(e+Vector3(0.,.167,.53*s),Vector3(.186,.473,.153),IRON)
		# Roll steel round the shoulder of the tread, then brace entirely
		# from the inboard side. The steering axle needs extra inner room.
		var wing:=hub-Vector3(.866,-.311,0.)
		for k in 12:
			var t:=(k+1)*.20+.36
			var next:=hub+Vector3(-cos(t),sin(t),0.)*.94
			beam(wing,next,.836,.036,RUST if k in [0,11] else IRON)
			beam(wing+Z*s*.413,next+Z*s*.413,.024,.069,STEEL)
			wing=next
		for q:float in S:
			var foot:=e+Vector3(.292*q,.434,s*.541)
			var tip:=e+Vector3(.306*q,.891,s*.54)
			beam(foot,tip,.064,.063,IRON)
			beam(tip,tip+Z*.351*s,.066,.066,STEEL)

func _front(kit,c:Color):
	for x:float in [-3.876,-2.569]:
		var pad:=Vector3(x,1.839,0.)
		beam(pad-Z*1.37,pad+Z*1.418,.145,.078,IRON)
		for side:float in S:
			var neck:=pad+Z*.529*side
			beam(neck,neck-Y*.511,.116,.141,STEEL)
			beam(neck-Y*.387,neck+Z*.252*side,.094,.073,IRON)
	# Bolster and front step. Two folding rungs stow across the door.
	box(Vector3(-3.223,1.899,.23),Vector3(1.76,.077,2.509),IRON)
	cab(CAB,.765,BODY)
	powerpack(MOTOR,.818)
	_apron()
	for s:float in S:
		var z:=s*1.165
		lamp(Vector3(-4.339,1.345,z),.169)
		beam(Vector3(-4.286,1.053,z),Vector3(-4.134,1.791,z),.098,.109,STEEL)
		beam(Vector3(-4.134,1.791,z),Vector3(-3.876,1.848,z),.099,.107,IRON)
		var stay:=CAB+Vector3(-.57,1.379,.521*s)
		beam(stay,stay+Vector3(-.161,.178,.044*s),.043,.047,IRON)
		var boot:=Vector3(-3.117+.233*s,1.914,1.524)
		pipe(boot-Z*.132,boot+Z*.129,.036,IRON)
		pipe(boot+Z*.126,boot+Z*.126+Y*.42,.027,STEEL)
		kit.fairlead(boot+Z*.138,Z,.047)
		for k in 2:
			var rung:=boot+Y*(.184+k*.205)+Z*.126
			pipe(rung,rung-X*s*.245,.021,STEEL)
	box(CAB+Vector3(-.066,1.621,0.),Vector3(1.631,.073,1.333),Gear.DUCK,.021)
	var link:=MOTOR+Vector3(-.737,-.013,0.)
	box(link,Vector3(.318,.066,1.161),IRON)
	# Filled space between fender and raised intake, below the pump.
	var grate:=Vector3(-4.137,1.563,0.)
	for k in 10:
		var lo:=grate+Z*(k-4.5)*.241
		pipe(lo-Y*.213,lo+Y*.24,.023,STEEL,8)
	for k in 3:
		var at:=grate+Y*(k-1)*.198
		beam(at-Z*1.17,at+Z*1.17,.047,.055,c)

func _walkway(h:float):
	var deck:=Vector3(.868,h,0.)
	box(deck,Vector3(5.881,.107,1.056),IRON)
	var seats:Array=[-1.038,.919,2.888] if not winter else [-.728,2.558]
	for x:float in seats:
		var trestle:=Vector3(x,h-.093,0.)
		beam(trestle-Z*.57,trestle+Z*.57,.078,.123,STEEL)
		for s:float in S:
			var q:=trestle+Z*.485*s
			beam(q,q-Y*.345,.073,.088,IRON)
	for n in 15:
		var tread:=deck+Y*.061+X*(-2.718+n*.387)
		box(tread,Vector3(.364,.022,.914),STEEL.darkened(.21+.038*(n%3)))
	for s:float in S:
		var rail:=deck+Z*.489*s
		for j in 6:
			var foot:=rail+X*(-2.74+1.104*j)
			pipe(foot,foot+Y*1.035,.029,STEEL)
			pipe(foot-Y*.044,foot+Y*.089,.048,RUST)
		for y:float in [.492,1.003]:
			pipe(rail-X*2.75+Y*y,rail+X*2.78+Y*y,.031,STEEL)
	# Boiled-oil watch wears a waxed overcoat, the berth hand a yellow
	# smock. Both reach the same hot-side valve from outside its sweep.
	var tap:=deck+Vector3(-1.942,1.094,.046)
	valve(tap,.269)
	pipe(tap-Y*1.553,tap,.061,IRON)
	for height:float in [.14,.731,.937]:
		var gland:=Vector3(tap.x,h+height,tap.z)
		pipe(gland-Y*.03,gland+Y*.03,.09,STEEL)
	Worker.fit(self,deck+Vector3(-1.412,.871,.066),"deck",Gear.BLUE if winter else Gear.OILSKIN,.94,
		[tap+Vector3(.152,0.,-.221),tap+Vector3(.195,0.,.185)])
	# Opening on the stern centreline. The top rung meets the landing.
	ladder(Vector3(4.217,.522,-.392),h-.444)
	var heel:=Vector3(3.971,h,-.318)
	box(heel,Vector3(.553,.105,.711),IRON)
	for s:float in S:
		var q:=heel+Vector3(.203,0.,.309*s)
		pipe(q,q+Y*1.019,.032,STEEL)
		pipe(q+Y*1.019,deck+X*2.78+Y*1.003+Z*.489*s,.027,STEEL)
	# A folding chain closes the front of the catwalk.
	var end:=deck-X*2.74+Y*.901
	hose([end-Z*.49,end-Y*.148,end+Z*.49],.014,STEEL)

func _rack(fit):
	super._rack(fit)
	# Bond each steel outlet to the chassis. Both unused service nipples
	# are capped and the flexible runs end at the same pump inlet.
	for j in 3:
		var x:=-1.042+j*1.963
		for side:float in S:
			var outlet:=Vector3(x,2.385,1.453*side)
			var pin:=outlet+Z*side*.058
			pipe(pin-X*.101,pin+X*.101,.021,IRON)
			fit.fairlead(outlet+Z*side*.033,Z*side,.049)
			for k in 12:
				var a:=TAU*(k+.5)/12.
				var lip:=Vector3(x+cos(a)*.898,2.935+sin(a)*.898,side*1.299)
				pipe(lip,lip+Z*side*.022,.031,BRIGHT,6)
			var foot:=Vector3(x,1.923,.895*side)
			beam(foot,foot-Y*.56-Z*.304*side,.124,.153,IRON)
	for s:float in S:
		var q:=Vector3(3.158,1.904,s*1.451)
		pipe(q-X*.037,q+X*.051,.095,IRON)
	# Cooling air enters behind the raised visor. Collar the snorkel.
	pipe(Vector3(-3.277,3.272,-.814),Vector3(-3.277,3.334,-.814),.146,STEEL)
	beam(Vector3(-3.277,3.31,-.814),Vector3(-2.814,3.293,-.948),.049,.048,IRON)
	hose([Vector3(-2.316,1.89,-.451),Vector3(-2.461,2.071,-.655),
		Vector3(-2.615,2.164,-.579)],.086,Gear.TAR)

func _lagged():
	super._lagged()
	# The two sleeves meet the rear crossover pipe rather than ending
	# half a metre shy of the pump return.
	for s:float in S:
		var aft:=Vector3(3.565,2.154,s*1.195)
		hose([aft,aft+X*.387,Vector3(4.069,2.404,s*.796),Vector3(4.06,2.637,.472)],.098,Gear.OXBLOOD)
		pipe(aft-X*.094,aft+X*.104,.137,IRON)
		var blade:=Vector3(-4.053,2.011,-.547)+Z*.495*s
		beam(blade+Y*.39,blade+X*.171+Y*.634,.077,.064,STEEL)
		beam(blade-Y*.358,blade-X*.085-Y*.29,.061,.053,IRON)
	hose([Vector3(-2.31,1.965,-.52),Vector3(-2.545,2.064,-.61)],.094,Gear.DUCK)
	# Thin enamel patch clamped under the stitching. The three strokes
	# on the curved tank now sit on a physical surface at both edges.
	var plate:=Vector3(.263,2.955,1.338)
	box(plate,Vector3(.934,.689,.043),Gear.BLUE)
	for s:float in S:
		for v:float in S:
			var screw:=plate+Vector3(.416*s,.285*v,0.)
			pipe(screw-Z*.09,screw+Z*.034,.024,STEEL,6)

# Narrow braces attach to the frame webs, inside the steered tyre.
# The wharf collects a rubber fender. Up north a split plough lip
# and two pale sight stakes mark its edges in the snow.
func _apron():
	var nose:=Vector3(-4.304,1.08,0.)
	box(nose,Vector3(.213,.242,3.198),IRON)
	for h:float in [-.13,.13]:box(nose+Y*h,Vector3(.291,.047,3.198),STEEL)
	for s:float in S:
		var d:=Z*s
		var pin:=nose+d*.479
		beam(pin+X*.46,pin-Y*.479,.129,.122,IRON)
		box(pin-Y*.284,Vector3(.162,.493,.144),STEEL)
		var edge:=nose-Y*.36-X*.091+d*.751
		box(edge,Vector3(.122,.473,1.487),RED,.029)
		box(edge-Y*.212-X*.038,Vector3(.149,.083,1.494),STEEL)
		for dz:float in [-.604,0.,.604]:
			pipe(edge+Z*dz,edge+Z*dz-X*.083,.052,IRON,6)
		if winter:
			var peg:=nose+d*1.556
			pipe(peg-Y*.111,peg+Y*.95,.028,IRON,8)
			pipe(peg+Y*.517,peg+Y*.873,.036,Gear.DUCK,9)
			pipe(peg+Y*.742,peg+Y*.844,.037,Gear.OXBLOOD,9)
			beam(peg+Y*.305,peg-Z*s*.239,.038,.038,STEEL)
		else:
			var belt:=nose-X*.092+d*1.138
			pipe(belt-d*.266,belt+d*.266,.095,Gear.TAR,16)
			for v:float in S:
				var eye:=belt+d*.156*v
				pipe(eye-Z*.031,eye+Z*.031,.102,Gear.OILSKIN,16)
		for j in 3:
			var q:=edge-X*.066+d*(.159+j*.15)
			beam(q-Y*.147,q+Y*.155+d*.113,.017,.077,ASH)

# The old roadside saddles meet the outer face of the leaf springs.
# The rear chains need that space, so use V-supports on the inner webs.
# The insulated shell covers the barrel and leaves just its dished ends.
func vessel(c:Vector3,length:float,r:float,paint:Color,sections:int):
	var half:=length*.5
	for side:float in S:
		var face:=c+X*side*half
		pipe(face-X*side*r*.29,face-X*side*r*.23,r,paint,40)
		pipe(face-X*side*r*.23,face,r,paint,40,r*.758)
		pipe(face,face+X*side*r*.028,r*.757,STEEL,36)
		pipe(face+X*side*r*.028,face+X*side*r*.059,r*.705,paint,36)
		var hatch:=c+X*side*length*.27+Y*r
		pipe(hatch-Y*.113,hatch+Y*.16,.426,IRON,24)
		pipe(hatch+Y*.146,hatch+Y*.204,.49,STEEL,24)
		pipe(hatch+Y*.2,hatch+Y*.266,.422,paint,24)
		for i in 10:
			var stem:=hatch+Vector3(cos(i*PI/5),0,sin(i*PI/5))*.433
			pipe(stem+Y*.193,stem+Y*.251,.029,BRIGHT,6)
	for i in range(sections+1):
		var hoop:=c+X*((i*1./sections-.5)*(length-r*.652))
		pipe(hoop-X*.07,hoop+X*.07,r+.032,BAR,40)
		pipe(hoop-X*.031,hoop+X*.031,r+.044,STEEL,40)
		for side:float in S:
			box(hoop+Z*r*.933*side-Y*r*.189,Vector3(.22,.277,.18),IRON)
			box(hoop+Z*r*.97*side-Y*r*.198,Vector3(.111,.134,.195),BRIGHT)
			var foot:=Vector3(hoop.x,1.308,side*.502)
			beam(foot,foot+Z*.093*side+Y*.491,.153,.186,IRON)
