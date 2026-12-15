extends "res://test/dry_road/shop.gd"
## A cut-open yard coupe on a tractor axle. The driver watches the railway
## buffers from an outside sling seat. Two sand pots feed the scavenged blower.
const RED:=Color("973d26")
const BURN:=Color("703322")
const FLAKE:=Color("ad5840")
const PRIMER:=Color("5d3a30")
const OX:=Color("713e28")
const SILT:=Color("c68a53")
const DULL:=Color("5a554c")
const DUST:=Color("917e60")
const ROPE:=Color("9d875d")
const RUBBER:=Color("282420")
const SHINE:=Color("beaa87")
const CYLINDER:=Vector3(-1.593,1.257,0.)
const FRONT:=-1.718
const REAR:=1.684

func build():
	_break_ladder()
	_break_scuttle()
	_break_shell()
	_break_bonnet()
	_break_filter()
	_break_buffer()

func _break_ladder():
	# The old central tunnel is still visible between the open side rails.
	pipe(Vector3(-1.637,.556,0),Vector3(REAR,.733,0),.086,IRON)
	pipe(Vector3(FRONT,.413,-.937),Vector3(FRONT,.413,.937),.072,INK)
	pipe(Vector3(REAR,.752,-1.108),Vector3(REAR,.752,1.108),.144,INK)
	pipe(Vector3(REAR,.752,-.274),Vector3(REAR,.752,.274),.222,IRON,16)
	box(Vector3(.189,.578,0),Vector3(1.834,.133,1.316),IRON)
	for s:float in S:
		wheel(Vector3(FRONT,.417,.924*s),.417,.268,s,OX,false)
		wheel(Vector3(REAR,.751,1.098*s),.751,.568,s,DUST)
		var a:=Vector3(-2.605,.565,.514*s)
		var b:=Vector3(.701,.658,.527*s)
		var c:=Vector3(1.52,.973,.527*s)
		var d:=Vector3(2.428,.969,.525*s)
		for seg in [[a,b],[b,c],[c,d]]:
			beam(seg[0],seg[1],.13,.155,IRON)
			beam(seg[0]+Y*.069,seg[1]+Y*.069,.145,.024,STEEL)
		beam(Vector3(-1.811,.493,.69*s),Vector3(-1.291,1.004,.671*s),.069,.092,IRON)
		pipe(Vector3(-1.687,.446,.696*s),Vector3(-1.914,.993,.694*s),.061,STEEL)
		pipe(Vector3(-1.682,.473,.682*s),Vector3(-1.733,.591,.687*s),.079,OX)
		# Tie the old hangers together in a separate subframe.
		beam(Vector3(.931,.697,.618*s),Vector3(2.366,.972,.614*s),.083,.123,OX)
		beam(Vector3(.671,.654,.712*s),Vector3(REAR,.744,.745*s),.094,.084,IRON)
		pipe(Vector3(1.462,1.351,.665*s),Vector3(1.617,.715,.669*s),.067,STEEL)
		pipe(Vector3(1.464,1.353,.666*s),Vector3(1.568,.919,.669*s),.087,OX)
		box(Vector3(.103,.41,.895*s),Vector3(1.411,.057,.373),IRON)
		for i in 7:
			var x:float=-.427+i*.097
			p.box(Vector3(x,.442,.916*s),Vector3(.045,.012,.293),DUST)
		hose([Vector3(-.676,.871,.878*s),Vector3(-.547,.412,1.093*s),
			Vector3(.722,.426,1.115*s),Vector3(.786,.931,1.069*s)],.04,STEEL)
		for x in [-.451,.612]:
			pipe(Vector3(x,.524,.498*s),Vector3(x,.417,1.063*s),.035,OX)

# A folded steel panel and a few mismatched bolts, always specified in order
# around the sheet. Used for the patched doors and buffer stanchions.
func _break_plate(points:Array,normal:Vector3,paint:Color,bolts:=true):
	var n:=normal.normalized()
	var av:=Vector3.ZERO
	for v:Vector3 in points:av+=v/points.size()
	for i in points.size():
		var a:Vector3=points[i]
		var b:Vector3=points[(i+1)%points.size()]
		p.triangle(a,b,av,paint)
		p.quad(a-n*.033,b-n*.033,b,a,paint.darkened(.39))
		pipe(a,b,.009,OX if i%3 else DUST,6)
		if bolts:
			var stud:=a.lerp(av,.131)
			pipe(stud-n*.024,stud+n*.017,.018,STEEL,6)
			pipe(stud+n*.013,stud+n*.027,.011,SHINE,6)

