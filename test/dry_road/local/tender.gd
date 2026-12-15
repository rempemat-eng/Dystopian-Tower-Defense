extends "res://test/dry_road/local/yard.gd"
## A lock pilot's launch fitted to a recovery chassis. The two black
## pontoons slide down short canted runners beside the wheel wells.
const PATINA=Color("598989")
const DORY=Color("416467")
const RESCUE=Color("b8542f")
const RIBBON=Color("c6b494")
const HUB=Vector3(2.919,.501,0)
# x, half-beam, top of gunwale, underbody, deck
const LINES:=[
	[-3.067,.111,1.732,1.256,1.596],[-2.947,.318,1.684,1.168,1.55],
	[-2.734,.539,1.626,.861,1.503],[-2.459,.729,1.561,.529,1.421],
	[-2.103,.847,1.526,.397,1.378],[-1.435,.899,1.48,.369,1.36],
	[-.976,.91,1.46,.345,.957],[.407,.915,1.44,.343,.957],
	[.881,.908,1.441,.357,1.095],[1.639,.868,1.403,.373,1.117],
	[2.188,.812,1.396,.402,1.153],[2.537,.763,1.391,.499,1.176],
	[2.692,.714,1.388,.521,1.186]]

func build():
	for pos in [-1.498,1.614]:axle(pos,.424,1.023,.297,DORY,.52)
	for s:float in S:
		_hull(s)
		_slide(s)
		_fender(s)
	_pilot()
	_deck()
	_drive()

func _hull(s:float):
	var d:=Z*s
	var prev:=[]
	for i in LINES.size():
		var row:=[]
		var a:Array=LINES[i]
		var x:float=a[0]
		var top:float=a[2]
		var w:float=a[1]
		var base:float=a[3]
		var deck:float=a[4]
		for pair in [[0.,base],[.58,base+.04],[.836,lerpf(base,top,.532)],[.938,top-.261],
				[1.,top-.167],[1.,top-.076],[.985,top-.011],[.945,top],[.892,top-.018],
				[.838,deck],[0.,deck]]:
			row.append(Vector3(x,pair[1],s*w*pair[0]))
		if prev:
			var color:=PATINA if i not in [3,9] else DORY
			var boards:=[TAR,ANVIL,DORY,color,RIBBON,TAR,IRON,STEEL,DORY,Color("665344")]
			for k in 10:
				var normal:=d
				if k in [6,7,9]:normal=Y
				if k==8:normal=-d
				if k in [0,1]:normal=-Y
				sheet(prev[k],row[k],row[k+1],prev[k+1],normal,boards[k])
			pipe(prev[4],row[4],.032,TYRE,8)
			pipe(prev[6],row[6],.035,STEEL,8)
			if i%2:rivet(row[5].lerp(prev[5],.4),d,.019)
		if i==LINES.size()-1 or i==0:
			for k in range(1,8):
				var left:Vector3=row[k]
				var right:Vector3=row[k+1]
				sheet(left,right,right-d*absf(right.z),left-d*absf(left.z),X if i else -X,DORY)
		prev=row
	# Hand rail follows the sheer. Each foot sits on the gunwale.
	for k in [0,1,2,3,4]:
		var a:Array=LINES[k]
		var b:Array=LINES[k+1]
		var foot:=Vector3(a[0],a[2]-.023,a[1]*s*.942)
		var other:=Vector3(b[0],b[2]-.023,b[1]*s*.942)
		var lift:=Y*.319
		if k in [0,3]:pipe(foot,foot+lift,.025,STEEL)
		pipe(foot+lift,other+lift,.018,ANVIL)
		if k==4:pipe(other,other+lift,.025,ANVIL)
	var bow:=Vector3(-2.317,1.674,.713*s)
	pipe(bow,bow-Y*.144,.029,ANVIL)
	lamp(bow,.109)
	var tie:=Vector3(2.289,1.382,.739*s)
	pipe(tie,tie+Y*.104,.034,IRON)
	pipe(tie-X*.143+Y*.099,tie+X*.143+Y*.099,.033,STEEL)

func _slide(s:float):
	var d:=Z*s
	for x:float in [-.741,.758]:
		var deck:=Vector3(x,1.396,.856*s)
		var knee:=deck+d*.243-Y*.021
		var foot:=knee-Y*.642+d*.362
		beam(deck,knee,.107,.093,ANVIL)
		beam(knee,foot,.116,.084,ANVIL)
		pipe(knee,foot,.038,STEEL)
		beam(foot,deck-Y*.517-d*.152,.073,.079,IRON)
		pipe(foot-X*.092,foot+X*.092,.061,CORK,9)

func _fender(s:float):
	var d:=Z*s
	var centre:=Vector3(.019,1.332,1.147*s)
	var start:=p.verts.size()
	var stations:=[[-2.329,.157,.034],[-2.232,.089,.111],[-2.091,.044,.172],[-1.906,.0,.209],
		[-1.134,.0,.217],[.54,.0,.221],[1.783,.0,.216],[2.042,.043,.171],[2.211,.061,.083]]
	var prev:=Vector3.ZERO
	var radius:=0.
	for i in stations.size():
		var at:Vector3=centre+X*stations[i][0]+Y*stations[i][1]
		var r:float=stations[i][2]
		if i:pipe(prev,at,radius,TYRE if i!=5 else COAL,20,r)
		prev=at
		radius=r
	for x:float in [-1.872,-1.198,-.739,.743,1.467,1.76]:
		var at:=centre+X*x
		pipe(at-X*.041,at+X*.041,.228,DORY if absf(x)<1.6 else RESCUE,18)
		pipe(at-X*.022,at+X*.022,.233,STEEL if absf(x)<1.6 else RIBBON,18)
		box(at+Y*.221,Vector3(.113,.064,.108),ANVIL)
		rivet(at+Y*.259,Y)
	var line:=centre+d*.237+Y*.032
	pipe(line-X*1.838,line+X*1.738,.015,TWINE,8)
	for x:float in [-1.87,-.738,.742,1.741]:
		ring(line+X*x,X*.042,Y*.043,.012,STEEL,10)
	joint(start,"float",centre)

