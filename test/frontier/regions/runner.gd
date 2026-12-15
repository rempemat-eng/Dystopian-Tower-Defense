extends "res://test/dry_road/runner.gd"
## Same fork and wash-can carriers. Screw a weather kit onto the starter
## box between the tyres. Its top rail is above the rotating chain links.
const Gear=preload("res://test/frontier/regions/gear.gd")
var winter:=false

func build():
	super()
	var kit:=Gear.new(p)
	_rack(kit)
	if winter:_freeze(kit)
	else:_berth(kit)
	var coat:=Gear.BLUE if winter else Gear.OILSKIN
	var cover:=Gear.OXBLOOD if winter else Gear.KEEL
	var wash:=Color("b09b70") if winter else Color("577f79")
	kit.finish(winter,{Color("ae7539"):coat,Color("843a23"):cover,
		Color("a7683e"):cover,TEAL:wash,TEAL.lightened(.205):wash,
		Color("d4ba85"):cover})

func _rack(kit):
	var c:=Vector3(.838,1.603,.006)
	var cloth:=Gear.OXBLOOD if winter else Gear.OILSKIN
	# The paper tube sits below the sighting slat and clears the rider.
	var r:=.125 if winter else .143
	var foot:=c-Y*(r+.015)
	box(foot,Vector3(.392,.034,.603),IRON)
	pipe(c-Z*.301,c+Z*.301,r,cloth,24)
	for s:float in S:
		var d:=Z*s
		var post:=foot+d*.121
		beam(post,post-Y*.141,.044,.051,STEEL)
		var cap:=c+d*.301
		pipe(cap,cap+d*.037,r,cloth.darkened(.18),20,r*.73)
		pipe(cap+d*.036,cap+d*.059,r*.705,Gear.DUCK,18,r*.66)
		kit.fairlead(cap+d*.066,d,r*.18)
		var loop:=c+d*.133
		pipe(loop-Z*.016,loop+Z*.016,r+.007,TYRE,24)
		for v:float in S:
			var bottom:=foot+d*.133+X*v*.164
			beam(loop+X*v*r,bottom,.034,.014,TYRE)
			beam(bottom,bottom-Y*.068,.037,.021,STEEL)
			kit.fairlead(bottom+X*v*.006,X*v,.016)
		# A clipped zinc seal on the end of the tube. The two winter
		# straps keep mitts clear. The yellow seal floats if dropped.
		var lock:=cap+d*.044+Y*.059
		var rim:=lock+X*.073-Y*.028
		pipe(lock,rim,.013,STEEL,8)
		pipe(rim,rim-Y*.084,.019,Gear.OXBLOOD if winter else Gear.OILSKIN,9)
	# The little docket goes on the front of the roll where it can be read.
	box(c-X*r+Y*.009,Vector3(.018,.103,.201),Gear.DUCK,.007)
	for i in 3:
		var q:=c-X*(r+.011)+Z*(i-1)*.039
		beam(q+Y*.042+Z*.017,q-Y*.024-Z*.012,.012,.01,Gear.OXBLOOD)

func _freeze(kit):
	for side:float in S:
		kit.shod(self,Vector3(.94,.52,side*.4),.52,.43)
		var d:=Z*side
		# Cuffs meet the rider's glove exactly. Leave the wrist exposed.
		var grip:=Vector3(-.384,1.18,side*.381)
		var wrist:=grip+Vector3(.118,-.027,-side*.041)
		pipe(wrist,grip,.078,Gear.BLUE,16,.089)
		pipe(grip,grip-X*.081-Y*.02,.089,Gear.BLUE,16,.054)
		pipe(wrist,wrist+X*.031,.087,Gear.DUCK,16,.08)
		pipe(grip+X*.011,grip+X*.042,.092,Gear.TAR,16,.089)
		# Quilted apron over the pump cover. Short loops to both frame rails.
		var a:=Vector3(-.555,.969,side*.164)
		var foot:=Vector3(-.392,.299,side*.185)
		var top:=Vector3(-.466,1.082,side*.107)
		pipe(a,top,.013,IRON)
		pipe(foot,Vector3(-.319,.24,side*.197),.013,STEEL)
		pipe(a,foot,.014,STEEL)
		for k in 5:
			var u:=foot.lerp(a,k/5.)
			var v:=foot.lerp(a,(k+1)/5.)
			var lip:=X*.153+d*.033
			p.quad(u,v,v+lip,u+lip,Gear.BLUE.lightened(.061*(k%2)))
			pipe(u,u+lip,.008,Gear.DUCK,6)
		# Felt over both oil flasks. Keep the original metal bands visible.
		var near:=Vector3(.152,.522,side*.542)
		box(near,Vector3(.204,.325,.017),Gear.OXBLOOD,.006)
		tally(near+d*.01,.142,.119,side)
		for dx:float in S:
			beam(near+X*dx*.092,near+X*dx*.117-d*.008,.03,.298,Gear.DUCK)

func _berth(kit):
	# Breather folded away from the rider. A split strap ties the upstand
	# to the carrier. The lower end enters the starter cover.
	var riser:=[Vector3(-.04,.477,-.111),Vector3(.077,.781,-.218),
		Vector3(.477,1.05,-.21),Vector3(.496,1.461,-.229)]
	hose(riser,.033,Gear.TAR)
	var high:Vector3=riser.back()
	pipe(high,high+Y*.041,.078,STEEL)
	pipe(high+Y*.039,high+Y*.077,.084,Gear.KEEL,14,.053)
	pipe(high-Y*.242,high-Y*.214,.049,STEEL)
	pipe(high-Y*.229,Vector3(.674,1.356,-.174),.017,IRON)
	for s:float in S:
		# Both corks sit outside the swept path of the laced front wheel.
		var head:=Vector3(-.466,1.082,s*.107)
		var heel:=Vector3(-1.49,.448,s*.095)
		var low:=heel.lerp(head,.215)
		var top:=heel.lerp(head,.709)
		var offset:=Z*s*.115
		for pivot in [low,top]:pipe(pivot,pivot+offset,.018,IRON)
		kit.fender(low+offset,top+offset,.075,low,top)
		var can:=Vector3(.152,.522,s*.415)
		pipe(can+Y*.262-X*.066,can+Y*.27-X*.066,.052,Gear.OILSKIN)
		hose([can-X*.074+Y*.267,can-X*.122+Y*.242+Z*s*.092,
			can-X*.118+Y*.077+Z*s*.141],.006,Gear.DUCK)