# The remains of the pressed roof run all the way back to the squared boot.
# Each arc has the crossbow of the old die, flattened at the centre, tight
# radii over the side glass. Preserve the visually open front passenger door.
func _break_shell():
	var last:=[]
	var gleam:=[]
	for row in [[-.486,1.755,.713],[-.404,1.827,.731],[-.195,1.889,.744],
			[.134,1.93,.764],[.571,1.938,.783],[.811,1.91,.801],
			[1.047,1.877,.806],[1.369,1.761,.798],[1.723,1.651,.78],
			[2.105,1.552,.744],[2.327,1.484,.73],[2.423,1.389,.698]]:
		var ring:=[]
		var normals:=[]
		for j in 21:
			var t:float=j*.1-1.
			var u:=pow(absf(t),4.8)
			var v:=Vector3(row[0],row[1]-.178*u,row[2]*t)
			var slope:=clampf((float(row[0])-.475)*.44,-.32,.32)
			normals.append(Vector3(slope,1.,signf(t)*pow(absf(t),3.8)*1.138).normalized())
			ring.append(v)
		if last:
			for j in 20:
				var paint:=RED if j<8 or j>11 else BURN
				if row[0]>1.18:paint=PRIMER if j<7 or j>12 else DULL
				if row[0]>.79 and j==5:paint=FLAKE
				for k in [0,1,2,2,1,3]:
					var col:int=j+(k>>1)
					p.verts.append(last[col] if (k&1)==0 else ring[col])
					p.normals.append(gleam[col] if (k&1)==0 else normals[col])
					p.colors.append(paint)
			for i in [0,20]:
				pipe(last[i],ring[i],.027,OX if row[0]>1.3 else STEEL)
			if row[0]==1.047 or row[0]==-.404 or row[0]==2.327:
				hose(ring,.012,DUST)
		last=ring
		gleam=normals
	# Five salvaged slats vent the hot tail above a short tool tray.
	for i in 5:
		var u:float=i/4.
		var v:=Vector3(1.214+u*.805,1.891-.249*u,0)
		beam(v-Z*.508,v+Z*.508,.09,.045,DULL if i else OX)
		for s:float in S:
			var at:=v+Z*.432*s
			pipe(at-Y*.096,at+Y*.032,.016,SHINE,6)
	# The deep quarter panels fair the new tyres into the cabin.
	box(Vector3(2.343,1.136,0),Vector3(.252,.362,1.433),BURN,.078)
	beam(Vector3(2.49,1.18,-.938),Vector3(2.49,1.18,.938),.105,.13,IRON)
	for s:float in S:
		var a:=Vector3(.836,.667,.78*s)
		var b:=Vector3(.67,1.692,.787*s)
		var c:=Vector3(1.072,1.723,.811*s)
		var d:=Vector3(2.437,1.317,.715*s)
		var e:=Vector3(2.39,1.091,.677*s)
		_break_plate([a,b,c,d,e],Z*s,RED if s>0 else DULL)
		_break_plate([Vector3(.866,1.282,.831*s),Vector3(.808,1.622,.811*s),
			Vector3(1.037,1.68,.83*s),Vector3(1.493,1.544,.839*s),
			Vector3(1.364,1.505,.849*s)],Z*s,PRIMER,false)
		for i in 5:
			var top:=Vector3(.923+.098*i,1.611-.012*i,.856*s)
			var foot:=Vector3(.964+.092*i,1.342+.042*i,.869*s)
			beam(top,foot,.061,.021,IRON)
			pipe(top+Z*.026*s,foot+Z*.026*s,.009,SILT,7)
		var strip:=[]
		for j in 24:
			var t:float=2.93-2.47*j/23.
			var dx:=cos(t)
			var dy:=sin(t)
			var l:=Vector3(REAR+dx*.866,.748+.805*dy,.74*s)
			var tip:=l+Vector3(dx*.052,.066*dy,.329*s)
			if j:
				p.quad(strip[0],l,tip,strip[1],BURN if j<6 else PRIMER)
				pipe(strip[1],tip,.024,RED,9)
				p.quad(strip[1],tip,tip-Y*.037,strip[1]-Y*.037,OX)
			strip=[l,tip]
		box(Vector3(2.542,1.179,.706*s),Vector3(.041,.093,.223),RED)
		beam(Vector3(.732,.568,.92*s),Vector3(.647,1.679,.813*s),.085,.073,DUST)
		if s<0:
			_break_plate([Vector3(-.468,.567,-.85),Vector3(-.392,1.183,-.85),
				Vector3(.681,1.228,-.852),Vector3(.811,.569,-.85)],-Z,OX)
			tally(Vector3(.157,.915,-.867),.39,.43,-1.)

