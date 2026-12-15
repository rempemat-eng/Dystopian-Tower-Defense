extends "res://test/dry_road/shop.gd"
## A Board inspector's coach. The district still has coachbuilders, stores of
## black stove enamel and the dies to roll a skirt around a replacement wheel.
## Keep the old brass bead, side steps, three passenger doors and glazed lights.
const STOVE:=Color("2d2c30")
const EBONY:=Color("22232a")
const TOP:=Color("272b2c")
const REFLECT:=Color("47454a")
const LIP:=Color("675649")
const STRIPE:=Color("bc9762")
const BRASS:=Color("bb8a4d")
const NICKEL:=Color("d0b084")
const STRAW:=Color("e0cda4")
const HEARTH:=Color("3c3231")
const TREAD:=Color("383330")
const CLEAR:=Color("141b1c")
const H:=.47
const AXLES:=[-1.748,1.72]

func build():
	box(Vector3(0,.471,0),Vector3(4.91,.19,1.21),INK,.049)
	for i in 2:
		var axle:float=AXLES[i]
		pipe(Vector3(axle,H,-.94),Vector3(axle,H,.94),.114,IRON)
		for s:float in S:
			# The skirted rear wheels use the narrower coach rims. Leave
			# working clearance between the hub covers and the return bead.
			wheel(Vector3(axle,H,s*(.872 if i else .892)),H,.244 if i else .313,s,LIP)
			_chief_wing(axle,i==1,s)
	_chief_coach()
	_chief_canopy()
	_chief_shell()
	for s:float in S:
		_chief_seams(s)
		_chief_step(s)
		_chief_visor(s)
	_chief_badge()
	# A fitted brass-edged call board, legible over the coach roof. Keep
	# the long centre stripe clear and leave the pennant in command.
	var c:=Vector3(.671,1.884,0.)
	for side:float in S:
		var pin:=c+Z*.401*side
		box(pin,Vector3(.454,.09,.061),LIP)
		pipe(pin-Y*.081,pin+Y*.115,.032,NICKEL)
	var heel:=c+Y*.083
	var crown:=heel+X*.061+Y*.169
	beam(heel-Z*.456,heel+Z*.456,.171,.059,BRASS)
	beam(crown-Z*.433,crown+Z*.433,.104,.041,NICKEL)
	for side:float in S:
		var l:=heel+Z*.444*side
		var r:=crown+Z*.418*side
		beam(l,r,.063,.074,BRASS)
		var x:=side*.041
		p.quad(heel-Z*.434+X*x,crown-Z*.417+X*x,crown+Z*.417+X*x,heel+Z*.434+X*x,STOVE)
		# Three slashes, identical on both directions of approach.
		for i in 3:
			var foot:=heel+Z*(i-1)*.168+X*(x+side*.008)
			var tip:=foot+(crown-heel)+Z*.081
			p.quad(foot-Z*.021,tip-Z*.021,tip+Z*.024,foot+Z*.024,STRAW)

# Hand-rolled bands interpolate normals across stations without rounding the
# window frame, coach line or the lower return of the wing. Winding follows
# the visible side to avoid reverse lighting on the offside panels.
func _chief_finish(rings:Array,colors:Array,axis:Vector3,flip:=false):
	var n:int=rings.size()
	var m:int=rings[0].size()
	var normals:=[]
	for i in n:
		var strip:=PackedVector3Array()
		for j in m:
			var a:Vector3=rings[mini(n-1,i+1)][j]-rings[maxi(0,i-1)][j]
			var b:Vector3=rings[i][mini(m-1,j+1)]-rings[i][maxi(0,j-1)]
			var normal:=b.cross(a).normalized()
			if flip:normal=-normal
			strip.append(normal)
		normals.append(strip)
	for i in n-1:
		for j in m-1:
			var paint:Color=colors[mini(colors.size()-1,j)]
			for index in ([0,2,1,2,3,1] if flip else [0,1,2,2,1,3]):
				var row:int=i+(index&1)
				var col:int=j+(index>>1)
				p.verts.append(rings[row][col])
				p.normals.append(normals[row][col])
				p.colors.append(paint)
	if axis==Vector3.ZERO:return
	for i in [0,n-1]:
		var centre:Vector3=(rings[i][0]+rings[i][-1])*.5
		for j in m-1:
			var a:Vector3=rings[i][j]
			var b:Vector3=rings[i][j+1]
			var face:Vector3=(b-centre).cross(a-centre)
			if face.length_squared()<1.e-12:continue
			if (face.dot(axis)>0)==(i>0):p.triangle(centre,a,b,colors[j])
			else:p.triangle(centre,b,a,colors[j])

