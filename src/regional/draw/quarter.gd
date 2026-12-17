extends RefCounted
## The pharmacy quarter. Two former market sheds, a bonded store serving
## the rail spur, the boiler house, one glass market and the old ward.
## All fixtures mount inside the surveyed walls, clear of road and posts.
const B=preload("res://src/fieldworks.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const LEAD=Color("565257")
const TAR=Color("353336")
const RUST=Color("714529")
const PENNY=Color("946344")
const CAST=Color("4f5653")
const CERAMIC=Color("c1b395")
const SLATE=Color("40514f")
const TILE=Color("815036")
const GLASS=Color("6d8582")
const COPPER=Color("49736e")
const CEMENT=Color("8b8173")

static func _vent(b:B,p:Vector3,width:float,depth:float):
	b.block(p+Y*.117,Vector3(width,.273,depth),.059,LEAD)
	b.block(p+Y*.267,Vector3(width+.053,.082,depth+.054),.036,CEMENT)
	b.block(p+Y*.312,Vector3(width-.127,.023,depth-.124),.018,TAR)
	var louvres:=ceili((width-.2)/.137)
	for j in louvres:
		var slat:=p+Y*.356+X*((j-(louvres-1)*.5)*(width-.197)/louvres)
		b.beam(slat-Z*(depth*.5-.043),slat+Z*(depth*.5-.043),.067,.066,CAST if j%3 else PENNY)
	for side:float in [-1.,1.]:
		var end:=p+Z*(depth*.5+.003)*side+Y*.138
		for n in 2:b.beam(end-X*(width*.5-.114)+Y*.057*n,end+X*(width*.5-.114)+Y*.057*n,.018,.016,TAR)

static func _stack(b:B,p:Vector3,ht:float,hue:Color):
	# A cracked unglazed flue, strapped and flanged above the coping.
	b.block(p+Y*.165,Vector3(.711,.364,.671),.032,LEAD)
	b.block(p+Y*.178,Vector3(.546,.489,.509),.022,TILE)
	var top:=p+Y*ht
	b.pipe(p+Y*.382,top,.256,hue,14,.192)
	for n in 4:
		var f:=n/3.
		var q:Vector3=p+Y*lerpf(.443,ht-.079,f)
		var r:=lerpf(.272,.215,f)
		b.pipe(q,q+Y*.076,r,LEAD if n%2==0 else RUST,13)
	b.pipe(top,top+Y*.013,.169,TAR,16)
	for side:float in [-1.,1.]:
		var start:=p+Z*.28*side+Y*.316
		b.beam(start,start+Y*.07,.14,.128,CAST)
		b.pipe(start+Y*.07,top+Z*.194*side-Y*.53,.018,PENNY,7)

static func _rooflight(b:B,p:Vector3,span:float,deep:float,broken:bool):
	var count:=maxi(2,roundi(span/.439))
	var first:=p-X*span*.5
	var dx:=X*span/count
	var raised:=Y*(.25+deep*.127)
	b.block(p+Y*.072,Vector3(span+.14,.179,deep*2.+.124),.026,TAR)
	for side:float in [-1.,1.]:
		var fall:=Z*deep*side+Y*.136-raised
		for i in count+1:
			var joint:=first+dx*i+raised
			b.beam(joint,joint+fall,.047,.062,COPPER.darkened(.23))
			if i==count:break
			var glass:=GLASS.darkened(.067*(i%4)+.13 if side<0. else .046*(i%4))
			if broken and ((i==2 and side>0.) or i==count-4):
				b.triangle(joint,joint+dx,joint+dx*.26+fall*.37,glass)
				b.triangle(joint+fall,joint+fall+dx,joint+dx*.81+fall*.65,glass.darkened(.13))
			else:
				b.quad(joint,joint+dx,joint+dx+fall,joint+fall,glass)
				b.triangle(joint+Y*.008+dx*.073,joint+Y*.008+dx*.37,joint+Y*.008+fall*.422+dx*.087,glass.lightened(.099))
		b.beam(first+raised+fall,first+raised+fall+X*span,.084,.079,COPPER)
		b.beam(first+raised+fall*.53,first+raised+fall*.53+X*span,.03,.037,CAST)
	b.beam(first+raised,first+raised+X*span,.079,.067,LEAD)
	for edge:Vector3 in [first,first+X*span]:
		b.triangle(edge+raised,edge+Z*deep+Y*.136,edge-Z*deep+Y*.136,SLATE)

static func _conduit(b:B,a:Vector3,c:Vector3):
	b.pipe(a,c,.082,CAST,12)
	for end in [a,c]:b.pipe(end-Y*.013,end+Y*.013,.094,CAST,12)
	for i in 4:
		var q:=a.lerp(c,(i+.5)/4.)
		b.pipe(q,q+a.direction_to(c)*.048,.091,PENNY,12)

static func roof(b:B,kind:int,p:Vector3):
	match kind:
		2: # Baths. Sunlit upper hall and small chimney lean on opposite walls.
			_rooflight(b,p-X*.622-Z*.733,2.619,.827,false)
			_stack(b,p-X*1.622+Z*1.174,1.273,PENNY)
			_vent(b,p-X*.106+Z*1.39,1.574,.677)
		3: # Refrigeration lines rise from the loading bay.
			for sx:float in [-1.,1.]:
				_vent(b,p+X*.758*sx-Z*.594,1.211,1.047)
				var q:=p+X*.758*sx+Y*.159
				_conduit(b,q-Z*.075,q+Z*.866)
				_conduit(b,q+Z*.866,q+X*.754*sx+Z*.866)
				_conduit(b,q+X*.754*sx+Z*.866,q+X*.754*sx+Z*.866-Y*.162)
		4:
			_stack(b,p-Z*.576,1.943,RUST)
			_stack(b,p+Z*.43,1.339,CAST)
		5: # Long window under the ridge. Two several-pane sections have fallen in.
			_rooflight(b,p-X*.673,6.449,.831,true)
			_vent(b,p+X*3.286,.832,1.688)
			_vent(b,p-X*4.62,.548,1.212)
		6: # Two window rows over the ward and an old steriliser chimney.
			for sg:float in [-1.,1.]:
				_rooflight(b,p-X*.587+Z*.893*sg,2.748,.644,sg<0.)
			_stack(b,p-X*2.581+Z*.723,1.557,CEMENT)
			_vent(b,p-X*2.558-Z*.796,.7,1.13)
		8: # Bakery with a narrow raised tank.
			_stack(b,p+Z*1.954,1.416,TILE)
			_rooflight(b,p-Z*.052,.991,1.046,true)
			_vent(b,p-Z*2.085,.843,.689)

static func front(b:B,k:int,p:Vector3,width:float,h:float):
	# A second, much smaller clerestory above the shutters. Some have been
	# boarded across. Each old stall has its own depth and width.
	if h<1.7:return
	var count:=maxi(2,int(width*1.44))
	var span:=width/count
	for i in count:
		var centre:=p+X*span*(i+.5-count*.5)+Y*(h-.391)
		b.box(centre,Vector3(span-.125,.321,.053),CAST)
		var q:=centre+Z*.036
		b.box(q,Vector3(span-.181,.237,.031),GLASS.darkened(.41 if i%3 else .23))
		for s:float in [-1.,1.]:
			b.beam(q-Y*.116+Z*.026+X*span*.214*s,q+Y*.124+Z*.026+X*span*.214*s,.032,.025,LEAD)
		b.beam(q-X*(span*.5-.094)-Y*.124,q+X*(span*.5-.094)-Y*.124,.144,.043,CEMENT)
		if (i*3+k)%7==0:
			b.beam(q-X*(span*.5-.088)+Z*.053-Y*.097,q+X*(span*.5-.088)+Z*.053+Y*.107,.042,.076,PENNY)

static func railcar(b:B,sleeper:Vector3):
	# Last refrigerated parcel wagon. Rear platform and buffers face the
	# buffers. Bogie treads lie on the two railheads.
	var c:=sleeper+Y*.145
	for end:float in [-1.,1.]:
		var pivot:=c+Z*end*1.197
		for dz:float in [-.229,.229]:
			var ax:=pivot+Z*dz+Y*.181
			b.pipe(ax-X*.42,ax+X*.42,.07,TAR,10)
			for side:float in [-1.,1.]:
				b.pipe(ax+X*.306*side,ax+X*.411*side,.182,TAR,12)
				b.pipe(ax+X*.411*side,ax+X*.431*side,.111,CAST,10)
		b.block(pivot+Y*.296,Vector3(.984,.136,.78),.045,TAR)
		var face:=c+Z*end*1.827
		b.beam(face-X*.514+Y*.417,face+X*.514+Y*.417,.126,.174,PENNY)
		for side:float in [-1.,1.]:
			var buf:=face+X*.334*side+Y*.428
			b.pipe(buf,buf+Z*.139*end,.059,CAST)
			b.pipe(buf+Z*.139*end,buf+Z*.177*end,.115,TAR,11)
	b.block(c+Y*.42,Vector3(1.135,.201,3.59),.081,CAST)
	b.block(c+Y*.914,Vector3(1.02,.83,3.417),.022,GLASS.darkened(.202))
	for s:float in [-1.,1.]:
		var wall:=c+X*.509*s
		for j in range(-5,6):
			var spar:=wall+Z*(.313*j)
			b.beam(spar+Y*.53,spar+Y*1.295,.04,.043,SLATE)
		b.block(wall+X*.046*s+Y*.913,Vector3(.09,.684,.893),.031,CEMENT)
		for h:float in [.537,1.272]:
			b.beam(wall+X*.081*s+Y*h-Z*.564,wall+X*.081*s+Y*h+Z*.564,.075,.093,TAR)
		var a:=c+Z*1.723*s
		for j in 7:b.beam(a+X*(j-3)*.119+Y*.53,a+X*(j-3)*.119+Y*1.255,.096,.04,TILE.darkened(.1*(j%2)))
	b.block(c+Y*1.351,Vector3(1.162,.135,3.474),.042,CERAMIC)
	for j in 9:b.beam(c+Y*1.429+Z*.396*(j-4)-X*.567,c+Y*1.429+Z*.396*(j-4)+X*.567,.035,.041,CEMENT)
	_vent(b,c+Y*1.418+Z*1.014,.752,.627)

static func arcade(b:B,c:Vector3):
	# Half a vaulted iron-and-glass market aisle. At the fracture line
	# the surviving arch still braces against the two lintels.
	var start:=c-Z*1.884+Y*2.348
	for row in 4:
		var q:=start+Z*.451*row
		var r:=q+Z*.451
		for n in 8:
			var t:=PI*n/8.
			var a:=X*cos(t)*.962+Y*sin(t)*.499
			var k:=X*cos(t+PI/8.)*.962+Y*sin(t+PI/8.)*.499
			b.beam(q+a,q+k,.047,.057,CAST)
			if row==3:continue
			b.beam(q+a,r+a,.028,.035,RUST)
			if n==7:b.beam(q+k,r+k,.028,.035,RUST)
			var state:=(n+row*11)%7
			if state==6 or (row>1 and n>2 and n<6):continue
			var pane:=GLASS.darkened(.027*state)
			if state==2 or (row==2 and n%2):
				b.triangle(q+a,q+k,q.lerp(r,.47)+a.lerp(k,.68),pane)
			else:b.quad(q+a,q+k,r+k,r+a,pane)
	# One folded canopy section still touches the broken front supports.
	for s:float in [-1.,1.]:
		var base:=c+X*s*.973+Z*1.77+Y*(1.52+s*.23)
		var low:=c+X*s*.425+Z*1.413+Y*.176
		b.beam(base,low,.067,.09,RUST)
		b.beam(base+X*.073*s-Y*.218,low,.042,.051,CAST)
	for j in 5:
		var at:=c+X*(.077*j-.366)+Z*(.11*j+1.162)+Y*.417
		b.beam(at,at-X*.263+Z*.091-Y*.37,.045,.028,SLATE)
