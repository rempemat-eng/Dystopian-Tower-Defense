extends "res://test/dry_road/shop.gd"
## Underground haulage, no. 04. A coach roof retained on an old chain tractor.
## The shutters follow the tumblehome. Both bogies wrap a continuous shoe loop.
const AU_SHELL:=Color("699995")
const AU_LIP:=Color("b5af8e")
const AU_OIL:=Color("342823")
const AU_CAST:=Color("614839")
const AU_CLAY:=Color("855639")
const AU_RAIL:=Color("aa8361")
const AU_SEAM:=Color("433931")
const AU_TRACK:=Color("594b3e")
# Station, half-width, lower crease, gutter line, crown.
const AU_STATIONS:=[
	[-1.91,.61,1.03,1.415,1.526],[-1.82,.701,.982,1.461,1.566],
	[-1.57,.747,.944,1.492,1.59],[-1.23,.804,.926,1.526,1.607],
	[-.914,.854,.911,1.557,1.649],[-.804,.88,.905,1.575,1.691],
	[-.537,.907,.897,1.593,2.073],[-.431,.912,.89,1.603,2.185],
	[-.207,.917,.89,1.614,2.265],[.137,.923,.896,1.628,2.289],
	[.596,.921,.917,1.651,2.293],[.978,.907,.937,1.673,2.257],
	[1.279,.898,.987,1.685,2.17],[1.50,.883,1.131,1.676,2.016],
	[1.756,.862,1.245,1.653,1.831],[1.991,.826,1.236,1.595,1.687],
	[2.197,.729,1.07,1.508,1.602],[2.314,.619,1.019,1.408,1.515]]
var au_dice:=RandomNumberGenerator.new()

func build():
	au_dice.seed=110608
	box(Vector3(.07,.633,0),Vector3(4.56,.431,1.68),INK,.07)
	box(Vector3(.14,.888,0),Vector3(4.188,.163,1.82),AU_CAST,.046)
	for side:float in S:
		_au_tracks(side)
		_au_skin(side)
		_au_glazing(side)
	_au_front()
	_au_drill()
	_au_motor()
	_au_boot()

# Coarse edges are polished by abrasion. Only the shoulder, window frame
# and grousers get exposed metal. Rust blooms spread along folded edges.
func _au_chip(o:Vector3,u:Vector3,v:Vector3,n:Vector3,tint:Color):
	var q:=o+n*.003
	var left:=q-u*.93-v*.29
	var right:=q+u
	var top:=q+u*.1+v
	var bottom:=q+u*.37-v*.65
	_au_face(left,top,right,bottom,tint,n)
	if u.length()>.028:
		_au_face(left,left+u*.81-v*.44,q-v*.31,left+v*.18,AU_LIP.darkened(.15),n)
		_au_face(q+v*.94,q+u*.51+v*.68,q+u*.87+v*1.39,q+v*1.66,tint.darkened(.15),n)

func _au_face(a:Vector3,b:Vector3,c:Vector3,d:Vector3,paint:Color,n:Vector3):
	if (c-a).cross(b-a).dot(n)>0:p.quad(a,b,c,d,paint)
	else:p.quad(a,d,c,b,paint)

func _au_smooth(pts:Array,ns:Array,tint:Color):
	var order:=[0,1,2,2,3,0]
	var d:Vector3=pts[2]-pts[0]
	if d.cross(pts[1]-pts[0]).dot(ns[0])<0:order=[0,3,2,2,1,0]
	for i in order:
		p.verts.append(pts[i])
		p.normals.append(ns[i])
		p.colors.append(tint)

func _au_spot(o:Vector3,n:Vector3,r:=.018,c:=AU_RAIL):
	pipe(o,o+n*.007,r*1.28,AU_OIL,8)
	pipe(o+n*.007,o+n*.019,r,c,6,r*.85)