func _break_scuttle():
	box(Vector3(-.773,.887,0),Vector3(.227,.563,1.549),PRIMER,.036)
	box(Vector3(.616,.817,0),Vector3(.41,.363,1.495),INK,.042)
	for s:float in S:
		var foot:=Vector3(-.82,1.113,.811*s)
		var head:=Vector3(-.458,1.64,.72*s)
		beam(foot,head,.09,.081,OX)
		pipe(foot-X*.052,head-X*.049,.022,STEEL,7)
		beam(Vector3(.588,.61,.637*s),Vector3(.615,1.701,.738*s),.091,.08,STEEL)
		beam(Vector3(.588,.61,.637*s),Vector3(.616,1.701,-.671*s),.051,.053,IRON)
		pipe(Vector3(-.393,1.683,.71*s),Vector3(.793,1.738,.741*s),.04,IRON)
		var a:=Vector3(-.901,.532,.87*s)
		var b:=Vector3(-.958,.972,.873*s)
		var c:=Vector3(-.815,1.181,.875*s)
		var d:=Vector3(-.444,1.222,.881*s)
		var e:=Vector3(-.319,.617,.88*s)
		_break_plate([a,b,c,d,e],Z*s,RED if s>0 else PRIMER)
		tally(Vector3(-.639,.899,.895*s),.318,.373,s)
		pipe(d+Y*.036,d-X*.461+Y*.002,.016,DUST)
		for y in [.637,1.081]:
			box(Vector3(-.419,y,.916*s),Vector3(.096,.051,.04),IRON)
	# Windshield split into a solid lower splash plate and a slotted top shutter.
	for s:float in S:
		var a:=Vector3(-.962,1.134,0)
		var b:=Vector3(-.512,1.785,0)
		var c:=Vector3(-.504,1.663,.72*s)
		var d:=Vector3(-.861,1.151,.833*s)
		for row in [[0.,.417,PRIMER],[.417,.673,INK],[.673,1.,DULL]]:
			var q:=a.lerp(b,row[0])
			var r:=a.lerp(b,row[1])
			var t:=d.lerp(c,row[1])
			var u:=d.lerp(c,row[0])
			if row[2]==INK:p.quad(q+X*.014,r+X*.014,t+X*.014,u+X*.014,INK)
			else:_break_plate([q,r,t,u],-X,RED if row[2]==PRIMER and s<0 else row[2])
		beam(a,b,.041,.033,STEEL)
		pipe(b,c,.024,OX)
		pipe(a,d,.021,DUST)
		pipe(a.lerp(b,.673)-X*.021,d.lerp(c,.673)-X*.021,.013,DUST)
	# Seat, step, controls and grip rail support the outside inspector.
	box(Vector3(.339,.769,.835),Vector3(.495,.139,.528),HEARTH_SEAT,.04)
	box(Vector3(.611,1.044,.838),Vector3(.11,.579,.487),HEARTH_SEAT,.036)
	beam(Vector3(.59,.427,.711),Vector3(.486,.778,.886),.094,.082,OX)
	beam(Vector3(.302,.427,.97),Vector3(.311,.763,.909),.062,.068,STEEL)
	hand(Vector3(.394,.939,.893),true,Color("816243"),.854)
	var grip:=Vector3(.008,1.264,.895)
	pipe(Vector3(-.475,.929,.649),grip,.031,DUST)
	pipe(grip-Z*.218,grip+Z*.208,.024,STEEL)
	for s:float in S:
		pipe(grip+Z*.092*s,grip+Z*.212*s,.033,INK,8)
	hose([Vector3(.447,.773,1.084),Vector3(.659,1.258,1.084),Vector3(.853,1.446,.823)],.026,DUST)
const HEARTH_SEAT:=Color("443129")