func _chief_coach():
	# Profiles cut across the chassis at the toe, radiator, cowl and boot.
	# Wide at the doors, narrow through the louvres. A flush dress strip
	# follows the pressed ridge of the bonnet into the armoured glass apron.
	var sections:=[
		[-2.495,.443,.91,.373],[-2.424,.44,1.09,.421],[-2.29,.43,1.228,.489],
		[-2.04,.426,1.259,.52],[-1.32,.42,1.312,.581],[-.897,.42,1.318,.629],
		[-.801,.412,1.31,.692],[-.69,.397,1.292,.777],[-.60,.392,1.29,.8],
		[.335,.39,1.292,.8],[1.219,.404,1.279,.802],[1.62,.432,1.264,.765],
		[1.942,.457,1.224,.737],[2.195,.458,1.16,.695],[2.435,.467,1.057,.624],
		[2.54,.487,.934,.578],[2.557,.518,.775,.523]]
	var rings:=[]
	for section in sections:
		var x:float=section[0]
		var h:float=section[2]
		var y:float=section[1]
		var w:float=section[3]
		var inner:=minf(w,.689) if x>=1.219 and x<=2.195 else w
		var line:=[Vector3(x,y,0)]
		for s:float in S:
			var row:=[Vector3(x,y,inner*.88*s),Vector3(x,y+.03,inner*.967*s),Vector3(x,y+.105,inner*s),
				Vector3(x,h-.203,inner*s),Vector3(x,h-.106,w*.995*s),Vector3(x,h-.056,w*.948*s),
				Vector3(x,h-.019,w*.814*s),Vector3(x,h-.006,w*.616*s),Vector3(x,h-.005,.195*s),
				Vector3(x,h,.163*s)]
			line.append_array(row if s<0 else [])
			if s>0:
				row.reverse()
				line.append_array(row)
		line.append(Vector3(x,y,0))
		rings.append(line)
	_chief_finish(rings,[HEARTH,LIP,EBONY,STOVE,STOVE,STOVE,TOP,TOP,TOP,NICKEL,STRAW,NICKEL,
							TOP,TOP,TOP,STOVE,STOVE,STOVE,EBONY,LIP,HEARTH],X)
	# Rear luggage door, two tail lamps and the duty step to reach it.
	box(Vector3(2.553,.665,0),Vector3(.057,.259,.773),EBONY,.021)
	box(Vector3(2.587,.67,0),Vector3(.018,.135,.382),LIP,.008)
	box(Vector3(2.603,.673,0),Vector3(.038,.041,.147),NICKEL,.008)
	for s:float in S:
		box(Vector3(2.554,.623,.669*s),Vector3(.115,.128,.162),INK)
		box(Vector3(2.615,.64,.669*s),Vector3(.033,.073,.129),Color("872e23"))
		beam(Vector3(2.38,.48,.39*s),Vector3(2.69,.426,.493*s),.061,.087,STEEL)
	box(Vector3(2.655,.435,0),Vector3(.146,.132,1.96),LIP,.031)
	box(Vector3(2.713,.473,0),Vector3(.056,.035,1.92),NICKEL)