func _au_skin(side:float):
	var w:=Z*side
	var grid:=[]
	for st in AU_STATIONS:
		var x:float=st[0]
		var b:float=st[1]
		var lo:float=st[2]
		var h:float=st[3]
		var roof:float=st[4]
		var row:=[]
		for pair in [[.93,lo],[.973,lo+.034],[.997,lerpf(lo,h,.53)],[1.,h-.049],
				[.985,h-.009],[.957,h],[.936,h+.015],[.915,lerpf(h,roof,.301)],
				[.844,lerpf(h,roof,.724)],[.812,lerpf(h,roof,.814)],
				[.752,lerpf(h,roof,.903)],[.658,lerpf(h,roof,.951)],
				[.525,lerpf(h,roof,.978)],[.307,lerpf(h,roof,.997)],[0.,roof]]:
			row.append(Vector3(x,pair[1],side*b*pair[0]))
		grid.append(row)
	var normals:=[]
	for i in grid.size():
		var ns:=[]
		for j in 15:
			var tangent:Vector3=grid[mini(i+1,grid.size()-1)][j]-grid[maxi(i-1,0)][j]
			var curve:Vector3=grid[i][mini(j+1,14)]-grid[i][maxi(j-1,0)]
			ns.append(tangent.cross(curve).normalized()*side)
		normals.append(ns)
	for i in range(1,grid.size()):
		var row:Array=grid[i-1]
		var nxt:Array=grid[i]
		for j in 14:
			var a:Vector3=row[j]
			var b:Vector3=nxt[j]
			var c:Vector3=nxt[j+1]
			var d:Vector3=row[j+1]
			var ns:=[normals[i-1][j],normals[i][j],normals[i][j+1],normals[i-1][j+1]]
			var base:=AU_SHELL.lerp(Color("709e97"),au_dice.randf_range(0.,.58))
			if j==0:base=AU_CAST
			if j==1:base=base.darkened(.19)
			if j==4:base=AU_SHELL.lightened(.125)
			if j==5:base=base.darkened(.25)
			if i<5:base=base.lerp(Color("619191"),.7)
			if i>14:base=base.darkened(.09)
			_au_smooth([a,b,c,d],ns,base)
			var vx:=(b-a)
			var vy:=(d-a)
			if vy.length()<.019:continue
			var n:=vx.cross(vy).normalized()*side
			var flakes:=ceili(vx.length()*vy.length()*37)
			for k in flakes:
				var rx:=au_dice.randf_range(.08,.92)
				var ry:=au_dice.randf_range(.03,.98)
				var q:=a.lerp(b,rx).lerp(d.lerp(c,rx),ry)
				var size:=au_dice.randf_range(.003,.024)
				if k==0 and j in [1,3,10,12]:size*=2.48
				_au_chip(q,vx.normalized()*size,vy.normalized()*size*au_dice.randf_range(.34,1.16),n,
					[AU_CAST,AU_CLAY,AU_LIP,AU_SHELL.darkened(.24),RUST][au_dice.randi_range(0,4)])
				if j==2 and k==0:
					var end:=q-vy*.49
					_au_face(q-X*.012+n*.005,q+X*.016+n*.005,end+n*.002,end-X*.003+n*.002,Color("83634b"),n)
		for j in [0,5]:
			var a:Vector3=row[j]+w*.007
			var b:Vector3=nxt[j]+w*.007
			pipe(a,b,.016 if j else .027,AU_SEAM,7)
			if j:pipe(a+Y*.01+w*.005,b+Y*.01+w*.005,.008,AU_LIP,6)
		if i in [4,5,14,16]:
			for j in range(5,14):
				pipe(nxt[j]+normals[i][j]*.002,nxt[j+1]+normals[i][j+1]*.002,.008,AU_CAST,7)
	for end:int in [0,grid.size()-1]:
		var row:Array=grid[end]
		for j in 14:
			var a:Vector3=row[j]
			var d:Vector3=row[j+1]
			var apex:=a*Vector3(1,1,0)
			var axis:=-X if end==0 else X
			if j==13:
				# The final crown station is already on the centreline.
				# Cap with a single triangle to avoid a zero-area normal.
				if (d-a).cross(apex-a).dot(axis)>0:p.triangle(a,apex,d,AU_SHELL.darkened(.21))
				else:p.triangle(d,apex,a,AU_SHELL.darkened(.21))
			else:_au_face(a,apex,d*Vector3(1,1,0),d,AU_SHELL.darkened(.21),axis)

