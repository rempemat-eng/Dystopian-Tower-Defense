extends "res://test/dry_road/shop.gd"
## Board 03. A breakdown lorry, with a retired quarry crane on the rear
## tandem. The rigger can see the landing from the near-side gallery.
const PK_OCHRE:=Color("c58b3f")
const PK_CAB:=Color("994a32")
const PK_FRAME:=Color("77432d")
const PK_EDGE:=Color("c88450")
const PK_LOOM:=Color("49312a")
const PK_WIRE:=Color("292323")
const PK_CLOTH:=Color("ae6030")

func build():
	_pk_chassis()
	_pk_bonnet()
	_pk_cab()
	_pk_upper()
	_pk_winch()
	_pk_derrick()

func _pk_face(a:Vector3,b:Vector3,c:Vector3,d:Vector3,n:Vector3,paint:Color):
	if (c-a).cross(b-a).dot(n)>0:p.quad(a,b,c,d,paint)
	else:p.quad(d,c,b,a,paint)

# The press-formed panels have turned shoulders. Cut separate stations so
# the bonnet narrows and the cab roof slopes in at both ends.
func _pk_form(stations:Array,paint:Color):
	var rings:=[]
	for row in stations:
		var section:=PackedVector3Array()
		var r:float=row[4]
		for q in 4:
			var start:=PI*.5*q
			var mid:=start+PI*.25
			var y:float=(row[2]-r) if sin(mid)>0 else (row[1]+r)
			var z:float=(row[3]-r)*signf(cos(mid))
			for k in 5:
				var a:=start+k*PI/8.
				section.append(Vector3(row[0],y+r*sin(a),z+r*cos(a)))
		rings.append(section)
	for j in range(1,rings.size()):
		var a:PackedVector3Array=rings[j-1]
		var b:PackedVector3Array=rings[j]
		for i in a.size():
			var h:=(i+1)%a.size()
			p.quad(a[h],b[h],b[i],a[i],paint)
	var front:PackedVector3Array=rings.front()
	var back:PackedVector3Array=rings.back()
	front.reverse()
	p.cap(front,paint)
	p.cap(back,paint)

func _pk_studs(a:Vector3,b:Vector3,count:int,n:Vector3,base:=STEEL,r:=.018):
	for i in count:
		var at:=a.lerp(b,(i+.5)/count)
		pipe(at-n*.004,at+n*.015,r,base,6)

func _pk_chain(a:Vector3,b:Vector3,drop:float,length:int,heavy:=false):
	var prev:=a
	var gauge:=.015 if heavy else .009
	for i in length:
		var u:=float(i+1)/length
		var at:=a.lerp(b,u)-Y*drop*(4.*u*(1.-u))
		var line:Vector3=(at-prev).normalized()
		var axis:=line.cross(Z).normalized() if i%2==0 else Z
		var out:Vector3=axis*gauge*1.85
		var st:=prev-line*gauge
		var en:=at+line*gauge
		var tone:Color=STEEL if (i%3==0 or heavy) else IRON
		for v:Vector3 in [out,-out]:
			pipe(st+v,en+v,gauge,tone,5)
		pipe(st-out,st+out,gauge,tone,5)
		pipe(en-out,en+out,gauge,tone,5)
		prev=at