func _chief_canopy():
	# This crown is one rolling seam, not a second box on top of the shell.
	var hoops:=[]
	for section in [[-.759,1.284,.60],[-.656,1.466,.67],[-.49,1.736,.706],
			[-.408,1.796,.723],[-.216,1.846,.729],[.169,1.872,.737],[.787,1.872,.738],
			[1.24,1.844,.738],[1.458,1.802,.721],[1.651,1.716,.711],
			[1.787,1.605,.694],[1.972,1.366,.675],[2.059,1.15,.661]]:
		var x:float=section[0]
		var y:float=section[1]
		var w:float=section[2]
		var row:=[]
		for s:float in S:
			var line:=[Vector3(x,minf(1.079,y-.234),s*(w+.041)),Vector3(x,minf(1.199,y-.206),s*(w+.034)),
				Vector3(x,y-.185,s*w),Vector3(x,y-.104,s*(w-.011)),Vector3(x,y-.043,s*(w-.059)),
				Vector3(x,y-.016,s*(w-.144)),Vector3(x,y-.004,s*.235),Vector3(x,y,s*.205)]
			if s>0:line.reverse()
			row.append_array(line)
		hoops.append(row)
	_chief_finish(hoops,[STOVE,STOVE,STOVE,TOP,TOP,TOP,BRASS,STRAW,BRASS,TOP,TOP,TOP,STOVE,STOVE,STOVE],X)
	# Two independently hinged shutters. A small sight gap, no blue glow.
	for s:float in S:
		var a:=Vector3(-.907,1.304,.009*s)
		var b:=Vector3(-.564,1.748,.009*s)
		var c:=Vector3(-.53,1.706,.663*s)
		var d:=Vector3(-.803,1.304,.737*s)
		for run in [[0.,.13,TOP],[.13,.164,BRASS],[.164,.451,CLEAR],[.451,.483,STRIPE],[.483,1.,REFLECT]]:
			var first:float=run[0]
			var last:float=run[1]
			var pad:=Vector3(-.026,.021,0) if first>.451 else Vector3.ZERO
			var lo:=a.lerp(b,first)+pad
			var hi:=a.lerp(b,last)+pad
			p.quad(lo,hi,d.lerp(c,last)+pad,d.lerp(c,first)+pad,run[2])
		# The deep rolled return behind the shutter must not break the slit.
		# An outer A-post joins it to the rearward side glazing.
		p.quad(d,c,Vector3(-.368,1.688,.736*s),Vector3(-.664,1.303,.797*s),STOVE)
		p.quad(d,a,a-Y*.083,d-Y*.083,EBONY)
		p.quad(c,b,b+X*.086,c+Vector3(.141,-.046,.026*s),STOVE)
		beam(a,b,.018,.023,BRASS)
		beam(c,d,.034,.027,LIP)
		beam(c,b,.018,.029,NICKEL)
		beam(a.lerp(b,.483)-X*.038,d.lerp(c,.483)-X*.038,.034,.031,NICKEL)
		pipe(b-X*.019,c-X*.019,.017,BRASS,9)
		for k in 4:
			var stud:=b.lerp(c,.134+k*.245)-X*.019
			pipe(stud,stud-X*.027,.013,NICKEL,7)

func _chief_visor(s:float):
	# Narrow safety glass with a brass gasket inside the two side shutters.
	for data in [[-.664,-.368,.359,.343],[.402,.419,1.226,1.153]]:
		var a:=Vector3(data[0],1.303,.797*s)
		var b:=Vector3(data[1],1.688,.736*s)
		var c:=Vector3(data[3],1.688,.74*s)
		var d:=Vector3(data[2],1.303,.796*s)
		p.quad(a,b,c,d,EBONY if s>0 else HEARTH)
		for i in [[a,b],[b,c],[c,d],[d,a]]:
			pipe(i[0],i[1],.011,STRIPE,7)
		var mid:=a.lerp(b,.508)
		var end:=d.lerp(c,.508)
		var panel:=mid.lerp(end,.5)+Z*.011*s
		var w:float=mid.distance_to(end)*.715
		for row in [[.114,STRIPE,.005],[.08,CLEAR,.014]]:
			var h:float=row[0]*.5
			var v:=Vector3(0,h,-.163*s*h)
			var u:=X*(w*.5-h*.51)
			var q:Vector3=panel+Z*s*float(row[2])
			p.quad(q-u-v,q-u+v,q+u+v,q+u-v,row[1])
	beam(Vector3(1.153,1.688,.74*s),Vector3(1.622,1.574,.718*s),.02,.021,STRIPE)
	beam(Vector3(1.622,1.574,.718*s),Vector3(1.811,1.306,.722*s),.02,.021,STRIPE)