func _au_glazing(side:float):
	var w:=Z*side
	# The oblique front quarter and the smaller rear pane share a B pillar.
	var l:=Vector3(-.642,1.644,.904*side)
	var a:=Vector3(-.354,2.092,.785*side)
	var b:=Vector3(.824,2.126,.783*side)
	var c:=Vector3(.896,1.709,.897*side)
	var panes:=[[l,a,b,c],[Vector3(.97,1.711,.889*side),Vector3(.907,2.116,.771*side),
		Vector3(1.182,2.044,.762*side),Vector3(1.535,1.72,.852*side)]]
	for pane:Array in panes:
		_au_face(pane[0],pane[1],pane[2],pane[3],INK,w)
		for k in 4:
			var p0:Vector3=pane[k]
			var p1:Vector3=pane[(k+1)%4]
			pipe(p0,p1,.027,AU_SEAM,8)
			pipe(p0+Y*.014+w*.015,p1+Y*.014+w*.015,.009,AU_LIP,7)
		for i in 3:
			var t:=.21+.305*i
			var start:Vector3=pane[0].lerp(pane[1],t)+w*.01
			var end:Vector3=pane[3].lerp(pane[2],t)+w*.01
			var blade:=Y*.047+w*.07
			_au_face(start,end,end+blade,start+blade,AU_CAST,Y)
			pipe(start+blade,end+blade,.013,STEEL,7)
			pipe(start+blade-Y*.017,end+blade-Y*.017,.014,AU_SEAM,7)
	for pos:float in [-.679,.906]:
		var q:=X*pos+w*.921
		hose([q+Y*1.005-w*.021,q+Y*1.317,q+Y*1.573-w*.009],.012,AU_SEAM)
		for y in [1.12,1.521]:
			box(q+Y*y,Vector3(.085,.047,.059),AU_CLAY,.008)
			_au_spot(q+Y*y+w*.028,w,.01,BRIGHT)
	tally(Vector3(-.049,1.331,.931*side),.513,.397,side)
	var h:=Vector3(.653,1.528,.923*side)
	hose([h-X*.071,h-X*.058+w*.06,h+X*.079+w*.06,h+X*.082],.018,STEEL)
	# Rolled entry step and the two wheel-arch closing plates.
	pipe(Vector3(-.73,.996,.935*side),Vector3(1.106,1.01,.947*side),.035,AU_CAST,10)
	for x:float in [-1.24,1.75]:
		var o:=Vector3(x,1.247,.859*side)
		box(o,Vector3(.762,.374,.128),AU_OIL,.059)
		for i in 6:
			var t:=PI*(i+.5)/6.
			var q:=o+w*.079+(X*cos(t)+Y*sin(t))*.349
			var d:=(-X*sin(t)+Y*cos(t))*.093
			pipe(q-d,q+d,.027,AU_TRACK,7)

# Each link has a black pin, cast web and bright folded grouser.
# Tangent +X on the upper run, clockwise round the drive and idler.
const AU_RUN:=3.916
const AU_R:=.448
const AU_N:=61
func _au_link(distance:float,w:Vector3)->Array:
	var s:=distance
	var q:=Y*.519+w*1.174
	if s<AU_RUN:
		return [q+X*(s-AU_RUN*.5)+Y*(AU_R-.053*sin(PI*s/AU_RUN)),X,Y]
	s-=AU_RUN
	if s<PI*AU_R:
		var d:=Vector3(sin(s/AU_R),cos(s/AU_R),0)
		return [q+X*AU_RUN*.5+d*AU_R,Vector3(d.y,-d.x,0),d]
	s-=PI*AU_R
	if s<AU_RUN:return [q+X*(AU_RUN*.5-s)-Y*AU_R,-X,-Y]
	var u:=(s-AU_RUN)/AU_R
	var r:=Vector3(-sin(u),-cos(u),0.)
	return [q-X*AU_RUN*.5+r*AU_R,Vector3(r.y,-r.x,0),r]