func _pk_chassis():
	for x:float in [-3.24,1.58,3.52]:
		var front:=x<0.
		var radius:=.535 if front else .91
		var axle:=Vector3(x,radius,0)
		pipe(axle-Z,axle+Z,.128,INK)
		pipe(axle-Z*.24,axle+Z*.24,.24,IRON)
		for side:float in S:
			var v:Vector3=Z*side
			var hub:=axle+v*.58
			beam(hub-X*.8+Y*.17,hub,.17,.08,IRON)
			beam(hub,hub+X*.8+Y*.17,.17,.08,IRON)
			box(hub,Vector3(.28,.34,.2),PK_LOOM)
			if front:
				wheel(axle+v*1.06,radius,.335,side,PK_OCHRE,false)
				pipe(hub+X*.12,hub+X*.34+Y*.52,.055,PK_FRAME)
			else:
				wheel(axle+v*.87,radius*.986,.399,side,IRON)
				wheel(axle+v*1.301,radius,.427,side,PK_CAB if x<2. else PK_OCHRE)
	for side:float in S:
		var v:Vector3=Z*side
		for h:float in [.72,.98]:
			box(Vector3(-.06,h,.59*side),Vector3(8.31,.073,.19),PK_FRAME)
		box(Vector3(-.056,.85,.59*side),Vector3(8.29,.255,.115),PK_LOOM)
		_pk_studs(Vector3(-4.,.86,.65*side),Vector3(4.,.86,.65*side),22,v)
		box(Vector3(-1.32,.899,side*.976),Vector3(2.11,.116,.464),IRON)
		beam(Vector3(-.59,.978,.69*side),Vector3(-.35,.342,1.44*side),.169,.121,PK_FRAME)
		box(Vector3(-.35,.326,1.44*side),Vector3(.233,.101,.174),STEEL)
		box(Vector3(2.02,1.903,1.14*side),Vector3(4.81,.089,.717),PK_FRAME)
		box(Vector3(2.81,1.971,1.39*side),Vector3(3.24,.055,.141),PK_EDGE)
		for h:float in [.07,.169]:
			pipe(Vector3(1.12,1.94+h,1.41*side),Vector3(4.11,1.94+h,1.41*side),.02,IRON)
		for x:float in [1.12,1.43,2.76,4.11]:
			pipe(Vector3(x,1.94,1.41*side),Vector3(x,2.153,1.41*side),.018,IRON)
		_pk_chain(Vector3(.12,1.11,side*1.16),Vector3(.864,1.811,side*1.24),.59,19,true)
	box(Vector3(2.28,1.365,0),Vector3(4.26,.623,1.29),IRON)
	box(Vector3(2.28,1.777,0),Vector3(4.23,.151,1.78),PK_FRAME)
	box(Vector3(4.244,1.041,0),Vector3(.246,.319,2.13),IRON)
	for i in 6:
		box(Vector3(1.32+i*.47,1.883,0),Vector3(.454,.076,1.77),PK_LOOM.lightened(.024*(i%3)))

func _pk_bonnet():
	_pk_form([[-4.12,1.01,2.049,.583,.139],[-4.,.94,2.16,.631,.154],
		[-3.72,.94,2.186,.664,.182],[-2.48,.94,2.212,.795,.204]],PK_OCHRE)
	_pk_form([[-4.15,1.082,2.036,.528,.111],[-4.109,1.038,2.048,.555,.124]],STEEL)
	_pk_form([[-4.168,1.128,1.982,.483,.079],[-4.14,1.079,2.006,.489,.094]],INK)
	for k in 17:
		var z:float=(k-8)*.054
		var margin:=maxf(0.,absf(z)-.39)
		pipe(Vector3(-4.177,1.141+margin,z),Vector3(-4.177,1.974-margin,z),.013,PK_EDGE,6)
	for h:float in [1.193,1.396,1.622,1.851]:
		box(Vector3(-4.169,h,0),Vector3(.014,.016,.916),IRON,.003)
	beam(Vector3(-4.,2.156,0),Vector3(-2.48,2.227,0),.027,.02,STEEL)
	box(Vector3(-4.368,.834,0),Vector3(.196,.22,2.155),PK_FRAME)
	box(Vector3(-4.401,.953,0),Vector3(.178,.036,2.24),PK_EDGE)
	_pk_studs(Vector3(-4.466,.854,-.97),Vector3(-4.466,.854,.97),12,-X)
	for side:float in S:
		var v:Vector3=side*Z
		var brow:=[]
		var rim:=[]
		for point:Vector3 in [Vector3(-4.086,.98,.675),Vector3(-4.018,1.25,.72),
			Vector3(-3.934,1.424,.73),Vector3(-3.821,1.525,.756),Vector3(-3.601,1.559,.763),
			Vector3(-3.158,1.561,.83),Vector3(-2.98,1.491,.851),Vector3(-2.817,1.34,.907),
			Vector3(-2.597,1.09,.963),Vector3(-2.42,1.017,.994)]:
			var q:=Vector3(point.x,point.y,point.z*side)
			brow.append(q)
			rim.append(q+v*.513)
		for j in range(1,brow.size()):
			_pk_face(brow[j-1],brow[j],rim[j],rim[j-1],Y,PK_CAB)
			_pk_face(rim[j-1]-Y*.072,rim[j-1],rim[j],rim[j]-Y*.072,v,PK_FRAME)
			pipe(rim[j-1],rim[j],.018,PK_EDGE,6)
		var head:=Vector3(-3.987,1.664,.944*side)
		box(head+X*.078-Y*.087,Vector3(.101,.128,.241),IRON)
		lamp(head,.129)
		pipe(head-X*.094-Y*.119,head-X*.094+Y*.119,.011,IRON,5)
		var side_at:=Vector3(-3.215,1.789,.738*side)
		beam(side_at-X*.586-v*.067,side_at+X*.61+v*.069,.079,.34,PK_LOOM)
		for j in 12:
			var mid:=side_at+Vector3((j-5.5)*.085,0,(.047+j*.01-.053)*side)
			beam(mid-Y*.113-X*.033,mid+Y*.129+X*.033,.041,.028,PK_EDGE)
		var end:=Vector3(-4.43,1.242,1.017*side)
		beam(end,end+X*1.061+Y*.318,.062,.063,IRON)
		var pin:=end-X*.36-Y*.892
		beam(pin,end,.083,.11,STEEL)
		beam(end-X*.012-Y*.397,pin+Y*.107,.127,.087,PK_FRAME)
		pipe(end-v*.08,end+v*.112,.105,PK_LOOM)
		pipe(end+v*.114,end+v*.134,.052,STEEL)
		beam(pin+X*.074+Y*.203,Vector3(-4.12,.709,side*.876),.079,.087,IRON)
		box(end,Vector3(.156,.084,.124),PK_FRAME)
		_pk_studs(end-X*.076,end+X*.076,1,v)
	pipe(Vector3(-4.45,1.224,-1.065),Vector3(-4.45,1.224,1.065),.038,STEEL)
	_pk_chain(Vector3(-4.49,.814,-.53),Vector3(-4.49,.814,.32),.216,11)

