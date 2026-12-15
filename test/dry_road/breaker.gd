extends "res://test/dry_road/shop.gd"
## A chopped yard coupe with the freight siding's twin sprung push pads.
## The brakeman watches the buffer stroke from the sill behind a wrap rail.
## Wide front wings follow the load-bearing quarry tyres. The exposed belt,
## one surviving door and the old pressing in the roof give away the donor.
const RED:=Color("903c21")
const BURN:=Color("643423")
const FLAKE:=Color("ad5840")
const PRIMER:=Color("5d3a30")
const OX:=Color("713e28")
const SILT:=Color("c68a53")
const DULL:=Color("5a554c")
const DUST:=Color("917e60")
const RUBBER:=Color("282420")
const SHINE:=Color("beaa87")
const BLACKENED:=Color("37332e")
const SCALE_RUST:=Color("573425")
const SLEEVE:=Color("424445")
const BUFFER:=Color("ba5726")
const PLATE:=Color("786d5b")
const CYLINDER:=Vector3(-1.593,1.241,0.)
const FRONT:=-1.718
const REAR:=2.076
const FRONT_R:=.492
const REAR_R:=.552

const Worker=preload("res://test/dry_road/worker.gd")

func build():
	_break_ladder()
	_break_scuttle()
	_break_shell()
	_break_ballast()
	_break_bonnet()
	_break_filter()
	_break_buffer()
	# Bent steel sighting vanes on the two buffer corners let the brakeman
	# see when the face is square on a load. Keep them below the roof.
	for s:float in S:
		var base:=Vector3(-2.675,.775,s*.948)
		box(base+Y*.072,Vector3(.141,.222,.113),OX)
		pipe(base,base+Y*.623,.022,DULL)
		pipe(base+Y*.523,base+Y*.583,.031,SHINE)
		pipe(base+Y*.583,base+Y*.652,.039,BUFFER)