func _au_tracks(side:float):
	var w:=Z*side
	var pitch:=(2*AU_RUN+TAU*AU_R)/AU_N
	# Deep shadow behind the carriage. Upper rollers touch the sagging chain.
	box(w*1.115+Y*.502,Vector3(3.822,.369,.326),AU_OIL,.08)
	for x:float in [-1.154,-.411,.411,1.154]:
		var pos:=X*x+w*1.204+Y*.38
		_au_roller(pos,w,.282,false)
		var leaf:=X*x+w*1.163+Y*.742
		_au_roller(leaf,w,.147,false)
		beam(pos+w*.165,leaf+w*.199+X*.21,.066,.059,AU_CLAY)
	for side_x:float in S:
		_au_roller(X*side_x*AU_RUN*.5+w*1.176+Y*.519,w,.411,true)
	# Two offset shrouds and a removable centre hatch.
	for i in 3:
		var o:=X*(i-1)*.943+w*1.455+Y*(.392+.016*i)
		var d:=Y*(.149+.014*i)
		var l:=X*(.451 if i!=1 else .425)
		var a:=o-l-d
		var b:=o-l+d+X*.067
		var c:=o+l+d+X*.013
		var e:=o+l-d-X*.031
		var paint:Color=[AU_CAST,AU_CLAY,AU_CAST.lightened(.043)][i]
		_au_face(a,b,c,e,paint,w)
		pipe(b,c,.017,AU_RAIL,7)
		pipe(a,e,.02,AU_SEAM,7)
		pipe(a,b,.015,AU_CAST,7)
		pipe(c,e,.015,AU_CAST,7)
		for k in 3:
			for v:float in S:_au_spot(o+X*(k-1)*.335+d*v*.71,w,.019)
		for j in 13:
			_au_chip(o+l*au_dice.randf_range(-.76,.8)+d*au_dice.randf_range(-.91,.86),
				X*au_dice.randf_range(.016,.046),Y*au_dice.randf_range(.004,.019),
				w,AU_RAIL if j%3 else AU_OIL)
	for i in AU_N:
		var slot:=_au_link((i+.5)*pitch,w)
		var o:Vector3=slot[0]
		var axis:Vector3=slot[1]
		var n:Vector3=slot[2]
		var a:=axis*pitch*.47
		var b:=w*.278
		var v:=n*.071
		var tint:=AU_TRACK.lerp(AU_CLAY,au_dice.randf_range(.013,.351))
		var shoulder:=o+n*.031
		_au_face(shoulder-a-b,shoulder-a+b,shoulder+a+b,shoulder+a-b,tint,n)
		_au_face(shoulder-a-b-v,shoulder-a+b-v,shoulder+a+b-v,shoulder+a-b-v,INK,-n)
		for d:float in S:
			var q:=shoulder+b*d
			_au_face(q-a,q+a,q+a-v,q-a-v,AU_CAST,w*d)
			var end:=shoulder+a*d
			_au_face(end-b,end+b,end+b-v,end-b-v,AU_OIL,axis*d)
		var lip:=shoulder-a*.52
		var lead:=lip-a*.182+n*.044
		_au_face(lip-b,lip+b,lead+b,lead-b,AU_RAIL if i%4 else STEEL,-axis)
		_au_face(lead-b,lead+b,lip+b+a*.24,lip-b+a*.24,AU_SEAM,axis)
		_au_face(lead-b,lead+b,lead+b+a*.116,lead-b+a*.116,AU_LIP,n)
		if n.y>=-.01:
			for d:float in S:
				var edge:=shoulder+b*.79*d+a*.46
				pipe(edge,edge+n*.014,.021,STEEL if i%6 else AU_CLAY,6)
			for k in 2:
				_au_chip(shoulder+b*au_dice.randf_range(-.97,.97)+a*au_dice.randf_range(.07,.8),
					w*.036,axis*.013,n,AU_RAIL if k else AU_OIL)
		var pin:=o-a+b-w*.052
		pipe(pin,pin+w*.065,.048,AU_OIL,8)
		pipe(pin+w*.065,pin+w*.079,.03,AU_RAIL if i%4 else RUST,7)

func _au_roller(o:Vector3,w:Vector3,r:float,drive:bool):
	var wheel_at:=p.verts.size()
	var edge:=o+w*(.181 if drive else .135)
	pipe(o-w*.178,edge,r,INK,25)
	var paint:=AU_CLAY if drive else IRON
	for row in [[.967,.009,AU_CAST],[.916,.019,STEEL],[.881,.025,AU_TRACK],
			[.79,.029,AU_OIL],[.726,.031,paint],[.412,.036,AU_RAIL],[.355,.051,AU_CAST],
			[.237,.069,paint],[.19,.079,AU_SEAM],[.133,.093,STEEL]]:
		pipe(edge,edge+w*row[1],r*row[0],row[2],24 if drive else 16)
	if not drive:return
	for i in 10:
		var theta:=TAU*i/10.
		var spoke:=(X*cos(theta)+Y*sin(theta))*r
		var bolt:=edge+w*.032+spoke*.577
		pipe(bolt,bolt+w*.005,.043,AU_OIL,9)
		_au_spot(edge+w*.05+spoke*.304,w,.013,AU_RAIL)
		_au_spot(edge+w*.024+spoke*.849,w,.012,STEEL)

	joint(wheel_at,"roller",o,r)