func _chief_seams(s:float):
	var edge:=Vector3(-.795,1.212,.714*s)
	pipe(edge,Vector3(-.589,1.228,.81*s),.016,NICKEL)
	pipe(Vector3(-.589,1.228,.81*s),Vector3(1.351,1.208,.805*s),.016,STRIPE)
	var a:=Vector3(-2.305,1.147,.483*s)
	var b:=Vector3(-.806,1.221,.681*s)
	pipe(a,b,.017,NICKEL)
	for i in 5:
		var u:=Vector3(-1.91+.069*i,1.019-i*.051,s*(.53+.005*i))
		var v:=Vector3(-.851,1.073-i*.051,.675*s)
		beam(u,v,.038,.052,INK)
		pipe(u+Y*.018+Z*.019*s,v+Y*.018+Z*.019*s,.009,STRIPE,7)
	for x in [-.615,.389,1.219]:
		var heel:=.484 if x<1. else .89
		beam(Vector3(x,heel,.804*s),Vector3(x,1.206,.804*s),.013,.013,INK)
		beam(Vector3(x+.011,heel,.805*s),Vector3(x+.011,1.206,.805*s),.007,.008,LIP)
		if x>0:
			box(Vector3(x-.14,1.106,s*.812),Vector3(.189,.04,.034),HEARTH)
			pipe(Vector3(x-.212,1.118,s*.846),Vector3(x-.072,1.118,s*.846),.016,NICKEL)
			box(Vector3(x-.083,1.108,s*.831),Vector3(.051,.045,.058),BRASS)
		else:
			for y in [.638,1.066]:
				pipe(Vector3(x,y,.82*s),Vector3(x,y+.084,.82*s),.016,BRASS,8)
	tally(Vector3(-.097,.868,.815*s),.452,.42,s)
	# Thin trail of ochre over the lower doors, deliberately below the ticket.
	var rng:=RandomNumberGenerator.new()
	rng.seed=801 if s>0 else 649
	for i in 185:
		var x:=rng.randf_range(-.677,1.054)
		var at:=Vector3(x,.489+pow(rng.randf(),3.)*.193,.802*s)
		var w:=rng.randf_range(.004,.027)
		p.triangle(at-X*w,at+X*w,at+Vector3(w*.3,rng.randf_range(.003,.019),0),LIP if i%5 else BRASS)

func _chief_step(s:float):
	var a:=Vector3(-.779,.434,.908*s)
	var b:=Vector3(1.045,.434,.908*s)
	box(a.lerp(b,.5),Vector3(1.927,.09,.262),STEEL,.032)
	pipe(a+Z*.133*s,b+Z*.133*s,.023,NICKEL)
	for i in 3:
		box(a.lerp(b,.47)+Vector3(0,.047,(i-1)*.054*s),Vector3(1.798,.012,.018),LIP,.004)
	for i in 8:
		var at:=a.lerp(b,i/7.)+Z*.11*s
		box(at,Vector3(.021,.071,.031),BRASS)

func _chief_wing(axle:float,back:bool,s:float):
	# Flared fronts sweep back into the step. Rear tyres run inside a removable
	# pressed-metal gaiter with a separate rock guard at the sill.
	var rings:=[]
	var lip:=[]
	var hem:=[]
	for i in 33:
		var u:=i/32.
		var t:=PI-PI*u
		var c:=cos(t)
		var h:=sin(t)
		var extent:=.619 if back else .574
		var tail:=pow(maxf(c,0.),3.)*(.291 if back else .433)
		var x:=axle+c*extent+tail
		var y:=H+h*(extent+.015)
		var w:=1.114-.086*tail
		var q:=Vector3(x,y,w*s)
		var dr:=Vector3(c,h,0)
		rings.append([q+dr*.105-Z*.538*s,q+dr*.147-Z*.308*s,
			q+dr*.148-Z*.184*s,q+dr*.129-Z*.102*s,q+dr*.094-Z*.052*s,
			q+dr*.041-Z*.01*s,q-Z*.002*s,q-dr*.024-Z*.003*s,q-dr*.025-Z*.079*s])
		lip.append(q-dr*.006)
		hem.append(q+dr*.124-Z*.099*s)
	_chief_finish(rings,[STOVE,TOP,TOP,REFLECT,TOP,STOVE,LIP,EBONY],Vector3.ZERO,s<0)
	hose(lip,.011,BRASS)
	hose(hem,.008,LIP)
	# Inner lip shadows terminate at the springing plane.
	for i in [0,32]:
		var ring:Array=rings[i]
		for j in 8:
			p.quad(ring[j],ring[j+1],ring[j+1]-Y*.081,ring[j]-Y*.081,LIP)
	if back:
		var sill:=[]
		var a:Vector3=lip[0]
		var b:Vector3=lip[32]
		for i in 32:
			var v:Vector3=lip[i]-Z*.022*s
			var w:Vector3=lip[i+1]-Z*.022*s
			var u:=Vector3(v.x,.427,v.z)
			var t:=Vector3(w.x,.427,w.z)
			p.quad(u,v,w,t,STOVE)
			sill.append(u)
		hose(sill,.031,LIP)
		pipe(a-Y*.039,b-Y*.039,.012,NICKEL)
		for x in [1.211,1.789,2.33]:
			var stud:=Vector3(x,.481,(1.1-.06*maxf(0,x-2.08))*s)
			pipe(stud-Z*.053*s,stud+Z*.009*s,.014,BRASS,6)