# A low cab sits below the old crane box. The front glazing and door
# windows have real openings, with all three workers in the mesh.
func _pk_cab():
	_pk_form([[-2.59,1.07,2.15,.905,.069],[-2.48,1.023,2.18,.965,.086],[-1.24,1.019,2.173,.99,.086],
		[-1.158,1.093,2.125,.934,.067]],PK_OCHRE)
	_pk_form([[-2.52,2.638,2.724,.896,.032],[-2.41,2.643,2.81,.994,.074],
		[-1.239,2.643,2.789,.997,.067],[-1.115,2.64,2.721,.927,.029]],PK_CAB)
	box(Vector3(-1.231,2.34,0),Vector3(.137,.715,1.876),PK_CAB)
	box(Vector3(-1.939,2.182,0),Vector3(1.087,.025,1.808),INK)
	box(Vector3(-2.154,2.227,-.371),Vector3(.619,.094,1.01),PK_LOOM)
	pipe(Vector3(-2.26,2.219,.487),Vector3(-2.096,2.345,.487),.027,IRON)
	for i in 12:
		var a:=TAU*i/12.
		var b:=TAU*(i+1)/12.
		var origin:=Vector3(-2.096,2.345,.487)
		var dir:=Vector3(-.052,.113,0)
		pipe(origin+dir*cos(a)+Z*.131*sin(a),origin+dir*cos(b)+Z*.131*sin(b),.013,TYRE,7)
	hand(Vector3(-1.647,1.834,.593),true,Color("7b5941"),.835)
	box(Vector3(-1.453,2.195,.583),Vector3(.101,.637,.461),TYRE)
	for side:float in S:
		var v:Vector3=Z*side
		var toe:=Vector3(-2.53,2.02,.941*side)
		var top:=Vector3(-2.349,2.712,.923*side)
		beam(toe,top,.088,.104,PK_CAB)
		pipe(toe-X*.035,top-X*.035,.023,PK_EDGE)
		beam(Vector3(-1.334,2.111,.939*side),Vector3(-1.334,2.7,.939*side),.175,.157,PK_CAB)
		box(Vector3(-1.921,1.593,side*.992),Vector3(1.106,1.011,.064),PK_FRAME)
		box(Vector3(-1.923,1.621,side*1.029),Vector3(1.037,.97,.026),PK_CAB,.008)
		box(Vector3(-1.951,2.137,side*.997),Vector3(1.128,.066,.107),STEEL)
		_pk_studs(Vector3(-2.43,1.197,1.044*side),Vector3(-1.42,1.197,1.044*side),6,v)
		_pk_studs(Vector3(-1.46,1.264,1.044*side),Vector3(-1.46,1.953,1.044*side),3,v)
		tally(Vector3(-1.973,1.62,1.046*side),.711,.55,side)
		box(Vector3(-1.556,1.984,1.068*side),Vector3(.159,.034,.034),IRON)
		for h:float in [1.304,1.844]:
			box(Vector3(-2.446,h,1.064*side),Vector3(.197,.077,.041),PK_OCHRE)
			pipe(Vector3(-2.455,h-.056,1.092*side),Vector3(-2.455,h+.056,1.092*side),.018,IRON)
		pipe(toe+Y*.237,toe+Y*.311+v*.339,.014,IRON)
		pipe(toe+Y*.09,toe+Y*.311+v*.339,.014,IRON)
		box(toe+Y*.365+v*.339,Vector3(.045,.201,.132),STEEL)
		var floor_at:=Vector3(-2.076,.901,side*1.296)
		hose([floor_at,floor_at-Y*.271,floor_at-Y*.322+X*.06,floor_at-Y*.314+X*.646,floor_at-Y*.249+X*.695,floor_at+X*.695],.023,STEEL)
		box(floor_at-Y*.312+X*.347-v*.056,Vector3(.636,.034,.165),PK_FRAME)
	beam(Vector3(-2.606,2.071,0),Vector3(-2.416,2.723,0),.063,.058,IRON)