func _break_ladder():
	# The old central tunnel is still visible between the open side rails.
	pipe(Vector3(-1.637,.556,0),Vector3(REAR,REAR_R,0),.086,IRON)
	pipe(Vector3(FRONT,FRONT_R,-1.089),Vector3(FRONT,FRONT_R,1.089),.097,INK)
	pipe(Vector3(REAR,REAR_R,-1.108),Vector3(REAR,REAR_R,1.108),.144,INK)
	pipe(Vector3(REAR,REAR_R,-.274),Vector3(REAR,REAR_R,.274),.222,IRON,16)
	box(Vector3(.189,.578,0),Vector3(1.834,.133,1.316),IRON)
	for s:float in S:
		wheel(Vector3(FRONT,FRONT_R,1.062*s),FRONT_R,.436,s,OX,false)
		wheel(Vector3(REAR,REAR_R,1.068*s),REAR_R,.452,s,DUST,false)
		var a:=Vector3(-2.654,.565,.568*s)
		var b:=Vector3(.701,.658,.564*s)
		var c:=Vector3(1.564,.802,.527*s)
		var d:=Vector3(3.047,.799,.525*s)
		for seg in [[a,b],[b,c],[c,d]]:
			beam(seg[0],seg[1],.13,.155,IRON)
			beam(seg[0]+Y*.069,seg[1]+Y*.069,.145,.024,STEEL)
		beam(Vector3(-1.811,.493,.69*s),Vector3(-1.291,1.004,.671*s),.069,.092,IRON)
		pipe(Vector3(-1.687,.446,.696*s),Vector3(-1.914,.993,.694*s),.061,STEEL)
		pipe(Vector3(-1.682,.473,.682*s),Vector3(-1.733,.591,.687*s),.079,OX)
		# Tie the old hangers together in a separate subframe.
		beam(Vector3(.931,.697,.618*s),Vector3(2.998,.806,.614*s),.083,.123,OX)
		beam(Vector3(.671,.654,.712*s),Vector3(REAR,REAR_R,.745*s),.094,.084,IRON)
		pipe(Vector3(1.832,1.155,.665*s),Vector3(REAR,.539,.669*s),.067,STEEL)
		pipe(Vector3(1.83,1.151,.666*s),Vector3(1.978,.777,.669*s),.087,OX)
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
			var u:=pow(absf(t),7.)
			var v:=Vector3(row[0],row[1]-.088*u-.094,row[2]*t)
			var slope:=clampf((float(row[0])-.475)*.31,-.26,.26)
			normals.append(Vector3(slope,1.,signf(t)*pow(absf(t),6.)*.82).normalized())
			ring.append(v)
		if last:
			for j in 20:
				var paint:=RED if j>=4 else BURN
				if row[0]>=1.047:paint=PRIMER if j<4 or j>15 else DULL
				if row[0]>.79 and j==5:paint=OX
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
	# Three chalk strokes across the old pressed crown, laid down by hand.
	# These follow the actual curved roof stations instead of a flat label.
	for j in 3:
		var prev:=[]
		for row in [[-.195,1.889],[.134,1.93],[.571,1.938],[.811,1.91]]:
			var shift:float=(j-1)*.252+(.272-row[0])*(.309+.027*j)
			var q:=Vector3(row[0],row[1]-.088*pow(absf(shift/.765),7.)-.088,shift)
			var edge:=[q-Z*.062,q+Z*(.052+.012*(j%2))]
			if prev:p.quad(prev[0],edge[0],edge[1],prev[1],Color("c3b28e"))
			prev=edge
	# Patch welded across the hot rear deck with five louvres on saddles.
	var vent:=Vector3(1.592,1.624,0.)
	var rise:=Vector3(.97,-.288,0.)
	beam(vent-rise*.569,vent+rise*.562,1.084,.044,INK)
	for i in 5:
		var u:float=i/4.
		var v:=vent+rise*((u-.5)*.922)+Y*.05
		beam(v-Z*.556,v+Z*.556,.16,.048,DULL if i else OX)
		for s:float in S:
			var at:=v+Z*.47*s
			pipe(at-Y*.044,at+Y*.032,.016,SHINE,6)
	for s:float in S:
		var wing:=vent+Z*.53*s
		beam(wing-rise*.55,wing+rise*.55,.085,.116,OX if s>0 else STEEL)
		beam(wing-rise*.55-Y*.06,wing+rise*.55-Y*.06,.056,.092,IRON)
	# The deep quarter panels fair the new tyres into the cabin.
	box(Vector3(2.343,1.136,0),Vector3(.252,.408,1.433),BURN,.078)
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
		beam(Vector3(.732,.568,.92*s),Vector3(.647,1.679,.813*s),.085,.073,DUST)
		if s<0:
			_break_plate([Vector3(-.468,.567,-.85),Vector3(-.392,1.183,-.85),
				Vector3(.681,1.228,-.852),Vector3(.811,.569,-.85)],-Z,OX)
			tally(Vector3(.157,.915,-.867),.39,.43,-1.)