func _chief_shell():
	# Horseshoe grille follows the rake of the radiator.
	var trim:=[]
	for i in 25:
		var t:=float(i)*PI/24.
		trim.append(Vector3(-2.514+.077*sin(t),1.063+.138*sin(t),.371*cos(t)))
	var left:=Vector3(-2.694,.418,.352)
	var right:=Vector3(-2.694,.418,-.352)
	trim.push_front(left)
	trim.append(right)
	for i in trim.size()-1:
		var a:Vector3=trim[i]
		var b:Vector3=trim[i+1]
		p.quad(a,a+X*.16,b+X*.16,b,LIP)
		p.triangle(Vector3(-2.693,.424,0),a,b,CLEAR)
	hose(trim,.043,BRASS)
	for i in 15:
		var t:=acos((i-7.)/8.)
		var high:=Vector3(-2.526+.076*sin(t),1.064+.13*sin(t),.365*cos(t))
		var foot:=Vector3(-2.715,.436,.341*cos(t))
		pipe(foot,high,.011 if i!=7 else .019,NICKEL,8)
	for s:float in S:
		var mount:=Vector3(-2.387,.876,.553*s)
		pipe(mount+X*.225,mount,.107,HEARTH,18,.144)
		pipe(mount,mount-X*.034,.148,NICKEL,22)
		lamp(mount-X*.05,.113)
		beam(Vector3(-2.15,.473,.423*s),Vector3(-2.724,.408,.51*s),.116,.105,IRON)
		pipe(Vector3(-2.81,.312,.488*s),Vector3(-2.755,.607,.488*s),.049,BRASS)
		beam(Vector3(-2.765,.439,.435*s),Vector3(-2.716,.439,1.06*s),.087,.123,BRASS)
		pipe(Vector3(-2.812,.461,.435*s),Vector3(-2.76,.461,1.056*s),.016,NICKEL)
		box(Vector3(-2.698,.431,1.058*s),Vector3(.144,.12,.064),HEARTH)
	box(Vector3(-2.762,.436,0),Vector3(.091,.126,.951),BRASS,.023)
	box(Vector3(-2.808,.466,0),Vector3(.026,.043,.944),NICKEL,.007)

func _chief_badge():
	# The red right-of-way flag is deliberately on the offside mudguard.
	var root:=Vector3(-1.805,1.174,-.918)
	var top:=root+Vector3(.043,1.005,-.021)
	pipe(root-Y*.074,root+Y*.084,.034,BRASS)
	pipe(root,top,.018,BRASS,9)
	pipe(top,top+Y*.033,.019,NICKEL)
	var last:=top-Y*.039
	var low:=last-Y*.389
	var cloth:=p.verts.size()
	for i in 6:
		var k:float=(i+1.)/6.
		var hi:=top+Vector3(.922*k,-.038-.127*k+.049*sin(k*5.),.084*sin(k*9.))
		var lo:=hi-Y*(.389-.166*k-.124*maxf(0.,(k-.816)*5.43))
		p.quad(last,hi,lo,low,Color("b64e2f") if i!=3 else STRAW)
		last=hi
		low=lo
	joint(cloth,"flag",top)