func _pk_upper():
	_pk_form([[-2.681,2.837,3.048,.886,.072],[-2.512,2.742,3.144,1.014,.07],[-.696,2.734,3.135,1.014,.051]],PK_OCHRE)
	box(Vector3(-1.042,3.374,0),Vector3(.668,.62,2.03),PK_OCHRE)
	box(Vector3(-1.12,3.46,0),Vector3(.498,.717,1.915),INK)
	box(Vector3(-2.144,3.133,0),Vector3(.91,.034,1.915),INK)
	for side:float in S:
		var v:Vector3=Z*side
		var a:=Vector3(-2.49,3.059,side*.981)
		var b:=Vector3(-2.302,3.663,side*.924)
		beam(a,b,.134,.114,PK_OCHRE)
		pipe(a+v*.051,b+v*.051,.022,PK_EDGE)
		box(Vector3(-1.648,3.317,.987*side),Vector3(.089,.496,.065),IRON)
		_pk_studs(Vector3(-2.528,3.047,1.014*side),Vector3(-.751,3.047,1.014*side),9,v)
		_pk_studs(Vector3(-1.215,3.485,1.018*side),Vector3(-.754,3.485,1.018*side),3,v)
		box(Vector3(-1.036,3.26,1.026*side),Vector3(.214,.16,.029),PK_FRAME)
		lamp(Vector3(-2.68,2.975,.772*side),.083)
		beam(Vector3(-1.094,2.788,.933*side),Vector3(-.659,.952,.833*side),.133,.146,PK_FRAME)
	_pk_form([[-2.618,3.447,3.578,.93,.034],[-2.515,3.487,3.791,1.035,.057],[-1.972,3.612,3.838,1.023,.067],[-.61,3.619,3.811,1.017,.056]],PK_OCHRE)
	beam(Vector3(-2.54,3.082,0),Vector3(-2.409,3.555,0),.067,.083,IRON)
	_pk_studs(Vector3(-2.633,3.55,-.884),Vector3(-2.633,3.55,.884),11,-X)
	box(Vector3(-1.624,3.853,0),Vector3(1.9,.099,2.197),PK_LOOM)
	for j in 9:
		box(Vector3(-2.454+j*.207,3.91,.001),Vector3(.195,.056,2.058),[PK_FRAME,IRON,PK_LOOM][j%3])
	for x:float in [-2.52,-.697]:
		for z:float in [-1.049,0.,1.049]:
			pipe(Vector3(x,3.863,z),Vector3(x,4.299,z),.023,IRON)
		pipe(Vector3(x,4.291,-1.069),Vector3(x,4.291,1.069),.026,PK_FRAME)
	for side:float in S:
		pipe(Vector3(-2.534,4.291,side*1.05),Vector3(-.696,4.291,side*1.05),.023,IRON)
		pipe(Vector3(-1.808,3.888,side*1.05),Vector3(-1.808,4.291,side*1.05),.019,IRON)
	_pk_spotter(Vector3(-2.045,4.737,-.333))
	box(Vector3(-1.109,4.075,.661),Vector3(.609,.256,.489),PK_FRAME)
	box(Vector3(-1.109,4.207,.661),Vector3(.641,.073,.526),STEEL)
	_pk_tarp()