# Rail fishplates as deadweight over the drive axle. Recess the wheels
# inside the quarter panels, with a straight, low return behind them.
func _break_ballast():
	box(Vector3(2.709,.908,.005),Vector3(.733,.531,1.541),IRON,.058)
	box(Vector3(2.751,1.183,0.),Vector3(.784,.202,1.557),PRIMER,.063)
	box(Vector3(3.027,.563,0.),Vector3(.235,.209,2.403),BLACKENED,.041)
	box(Vector3(3.101,.648,0.),Vector3(.157,.084,2.488),PLATE,.03)
	for side:float in S:
		beam(Vector3(.764,.533,.662*side),Vector3(1.308,1.036,1.057*side),.102,.128,IRON)
		beam(Vector3(2.904,.777,.568*side),Vector3(3.027,.559,1.031*side),.091,.119,STEEL)
		beam(Vector3(.638,.456,.842*side),Vector3(1.396,.487,1.019*side),.118,.154,OX)
		var last:=[]
		# An angled pressing over the wheel and two closed pockets below.
		# The rim width tracks the tread, leaving the bright hub visible.
		var sections:=[
			[.759,1.272,.811,1.107,1.136,.483],
			[1.061,1.413,.812,1.207,1.218,.452],
			[1.351,1.449,.796,1.289,1.278,.449],
			[1.443,1.444,.798,1.306,1.303,.674],
			[1.569,1.437,.792,1.337,1.321,.983],
			[1.796,1.422,.784,1.361,1.327,1.128],
			[2.083,1.384,.755,1.342,1.338,1.174],
			[2.378,1.345,.723,1.306,1.334,1.112],
			[2.578,1.323,.701,1.265,1.321,.954],
			[2.699,1.317,.695,1.222,1.313,.697],
			[2.751,1.292,.69,1.211,1.297,.446],
			[2.966,1.269,.679,1.162,1.263,.477],
			[3.124,1.224,.66,1.097,1.164,.513]]
		for j in sections.size():
			var row:Array=sections[j]
			var x:float=row[0]
			var lip:=Vector3(x,row[3],row[4]*side)
			var base:=Vector3(x,row[5],(row[4]-.023)*side)
			var face:=[Vector3(x,row[1],row[2]*side),lip-Z*.067*side,
				lip-Y*.067,base,base-Z*.169*side]
			if last:
				for k in 4:
					var coat:Color=[RED,BURN,PRIMER,IRON][k]
					if side<0.:coat=coat.lerp(DULL,.35)
					if j>9 and side>0.:coat=coat.lerp(OX,.55)
					p.quad(last[k],face[k],face[k+1],last[k+1],coat)
				pipe(last[1],face[1],.019,DUST if side>0 else PLATE,7)
				pipe(last[3],face[3],.027,OX if j==2 else IRON,9)
				beam(last[2],face[2],.028,.026,FLAKE)
			var rivet:=lip-Z*.09*side
			pipe(rivet-Y*.024,rivet+Y*.021,.017,STEEL,7)
			if j==0 or j==sections.size()-1:
				var dir:=X if j else -X
				_break_plate([face[0],face[1],face[2],face[3],
					Vector3(x,row[5],.671*side)],dir,PRIMER)
			last=face
		# The axle weights sit between the retained vents and the lamp
		# rail, clamped in angle iron. Recessed lamp under each return.
		for i in 3:
			var y:=.784+i*.097
			var rib:=Vector3(2.924,y,1.253*side)
			beam(rib-X*.133+Z*.024*side,rib+X*.12-Z*.058*side,.042,.052,DULL)
		_break_plate([Vector3(.854,.607,1.16*side),Vector3(.884,1.058,1.197*side),
			Vector3(1.304,1.123,1.267*side),Vector3(1.317,.54,1.245*side)],Z*side,OX)
		beam(Vector3(.88,.627,1.184*side),Vector3(1.265,1.072,1.274*side),.057,.039,DUST)
		beam(Vector3(2.563,1.245,.78*side),Vector3(3.098,1.214,.781*side),.063,.125,IRON)
		box(Vector3(3.145,.99,.91*side),Vector3(.082,.159,.303),RUBBER,.027)
		box(Vector3(3.195,.996,.91*side),Vector3(.029,.1,.224),RED,.009)
	# Three different salvage cuts, held down with opposing straps.
	for i in 3:
		box(Vector3(2.728-.037*i,1.291+.047*i,.011*(i-1)),Vector3(.722-.073*i,.045,1.335-.022*i),[IRON,DULL,PLATE][i],.016)
	for s:float in S:
		var z:=.448*s
		hose([Vector3(2.321,1.293,z),Vector3(2.377,1.42,z),Vector3(2.924,1.425,z),
			Vector3(3.117,1.304,z),Vector3(3.118,1.151,z)],.029,SCALE_RUST)
		for x in [2.454,2.869]:
			pipe(Vector3(x,1.37,z),Vector3(x,1.461,z),.034,STEEL,7)
	for j in 3:
		var x:=2.542+.073*j
		p.quad(Vector3(x,1.408,-.269),Vector3(x+.036,1.408,-.269),
			Vector3(x+.138,1.408,.227),Vector3(x+.1,1.408,.227),BLACKENED)

