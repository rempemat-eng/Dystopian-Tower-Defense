extends "res://test/dry_road/runner.gd"
const Fit=preload("res://test/dry_road/regions/fittings.gd")
var winter:=false

const TRAY_X:=.152

func build():
	super()
	var kit:=Fit.new(p)
	if winter:
		for s:float in S:
			kit.chains(Vector3(.94,.52,.4*s),.52,.43)
			# Sheepskin cuffs round the handlebar levers.
			var wrist:=Vector3(-.257,1.208,.346*s)
			var glove:=Vector3(-.431,1.187,.371*s)
			pipe(wrist,glove,.089,Fit.TAR,16,.104)
			pipe(glove,glove-X*.052-Y*.018,.104,Fit.TAR,16,.051)
			pipe(wrist,wrist+X*.034,.098,Fit.DUCK,16,.092)
			pipe(glove+X*.017,glove+X*.053,.108,IRON,16,.101)
			# A scalloped front apron shields the engine fins but leaves the
			# lower fins open. The brass loops fasten to the frame rails.
			var rail:=Vector3(-.551,.931,s*.151)
			var peg:=Vector3(-.363,.314,s*.186)
			pipe(rail,peg,.012,IRON)
			pipe(rail,rail+Vector3(.119,.101,-s*.054),.015,STEEL)
			pipe(peg,peg+X*.113,.017,STEEL)
			for i in 5:
				var a:=peg.lerp(rail,i/5.)
				var b:=peg.lerp(rail,(i+1)/5.)
				var edge:=Vector3(.16,0,s*.039)
				p.quad(a,b,b+edge,a+edge,Fit.BLUE.lightened(.04*(i%2)))
				pipe(a+edge,a-X*.016,.012,Fit.DUCK,8)
			# Runner's sample cans now carry padded heating oil flasks.
			var c:=Vector3(TRAY_X,.519,s*.43)
			box(c,Vector3(.374,.394,.255),Fit.OXBLOOD,.046)
			tally(c+Z*.135*s,.172,.128,s)
		# Duck covers the small pump battery between the chained tyres.
		_roll(Vector3(.79,1.156,.01),.126,.57,Fit.DUCK)
		kit.finish(true,{Color("ae7539"):Fit.BLUE,Color("d4ba85"):Fit.OXBLOOD,
			TEAL:Fit.OXBLOOD,TEAL.lightened(.205):Fit.OXBLOOD,Color("843a23"):Fit.OXBLOOD})
	else:
		# A dry roll projects behind the rider, held clear of both axles.
		_roll(Vector3(.906,1.242,.019),.185,.679,Fit.OILSKIN)
		var breather:=[Vector3(-.101,.461,-.122),Vector3(.175,.867,-.18),
			Vector3(.546,1.134,-.23),Vector3(.575,1.493,-.239)]
		hose(breather,.039,Fit.TAR)
		pipe(breather.back(),breather.back()+Y*.033,.079,STEEL)
		pipe(breather.back()+Y*.035,breather.back()+Y*.066,.085,Fit.KEEL,12,.058)
		for s:float in S:
			var a:=Vector3(-1.47,.448,s*.094)
			var b:=Vector3(-.517,1.047,s*.113)
			kit.fender(a.lerp(b,.23)+Z*s*.099,a.lerp(b,.72)+Z*s*.076,.076,a,b)
			# Brackets for the fender rope isolate it from the spokes.
			for n:float in [.24,.64]:
				var pt:=a.lerp(b,n)
				pipe(pt,pt+Z*s*.128,.016,IRON)
		kit.finish(false,{Color("ae7539"):Fit.OILSKIN,Color("843a23"):Fit.KEEL,
			Color("d4ba85"):Fit.OILSKIN,Color("a7683e"):Fit.KEEL})

func _roll(c:Vector3,r:float,w:float,cotton:Color):
	pipe(c-Z*w*.5,c+Z*w*.5,r,cotton,24)
	for side:float in S:
		var d:=Z*side
		var end:=c+d*w*.5
		pipe(end,end+d*.052,r,cotton.darkened(.135),22,r*.675)
		pipe(end+d*.052,end+d*.071,r*.67,IRON,20,r*.449)
		var strap:=c+d*.145
		pipe(strap-Z*.017,strap+Z*.017,r+.008,Fit.TAR,24)
		for k:float in S:
			var outer:=strap+X*k*r
			var toe:=Vector3(.825+k*.153,.926,side*.147)
			beam(outer,toe,.035,.012,Fit.TAR)
			box(outer.lerp(toe,.48),Vector3(.021,.035,.048),STEEL)