func _pk_spotter(hip:Vector3):
	var coat:=Color("926034")
	var head:=hip+Y*.677-X*.147
	pipe(hip,hip+Y*.482-X*.078,.139,coat,12,.171)
	_round(hip+Y*.442-X*.078,Vector3(.137,.133,.211),coat)
	pipe(hip,hip+Y*.047,.157,IRON)
	_round(head,Vector3(.106,.137,.098),Color("a76c45"))
	_round(head+Y*.052,Vector3(.121,.111,.109),PK_FRAME)
	pipe(head+Y*.058,head+Y*.089,.119,PK_LOOM)
	pipe(head-Y*.112,head-Y*.024,.119,IRON)
	for side:float in S:
		var v:Vector3=Z*side
		var foot:=hip-Y*.739+v*.169-X*(.081+side*.096)
		var knee:=foot+Y*.36-X*.084
		pipe(hip+v*.087,knee,.093,IRON,10,.076)
		pipe(knee,foot,.076,IRON.darkened(.14),10,.058)
		pipe(foot,foot+Y*.174,.066,TYRE)
		box(foot-X*.047,Vector3(.209,.113,.128),TYRE,.033)
		var lens:=head-X*.188+v*.061
		pipe(lens+X*.101,lens-X*.104,.041,PK_LOOM,12,.062)
		pipe(lens-X*.105,lens-X*.127,.052,GLASS)
		var elbow:=hip-X*.361+v*.24+Y*.331
		var glove:=lens+v*.076-Y*.047
		pipe(hip-X*.094+v*.166+Y*.459,elbow,.073,coat,10,.061)
		pipe(elbow,glove,.054,Color("926443"),9,.043)
		_round(glove,Vector3(.067,.082,.049),IRON)
		pipe(glove,lens,.034,IRON,6)
	box(hip+Y*.272+X*.08,Vector3(.127,.23,.233),PK_LOOM)
	pipe(hip+Y*.319+X*.114+Z*.059,hip+Y*.602+X*.176+Z*.068,.008,INK,6)

func _pk_sail(u:float,v:float)->Vector3:
	var sag:=sin(PI*v)
	return Vector3(-1.429+u*1.554+v*.123,5.471-.174*u-.156*sag-.027*sin(v*PI*5+u)-.037*sin(u*PI),-1.149+v*2.196)
func _pk_tarp():
	for i in 2:
		for j in 2:
			var at:=_pk_sail(float(i),float(j))
			var foot:=Vector3(-1.31+i*.691,3.898,at.z*.911)
			pipe(foot,at+Y*.055,.027,IRON)
			pipe(at,at+Y*.054,.047,STEEL)
			pipe(foot+Y*.128,at*.68+foot*.32,.043,PK_FRAME)
		pipe(_pk_sail(0.,float(i)),_pk_sail(1.,float(i)),.021,PK_LOOM)
	for k in 16:
		var v:=k/16.
		var w:=(k+1)/16.
		_pk_face(_pk_sail(0.,v),_pk_sail(1.,v),_pk_sail(1.,w),_pk_sail(0.,w),Y,PK_CLOTH.darkened(.04*(k%3)))
		if k in [0,4,9,14]:
			pipe(_pk_sail(0.,v),_pk_sail(1.,v),.01,PK_EDGE,6)
		if k!=6 and k!=13:
			var d:=.1+.115*sin(13.*k+.41)
			var a:=_pk_sail(1.,v)
			var b:=_pk_sail(1.,w)
			_pk_face(a,a+X*(.17+d)-Y*.124,b+X*(.19-d)-Y*.07,b,Y,PK_CLOTH)
	for k in 10:
		var a:=_pk_sail(k*.1,1.)
		var b:=_pk_sail(k*.1+.1,1.)
		var loose:float=[.047,.052,.051,.056,.082,.143,.16,.052,.029,.038,.04][k]
		var next:float=[.052,.051,.056,.082,.143,.16,.052,.029,.038,.04][k]
		_pk_face(a,b,b+X*.014-Y*next+Z*.033,a+X*.012-Y*loose+Z*.033,Z,PK_CLOTH.darkened(.12))
		if k in [5,7]:
			pipe(a,a+X*.039-Y*.23,.006,PK_EDGE,5)