func _break_scuttle():
	box(Vector3(-.773,.887,0),Vector3(.227,.563,1.549),PRIMER,.036)
	box(Vector3(.616,.817,0),Vector3(.41,.363,1.495),INK,.042)
	for s:float in S:
		var foot:=Vector3(-.82,1.113,.811*s)
		var head:=Vector3(-.458,1.58,.72*s)
		beam(foot,head,.09,.081,OX)
		pipe(foot-X*.052,head-X*.049,.022,STEEL,7)
		beam(Vector3(.588,.61,.637*s),Vector3(.615,1.701,.738*s),.091,.08,STEEL)
		beam(Vector3(.588,.61,.637*s),Vector3(.616,1.701,-.671*s),.051,.053,IRON)
		pipe(Vector3(-.393,1.646,.71*s),Vector3(.793,1.738,.741*s),.04,IRON)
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
		var b:=Vector3(-.486,1.661,0)
		var c:=Vector3(-.486,1.573,.713*s)
		var d:=Vector3(-.861,1.151,.833*s)
		for row in [[0.,.436,PRIMER],[.436,.743,INK],[.743,1.,DULL]]:
			var q:=a.lerp(b,row[0])
			var r:=a.lerp(b,row[1])
			var t:=d.lerp(c,row[1])
			var u:=d.lerp(c,row[0])
			if row[2]==INK:p.quad(q+X*.014,r+X*.014,t+X*.014,u+X*.014,INK)
			else:_break_plate([q,r,t,u],-X,RED if row[2]==PRIMER and s<0 else row[2])
		beam(a,b,.041,.033,STEEL)
		pipe(b,c,.024,OX)
		pipe(a,d,.021,DUST)
		pipe(a.lerp(b,.743)-X*.021,d.lerp(c,.743)-X*.021,.013,DUST)
	# Seat, step, controls and grip rail support the outside inspector.
	box(Vector3(.339,.769,.928),Vector3(.495,.139,.528),HEARTH_SEAT,.04)
	box(Vector3(.611,1.044,.924),Vector3(.11,.579,.487),HEARTH_SEAT,.036)
	beam(Vector3(.59,.427,.711),Vector3(.486,.778,.886),.094,.082,OX)
	beam(Vector3(.302,.427,.97),Vector3(.311,.763,.909),.062,.068,STEEL)
	var grip:=Vector3(.008,1.264,.974)
	pipe(Vector3(-.475,.929,.649),grip,.031,DUST)
	pipe(grip-Z*.218,grip+Z*.208,.024,STEEL)
	Worker.fit(self,Vector3(.394,.939,.973),"driver",Color("a67442"),.854,
		[grip-Z*.151,grip+Z*.158],
		[Vector3(.043,.492,.858),Vector3(.022,.492,1.012)])
	for s:float in S:
		pipe(grip+Z*.092*s,grip+Z*.212*s,.033,INK,8)
	# Open door, sill protector and the brakeman's lap rail.
	hose([Vector3(-.497,.838,.882),Vector3(-.296,1.104,1.228),
		Vector3(.574,1.091,1.263),Vector3(.845,1.45,.816)],.034,OX)
	pipe(Vector3(.658,.43,1.078),Vector3(.574,1.091,1.263),.033,DUST)
	pipe(Vector3(-.504,.415,1.071),Vector3(-.296,1.104,1.228),.031,DULL)
	_break_plate([Vector3(.062,.779,1.188),Vector3(.154,1.099,1.266),
		Vector3(.553,1.086,1.273),Vector3(.569,.743,1.192)],Z,PRIMER)
const HEARTH_SEAT:=Color("443129")