func _au_front():
	# Two narrow windscreens under a bent inspection visor.
	for side:float in S:
		var w:=Z*side
		var a:=Vector3(-.831,1.691,0)
		var b:=Vector3(-.572,2.086,0)
		var c:=Vector3(-.566,2.036,.702*side)
		var d:=Vector3(-.825,1.677,.747*side)
		var n:=(Y*.43-X).normalized()
		_au_face(a,b,c,d,INK,n)
		# Recessed blackout surround and the driver's hinged dust wiper.
		# Separate the two nearly coplanar sheets to prevent a flicker.
		var pad:=n*.007
		_au_face(a.lerp(d,.13)+pad,b.lerp(c,.093)+pad,c.lerp(b,.073)+pad,d.lerp(a,.052)+pad,GLASS,n)
		var toe:=a.lerp(d,.828)+n*.036
		var blade:=a.lerp(b,.334).lerp(d.lerp(c,.334),.464)+n*.026
		pipe(toe,toe-n*.072,.037,AU_RAIL,10)
		pipe(toe,blade,.014,STEEL,7)
		var edge:=w*.218+(b-a)*.126
		pipe(blade-edge,blade+edge,.021,AU_SEAM,8)
		pipe(a,d,.032,AU_CLAY,8)
		pipe(a+Y*.019,d+Y*.017,.014,AU_LIP,7)
		pipe(a,b,.024,STEEL,7)
		pipe(c,d,.031,AU_SEAM,8)
		var lip:=Vector3(-.237,-.135,0.)
		var s:=b+Y*.014
		var e:=c+Y*.015+w*.029
		_au_face(s,e,e+lip,s+lip,AU_CAST,Y)
		pipe(s,e,.019,AU_RAIL,7)
		pipe(s+lip,e+lip,.023,STEEL,7)
		var visor:=s+lip-Y*.061
		_au_face(s+lip,e+lip,e+lip-Y*.061,visor,AU_SEAM,-X)
		for j in 4:
			_au_spot(e.lerp(s,(j+.5)*.25)+lip*.57,n,.012)
		pipe(Vector3(-1.796,1.572,.431*side),Vector3(-.84,1.645,.691*side),.013,AU_LIP,7)
		box(Vector3(-1.701,1.245,.761*side),Vector3(.198,.31,.051),AU_CLAY)
		for j in 4:
			box(Vector3(-1.714,1.161+j*.059,.796*side),Vector3(.166,.024,.026),AU_OIL,.004)
		for x:float in [-1.868,-1.373,-.958]:
			var q:=Vector3(x,1.475+(x+1.9)*.08,(.701+(x+1.88)*.17)*side)
			pipe(q,q-Y*.104,.019,AU_CAST,6)
			_au_spot(q-Y*.094,w,.013,STEEL)

