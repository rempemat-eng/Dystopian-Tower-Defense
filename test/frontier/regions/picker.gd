extends "res://test/dry_road/picker.gd"
## Share every moving part of the open recovery lorry. Never tie a fixed
## web to the swinging hook. The yellow sling stows on its own fairlead.
const Gear=preload("res://test/frontier/regions/gear.gd")
var winter:=false

func build():
	super()
	var kit:=Gear.new(p)
	if winter:_winter(kit)
	else:_wharf(kit)
	var crew:=Gear.BLUE if winter else Gear.OILSKIN
	var shelter:=Gear.DUCK if winter else Gear.KEEL
	kit.finish(winter,{PK_CAB:Gear.BLUE if winter else Gear.OXBLOOD,
		PK_FRAME:Color("614a39") if winter else Color("713420"),
		PK_EDGE:Color("b09978") if winter else Color("958d7a"),
		PK_OCHRE:Color("a34428") if winter else Gear.KEEL,
		Color("bd8446"):crew,Color("ac6130"):crew.darkened(.077),
		Color("7b5941"):crew.darkened(.193),PK_CLOTH:shelter})

func _pk_tarp():
	if winter:_shelter()
	else:_fenders()

func _shelter():
	# A tight canvas roof tied down to its four original deck points.
	# Offset the hanging edge at the far rail to clear the ladder.
	for i in 2:
		for j in 2:
			var at:=_pk_sail(float(i),float(j))
			var foot:=Vector3(-1.31+i*.691,3.898,at.z*.911)
			pipe(foot,at+Y*.041,.028,IRON)
			pipe(at,at+Y*.052,.046,STEEL)
			beam(foot+Y*.116,at*.72+foot*.28,.048,.054,PK_FRAME)
	for i in 8:
		var u:=i/8.
		var f:=(i+1)/8.
		for j in 16:
			var v:=j/16.
			var w:=(j+1)/16.
			_pk_face(_pk_sail(u,v),_pk_sail(f,v),_pk_sail(f,w),_pk_sail(u,w),Y,PK_CLOTH)
			if i in [0,7]:
				var edge:=0. if not i else 1.
				pipe(_pk_sail(edge,v),_pk_sail(edge,w),.019,IRON,6)
		var a:=_pk_sail(u,0.)
		var b:=_pk_sail(f,0.)
		var e:=_pk_sail(u,1.)
		var end:=_pk_sail(f,1.)
		pipe(a,b,.024,PK_LOOM)
		pipe(e,end,.024,PK_LOOM)
		var low:=Vector3(-1.31+u*.691,4.302,-1.056-.049*sin(.78*i))
		var next:=Vector3(-1.31+f*.691,4.302,-1.056-.049*sin(.78*(i+1)))
		_pk_face(a,b,next,low,-Z,Gear.BLUE.lightened(.024*(i%3)))
		pipe(low,next,.019,Gear.DUCK,6)
		if i in [0,4,7]:
			pipe(low,Vector3(low.x,4.138,-1.043),.01,IRON,7)
		# Rolled opening along the lever side. Keep the tarpaulin out of
		# the operator's sight line and the standing chain well.
		var drop:=Y*.087
		pipe(e-drop,end-drop,.083,Gear.BLUE,12)
		if i in [1,6]:pipe(e-drop,e.lerp(end,.349)-drop,.091,Gear.DUCK,12)
	for x:float in [-1.31,-.619]:
		pipe(Vector3(x,3.904,-1.05),Vector3(x,4.33,-1.05),.021,IRON)