func _break_bonnet():
	# A pair of long plunging rails leave the motor and its belt visible.
	for s:float in S:
		var sections:=[[-2.462,1.034,.869],[-2.214,1.086,.844],[-1.904,1.136,.823],
			[-1.368,1.156,.806],[-1.151,1.151,.809],[-.904,1.166,.85]]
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

		# Both wings came from the old haul shovel. The rolled steel returns
		# bolt to the inner rail, leaving daylight above the knobbly tread.
		var prev:=[]
		var plates:=[[-2.673,.86,1.225],[-2.493,.969,1.317],[-2.12,1.136,1.341],
			[-1.755,1.18,1.336],[-1.342,1.15,1.313],[-1.095,.967,1.261],[-.887,.828,1.087]]
		for j in plates.size():
			var row:Array=plates[j]
			var x:float=row[0]
			var y:float=row[1]
			var z:float=row[2]
			var corner:=Vector3(x,y,z*s)
			var down:float=[.441,.336,.11,.089,.146,.288,.258][j]
			var outline:=[Vector3(x,y-.048,.77*s),corner-Z*.101*s,corner-Y*.067,
				corner-Y*down,corner-Y*down-Z*.045*s]
			if j:
				var coat:=OX if s<0 and j<5 else BURN
				for k in 4:
					var c:Color=[coat,RED if j>2 else PLATE,BLACKENED,STEEL][k]
					p.quad(prev[k],prev[k+1],outline[k+1],outline[k],c)
				var a:Vector3=outline[3]
				var b:Vector3=prev[3]
				pipe(a,b,.018,OX,8)
				var strip:=.026 if j<6 else .018
				beam(prev[1],outline[1],.06,strip,PLATE if s>0 else DUST)
			beam(outline[0],outline[1],.033,.026,RUST if j in [2,5] else IRON)
			var fastener:Vector3=outline[1]-Z*.058*s
			pipe(fastener-Y*.038,fastener+Y*.015,.019,SHINE,6)
			prev=outline
		# Folded corner gussets fix the heavy wings to the shunt frame.
		_break_plate([Vector3(-2.654,.406,1.207*s),Vector3(-2.673,.86,1.225*s),
			Vector3(-2.481,.973,1.317*s),Vector3(-2.403,.683,1.312*s),
			Vector3(-2.492,.412,1.256*s)],Z*s,SCALE_RUST)
		beam(Vector3(-2.523,.632,.676*s),Vector3(-2.593,.733,1.265*s),.096,.094,IRON)
		beam(Vector3(-.989,.544,.681*s),Vector3(-1.055,.903,1.196*s),.087,.12,DULL)
		beam(Vector3(-.709,.596,.881*s),Vector3(-.859,.772,1.046*s),.102,.112,OX)
	# A deep radiator grille sits back behind the sprung rail. The upper
	# steel visor protects both lamps from the vehicle being shoved.
	box(Vector3(-2.454,.852,0),Vector3(.278,.474,1.844),INK,.045)
	for i in 6:
		var y:=.641+.081*i
		beam(Vector3(-2.597,y,-.737),Vector3(-2.597,y,.737),.052,.024,DUST if i%2 else IRON)
	for z in [-.747,-.368,0.,.368,.747]:
		beam(Vector3(-2.619,.621,z),Vector3(-2.602,1.063,z),.044,.043,OX)
	for s:float in S:
		box(Vector3(-2.519,.873,.951*s),Vector3(.155,.301,.39),BLACKENED)
		lamp(Vector3(-2.626,.895,.942*s),.137)
		beam(Vector3(-2.602,1.075,0),Vector3(-2.629,1.043,1.149*s),.164,.062,BURN)
		beam(Vector3(-2.604,.646,0),Vector3(-2.64,.643,1.186*s),.109,.076,SLEEVE)
	# The narrow deck at the front of the blower used to be a black hole.
	_break_plate([Vector3(-2.529,1.069,-.641),Vector3(-2.486,1.081,.632),
		Vector3(-2.088,1.114,.57),Vector3(-2.101,1.12,-.582)],Y,PLATE)
	for j in range(-3,4):
		var z:=j*.126
		beam(Vector3(-2.438,1.089,z),Vector3(-2.219,1.117,z),.056,.026,INK)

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

# The siding's loose buffer pads are carried by individual sliding shanks.
# The broad black wear faces have chamfered corners and a bright, flattened
# contact belt. Rubber rings are visible in the gap at the back of each pad.
func _buffer_head(center:Vector3,s:float):
	var prev:=[]
	for layer in [[.037,.448,.188,.058,.048,IRON],[.011,.487,.239,.068,.072,SCALE_RUST],
			[-.072,.51,.238,.069,.077,BUFFER],[-.103,.493,.222,.062,.057,OX],
			[-.124,.465,.196,.052,.052,STEEL],[-.137,.446,.181,.047,.047,BLACKENED]]:
		var u:float=layer[1]
		var v:float=layer[2]
		var bevel:float=layer[3]
		var nose:float=layer[4]
		var cross_section:=[]
		for pair in [[-u+bevel,-v],[u-nose,-v],[u,-v+nose],[u,v-nose],
				[u-nose,v],[-u+bevel,v],[-u,v-bevel],[-u,-v+bevel]]:
			cross_section.append(center+Vector3(layer[0]+.063*pair[0],pair[1],s*pair[0]))
		if prev:
			p.band(prev,cross_section,layer[5])
		else:
			p.cap(cross_section,IRON)
		prev=cross_section
	p.cap(prev,SLEEVE)
	for row in [[-.034,.137,STEEL],[.014,.053,DUST],[-.064,.044,DULL]]:
		var a:=center+Vector3(-.173,row[0],-.443*s)
		var b:=center+Vector3(-.118,row[0]-.011,.439*s)
		beam(a,b,.01,row[1],row[2])
	# Four recessed fixings stand clear of the face.
	for side:float in S:
		for upper:float in S:
			var at:=center+Vector3(-.148+.023*side,.139*upper,.377*s*side)
			pipe(at+X*.032,at,.029,INK,10)
			pipe(at,at-X*.007,.016,STEEL,6)
	# The sides of each contact pad have two ribs to spread the load.
	for side:float in S:
		var z:=.233*s*side
		var foot:=center+Vector3(.005,.196,z)
		var heel:=foot+Vector3(.192,-.159,0.)
		var low:=foot-Y*.328
		_break_plate([foot,heel,low],Z*s*side,OX,false)