func _au_drill():
	var root:=Vector3(-2.619,.786,0)
	var axis:=(-X-Y*.155).normalized()
	var vert:=Vector3(axis.y,-axis.x,0.)
	# Cast bell, insulated coupling and a bolted flange. Successive collars
	# step forward, leaving the dark seam visible from above.
	var bands:=[[-.468,.424,AU_OIL],[-.333,.484,AU_CAST],[-.243,.48,AU_TRACK],
		[-.208,.554,AU_CAST],[-.167,.575,AU_RAIL],[-.142,.573,AU_CLAY],[-.063,.579,AU_CAST],
		[-.04,.592,AU_RAIL],[-.019,.585,AU_CAST],[0.,.532,AU_SEAM],
		[.024,.477,AU_RAIL],[.074,.469,AU_CAST]]
	for i in range(1,bands.size()):
		var a:Array=bands[i-1]
		var b:Array=bands[i]
		pipe(root+axis*a[0],root+axis*b[0],a[1],b[2],38,b[1])
	for i in 15:
		var phi:=TAU*i/15.
		var d:=Z*cos(phi)+vert*sin(phi)
		_au_spot(root+d*.548-axis*.017,axis,.033,STEEL)
	# Close-wound spire. The tip and leading edges are polished, while the
	# receding faces and shaft keep the dark colour of oil mixed with fines.
	var first:=p.verts.size()
	var knee:=root+axis*.067
	var length:=1.826
	for j in 7:
		var dist:=float(j)/7.
		var r:=.436-.418*dist
		pipe(knee+axis*dist*length,knee+axis*(dist+1./7.)*length,r,AU_OIL if j<5 else AU_CAST,29,r-.418/7.)
	var last:=[]
	var last_n:=[]
	var cuts:=229
	for j in range(cuts+1):
		var f:=float(j)/cuts
		# More turns towards the point.
		var t:=(1.-pow(1.-f,1.37))
		var angle:=TAU*(.107+f*6.45)
		var d:=Z*cos(angle)+vert*sin(angle)
		var o:=knee+axis*t*length
		var r:=.427-.414*t
		var lip:=.142*pow(1.-t,.67)+.014
		var v:=axis*lip
		var row:=[o+d*r-v*.32,o+d*(r+lip*.82)-v*.195,o+d*(r+lip)-v*.038,
			o+d*(r+lip)+v*.032,o+d*(r+lip*.795)+v*.109,o+d*r+v*.222]
		var ns:=[(-axis+d*.18).normalized(),(-axis+d*.35).normalized(),(d-axis*.35).normalized(),
			(d+axis*.42).normalized(),(axis+d*.22).normalized(),(axis+d*.16).normalized()]
		if j:
			for k in 5:
				var paint:Color=[AU_CAST,STEEL,AU_LIP,AU_RAIL,Color("765641")][k]
				if k==2 and j%9<3:paint=BRIGHT
				if k in [1,3] and j%5==1:paint=paint.darkened(.2)
				if k==4 and j>153:paint=Color("906f4a")
				_au_smooth([last[k],row[k],row[k+1],last[k+1]],
					[last_n[k],ns[k],ns[k+1],last_n[k+1]],paint)
			if j%3==0:
				var u:=d.cross(axis)
				_au_chip(o+d*(r+lip*.606)+v*.15,d*lip*.23,u*lip*.093,axis,
					AU_OIL if j%2 else AU_CLAY)
		last=row
		last_n=ns
	pipe(knee+axis*1.691,knee+axis*1.934,.055,AU_RAIL,13,.003)

	joint(first,"drill",root,0.,axis)

