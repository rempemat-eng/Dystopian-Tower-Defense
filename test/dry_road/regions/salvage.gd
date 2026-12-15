extends "res://test/dry_road/picker.gd"
## Keep both crew positions and every joint of the existing derrick.
const Fit=preload("res://test/dry_road/regions/fittings.gd")
var winter:=false

func build():
	super()
	var fit:=Fit.new(p)
	if winter:
		_hot_return(fit)
		fit.finish(true,{PK_CAB:Fit.BLUE,PK_FRAME:Color("553f35"),
			PK_OCHRE:Color("a7452a"),PK_CLOTH:Fit.DUCK,
			Color("926034"):Fit.BLUE,Color("815a36"):Fit.BLUE})
	else:
		_wet_deck(fit)
		fit.finish(false,{PK_CAB:Fit.OXBLOOD,PK_OCHRE:Fit.KEEL,PK_EDGE:Color("8f9c89"),
			Color("926034"):Fit.OILSKIN,Color("815a36"):Fit.OILSKIN})

func _pk_tarp():
	if winter:
		super()
		# Extend the offside wall of the weather hood. The lookout keeps
		# the front open for the glass and the near side for the ladder.
		for i in 8:
			var a:=_pk_sail(i/8.,0.)
			var b:=_pk_sail((i+1)/8.,0.)
			var u:=Vector3(-1.304+i*.0863,4.223,-1.061-.047*sin(.74*i))
			var v:=Vector3(-1.304+(i+1)*.0863,4.223,-1.061-.047*sin(.74*(i+1)))
			_pk_face(a,b,v,u,-Z,Fit.BLUE.lightened(.033*(i%3)))
			pipe(u,v,.022,Fit.DUCK,7)
	else:
		# Coastal crews strike the sun fly before taking the harbour
		# crosswind. A stack of rope fenders fills the empty aft rack.
		for i in 3:
			var c:=Vector3(-.87,4.055+i*.18,-.328)
			pipe(c-Z*.48,c+Z*.48,.099,Fit.TAR,20)
			for s:float in S:pipe(c+Z*s*.318,c+Z*s*.402,.104,Fit.DUCK,16)
		for s:float in S:
			var o:=Vector3(-.86,4.483,s*.25-.328)
			beam(o-X*.107,o+X*.114,.033,.02,Fit.OILSKIN)
			for u:float in S:beam(o+X*.11*u,o+X*.122*u-Y*.555,.03,.021,Fit.OILSKIN)

func _wet_deck(fit):
	# A flat web sling passes over the stern roller to the travelling hook.
	var roll:=Vector3(4.59,2.188,0.)
	for s:float in S:
		var d:=Z*s
		var block:=roll+d*1.232
		beam(block,block-X*.65-Y*.286,.143,.162,IRON)
		beam(block,block-X*.209-Y*.392,.146,.131,STEEL)
		pipe(block-d*.12,block+d*.12,.214,Fit.KEEL,18)
		pipe(block+d*.13,block+d*.176,.095,BRIGHT)
		var foot:=Vector3(.239,1.52,s*1.42)
		fit.fender(foot-Y*.372,foot-Y*.076,.123,foot+X*.177+Y*.34,foot+Y*.184)
	pipe(roll-Z*1.167,roll+Z*1.167,.169,Fit.TAR,28)
	for n in range(-4,5):
		var band:=roll+Z*n*.247
		pipe(band-Z*.034,band+Z*.034,.182,STEEL,24)
	var strap:=[Vector3(3.724,2.4,.79),Vector3(4.067,2.497,.712),
		Vector3(4.466,2.382,.366),Vector3(4.636,2.381,.322),
		Vector3(5.082,2.187,.151),Vector3(5.497,2.366,.064),Vector3(5.517,2.446,.004)]
	for k in range(strap.size()-1):
		beam(strap[k],strap[k+1],.213,.043,Fit.OILSKIN)
		beam(strap[k]+Y*.024,strap[k+1]+Y*.024,.032,.007,Fit.OXBLOOD)
	# The front pump filter clears the splash board. Both stays are bolted
	# to the bonnet and the outside of the upper cab.
	var air:=Vector3(-2.762,3.776,-1.019)
	hose([Vector3(-3.211,1.934,-.603),Vector3(-3.078,2.34,-.869),
		Vector3(-2.762,2.435,-1.019),air],.082,IRON)
	pipe(air-Y*.057,air+Y*.174,.141,Fit.KEEL,18)
	pipe(air+Y*.153,air+Y*.195,.153,BRIGHT,18,.131)
	pipe(air-Y*.282,air-Y*.282+X*.373,.028,STEEL)
	# Cypress guide poles keep the rescue sling off the rear tandem.
	for x:float in [1.451,3.15]:
		var a:=Vector3(x,1.969,1.412)
		pipe(a,a+Y*.65,.051,Fit.DUCK)
		pipe(a+Y*.51,a+Y*.603,.054,Fit.OXBLOOD)

func _hot_return(fit):
	for x:float in [1.58,3.52]:
		for s:float in S:fit.chains(Vector3(x,.91,1.301*s),.91,.427)
	# Removable shutter blades over the old radiator.
	for j in 7:
		var u:=Vector3(-4.201,1.178+.121*j,0.)
		beam(u-Z*.443,u+Z*.443,.068,.091,Fit.BLUE)
	for s:float in S:
		var v:=Vector3(-4.218,1.582,.391*s)
		pipe(v-Y*.491,v+Y*.443,.024,STEEL)
	# A cowl over the brake drum stops sleet packing into the wire.
	# Keep the paying-out side open for the line and the lever hand.
	var center:=Vector3(-.28,2.588,0.)
	for i in 11:
		var a:=PI*(.273+i*.076)
		var b:=PI*(.273+(i+1)*.076)
		var lo:=center+Vector3(cos(a),sin(a),0.)*.414
		var hi:=center+Vector3(cos(b),sin(b),0.)*.414
		p.quad(lo-Z*.626,hi-Z*.626,hi+Z*.626,lo+Z*.626,
			Fit.OXBLOOD.lightened(.029*(i%3)))
		for s:float in S:
			var d:=Z*s
			pipe(lo+d*.619,hi+d*.619,.019,BRIGHT,7)
			p.quad(lo+d*.62,hi+d*.62,center.lerp(hi,.33)+d*.62,
				center.lerp(lo,.33)+d*.62,Fit.BLUE)
	var supply:=Vector3(-.804,1.912,-.787)
	hose([Vector3(-1.55,1.20,-.742),supply,Vector3(-.702,2.796,-.682),
		Vector3(-.291,3.004,-.51)],.074,Fit.DUCK)
	for j in 7:
		var t:=supply+Vector3(.102,.884,.105)*((j+.25)/7.)
		pipe(t,t+Y*.026,.078,IRON,9)
	# Thaw blanket on the far toolbox, buckled down to the deck.
	var bag:=Vector3(3.88,2.572,-.823)
	pipe(bag-Z*.369,bag+Z*.369,.167,Fit.BLUE,20)
	for s:float in S:
		var strap:=bag+Z*s*.212
		pipe(strap-Z*.026,strap+Z*.026,.175,Fit.DUCK,20)
		for i:float in S:beam(strap+X*.172*i,strap+X*i*.23-Y*.181,.047,.021,Fit.DUCK)