func _pk_winch():
	# Access to the crane deck is from the off-side only. The other
	# gallery has the lowering levers, a brake wheel and the lookout.
	box(Vector3(-.133,1.182,0),Vector3(1.481,.34,1.901),PK_LOOM)
	box(Vector3(-.25,1.408,0),Vector3(1.409,.134,2.781),PK_FRAME)
	for side:float in S:
		var v:Vector3=Z*side
		for x:float in [-.911,-.292,.418]:
			pipe(Vector3(x,1.441,1.36*side),Vector3(x,2.235,1.36*side),.026,IRON)
		for h:float in [1.816,2.222]:
			pipe(Vector3(-.952,h,1.36*side),Vector3(.45,h,1.36*side),.027,STEEL)
			pipe(Vector3(.418,h,.775*side),Vector3(.418,h,1.395*side),.024,IRON)
		_pk_studs(Vector3(-.94,1.412,side*1.396),Vector3(.48,1.412,side*1.396),9,v)
		var at:=Vector3(-.28,2.588,side*.613)
		beam(at+X*.95-Y*1.135,at,.194,.198,IRON)
		beam(at-X*.41-Y*1.123,at,.165,.17,PK_FRAME)
		pipe(at-v*.052,at+v*.081,.191,PK_FRAME)
		pipe(at+v*.061,at+v*.125,.079,STEEL)
	pipe(Vector3(-.28,2.588,-.61),Vector3(-.28,2.588,.61),.25,IRON,24)
	for i in 18:
		var z:=-.45+i*.05
		pipe(Vector3(-.28,2.588,z),Vector3(-.28,2.588,z+.034),.286,PK_WIRE,20)
	for z:float in [-1.32,-.894]:
		pipe(Vector3(-.8,.82,z),Vector3(-.8,4.14,z),.025,IRON)
	for i in 11:
		pipe(Vector3(-.81,.931+i*.294,-1.32),Vector3(-.81,.931+i*.294,-.894),.025,STEEL)
	hand(Vector3(-.141,2.221,1.03),false,Color("815a36"),.838)
	box(Vector3(-.718,1.783,1.06),Vector3(.157,.58,.541),IRON)
	for i in 3:
		var ball:=Vector3(-.56+i*.031,2.511, .881+i*.157)
		pipe(Vector3(-.69,2.,ball.z),ball,.019,STEEL)
		pipe(ball,ball+Y*.064,.032,PK_CAB)
	box(Vector3(3.864,2.149,-.824),Vector3(.68,.44,.73),PK_FRAME)
	box(Vector3(3.864,2.386,-.824),Vector3(.714,.058,.767),PK_OCHRE)
	box(Vector3(3.859,2.241,-.443),Vector3(.114,.144,.048),STEEL)

	# Spare line paid off at the back. The rigger can get to its handle
	# from the step without going between the lifting beam and the truck.
	var reel:=Vector3(3.593,2.357,.812)
	for side:float in S:
		var pin:=reel+Z*.343*side
		pipe(pin-Z*.026,pin+Z*.026,.341,PK_OCHRE if side<0 else PK_FRAME,28)
		pipe(pin+Z*.026,pin+Z*.042,.258,IRON,24)
		for span:float in S:
			beam(pin+Z*side*.067,pin+X*.289*span+Z*side*.067-Y*.433,.063,.067,STEEL)
		pipe(pin,pin+Z*side*.126,.075,STEEL)
	pipe(reel-Z*.321,reel+Z*.321,.207,PK_WIRE,24)
	for i in 12:
		var line:=reel+Z*(i*.052-.311)
		pipe(line,line+Z*.04,.252,IRON if i%4 else PK_LOOM,24)
	_pk_chain(Vector3(3.184,2.119,1.41),Vector3(4.095,2.119,1.41),.223,13)
	box(Vector3(2.182,1.986,1.047),Vector3(1.333,.073,.246),STEEL)
	box(Vector3(2.021,2.058,1.077),Vector3(1.559,.071,.181),PK_LOOM)
	for x:float in [1.681,2.392]:
		hose([Vector3(x,1.95,.899),Vector3(x,2.102,.942),Vector3(x,2.106,1.175),Vector3(x,1.946,1.204)],.019,PK_FRAME)