func _au_motor():
	# Radiator exposed in front of the old grille. The feed pipes arc past it
	# and disappear below the bonnet on each side.
	box(Vector3(-2.055,1.078,0),Vector3(.832,.854,1.461),AU_OIL,.093)
	box(Vector3(-2.109,1.383,0),Vector3(.549,.622,1.161),IRON,.049)
	box(Vector3(-2.188,1.509,0),Vector3(.324,.897,.826),AU_CAST,.042)
	box(Vector3(-2.368,1.521,0),Vector3(.091,.751,.736),INK,.025)
	for i in 17:
		var z:=(i-8)*.039
		pipe(Vector3(-2.416,1.242,z),Vector3(-2.416,1.869,z),.012,
			AU_RAIL if i%4 else AU_CAST,6)
	for y:float in [1.31,1.816,1.89]:
		beam(Vector3(-2.439,y,-.339),Vector3(-2.439,y,.339),.026,.031,AU_CLAY)
	box(Vector3(-2.241,1.949,0),Vector3(.323,.068,.741),AU_RAIL,.021)
	pipe(Vector3(-2.239,1.981,-.156),Vector3(-2.239,2.018,-.156),.063,AU_CAST)
	pipe(Vector3(-2.239,2.011,-.156),Vector3(-2.239,2.038,-.156),.076,BRIGHT)
	for side:float in S:
		var w:=Z*side
		var nose:=Vector3(-2.442,.849,.457*side)
		var sidefeed:=[nose,nose-X*.021+w*.122+Y*.095,Vector3(-2.288,1.039,.681*side),
			Vector3(-2.049,1.16,.758*side),Vector3(-1.942,1.28,.784*side),
			Vector3(-1.942,1.489,.784*side),Vector3(-2.008,1.606,.756*side),
			Vector3(-2.097,1.656,.647*side),Vector3(-2.097,1.656,.382*side)]
		hose(sidefeed,.079,AU_CAST)
		for i in [2,4,5,7]:
			var line:Vector3=(sidefeed[i+1]-sidefeed[i-1]).normalized()
			pipe(sidefeed[i]-line*.027,sidefeed[i]+line*.024,.093,STEEL,11)
			pipe(sidefeed[i]-line*.011,sidefeed[i]+line*.013,.097,AU_RAIL,11)
		hose([Vector3(-2.429,1.11,.411*side),Vector3(-2.479,1.224,.537*side),
			Vector3(-2.479,1.546,.537*side),Vector3(-2.432,1.619,.537*side),
			Vector3(-2.254,1.664,.522*side),Vector3(-2.111,1.539,.514*side)],.042,AU_RAIL)
		for z:float in [.473,.612]:
			hose([Vector3(-1.344,1.56,z*side),Vector3(-1.407,1.706,z*side),Vector3(-1.493,1.79,z*side),
				Vector3(-1.901,1.79,z*side),Vector3(-1.998,1.725,z*side),Vector3(-1.998,1.44,z*side)],.043,AU_TRACK if z<.5 else STEEL)
		for i in 4:
			var o:=Vector3(-1.521-i*.122,1.63,.556*side)
			pipe(o,o+Y*.103,.059,AU_CLAY,10)
			pipe(o+Y*.077,o+Y*.101,.067,AU_RAIL,10)
		var step:=Vector3(-1.814,1.173,.891*side)
		hose([step-X*.136-Y*.19,step-X*.136+Y*.214,step-X*.059+Y*.304,
			step+X*.385+Y*.304,step+X*.458+Y*.211,step+X*.571-Y*.168],.034,STEEL)
		hose([step-Y*.064,step+X*.241-Y*.069,step+X*.371-Y*.151],.024,AU_OIL)
	# Exhaust and the shorter arched air intake.
	var o:=Vector3(-1.644,1.574,.196)
	pipe(o,o+Y*.572,.073,AU_CAST,15)
	for h:float in [.051,.215,.501,.559]:
		pipe(o+Y*h,o+Y*(h+.025),.087,STEEL if h<.47 else AU_SEAM,15)
	pipe(o+Y*.583,o+Y*.585,.065,INK,16)
	hose([Vector3(-1.492,1.566,-.265),Vector3(-1.492,1.886,-.265),
		Vector3(-1.554,1.955,-.265),Vector3(-1.833,1.955,-.265),Vector3(-1.873,1.896,-.265),
		Vector3(-1.873,1.635,-.265)],.052,AU_CLAY)
	for k in 5:
		var x:=-1.498-k*.104
		box(Vector3(x,1.637,-.012),Vector3(.071,.051,.209),AU_SEAM,.01)
	box(Vector3(-1.084,1.644,0),Vector3(.186,.055,.659),AU_CAST,.016)
	for k in 11:
		box(Vector3(-1.084,1.677,(k-5)*.052),Vector3(.142,.027,.021),STEEL,.006)

func _au_boot():
	# Boot lid rails, grab hoop and the last strip of rear glass.
	for side:float in S:
		var w:=Z*side
		hose([Vector3(1.971,1.598,.622*side),Vector3(1.971,1.808,.622*side),
			Vector3(2.167,1.776,.622*side),Vector3(2.281,1.659,.622*side),
			Vector3(2.281,1.251,.622*side)],.026,AU_CAST)
		var a:=Vector3(1.484,2.053,0)
		var b:=Vector3(1.862,1.819,0)
		var c:=Vector3(1.842,1.796,.576*side)
		var d:=Vector3(1.458,2.053,.559*side)
		_au_face(a,b,c,d,AU_OIL,Y)
		for k in 4:
			var s:=k*.29
			pipe(a.lerp(b,s),d.lerp(c,s),.021,STEEL,8)
		pipe(c,d,.028,AU_SEAM,8)
		_au_spot(Vector3(2.301,1.302,.494*side),X,.073,Color("8f3925"))
	for v in [Vector3(2.285,1.644,0),Vector3(2.318,1.243,0)]:
		pipe(v+Z*.666,v-Z*.666,.026,AU_TRACK)
	hose([Vector3(.414,2.249,-.539),Vector3(.414,2.348,-.539),Vector3(.414,2.348,.539),
		Vector3(.414,2.249,.539)],.018,AU_SEAM)
	for z in [-.535,.535]:
		pipe(Vector3(.413,2.233,z),Vector3(.413,2.286,z),.048,AU_CAST,8)
