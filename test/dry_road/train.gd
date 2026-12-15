extends "res://test/dry_road/bowser.gd"
## A retired travelling priming plant. The two tanks turn separately.
const ENAMEL=Color("344448")
const ASH_WHITE=Color("c4ad89")
const FRONT:=-10.686
const HITCH:=-3.977
const PITCH:=8.8
const LENGTH:=6.55
const REAR:=2.357

# Workshop cuts at triangle boundaries. Keep a second range for each hard
# shell, excluding the two interlocking halves of its coupler.
var cuts:=PackedInt32Array([0])
var shells:Array[Vector2i]=[]

func build():
	chassis(-12.,-4.924,1.112,2.676)
	for a:float in [FRONT,-7.55,-5.87]:
		axle(a,.796,1.33,.666,IRON)
	# Broad, sloping plate cheeks clipped to a narrow rail inspection cab.
	var levels:=[
		[1.24,-12.11,-7.778,1.426,ENAMEL],
		[1.514,-12.29,-7.76,1.47,IRON],
		[2.505,-11.71,-7.821,1.336,Color("54453c")],
		[2.584,-11.621,-7.89,1.31,RUST],
		[3.312,-11.266,-7.96,1.223,INK],
		[3.401,-11.432,-7.786,1.347,STEEL],
		[3.594,-11.154,-7.923,1.229,ENAMEL],
		[3.867,-10.722,-8.1,1.101,ENAMEL]
	]
	var lower:=PackedVector3Array()
	for part in levels:
		var y:float=part[0]
		var left:float=part[1]
		var right:float=part[2]
		var w:float=part[3]
		var ring:=PackedVector3Array()
		for s:float in S:
			var edge:=[Vector3(left,y,s*w*.713),Vector3(left+.442,y,s*w),Vector3(right-.171,y,s*w),Vector3(right,y,s*(w-.178))]
			if s==1.:edge.reverse()
			ring.append_array(edge)
		if lower.size():p.band(lower,ring,part[4])
		lower=ring
	p.cap(lower,ENAMEL)
	# Broad grading shoe with a relief for the fill manifold. The open
	# arches are skinned with old locomotive panels and enamel rubbing strips.
	for i in 7:
		var z:=(i-3)*.415
		var mid:=Vector3(-12.254+absf(z)*.322,1.568,z)
		var foot:=mid+Vector3(-.878,-1.066,0)
		beam(mid,foot,.408,.136,ENAMEL if i%3 else BAR)
		beam(mid-X*.063,foot-X*.073,.053,.166,RUST)
		beam(foot-Z*.208,foot+Z*.208,.185,.248,STEEL)
		for part:float in [.16,.713]:
			var pt:=mid.lerp(foot,part)-X*.13
			pipe(pt+X*.14,pt,.041,BRIGHT,6)
		beam(mid+X*1.005-Y*.585,foot+X*.111+Y*.08,.125,.187,IRON)
	for s:float in S:
		var d:=Z*s
		var glass:=Vector3(-11.095,2.589,s*1.348)
		for j in 11:
			var x:=.278*j
			pipe(glass+X*x,glass+X*(x+.187)+Y*.771-d*.113,.023,STEEL,8)
			if j<10:pipe(glass+X*(x+.271),glass+X*(x-.035)+Y*.744-d*.11,.014,IRON,7)
		for xx:float in [-10.74,-9.188,-8.02]:
			var t:=Vector3(xx,2.469,s*1.375)
			beam(t,t+Vector3(.109,.999,-.129*s),.089,.103,RUST)
		var panel:=Vector3(-9.477,2.035,s*1.458)
		box(panel,Vector3(1.233,.939,.076),ENAMEL,.023)
		tally(panel+d*.052,.772,.613,s)
		for j in 5:
			var pt:=panel+X*.077+X*(j-2)*.229
			for a:float in S:pipe(pt+Y*a*.373,pt+Y*a*.373+d*.062,.032,STEEL,6)
		var step:=Vector3(-8.714,.666,1.52*s)
		for h:float in S:
			pipe(step+X*h*.298,step+X*h*.298+Y*1.556,.043,IRON)
		for j in 4:beam(step-X*.319+Y*.293*j,step+X*.319+Y*.293*j,.213,.047,STEEL)
		box(Vector3(-11.76,1.45,s*1.42),Vector3(1.057,.224,.346),IRON)
		lamp(Vector3(-12.204,1.879,s*1.199),.242)
		lamp(Vector3(-12.161,1.894,s*.741),.17)
		var muffler:=Vector3(-7.645,1.24,1.201*s)
		pipe(muffler,muffler+Y*2.226,.211,RUST,18)
		pipe(muffler+Y*2.13,muffler+Y*3.958,.153,IRON,14)
		for h in [1.118,1.953,2.15,3.581]:
			pipe(muffler+Y*h,muffler+Y*(h+.114),.225,STEEL)
		var cap:=muffler+Y*3.919
		pipe(cap,cap+X*.371+Y*.374,.153,IRON)
		pipe(cap+X*.371+Y*.374,cap+X*.405+Y*.408,.118,INK)
	for i in 15:
		var edge:=Vector3(-11.682,2.507,(i-7)*.124)
		pipe(edge,edge+Y*.886+X*.41,.024,STEEL,6)
		if i%5==0:beam(edge,edge+Y*.91+X*.452,.043,.131,RUST)
	for j in 3:
		var pt:=Vector3(-11.658+.107*j,2.564+.24*j,0)
		pipe(pt-Z*1.062,pt+Z*1.062,.034,IRON)
	# Tall pump speed dial for the deck hand.
	var hub:=Vector3(-11.079,3.687,0.)
	pipe(hub,hub-X*.31,.443,IRON,24)
	pipe(hub-X*.29,hub-X*.374,.347,ASH_WHITE,28)
	pipe(hub-X*.38,hub-X*.393,.229,SEA,24)
	pipe(hub-X*.394-Y*.153-Z*.117,hub-X*.403+Y*.24+Z*.211,.041,RED)
	# A service platform and the gangway line to the two tank beds.
	var deck:=Vector3(-8.597,3.973,0.)
	box(deck,Vector3(2.962,.211,2.359),IRON)
	handrail(deck,2.802,1.116)
	var wheel_at:=deck-X*.426+Y*1.214
	pipe(deck-X*.426,wheel_at,.058,STEEL)
	valve(wheel_at,.413)
	Worker.fit(self,Vector3(-8.351,4.979726,.066),"deck",Color("9b4b33"),1.,
		[wheel_at+Vector3(.278,0.,-.305),wheel_at+Vector3(.337,0.,.239)],
		[Vector3(-8.409,4.14,-.14),Vector3(-8.284,4.14,.214)])
	# A forward coaming shields the gangway. The sight line from the
	# pump wheel clears the centre recess between the two cheek plates.
	for s:float in S:
		var side:=s*Z
		var lower_edge:=deck-X*1.392+side*1.111
		var lip:=lower_edge+Y*.94-X*.074
		var turn:=deck-X*1.387+side*.373
		p.quad(lower_edge,lip,turn+Y*.645-X*.06,turn,ENAMEL)
		beam(lip,turn+Y*.645-X*.06,.064,.065,STEEL)
		beam(lower_edge,lip,.071,.063,STEEL)
		beam(lip,lip+X*.68+Y*.043,.052,.062,STEEL)
		p.quad(lower_edge,lip,lip+X*.68+Y*.043,lower_edge+X*.667,ENAMEL)
		tally(lower_edge+Vector3(.346,.512,.023*s),.401,.382,s)
	ladder(Vector3(-7.12,.806,.418),3.321)
	powerpack(Vector3(-6.315,1.339,-.087),.794)
	# The two orange coupling yokes are the only break points.
	shells.append(Vector2i(cuts[-1],p.verts.size()))
	_heel(HITCH)
	cuts.append(p.verts.size())
	for k in 2:
		var x:=HITCH+PITCH*(.5+k)
		var middle:=Vector3(x,2.922,0.)
		chassis(x-3.178,x+3.198,1.061,2.32)
		for a:float in [-2.32,.77,REAR]:
			axle(x+a,.736,1.238,.648,IRON if k else RUST)
		var paint:=ASH_WHITE if not k else Color("935438")
		vessel(middle,6.44,1.374,paint,5)
		var top:=middle+Y*1.386
		handrail(top,5.6,.648)
		# Twin walkway boards span the round tank and reach the ladder.
		for side:float in S:
			var run:=top+Z*side*.563
			beam(run-X*2.86,run+X*3.391,.221,.061,ASH_WHITE)
			for xx:float in [-2.8,-1.004,1.026,2.817,3.198]:
				beam(run+X*xx,run+X*xx-Y*.329-Z*side*.084,.05,.06,IRON)
		box(top+X*3.135-Z*.297,Vector3(.63,.06,.751),ENAMEL)
		for s:float in S:
			var side:=Z*s
			for i in 2:
				var hatch:=top+X*(i-.5)*3.787
				if s>0:
					pipe(hatch+Y*.172,hatch+Y*.42,.076,IRON)
					valve(hatch+Y*.47,.231)
			var belt:=middle+Z*1.382*s
			# Water level sight pipe, graduation handed for the near side reader.
			var frame:=belt+X*.064
			box(frame,Vector3(.79,1.55,.148),ENAMEL)
			box(frame+side*.1,Vector3(.514,1.293,.114),INK)
			box(frame+side*.17-Y*.141,Vector3(.36,.945,.061),TEAL.lightened(.286))
			for j in 8:
				var row:=frame+Y*(j-3.5)*.18
				box(row+side*.207+X*.21,Vector3(.317 if j%3==0 else .166,.039,.037),IVORY)
			for xx:float in [-2.753,-1.224,1.313,2.682]:
				var near:=belt+X*xx
				beam(near-Y*.861-side*.22,near-Y*.977+side*.14,.096,.123,IRON)
			var ledge:=belt-Y*.973
			beam(ledge-X*3.156,ledge+X*3.156,.337,.117,IRON)
			var tank_mark:=belt-X*1.826
			box(tank_mark,Vector3(1.007,.891,.061),SEA if not k else ENAMEL)
			# One or two ivory rings identify the first and second tanks
			# on each independently pivoted running bed.
			if s>0:
				for i in range(k+1):
					var line:=middle+X*(1.033+i*.203)
					pipe(line-X*.048,line+X*.048,1.394,ASH_WHITE.lightened(.33),42)
			tally(tank_mark+side*.039,.719,.561,s)
			var feed:=ledge-X*2.25+Y*.433
			pipe(feed,feed+X*1.702,.088,SEA)
			pipe(feed+X*1.698,feed+X*1.875,.147,STEEL)
			hose([feed,feed-X*.863+Y*.123,feed-X*1.051+Y*.487,feed-X*1.08+Y*.487-side*.37],.088,IRON)
		ladder(Vector3(x+3.45,.49,-.516),3.829)
		return_line(middle+X*3.32+Z*.336,.74)
		reel(middle+X*1.954+Z*1.412,.58)
		shells.append(Vector2i(cuts[-1],p.verts.size()))
		var jaw:=Vector3(x-PITCH*.5,1.2,0.)
		for s:float in S:
			var anchor:=jaw+X*1.61+Z*s*.88
			beam(anchor,jaw+X*.138,.21,.162,RUST)
			box(anchor,Vector3(.48,.23,.19),IRON)
		pipe(jaw-Y*.084,jaw+Y*.084,.232,STEEL,18)
		if not k:_heel(HITCH+PITCH)
		cuts.append(p.verts.size())

# A true drawpin through a horizontal eye, with the fork above and below.
func _heel(at:float):
	var pin:=Vector3(at,1.2,0)
	for s:float in S:
		var clevis:=pin+Y*.16*s
		beam(pin-X*1.57+Z*.69*s,pin-X*.48,.218,.27,IRON)
		beam(clevis-X*.69,clevis,.419,.114,GOLD)
		pipe(clevis-Y*.059,clevis+Y*.059,.218,GOLD,18)
	pipe(pin-Y*.27,pin+Y*.32,.105,IRON,16)
	pipe(pin+Y*.24,pin+Y*.36,.151,IVORY,16)

func handrail(at:Vector3,length:float,width:float):
	for s:float in S:
		var line:=at+Z*width*s
		beam(line-X*length*.5,line+X*length*.5,.196,.077,STEEL)
		for i in 7:
			var post:=line+X*(i/6.-.5)*length
			pipe(post-Y*.269,post+Y*1.046,.031,IRON,8)
			pipe(post+Y*.906,post+Y*1.019,.046,GOLD,8)
		for h:float in [.529,1.023]:
			pipe(line+Y*h-X*length*.5,line+Y*h+X*length*.5,.032,STEEL,8)