func _break_bonnet():
	# A pair of long plunging rails leave the motor and its belt visible.
	for s:float in S:
		var sections:=[[-2.462,.986,.869],[-2.214,1.036,.844],[-1.904,1.064,.823],
			[-1.368,1.136,.806],[-1.151,1.141,.809],[-.904,1.166,.85]]
		var last:=[]
		for sec in sections:
			var x:float=sec[0]
			var y:float=sec[1]
			var z:float=sec[2]
			var edge:=[Vector3(x,y-.095,.473*s),Vector3(x,y-.012,.475*s),Vector3(x,y,.545*s),
				Vector3(x,y-.022,(z-.041)*s),Vector3(x,y-.067,z*s),Vector3(x,y-.182,z*s)]
			if last:
				for j in 5:
					var paint:Color=[IRON,DUST,RED,FLAKE,BURN][j]
					if s<0 and sec[0]<-1.471:paint=paint.lerp(DULL,.53)
					p.quad(edge[j],edge[j+1],last[j+1],last[j],paint)
				pipe(last[2],edge[2],.013,OX,7)
				pipe(last[4],edge[4],.012,STEEL,7)
			pipe(edge[2],edge[3],.008,OX,7)
			pipe(edge[3],edge[3]+Y*.022,.019,SHINE,6)
			last=edge
		# Cut wings with worn returns and a contrasting sheet over the apron.
		var tip:=Vector3(-1.287,.681,.857*s)
		var nose:=Vector3(-2.411,.65,.864*s)
		_break_plate([nose,nose+Y*.265,Vector3(-2.132,.966,.87*s),
			Vector3(-2.211,.744,.867*s)],Z*s,RED)
		_break_plate([tip,Vector3(-1.404,.997,.835*s),Vector3(-.845,1.064,.865*s),
			Vector3(-.881,.539,.873*s)],Z*s,DULL if s<0 else BURN)
		beam(Vector3(-1.149,.68,.694*s),Vector3(-2.378,.654,.691*s),.075,.053,IRON)
		# Heat stain and a few replacement rivets along the returned lip.
		for i in 9:
			var t:float=i/8.
			var spot:=Vector3(-2.441+1.522*t,.822+.181*t,(.857-.034*sin(t*PI))*s)
			pipe(spot-Z*.043*s,spot+Z*.021*s,.013,STEEL,6)
	# Three grille bays and two protected lamps behind the head stock.
	box(Vector3(-2.387,.789,0),Vector3(.159,.326,1.71),INK,.046)
	for i in 5:
		beam(Vector3(-2.47,.66+.057*i,-.57),Vector3(-2.47,.66+.057*i,.57),.028,.026,DUST if i%2 else IRON)
	for z in [-.831,-.543,-.183,.183,.543,.831]:
		beam(Vector3(-2.484,.63,z),Vector3(-2.462,.945,z),.031,.039,OX)
	for s:float in S:
		lamp(Vector3(-2.475,.792,.689*s),.125)
		beam(Vector3(-2.487,.629,0),Vector3(-2.49,.637,.838*s),.051,.058,STEEL)
		beam(Vector3(-2.445,.956,0),Vector3(-2.454,.937,.875*s),.092,.067,RED)

func _break_filter():
	# Centrifugal pre-cleaners carry a sand cup under each louvred cap.
	# Both pipes turn into the back of the same belt-driven supercharger.
	var a:=CYLINDER
	box(a-Y*.368,Vector3(1.067,.494,.806),INK,.053)
	box(a-Y*.126,Vector3(.845,.108,.576),DULL,.03)
	pipe(a-X*.396,a+X*.292,.197,DUST,24)
	for i in 6:
		var ring:=a+X*(-.319+.107*i)
		pipe(ring,ring+X*.024,.204,DULL if i%2 else SHINE,20)
	box(a+Y*.187-X*.085,Vector3(.482,.103,.293),OX)
	for s:float in S:
		var pot:=Vector3(-1.091,1.468,.446*s)
		var feed:=a+Vector3(.128,.22,.114*s)
		hose([feed,feed+Y*.084,pot+Vector3(-.191,.102,-.107*s),pot+Y*.077],.071,DULL)
		pipe(pot-Y*.256,pot-Y*.099,.048,OX,12,.134)
		pipe(pot-Y*.099,pot+Y*.147,.135,STEEL,18)
		for i in 5:
			var ring:=pot+Y*(.035*i-.065)
			pipe(ring,ring+Y*.019,.146,DULL,16)
		pipe(pot+Y*.141,pot+Y*.193,.16,OX,18,.114)
		pipe(pot+Y*.189,pot+Y*.206,.094,DUST)
		pipe(pot-Y*.277,pot-Y*.197,.063,HEARTH_SEAT)
		beam(Vector3(-1.197,1.124,.632*s),pot-Y*.141,.055,.027,IRON)
		var cover:=a+Vector3(-.059,-.169,.332*s)
		pipe(cover-X*.387,cover+X*.358,.109,STEEL,12)
		for j in 4:
			var mount:=cover+X*(.165*j-.267)
			pipe(mount,mount+X*.07,.114,OX,12)
			hose([mount,mount+Vector3(-.052,-.091,s*.093),
						mount+Vector3(-.102,-.3,s*.068)],.039,DUST)
			pipe(mount+Y*.062,mount+Y*.15,.024,SHINE,7)
	# Moving belt under a bronze service guard.
	var c:=a-X*.443
	pipe(c+X*.059,c-X*.023,.146,SHINE,18)
	pipe(c,c-X*.039,.12,IRON,18)
	pipe(c,c-X*.069,.047,GOLD)
	for j in 5:
		var t:=j*TAU/5.
		var centre:=c+.077*Vector3(0,sin(t),cos(t))
		pipe(centre-X*.023,centre-X*.044,.021,INK,8)
	for s:float in S:
		beam(c+Z*.128*s,c+Vector3(-.022,-.321,.151*s),.041,.026,RUBBER)
	# Broad rounded rectangular intake and its inset honeycomb.
	for layer in [[.317,.113,-.412,STEEL],[.292,.082,-.439,INK]]:
		var center:=a+Vector3(-.066,.336,0)
		var w:float=layer[0]
		var r:float=layer[1]
		var face:=center+X*float(layer[2])
		var ring:=[]
		for s:float in S:
			for i in 11:
				var t:=PI*i*.1
				ring.append(face+Vector3(0.,-cos(t)*r*s,(w-r+sin(t)*r)*s))
		for i in ring.size():
			var q:Vector3=ring[i]
			var b:Vector3=ring[(i+1)%ring.size()]
			p.triangle(face,q,b,layer[3])
			p.quad(q,b,b+X*.507,q+X*.507,layer[3])
		if layer[3]==STEEL:
			ring.append(ring[0])
			hose(ring,.018,SHINE)
	for j in [-.154,0.,.154]:
		var loc:=a+Vector3(-.517,.336,j)
		pipe(loc-Y*.078,loc+Y*.078,.009,GOLD,7)