func _fenders():
	# Windward canvas comes off. A dry rack between the deck stanchions
	# holds spare dock fenders, lashed down with orange webbing.
	box(Vector3(-1.003,3.975,-.267),Vector3(.475,.066,1.16),PK_LOOM)
	for i in 3:
		var c:=Vector3(-1.016,4.106+i*.19,-.267)
		pipe(c-Z*.448,c+Z*.448,.099,Gear.TAR,20)
		for side:float in S:
			var d:=Z*side
			pipe(c+d*.318,c+d*.384,.103,Gear.DUCK,16)
			pipe(c+d*.448,c+d*.534,.096,IRON,16,.044)
			pipe(c+d*.523,c+d*.558,.047,STEEL)
	for side:float in S:
		var o:=Vector3(-1.016,4.59,side*.23-.267)
		beam(o-X*.104,o+X*.104,.032,.024,Gear.OILSKIN)
		for u:float in S:
			var at:=o+X*.104*u
			beam(at,at+X*.011*u-Y*.613,.033,.018,Gear.OILSKIN)
			box(at-Y*.282+X*.011*u,Vector3(.024,.076,.057),STEEL)
	# Deck-top corks hang from the upper rail where the grab can reach.
	var c:=Vector3(-1.237,4.068,1.112)
	for i in 2:
		var mid:=c-X*i*.431
		pipe(mid-Y*.162,mid+Y*.142,.121,Gear.OILSKIN,20)
		pipe(mid-Y*.116,mid-Y*.065,.125,Gear.DUCK)
		pipe(mid+Y*.138,mid+Y*.2,.121,Gear.TAR,16,.057)
		pipe(mid+Y*.186,mid+Y*.251-Z*.063,.018,STEEL)

func _wharf(kit):
	var roll:=Vector3(4.59,2.188,0.)
	for s:float in S:
		var d:=Z*s
		var block:=roll+d*1.232
		beam(block,block-X*.65-Y*.286,.143,.162,IRON)
		beam(block,block-X*.209-Y*.297,.146,.131,STEEL)
		pipe(block-d*.12,block+d*.12,.214,Gear.KEEL,18)
		kit.fairlead(block+d*.141,d,.093)
		var pt:=Vector3(.189,1.517,s*1.442)
		kit.fender(pt-Y*.362,pt-Y*.071,.108,
			Vector3(.418,1.812,s*1.36),Vector3(.196,1.816,s*1.36))
	pipe(roll-Z*1.167,roll+Z*1.167,.169,Gear.TAR,28)
	for k in range(-4,5):
		var band:=roll+Z*k*.247
		pipe(band-Z*.034,band+Z*.034,.182,STEEL,24)
	# One white band at each end shows the safe winding width.
	for s:float in S:
		var caution:=roll+Z*.975*s
		pipe(caution-Z*.061,caution+Z*.061,.186,Gear.DUCK,20)
	# Feed the spare web off the reel tangent, round the drum and back
	# under the rear crossmember. Its loop stays far below the hoist.
	var path:=[Vector3(3.611,2.606,.806),Vector3(4.175,2.482,.806)]
	for i in 9:
		var t:=i*.371
		path.append(roll+Z*.806+Vector3(sin(t),cos(t),0.)*.191)
	var catch:=Vector3(4.415,1.686,.806)
	path.append(catch)
	beam(catch,catch-X*.37+Y*.165,.147,.089,IRON)
	pipe(catch-Z*.188,catch+Z*.188,.041,STEEL)
	for j in range(path.size()-1):
		var a:Vector3=path[j]
		var b:Vector3=path[j+1]
		var normal:=(b-a).normalized().cross(-Z)
		var half:=Z*.124
		p.quad(a-half,b-half,b+half,a+half,Gear.OILSKIN)
		p.quad(a+normal*.004-Z*.016,b+normal*.004-Z*.016,
				b+normal*.004+Z*.016,a+normal*.004+Z*.016,Gear.OXBLOOD)
	# Mesh-sided breather clamped twice to the cab pillars.
	var air:=Vector3(-2.762,3.776,-1.019)
	hose([Vector3(-3.211,1.934,-.603),Vector3(-3.078,2.34,-.869),
		Vector3(-2.762,2.435,-1.019),air],.082,IRON)
	pipe(air-Y*.057,air+Y*.174,.141,Gear.KEEL,18)
	pipe(air+Y*.153,air+Y*.195,.153,BRIGHT,18,.131)
	for y:float in [.246,.783]:
		var clamp:=air-Y*y
		pipe(clamp-Y*.039,clamp+Y*.039,.102,STEEL)
		beam(clamp,clamp+X*.451+Z*.104,.052,.045,IRON)
	for x:float in [1.451,3.15]:
		var post:=Vector3(x,1.969,1.412)
		pipe(post,post+Y*.65,.051,Gear.DUCK)
		pipe(post+Y*.51,post+Y*.603,.054,Gear.OXBLOOD)
		pipe(post,post+Y*.184,.066,STEEL)