func _pk_derrick():
	var crown:=Vector3(5.283,4.707,0)
	var base:=Vector3(.273,2.777,0)
	var heel:=Vector3(.758,1.76,0)
	for side:float in S:
		var v:Vector3=Z*side
		var root:=base+v*.611
		var foot:=heel+v*.614
		var tip:=crown+v*.162
		var lower:=tip-Y*.172
		beam(root,tip,.103,.117,PK_FRAME)
		beam(root+Y*.064,tip+Y*.066,.163,.027,PK_EDGE)
		beam(foot,lower,.148,.137,PK_FRAME)
		beam(foot-Y*.073,lower-Y*.073,.199,.036,STEEL)
		beam(foot,root,.163,.156,PK_LOOM)
		beam(root-X*.585-Y*.189,root,.107,.113,PK_FRAME)
		pipe(foot-v*.177,foot+v*.101,.166,IRON)
		pipe(foot+v*.103,foot+v*.126,.095,STEEL)
		for j in 6:
			var t:=j/6.
			var bot:=foot.lerp(lower,t)
			var high:=root.lerp(tip,t)
			var next:=root.lerp(tip,t+1./6.)
			beam(bot,high,.079,.085,IRON)
			beam(bot,next,.077,.084,PK_EDGE if j==2 else PK_FRAME)
			for n:Vector3 in [high,bot]:
				pipe(n+v*.037,n+v*.081,.061,STEEL,8)
				pipe(n+v*.081,n+v*.094,.026,PK_LOOM,6)
			if side>0:
				var far:=base.lerp(crown,t)-v*lerpf(.611,.162,t)
				beam(far,high,.079,.084,IRON)
				beam(far,next,.057,.053,PK_EDGE)
			if j in [0,3,5]:
				pipe(high,high+Y*.167,.02,STEEL)
		# Hoist and return line. The second line hangs slack with its
		# own short bow between the forward bridle and the sheave.
		var reel:=Vector3(-.277,2.87,.366*side)
		pipe(reel,tip+Y*.182-v*.091,.024,PK_WIRE)
		pipe(reel+Y*.022,tip+Y*.205-v*.107,.009,STEEL)
		pipe(tip-v*.043,tip+v*.071,.157,PK_FRAME,20)
		pipe(tip+v*.061,tip+v*.098,.066,STEEL,12)
		_pk_chain(foot.lerp(lower,.646),crown+X*.019+v*.045,.858,28)
	var block:=crown+X*.16-Y*1.623
	pipe(crown-Z*.127,crown+Z*.127,.183,IRON,24)
	var tackle:=p.verts.size()
	for side:float in S:
		var v:Vector3=Z*side
		_pk_chain(crown+X*.178+v*.061,block+v*.099,.013,16,true)
		pipe(block+v*.047,block+v*.135,.193,PK_OCHRE)
		pipe(block+v*.131,block+v*.159,.079,STEEL)
		box(block+v*.077-Y*.116,Vector3(.211,.231,.067),PK_OCHRE)
		pipe(block+v*.153,block+v*.179,.046,BRIGHT,6)
		# Black identification slash on the travelling block, away from the sheave.
		beam(block+v*.116-Y*.139-X*.101,block+v*.116-Y*.211+X*.083,.019,.047,IRON)
	pipe(block,block-Y*.239,.069,STEEL)
	pipe(block-Y*.169,block-Y*.237,.094,PK_FRAME)
	var hook:=block-Y*.2
	var prev:=hook
	for k in 17:
		var angle:=PI*(.083+k*.081)
		var q:=hook+Vector3(.082-.199*cos(angle),-.273+.206*cos(angle+1.565),0)
		pipe(prev,q,.095-maxf(0.,(k-10)*.011),BRIGHT,11)
		prev=q
	joint(tackle,"hook",crown+X*.178)