func _break_buffer():
	# A welded length of rail carries two short sliding shanks. They still
	# compress against the rubber blocks. The front face is flat and battered.
	box(Vector3(-2.62,.489,0),Vector3(.125,.193,1.758),RUST,.036)
	for s:float in S:
		var root:=Vector3(-2.509,.477,.578*s)
		beam(root+X*.664+Y*.118,root-X*.209,.117,.131,OX)
		_break_plate([root+Vector3(.36,.191,.116*s),root+Vector3(-.163,.168,.116*s),
			root+Vector3(-.126,-.117,.116*s)],Z*s,DULL)
		pipe(root-X*.107,root-X*.284,.134,IRON,18)
		for j in 3:
			var y:=root-X*(.169+j*.049)
			pipe(y,y-X*.023,.152,STEEL,18)
		pipe(root-X*.242,root-X*.38,.08,SHINE,14)
		pipe(root-X*.337,root-X*.381,.187,RUST,20)
		pipe(root-X*.371,root-X*.407,.174,DUST,20)
		pipe(root-X*.401,root-X*.419,.151,DULL,20)
		for y in [-.088,.088]:
			var stud:=root+Vector3(-.123,y,.158*s)
			pipe(stud,stud-X*.048,.022,SHINE,6)
	for y in [.369,.583]:
		box(Vector3(-2.665,y,0),Vector3(.167,.055,1.968),RUST,.019)
		box(Vector3(-2.74,y+.015,0),Vector3(.025,.019,1.961),SILT,.005)
	for i in range(-2,3):
		box(Vector3(-2.695,.483,.147*i),Vector3(.029,.167,.026),IRON)
	# Chipped ochre at the two outer corners. Central eyes connect the haul
	# crew's short lifting chain to the lower flange.
	for s:float in S:
		box(Vector3(-2.667,.482,.94*s),Vector3(.161,.242,.093),GOLD,.011)
		for i in 2:
			var a:=Vector3(-2.752,.387+.092*i,.898*s)
			beam(a,a+Vector3(0,.056,.084*s),.009,.046,INK)
		var q:=Vector3(-2.72,.348,.222*s)
		box(q,Vector3(.104,.095,.092),OX)
		pipe(q+X*.014-Z*.079,q+X*.014+Z*.079,.036,STEEL,8)
	for i in 9:
		var t:=i/8.
		var c:=Vector3(-2.719,.339-.097*sin(PI*t),-.217+.434*t)
		var u:=Z*.041-Y*.021*cos(t*PI)
		var v:=X*.022 if i%2 else Y*.021
		hose([c-u,c+v,c+u,c-v,c-u],.009,DUST)