func _break_buffer():
	# Fixed crosshead and two folded outriggers bolted to both ladder rails.
	box(Vector3(-2.672,.553,0),Vector3(.168,.352,2.477),SLEEVE,.022)
	for h in [.358,.749]:
		box(Vector3(-2.675,h,0),Vector3(.239,.068,2.598),BUFFER,.021)
		box(Vector3(-2.791,h-.013,0),Vector3(.017,.031,2.566),OX,.004)
	for s:float in S:
		var root:=Vector3(-2.681,.552,.689*s)
		beam(root+Vector3(.537,-.028,-.19*s),root,.177,.214,IRON)
		beam(root+Vector3(.422,.003,-.145*s),root+Z*.544*s,.094,.114,STEEL)
		var edge:=root+Z*.591*s
		beam(edge-Y*.21,edge+Y*.211,.193,.076,OX)
		# Two brake-cylinder sleeves, exposed ram, compressed rubber donuts.
		pipe(root+X*.076,root-X*.237,.207,IRON,20)
		pipe(root-X*.084,root-X*.131,.237,OX,22)
		pipe(root-X*.132,root-X*.203,.24,BUFFER,22)
		pipe(root-X*.207,root-X*.472,.103,SHINE,18)
		for j in 4:
			var face:=root-X*(.219+.054*j)
			pipe(face,face-X*.034,.159,RUBBER,20)
			pipe(face-X*.034,face-X*.043,.152,DULL,20)
		var shoe:=root-X*.459
		pipe(shoe+X*.079,shoe,.202,OX,20)
		_buffer_head(shoe,s)
		# A removable rubbing shoe below the pads closes the low gap.
		var inner:=Vector3(-3.228,.218,.086*s)
		var outer:=Vector3(-3.104,.239,1.289*s)
		_break_plate([inner,inner+Vector3(.473,.242,0.),
			outer+Vector3(.358,.219,-.127*s),outer],-X,BLACKENED)
		beam(inner,outer,.063,.06,PLATE)
		beam(inner+Y*.045,outer+Y*.045,.039,.058,BUFFER)
		beam(outer+X*.099,edge-Y*.133,.066,.091,DULL)
		for i in 2:
			var runner:=inner.lerp(outer,.272+i*.474)
			beam(runner+X*.046,runner+Vector3(.411,.213,0.),.094,.056,SLEEVE)
		# Chipped diagonal paint runs round the rail ends. The pattern is
		# deliberately broken where the shunter's central lifting eye sits.
		var near:=Vector3(-2.783,.786,.921*s)
		for i in 3:
			var a:=near+Z*(.128*i*s)
			var u:=Vector3(.207,0.,.064*s)
			var v:=Z*.074*s
			p.quad(a,a+u,a+u+v,a+v,INK)
		for z in [.383,.986,1.218]:
			var at:=Vector3(-2.702,.782,z*s)
			pipe(at-Y*.024,at+Y*.022,.022,SHINE,6)
			pipe(at+Y*.022,at+Y*.03,.012,IRON,6)
	# The keeper sits in the gap to keep the lashing from fouling the road.
	box(Vector3(-2.817,.532,0),Vector3(.183,.233,.265),BLACKENED,.043)
	pipe(Vector3(-2.912,.498,-.172),Vector3(-2.912,.498,.172),.044,SILT,12)
	for i in 7:
		var t:=i/6.
		var c:=Vector3(-2.925,.501-.154*sin(PI*t),-.117+.234*t)
		var u:=Z*.032-Y*.071*cos(t*PI)
		var v:=X*.029 if i%2 else Vector3(.0,.028,.018)
		hose([c-u,c+v,c+u,c-v,c-u],.012,OX)