func _winter(kit):
	# Chains are clamped on the outer twins only. Both original inner
	# rims remain on the lorry and share their own drive rotation.
	for x:float in [1.58,3.52]:
		for s:float in S:kit.shod(self,Vector3(x,.91,1.301*s),.91,.427)
	for j in 7:
		var u:=Vector3(-4.201,1.178+.121*j,0.)
		beam(u-Z*.443,u+Z*.443,.068,.091,Gear.BLUE)
	for s:float in S:
		var v:=Vector3(-4.218,1.582,.391*s)
		pipe(v-Y*.491,v+Y*.443,.024,STEEL)
		for h:float in S:pipe(v+Y*.313*h,v+Y*.313*h+X*.099,.022,BRIGHT,6)
	# Cowl over the brake. The open after quarter clears the two wire
	# tangents. Each cheek seats against the original winch axle.
	var drum:=Vector3(-.28,2.588,0.)
	for i in 12:
		var a:=PI*(.49+i*.064)
		var b:=PI*(.49+(i+1)*.064)
		var lo:=drum+Vector3(cos(a),sin(a),0.)*.411
		var hi:=drum+Vector3(cos(b),sin(b),0.)*.411
		p.quad(lo-Z*.632,hi-Z*.632,hi+Z*.632,lo+Z*.632,
				Gear.OXBLOOD.lightened(.029*(i%3)))
		for s:float in S:
			var d:=Z*s
			pipe(lo+d*.632,hi+d*.632,.019,BRIGHT,7)
			p.quad(lo+d*.631,hi+d*.631,drum.lerp(hi,.33)+d*.631,
				drum.lerp(lo,.33)+d*.631,Gear.BLUE)
	var feed:=Vector3(-.804,1.912,-.763)
	var rise:=Vector3(-.702,2.796,-.682)
	hose([Vector3(-1.55,1.202,-.742),feed,rise,Vector3(-.291,3.004,-.51)],.069,Gear.DUCK)
	for j in 7:
		var t:=feed.lerp(rise,(j+.25)/7.)
		pipe(t,t+Y*.026,.077,IRON,9)
	# The return line ends on the pump's far side, clear of the controls.
	hose([drum+Vector3(-.396,-.041,-.313),Vector3(-.721,2.272,-.351),
		Vector3(-.745,1.487,-.412)],.047,PK_FRAME)
	# Both insulated couplings are captive on the warm feed.
	for t:float in [.022,.96]:
		var end:=feed.lerp(rise,t)
		var along:=feed.direction_to(rise)
		pipe(end-along*.051,end+along*.051,.083,Gear.OXBLOOD,12)
		pipe(end-along*.015,end+along*.015,.091,STEEL,12)
	var bag:=Vector3(3.88,2.578,-.823)
	pipe(bag-Z*.369,bag+Z*.369,.167,Gear.BLUE,20)
	for s:float in S:
		var strap:=bag+Z*s*.212
		pipe(strap-Z*.026,strap+Z*.026,.175,Gear.DUCK,20)
		for i:float in S:
			beam(strap+X*.172*i,strap+X*i*.23-Y*.181,.047,.021,Gear.DUCK)
			kit.fairlead(strap+X*i*.229-Y*.17,Y,.036)