func _pilot():
	var hip:=Vector3(-.226,1.499,.282)
	driver(hip,RESCUE)
	var dash:=Vector3(-.934,1.427,.031)
	box(dash,Vector3(.229,.769,1.361),PATINA,.083)
	var top:=dash+Y*.383
	var canopy:=Vector3(-.092,2.704,0)
	beam(top-Z*.811,top+Z*.811,.214,.062,ANVIL)
	for s:float in S:
		var d:=Z*s
		var toe:=top+d*.69
		var upper:=canopy+d*.718
		var end:=Vector3(.672,1.392,.816*s)
		hose([toe,upper-X*.664,upper+X*.672,end],.038,STEEL)
		beam(end,end-X*1.479,.074,.077,IRON)
		pipe(end-X*.092,end-X*.092+Y*.531,.024,ANVIL)
		pipe(end-X*.092+Y*.513,top+d*.701,.021,ANVIL)
		var sign_at:=Vector3(-.017,1.681,.807*s)
		box(sign_at,Vector3(.598,.301,.065),ENAMEL)
		tally(sign_at+d*.038,.373,.201,s)
		beam(sign_at-X*.214,sign_at-X*.215-Y*.198,.042,.038,IRON)
		beam(sign_at+X*.213,sign_at+X*.213-Y*.226,.042,.038,ANVIL)
		var q:=upper+X*.477+Y*.032
		pipe(q,q+Y*.092,.071,ENAMEL if s<0. else PATINA,12,.051)
	for x:float in [-.659,.578]:
		var crossbar:=canopy+X*x
		pipe(crossbar-Z*.741,crossbar+Z*.741,.032,ANVIL)
	# The canopy is furled to port so the pilot can read the right bank.
	for k in 4:
		var o:=canopy+Z*(k*.171-.633)+Y*.078
		pipe(o-X*.702,o+X*.659,.109,TWINE if k!=1 else CORK)
	for x:float in [-.593,-.102,.54]:
		var a:=canopy+Y*.195+X*x
		hose([a-Z*.707-Y*.222,a-Z*.705,a+Z*.011,a+Z*.024-Y*.214],.018,IRON)
	var stack:=Vector3(.691,1.141,-.547)
	pipe(stack,stack+Y*1.917,.073,ANVIL)
	pipe(stack+Y*.319,stack+Y*1.186,.098,DORY)
	pipe(stack+Y*1.857,stack+Y*1.957+X*.24,.089,TAR)
	beam(stack+Y*1.341,stack+Y*1.354-X*.221,.049,.043,IRON)

func _deck():
	var inlet:=Vector3(-1.792,1.378,.031)
	pipe(inlet,inlet+Y*.247,.131,IRON)
	pipe(inlet+Y*.24,inlet+Y*.274,.169,STEEL)
	for j in 6:
		var hub:=inlet+Y*(.072+j*.024)
		ring(hub,X*.146,Z*.146,.016,TWINE,16)
	hose([inlet+X*.106+Y*.104,inlet+X*.174+Y*.061,inlet+X*.389+Y*.036,inlet+X*.361-Z*.265+Y*.028],.02,TWINE)
	var key:=Vector3(.173,1.129,-.443)
	box(key,Vector3(.642,.355,.311),BROWN)
	pipe(key+Y*.162,key+Y*.287,.122,IRON)
	ring(key+Y*.287,X*.227,Z*.227,.023,RESCUE)
	for s:float in S:pipe(key+Y*.289,key+Y*.29+X*.227*s,.017,STEEL)
	for s:float in S:
		var pad:=Vector3(1.439,1.136,s*.361)
		box(pad,Vector3(.678,.125,.673),IRON)
		drum(pad+Y*.059,.314,.767,RESCUE if s<0 else ASH)
	var hoop:=Vector3(2.218,1.623,.103)
	for s:float in S:pipe(hoop+Z*.337*s-Y*.411,hoop+Z*.337*s,.033,IRON)
	ring(hoop,Y*.358,Z*.358,.094,RESCUE,24)
	for s:float in S:
		pipe(hoop+Y*.358*s-Z*.084,hoop+Y*.358*s+Z*.084,.103,TAPE)
		pipe(hoop+Z*.358*s-Y*.084,hoop+Z*.358*s+Y*.084,.103,TAPE)

func _drive():
	pipe(HUB-X*.551,HUB,.092,ANVIL)
	ring(HUB,X.cross(Y)*.362,Y*.362,.029,ANVIL,24)
	for s:float in S:pipe(HUB+Z*.367*s,HUB+Z*.534*s-X*.28+Y*.264,.048,IRON)
	var first:=p.verts.size()
	pipe(HUB-X*.044,HUB+X*.13,.097,STEEL,12,.028)
	for j in 4:
		var t:=TAU*j/4.
		var u:=Z*sin(t)+Y*cos(t)
		var v:=X.cross(u)
		var a:=HUB+u*.065
		var b:=HUB+u*.319
		sheet(a-v*.064,b-v*.036-X*.021,b+v*.094+X*.05,a+v*.053,X,GOLD)
	joint(first,"screw",HUB,0.,X)
