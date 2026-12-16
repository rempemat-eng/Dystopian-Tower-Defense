extends "res://src/fieldworks.gd"
## Deadwater's beam lift, wind pump and treatment depot. The fixed steelwork
## is batched by site. Only the actual pins and shafts have separate pivots.
const RED:=Color("a43e2b")
const OXIDE:=Color("b4633b")
const TEAL:=Color("428c85")
const SKY:=Color("86afa1")
const LIME:=Color("e5d7ac")
const IRON:=Color("444546")
const STEEL:=Color("9c9786")
const COPPER:=Color("ce8953")
const REPAIR:=Color("c45433")
const PIVOT:=Vector3(0,2.43,0)
const AXLE:=Vector3(-1.24,.996,0)
const STROKE:=.283
# Keep the throws outside the bearings and the pitmen outside the throws.
const CRANK_Z:=.754
const LINK_Z:=.904
const WIND_HUB:=Vector3(0,2.868,.633)
const CABLE_X:=1.861

func build(key:String)->Node3D:
	var root:=Node3D.new()
	root.name=key.capitalize()
	match key:
		"pump":_horse(root)
		"mill":_wind(root)
		"depot":
			_depot()
			# The map faces the bay down the incoming westbound road.
			_part(root,"ReceivingBay").rotation.y=PI
	return root

func _part(root:Node3D,label:String,at:=Vector3.ZERO)->MeshInstance3D:
	for i in colors.size():colors[i]=colors[i].srgb_to_linear()
	var part:=mesh(true)
	part.name=label
	part.position=at
	root.add_child(part)
	verts.clear()
	colors.clear()
	normals.clear()
	return part

func _ladder(p:Vector3,span:float,w:float,steps:int,axis:=X):
	for s in [-1.,1.]:
		var rail:Vector3=p+axis*w*s
		beam(rail,rail+Y*span,.044,.048,IRON)
		pipe(rail+Y*span*.91,rail+Y*span,.031,BRASS,6)
	for i in steps:
		var a:=p+Y*((i+.44)*span/steps)
		beam(a-axis*w,a+axis*w,.031,.04,STEEL if i%3 else OXIDE)

# Short unwelded patches running down the flank of a curved plate.
func _leach(p:Vector3,r:float,count:int,length:float):
	var edge:=ring(p.x,p.y,p.z,r+.006,r+.006,count)
	for i in count/2:
		var origin:=edge[i].lerp(edge[i+1],.47+_j(.16))
		var across:=edge[i].direction_to(edge[i+1])
		var width:=across*(.033+_j(.018))
		var tip:=origin-Y*length*wear.randf_range(.21,.99)
		triangle(origin-width,origin+width,tip,RUST)
		triangle(origin+width*1.12,origin+width*1.47,tip.lerp(origin,.39)+width,OXIDE)

func _horse(root:Node3D):
	# Two sleepers, paired Samson posts and crossed ties. The pump is
	# bolted to a narrow skid; daylight shows between the steel rails.
	for s in [-1.,1.]:
		var rail:Vector3=Z*s*.625
		for x in [-1.54,.173,1.59]:
			block(rail+Vector3(x,.081,0),Vector3(.59,.226,.37),.061,TIMBER,_j(.061))
		beam(rail+Vector3(-2,.246,0),rail+Vector3(2.09,.246,0),.177,.154,IRON)
		beam(rail+Vector3(-2,.332,0),rail+Vector3(2.09,.332,0),.212,.033,RUST)
		for side in [-1.,1.]:
			var foot:Vector3=rail+Vector3(side*.841,.313,0)
			var apex:Vector3=PIVOT+Z*s*.346-Y*.096
			beam(foot,apex,.144,.127,TEAL)
			beam(foot+rail*.127,apex+rail*.127,.036,.162,SKY)
			block(foot+Y*.06,Vector3(.345,.146,.241),.026,CAST)
			pipe(foot+Y*.12+X*side*.12,foot+Y*.17+X*side*.12,.036,STEEL,6)
			beam(foot,apex-Z*s*.694,.061,.066,CAST)
		beam(rail*.853+Vector3(-.53,1.1,0),rail*.853+Vector3(.53,1.1,0),.078,.095,RUST)
	for x in [-1.77,-.86,.865,1.831]:
		beam(Vector3(x,.27,-.657),Vector3(x,.27,.657),.133,.121,CAST)
	pipe(PIVOT-Z*.517,PIVOT+Z*.517,.114,IRON,12)
	for s in [-1.,1.]:
		var a:Vector3=PIVOT+Z*.407*s
		pipe(a,a+Z*.091*s,.181,RUST,12)
		pipe(a+Z*.078*s,a+Z*.14*s,.104,BRASS,8)
		pipe(a+Z*.127*s,a+Z*.158*s,.058,STEEL,6)
	block(AXLE-Y*.289,Vector3(.746,.748,.694),.086,PATINA)
	pipe(AXLE-Z*.404,AXLE+Z*.404,.368,IRON,16)
	pipe(AXLE-Z*CRANK_Z,AXLE+Z*CRANK_Z,.089,STEEL,12)
	for side:float in [-1.,1.]:
		pipe(AXLE+Z*.391*side,AXLE+Z*.485*side,.184,OXIDE,12)
	for j in 8:
		var p:=AXLE+Vector3(-.303+.083*j,.302,0)
		box(p,Vector3(.049,.239-.014*abs(j-4),.646),ENAMEL)
	# Overhung motor and ribbed fan cover at the west end.
	var motor:=Vector3(-1.898,.682,0)
	pipe(motor+X*.167,motor+X*.339,.09,IRON,10)
	pipe(motor+X*.232,motor+X*.271,.114,OXIDE,10)
	block(motor-Y*.262,Vector3(.253,.19,.49),.022,CAST)
	pipe(motor-Z*.36,motor+Z*.36,.203,PATINA,14)
	for i in 7:
		var u:=motor+Z*(i*.088-.298)
		pipe(u,u+Z*.036,.223,TEAL,10)
	pipe(motor+Z*.357,motor+Z*.405,.197,IRON,12)
	for i in 5:
		var g:=motor+Z*.411+Y*(i-2)*.054
		beam(g-X*.145,g+X*.145,.027,.029,STEEL)
	var well:=X*CABLE_X
	for tier in [[.31,.65,.213,IRON],[.62,.816,.168,TEAL],[.799,.89,.226,OXIDE],
			[.865,1.118,.095,IRON],[1.08,1.187,.138,BRASS]]:
		pipe(well+Y*tier[0],well+Y*tier[1],tier[2],tier[3],10)
	pipe(well+Y*.574,well+Y*.574+Z*.81,.11,ENAMEL)
	pipe(well+Y*.574+Z*.78,well+Z*.786,.116,PATINA)
	pipe(well+Y*.569+Z*.526,well+Y*.569+Z*.625,.143,OXIDE)
	# Clean-water surge pot saddled on the near skid, outboard of the
	# walking beam and its hanging rod. The outlet tees into the buried main.
	var pot:=Vector3(1.267,.352,.622)
	pipe(pot,pot+Y*.119,.265,IRON,18)
	pipe(pot+Y*.11,pot+Y*1.15,.244,TEAL,22)
	pipe(pot+Y*1.15,pot+Y*1.25,.244,SKY,22,.156)
	pipe(pot+Y*1.25,pot+Y*1.318,.098,CAST,12)
	for h in [.173,.922,1.126]:
		pipe(pot+Y*h,pot+Y*(h+.038),.258,LIME if h==.922 else STEEL,18)
	pipe(pot+Y*.222,well+Y*.574+Z*.622,.087,SKY,12)
	pipe(pot+Vector3(.308,.222,0),pot+Vector3(.361,.222,0),.127,BRASS,12)
	var sight:=pot+Z*.253
	box(sight+Y*.587,Vector3(.075,.625,.047),CAST)
	box(sight+Y*.513+Z*.028,Vector3(.041,.44,.019),SKY)
	for h in [.262,.89]:
		pipe(pot+Y*h+Z*.226,sight+Y*h+Z*.066,.053,BRASS,8)
	_part(root,"Wellhead")
	# Flanged walking beam. Arc of the horsehead is concentric with the
	# pivot so the polished rod stays vertical across the entire stroke.
	beam(-X*1.472,X*1.59,.198,.285,TEAL)
	for s in [-1.,1.]:
		beam(Vector3(-1.507,s*.141,0),Vector3(1.61,s*.141,0),.401,.051,SKY)
		for x in [-1.283,-.358,.244,1.227]:
			var brace:=Vector3(x,0,s*.117)
			beam(brace-Y*.127,brace+Y*.127,.063,.045,IRON)
	# Replacement strap over the rear splice and witness marks on the
	# walking beam. Both halves ride on the beam, never on the fixed tower.
	var strap:=Vector3(-.817,.176,0.)
	box(strap,Vector3(.512,.029,.389),STEEL)
	for x:float in [-.18,.18]:
		for z:float in [-.139,.139]:
			var pin:=strap+Vector3(x,.012,z)
			pipe(pin,pin+Y*.032,.036,IRON,6)
	for i in 3:
		var at:=Vector3(.644+.139*i,.168,0.)
		beam(at-X*.064-Z*.179,at+X*.064+Z*.179,.055,.008,LIME if i else OXIDE)
	for i in 14:
		var p:=Vector3(_j(1.316),.168,_j(.132))
		triangle(p,p+Vector3(.031,0,.052),p+X*(.061+_j(.133)),RUST)
	pipe(Vector3(-1.24,0,-LINK_Z),Vector3(-1.24,0,LINK_Z),.073,IRON,12)
	for s in [-1.,1.]:
		var pivot:Vector3=Z*.211*s
		var a:=X*CABLE_X
		for j in 11:
			var b:=a.rotated(Z,(j-5)*.081)
			var c:=a.rotated(Z,(j-4)*.081)
			var u:=pivot+b
			var v:=pivot+c
			var inside:=Vector3(1.346,0.,0)+pivot
			triangle(inside,u,v,TEAL if j!=3 else SKY)
			beam(u,v,.049,.054,RUST)
			if s>0:quad(u,v,v-pivot*2.,u-pivot*2.,IRON)
		beam(pivot+X*1.391,pivot+X*1.813,.053,.062,RUST)
		for j in [-1.,1.]:
			var tip:=pivot+a.rotated(Z,j*.398)
			beam(pivot+X*1.34,tip,.054,.049,OXIDE)
			beam(tip,tip-pivot*2.,.066,.059,IRON)
		pipe(pivot+X*1.511,pivot+X*1.511+Z*.052*s,.061,BRASS,6)
	var lever:=_part(root,"Beam",PIVOT)
	# A pair of cast counterweights carry the two offset wrist pins.
	for s in [-1.,1.]:
		var mid:Vector3=Z*CRANK_Z*s
		pipe(mid,mid+Z*.086*s,.161,RUST,12)
		beam(mid-X*.335,mid+X*.35,.091,.172,REPAIR)
		for j in 6:
			var a:Vector3=mid-X.rotated(Z,(j-3)*.2)*.407
			var b:Vector3=mid-X.rotated(Z,(j-2)*.2)*.407
			beam(a,b,.132,.211,RED if j!=3 else OXIDE)
		pipe(mid+X*STROKE,mid+X*STROKE+Z*.157*s,.077,STEEL,8)
		pipe(mid+Z*.067*s,mid+Z*.116*s,.081,BRASS,6)
	_part(root,"Crank",AXLE)
	for s in [-1.,1.]:
		var mid:Vector3=Z*s*LINK_Z
		beam(mid,mid+Y,.077,.073,STEEL)
		for j in [0.,1.]:
			var pin:Vector3=mid+Y*j
			pipe(pin-Z*.052,pin+Z*.052,.095,IRON,10)
			pipe(pin,pin+Z*.079*s,.051,COPPER,6)
	_part(root,"Pitman")
	pipe(Y*.693,Y*1.698,.038,STEEL,8)
	beam(Vector3(0,1.694,-.203),Vector3(0,1.694,.203),.096,.121,IRON)
	for s in [-1.,1.]:
		var low:Vector3=Vector3(0,1.7,s*.166)
		pipe(low,low+Y*.732,.018,TAR,5)
	_part(root,"Bridle")
	stroke(lever,0.)

# Solve the crank-rocker linkage from its four fixed lengths. The same
# pose can be sampled independently by the title and the simulation clock.
static func stroke(lever:Node3D,phase:float):
	var crank:=lever.get_node("../Crank") as Node3D
	var link:=lever.get_node("../Pitman") as Node3D
	var cable:=lever.get_node("../Bridle") as Node3D
	crank.rotation.z=-phase
	var pin:=AXLE+X.rotated(Z,-phase)*STROKE
	var d:=pin.distance_to(PIVOT)
	var arm:=-AXLE.x
	var rod:=PIVOT.y-AXLE.y
	var theta:=acos(clampf((d*d+arm*arm-rod*rod)/(2.*d*arm),-1.,1.))
	lever.rotation.z=atan2(PIVOT.y-pin.y,-pin.x)-theta
	var delta:=PIVOT-X.rotated(Z,lever.rotation.z)*arm-pin
	link.position=pin
	link.rotation.z=atan2(-delta.x,delta.y)
	link.scale.y=rod
	cable.position=Vector3(CABLE_X,lever.rotation.z*CABLE_X,0)

func _wind(root:Node3D):
	# Galvanised angle iron over an old concrete well. Step the bracing
	# pitch down towards the head. Keep the far side open to the sky.
	var base:=[Vector3(-.554,0,-.51),Vector3(.514,0,-.526),
		Vector3(.54,0,.573),Vector3(-.542,0,.542)]
	var hub:=WIND_HUB
	for i in 4:
		var leg:Vector3=base[i]
		var other:Vector3=base[(i+1)%4]
		block(leg+Y*.074,Vector3(.248,.232,.259),.034,PINE,_j(.108))
		var high:=leg*.223+Y*2.51
		var far:=other*.223+Y*2.51
		beam(leg,high,.079,.065,IRON)
		beam(leg*1.05,high+leg*.048,.033,.083,OXIDE if i==2 else STEEL)
		var lo:=leg+Y*.127
		var opposite:=other+Y*.127
		for h in [.43,.75,1.]:
			var u:=leg.lerp(high,h)
			var v:=other.lerp(far,h)
			beam(lo,v,.032,.038,RUST)
			beam(opposite,u,.033,.028,ZINC)
			beam(u,v,.046,.05,IRON)
			lo=u
			opposite=v
	pipe(Y*.056,Y*.477,.191,PATINA)
	pipe(Y*.438,Y*.572,.224,OXIDE)
	pipe(Y*.5,Y*2.652,.047,STEEL,7)
	pipe(Y*.351,Y*.345-X*.64,.074,TEAL)
	pipe(Y*.349-X*.64,Vector3(-.65,-.032,.021),.077,ENAMEL)
	for i in 9:
		var foot:=Vector3(-.287,.233+i*.242,.531-i*.041)
		beam(foot,foot+X*.276,.032,.029,OXIDE if i%2 else ZINC)
	for x in [-.286,-.018]:
		beam(Vector3(x,.125,.548),Vector3(x,2.374,.167),.036,.033,IRON)
	for j in 5:
		box(Vector3(0,2.291+_j(.013),-.295+.146*j),Vector3(.756+_j(.065),.067,.132),TIMBER.lerp(PINE,wear.randf()),_j(.034))
	pipe(Y*2.473,Y*2.866,.116,RUST)
	# Keep the gearbox over the mast, extending just the carrier shaft.
	# Pitched sheet and the trailing hoops must both miss the ladder.
	pipe(hub-Z*.89,hub-Z*.414,.171,PATINA,12)
	pipe(hub-Z*.432,hub-Z*.336,.189,OXIDE,12)
	pipe(hub-Z*.347,hub-Z*.135,.099,IRON)
	pipe(hub-Z*.164,hub-Z*.053,.064,STEEL)
	# Triangular tail truss. An old patch of red enamel is still visible
	# on the fabric between the two reinforcing bars.
	var a:=hub-Z*.837
	var tip:=a+Vector3(.542,.021,-1.066)
	var end:=a+Vector3(.957,.063,-1.614)
	beam(a,end,.06,.055,RUST)
	for s in [-1.,1.]:
		var u:Vector3=tip+Y*.152*s
		var v:Vector3=end+Y*.299*s
		beam(a,u,.033,.032,IRON)
		quad(tip,u,v,end,LINEN)
		quad(tip.lerp(end,.58)+X*.005,u.lerp(v,.58)+X*.005,v+X*.006,end+X*.006,RED)
		beam(u,v,.027,.03,STEEL)
		beam(end,v,.024,.024,IRON)
	_part(root,"WindPump")
	# A curved, pitched sheet for each sail. Two rolled hoops and six
	# spokes run behind the blades. One tip has been replaced in bare zinc.
	for i in 18:
		var angle:=TAU*i/18.
		var dir:=X.rotated(Z,angle)
		var next:=X.rotated(Z,angle+TAU/18.)
		for r in [.432,.949]:
			beam(dir*r-Z*.041,next*r-Z*.041,.019,.026,IRON)
		if i%3==0:
			beam(dir*.126+Z*.013,dir*.94-Z*.062,.034,.045,RUST)
		if i==14:continue
		var edge:=dir.cross(Z)
		var inner:=dir*.391
		var limit:=1.064+_j(.014)
		var tin:Color=[LINEN,STEEL,Color("d5cab1"),Color("cabea4"),OXIDE][i%4 if i!=6 else 4]
		var outer:=inner+dir*(limit-.391)
		var left:=inner-edge*.038
		var right:=outer-edge*.139-Z*.038
		for k in 3:
			var q:=float(k+1)/3.
			var lip:=inner+edge*(.103*q-.038)+Z*(.046*q)
			var rim:=outer+edge*(.277*q-.139)+Z*(.161*q*q-.038)
			var u:=left.lerp(right,.806)
			var v:=lip.lerp(rim,.806)
			quad(left,u,v,lip,tin.darkened(k*.042))
			quad(u,right,rim,v,RED if i not in [2,6,15] else ZINC)
			if k==0:
				beam(left,right,.018,.024,RUST)
				triangle(right+Z*.006,rim+Z*.006,left.lerp(right,.52)+Z*.006,OXIDE)
			left=lip
			right=rim
	pipe(-Z*.102,Z*.071,.195,IRON,16)
	pipe(Z*.066,Z*.158,.178,RED,16,.137)
	pipe(Z*.152,Z*.201,.079,COPPER,8)
	_part(root,"Rotor",hub)

func _depot():
	var core:=Vector3(-.552,0,.073)
	# The old broad black slab is gone. The four feet bear directly on
	# separate stone piers, exposing the crossover and loading lane.
	for ix in [-1.,1.]:
		for iz in [-1.,1.]:
			var p:Vector3=core+Vector3(ix*.703,0,iz*.732)
			var q:Vector3=p+Vector3(-ix*.141,1.394,-iz*.143)
			block(p+Y*.094,Vector3(.399,.258,.413),.066,PINE,_j(.084))
			block(p+Y*.267,Vector3(.272,.156,.261),.042,RUST)
			beam(p+Y*.166,q,.149,.155,IRON)
			beam(p+Z*.086+Y*.284,q+Z*.086,.161,.038,RUST)
			beam(p+Y*.311,q-X*ix*1.124,.076,.079,STEEL)
			beam(p+Y*.32,q-Z*iz*1.178,.073,.084,TIMBER)
		beam(core+Vector3(-.886,1.326,ix*.593),core+Vector3(.886,1.326,ix*.593),.137,.133,IRON)
	pipe(core+Y*.051,core+Y*1.61,.155,TEAL,10)
	pipe(core+Y*.384,core+Y*.384+X*1.108,.143,PATINA,10)
	for x in [.26,.482,.838]:
		var collar:Vector3=core+X*x+Y*.382
		pipe(collar,collar+X*.088,.177,OXIDE,10)
	# Weathered catwalk on a rolled steel rim.
	var low:=ring(core.x,1.394,core.z,1.169,1.169,32)
	var deck:=ring(core.x,1.5,core.z,1.169,1.169,32)
	band(low,deck,CAST)
	cap(deck,TIMBER)
	for i in 32:
		var j:=(i+1)%32
		var p:=deck[i]
		var q:=deck[j]
		quad(p+Y*.011,q+Y*.011,q.lerp(core+Y*1.5,.363),p.lerp(core+Y*1.5,.363),PINE.darkened(_j(.161)))
		# The access bay is on the west quarter, away from the
		# freestanding water meter in front of the tank.
		if i%2 or i==12:continue
		var next:=deck[(i+2)%32]
		beam(p,p+Y*.369,.036,.036,RUST)
		if i==10:continue
		beam(p+Y*.367,next+Y*.365,.036,.041,BRASS if i%3 else LINEN)
		beam(p+Y*.191,next+Y*.193,.027,.027,IRON)
	var out:=(Z-X).normalized()
	var along:=(Z+X).normalized()
	var sole:=core+out*1.229
	block(sole+Y*.053,Vector3(.685,.144,.31),.042,PINE,-PI*.25)
	_ladder(sole+Y*.114,1.774,.211,9,along)
	for side:float in [-1.,1.]:
		var grip:=sole+along*side*.211
		beam(grip+Y*1.444,grip+Y*1.444-out*.146,.049,.048,IRON)
		var post:=deck[10 if side>0. else 14]
		beam(post+Y*.366,grip+Y*1.862,.035,.038,BRASS)
	# A rolled shell in sixteen two-facet courses. Differential enamel
	# fading, seams, a patched front sheet and leaks from the retaining hoop.
	var base:=ring(core.x,1.618,core.z,.942,.942,32)
	var upper:=ring(core.x,3.024,core.z,.942,.942,32)
	for i in 32:
		var j:=(i+1)%32
		var sheet:=ENAMEL.lerp(TEAL,.61+_j(.321))
		if i in [2,3,11]:sheet=PATINA
		quad(base[i],base[j],upper[j],upper[i],sheet)
		if i%2==0:
			beam(base[i],upper[i],.024,.029,SKY if i%6 else RUST)
		if i%3==0:
			var p:=upper[i]
			triangle(p,p.lerp(upper[j],.82),p-Y*.311+Z*.028,RUST)
	_leach(core+Y*2.922,.942,32,.614)
	for trim in [[1.486,1.641,.958,IRON],[1.621,1.722,.966,LIME],
			[1.794,1.855,.963,RUST],[2.032,2.065,.947,SKY],[2.69,2.744,.961,PATINA],
			[2.887,2.963,.97,LINEN],[2.955,3.052,.989,IRON]]:
		var a:=ring(core.x,trim[0],core.z,trim[2],trim[2],32)
		band(a,ring(core.x,trim[1],core.z,trim[2],trim[2],32),trim[3])
	# Raised roof lip, eight seamed panels, vent and a painted water mark.
	var rim_top:=ring(core.x,3.096,core.z,1.012,1.012,32)
	band(ring(core.x,3.029,core.z,1.012,1.012,32),rim_top,TEAL)
	var center:=core+Y*3.226
	var inner:=ring(core.x,3.226,core.z,.687,.687,32)
	cap(inner,TEAL)
	for i in 32:
		var j:=(i+1)%32
		quad(rim_top[i],rim_top[j],inner[j],inner[i],TEAL.darkened(_j(.112)))
		if i%4==0:beam(rim_top[i],inner[i],.029,.026,STEEL)
		if i%6==1:
			var p:=rim_top[i]+Y*.008
			triangle(p,p.lerp(rim_top[j],.47),p.lerp(inner[i],.79),OXIDE)
	var vent:=center-X*.526-Z*.482
	pipe(vent-Y*.167,vent+Y*.088,.141,PATINA,12)
	pipe(vent+Y*.072,vent+Y*.14,.171,OXIDE,12,.09)
	preload("res://src/yard_steel.gd").tank_plate(self,core+Y*2.372,.942,PATINA)
	# Gauge on the flank and an external intake with a plugged cleanout.
	var gauge:=core+Vector3(-.48,1.862,.838)
	beam(gauge,gauge+Y*.951,.112,.044,IRON)
	for j in 8:
		var mid:=gauge+Y*(j*.112+.082)+Z*.037
		beam(mid-X*.046,mid+X*(.065 if j%2 else .026),.024,.031,LIME)
	# Keep the riser outside the rolled catwalk, with the cleanout
	# facing the service yard and the intake socket down in the apron.
	var down:=core+Vector3(-1.329,0,-.214)
	pipe(down-Y*.136,down+Y*2.753,.078,TEAL)
	pipe(down-Y*.057,down+Y*.121,.153,CAST,10)
	pipe(down+Y*2.7,down+Y*2.7+X*.445,.084,ENAMEL)
	for level:float in [1.883,2.475]:
		var bracket:=down+Y*level
		beam(bracket,bracket+X*.44,.058,.05,IRON)
	for h in [.44,1.85,2.44]:pipe(down+Y*h,down+Y*(h+.076),.111,OXIDE)
	var port:=down+Y*.268
	pipe(port,port+Z*.299,.081,PATINA)
	pipe(port+Z*.286,port+Z*.332,.107,OXIDE,12)
	pipe(port+Z*.33,port+Z*.349,.071,CAST,12)
	for j in 4:
		var lug:=port+Z*.328+X.rotated(Z,PI*.5*j)*.085
		pipe(lug,lug+Z*.02,.015,STEEL,6)
	# The truck docks below a leaning corrugated canopy, with one bay
	# open. There is no closed block or painted-in shadow under this roof.
	for x in [.654,1.512]:
		for z in [-.831,.917]:
			var heel:=Vector3(x,0,z)
			beam(heel,heel+Y*1.082,.083,.099,TIMBER)
			beam(heel+Y*.591,heel+Y*1.062-Z*signf(z)*.39,.052,.062,PINE)
			block(heel+Y*.094,Vector3(.196,.22,.184),.033,IRON)
		beam(Vector3(x,1.083,-.94),Vector3(x,1.083,1.07),.115,.122,TIMBER)
		var under:float=1.4-.242*(x-.517)/1.208-.039
		for z in [-.831,.917]:
			beam(Vector3(x,1.106,z),Vector3(x,under,z),.102,.098,TIMBER)
		beam(Vector3(x,under,-.946),Vector3(x,under,1.081),.115,.101,IRON)
	roof(Vector3(.517,1.4,.083),Vector3(1.208,-.242,.014),2.086,[ZINC,ENAMEL,RUST,STEEL,TEAL])
	for j in 7:
		var p:=Vector3(.636+j*.141,.546,1.027+_j(.017))
		box(p,Vector3(.139,1.002,.049),TIMBER.lerp(PINE,wear.randf()),_j(.098))
	beam(Vector3(.574,.251,1.066),Vector3(1.529,1.059,1.075),.065,.089,OXIDE)
	block(Vector3(1.159,.824,1.104),Vector3(.654,.22,.052),.018,PATINA)
	for i in 3:
		var p:=Vector3(.997+i*.159,.742,1.14)
		beam(p,p+Vector3(.095,.161,0),.017,.067,LIME)
	for i in 2:
		var c:=Vector3(.769+i*.409,0,1.336+_j(.081))
		pipe(c,c+Y*.519,.181,RED if i==1 else TEAL,10)
		for h in [.127,.391,.517]:pipe(c+Y*h,c+Y*(h+.034),.191,IRON,10)
		pipe(c+Y*.546,c+Y*.563,.169,OXIDE,10)

# These fittings sit on the existing concrete pads. The pressure vessels
# themselves belong to the terrain batch and are aligned with the road grid.
func waterworks(root:Node3D,kind:String,x:float):
	wear.seed=4857+int(x*100)
	if kind=="boiler":
		_kiln(x>0.)
	else:
		_isolator(x)
		if x<6.0:
			_tanks(x>0.)
		else:
			_motor_shade()
	_part(root,"Plumbing")

# The exposed east intake has no sand filters to shelter its motor.
# A louvred cover clips to its collar and keeps air moving under the lid.
func _motor_shade():
	var centre:=Vector3(.196,1.306,-.137)
	for s:float in [-1.,1.]:
		var edge:=centre+X*s*.299
		var shoe:=edge-Y*.291
		beam(shoe-X*s*.113,shoe,.059,.046,IRON)
		beam(shoe,edge,.035,.038,IRON)
		for side:float in [-1.,1.]:
			beam(edge-Y*.128,edge+Z*side*.17,.026,.027,OXIDE)
		beam(edge-Z*.273,edge+Z*.273,.045,.04,IRON)
	for j in 5:
		var blade:=centre+Z*(j-2)*.12+Y*.031
		var up:=Y*.022-Z*.054
		quad(blade-X*.338+up,blade+X*.338+up,blade+X*.338-up,blade-X*.338-up,STEEL.darkened(.081*j) if j!=2 else PATINA)
		beam(blade-X*.338-up,blade+X*.338-up,.018,.02,RUST)

func _tanks(filters:bool):
	var gap:=1.22 if filters else 1.54
	var h:=1.972 if filters else 1.8
	var r:=.48 if filters else .94
	for s in [-1.,1.]:
		var p:Vector3=X*s*gap
		var head:=p+Y*h
		# Segmented standing seams on the cone. One dark interleaved
		# plate and a brass latch stay readable beside the relief vent.
		var step:=.46 if filters else .83
		var radius:=.22 if filters else .24
		var ledge:=1.82 if filters else 1.58
		for i in 12:
			var v:=X.rotated(Y,(i+.23)*TAU/12.)
			var top:=head+v*radius
			var edge:=p+v*step+Y*ledge
			beam(top,edge,.024,.025,OXIDE if i%3 else PINE)
			var a:=edge+Y*.015
			triangle(a-v*.083,a+v.cross(Y)*.042,a.lerp(top,.51+_j(.39)),RUST)
			if i%2:
				var bolt:=p+Y*(ledge-.104)+v*r
				pipe(bolt-v*.046,bolt+v*.044,.034,STEEL,6)
		# Relief vent on left, inspection meter and impulse line on right.
		var socket:=head+Vector3(.062,s*.026,.012)
		if filters:socket+=Y*.036
		if s<0.:
			pipe(socket-Y*.063,socket+Y*.183,.077,IRON,10)
			pipe(socket+Y*.163,socket+Y*.223,.123,OXIDE,10,.086)
		else:
			var edge:=head+Vector3(.193,.172,-.113)
			pipe(socket-Y*.072,edge,.044,ENAMEL,7)
			pipe(edge-Z*.061,edge+Z*.079,.121,CAST,12)
			pipe(edge+Z*.072,edge+Z*.089,.097,LIME,12)
			beam(edge+Z*.093,edge+Z*.093+Vector3(-.054,.052,0),.016,.019,TAR)
		if filters:
			for y in [.572,1.317]:
				var a:=ring(p.x,y,0,.489,.489,20)
				band(a,ring(p.x,y+.048,0,.489,.489,20),IRON)
			for j in 6:
				var v:=Vector3(p.x,.601+j*.128,.545)
				beam(v-X*.041,v+X*.065,.018,.022,TAR)
		else:
			var elbow:=p+Vector3(s*.653,1.963,.132)
			var inlet:=elbow+Vector3(s*.43,0,.014)
			pipe(elbow-Y*.478,elbow,.079,TEAL)
			pipe(elbow-X*.062*s,inlet+X*.093*s,.085,ENAMEL)
			var toe:=Vector3(inlet.x,0.,inlet.z)
			block(toe,Vector3(.357,.253,.367),.063,STEEL)
			pipe(inlet+Y*.032,toe-Y*.223,.091,PATINA)
			pipe(toe+Y*.104,toe+Y*.192,.143,IRON,10)
			for y in [.24,.97,1.732]:
				pipe(inlet-Y*(y-.07),inlet-Y*y,.113,OXIDE,8)
			for j in [1,3,4,6,9]:
				var a:=p+X.rotated(Y,-TAU*j/24.)*.947
				beam(a+Y*.363,a+Y*1.264,.026,.042,IRON)
			# The apron is split by expansion joints and a grated drain.
			for i in 9:
				var v:=p+Vector3(_j(.762),.083,1.175+_j(.213))
				triangle(v,v+X*.192,v+Z*.092,TIMBER)
		if s<0.:continue
		# Two tank-mounted cable glands carry the gauge link directly.
		# A centre mast here would run through the pump drive.
		var eye:=Vector3(gap-.109,h+.191,-.081)
		var other:=Vector3(-eye.x,eye.y,eye.z)
		for lug:Vector3 in [eye,other]:
			pipe(lug-Y*.212,lug-Y*.151,.063,IRON,9)
			pipe(lug-Y*.161,lug,.033,STEEL,8)
			pipe(lug-X*.046,lug+X*.046,.045,OXIDE,9)
		lead(eye,other,.181,.015)
	if not filters:
		var grate:=Vector3(0,.09,1.223)
		box(grate,Vector3(1.568,.034,.233),CAST)
		for i in 13:
			var p:=grate+Vector3(.119*(i-6),.026,0)
			beam(p-Z*.123,p+Z*.123,.053,.021,ZINC if i%3 else RUST)
		for s in [-1.,1.]:
			beam(Vector3(.847*s,.083,.895),Vector3(.847*s,.083,1.445),.021,.012,TAR)

# One compact pump between vessels. The pipe enters the inner cheek of
# each vessel and jogs forward to a manual shutoff on the aisle side.
# Keep the entire drive and hand clearance inside the narrowest gap.
const HAND_CENTRE:=Vector3(-.174,1.016,.512)
const HAND_RADIUS:=.183
const GRIP:=.018
const STARTER:=Vector3(.449,1.055,.686)
const MOTOR:=Vector3(.196,.562,-.137)

func _isolator(x:float):
	var free:=x>6.
	var skid:=Vector3(0.,.109,.117)
	block(skid,Vector3(2.62 if free else 1.09,.194,1.24),.071,IRON)
	block(skid+Y*.099,Vector3(2.51 if free else 1.039,.044,1.168),.055,CAST)
	for s:float in [-1.,1.]:
		var last:=1.202 if free else (.85 if x>0. else .654)
		var inlet:=Vector3(last*s,.479,.173)
		var elbow:=Vector3(.454*s,inlet.y,inlet.z)
		var front:=Vector3(elbow.x,elbow.y,HAND_CENTRE.z)
		pipe(inlet,elbow,.101,PATINA,14)
		pipe(elbow,front,.101,PATINA,14)
		pipe(front,front-X*s*.466,.102,TEAL,14)
		for p:Vector3 in [elbow,front]:
			pipe(p-Y*.096,p+Y*.096,.112,ENAMEL,14)
		var flange:=Vector3(.514*s,inlet.y,inlet.z)
		pipe(flange-X*.029,flange+X*.029,.143,OXIDE,14)
		for i in 6:
			var bolt:=flange+Y.rotated(X,i*TAU/6.)*.118
			pipe(bolt-X*.044,bolt+X*.044,.014,STEEL,6)
		# Adjustable shoes bolt the manifold down at the two front bends.
		block(front-Y*.18,Vector3(.125,.196,.156),.014,IRON)
		if free:
			# The intake's connections rise through the plinth. The west
			# flange meets the delivery main from the filter station.
			pipe(inlet-Y*.536,inlet+Y*.056,.121,PATINA,12)
			pipe(inlet-Y*.271,inlet-Y*.214,.163,CAST,14)
			if s<0.:
				var tie:=Vector3(-1.27,.225,.41)
				pipe(inlet-Y*.253,tie,.105,TEAL,12)
				pipe(tie-X*.038,tie+X*.031,.133,OXIDE,12)
	# Ribbed motor and short coupling behind the delivery branch.
	var p:=MOTOR
	pipe(p-Y*.347,p-Y*.238,.261,IRON,16)
	pipe(p-Y*.24,p+Y*.062,.239,TEAL,16)
	pipe(p+Y*.041,p+Y*.145,.135,CAST,12)
	pipe(p+Y*.129,p+Y*.493,.213,PATINA,16)
	pipe(p+Y*.466,p+Y*.532,.244,ENAMEL,16,.224)
	pipe(p+Y*.519,p+Y*.557,.179,IRON,14)
	for i in 13:
		var rib:=p+X.rotated(Y,(i+.17)*TAU/13.)*.217
		beam(rib+Y*.136,rib+Y*.455,.029,.03,SKY if i%4 else ENAMEL)
	for j in 5:
		var vent:=p+Y*.561+Z*(j-2)*.054
		var r:=.147-.018*absf(j-2)
		beam(vent-X*r,vent+X*r,.023,.019,STEEL)
	var outlet:=Vector3(p.x,.479,p.z)
	pipe(outlet,outlet+Z*.65,.111,PATINA,12)
	pipe(outlet+Z*.297,outlet+Z*.344,.14,OXIDE,14)
	# Grip at waist height. A single cut of bare metal catches the light.
	var seat:=Vector3(HAND_CENTRE.x,.479,HAND_CENTRE.z)
	pipe(seat-Y*.133,seat+Y*.14,.143,STEEL,14)
	pipe(seat+Y*.119,seat+Y*.159,.161,IRON,14)
	pipe(seat+Y*.156,seat+Y*.298,.117,PATINA,14,.063)
	pipe(seat+Y*.282,seat+Y*.344,.076,OXIDE,12)
	pipe(seat+Y*.327,HAND_CENTRE,.031,STEEL,10)
	pipe(HAND_CENTRE-Y*.041,HAND_CENTRE+Y*.019,.054,RED,12)
	pipe(HAND_CENTRE+Y*.018,HAND_CENTRE+Y*.034,.026,BRASS,6)
	for i in 24:
		var a:=X.rotated(Y,TAU*(i+.73)/24.)*HAND_RADIUS
		var b:=a.rotated(Y,TAU/24.)
		pipe(HAND_CENTRE+a,HAND_CENTRE+b,GRIP,STEEL if i==17 else RED,8)
		if i%6==0:pipe(HAND_CENTRE+a,HAND_CENTRE-Y*.019,.013,RED,7)
	# The armoured service riser enters the panel from the footing.
	beam(STARTER-Y*.842,STARTER-Y*.142,.061,.071,ENAMEL)
	block(STARTER,Vector3(.188,.304,.121),.022,IRON)
	box(STARTER+Z*.064,Vector3(.153,.254,.014),OXIDE)
	for j in 3:
		var key:=STARTER+Z*.072+Y*(j-1)*.067
		pipe(key,key+Z*.014,.021,LINEN if j==0 else RED,8)
	lead(STARTER-Z*.056,p+Z*.178+Y*.28,.154,.014)

func _kiln(east:bool):
	# Split refractory blocks and a firebrick repair. The oxide crust
	# breaking over the melt has a different outline at each basin.
	var bowl:=Vector3(-.18,1.22,.28)
	for i in 19:
		var a:=TAU*i/19.
		var d:=X.rotated(Y,a)
		var b:=X.rotated(Y,a+.307)
		var p:=bowl+d*.69
		beam(p-Y*.081,bowl+b*.69-Y*.081,.087,.093,TIMBER if i%4 else OXIDE)
		var slag:=bowl+d*(.398+_j(.073))+Y*.024
		var tip:=slag-d*(.083+_j(.078))
		triangle(slag,bowl+b*.52+Y*.018,tip,REPAIR if i%3 else BRASS)
		triangle(slag,tip,bowl+d*.561+Y*.01,RED)
		if i%3==0:
			var rivet:=p-Y*.091
			pipe(rivet,rivet+d*.062,.037,STEEL,6)
	for i in 2:
		var stack:=Vector3(-.99+i*1.98,0,-.51)
		var h:=2.67-i*.57
		for j in 3:
			var root:=stack+Y*1.051+X.rotated(Y,j*TAU/3.)*.271
			beam(root,stack+Y*1.596,.058,.057,OXIDE)
		var lip:=stack+Y*(h-.131)
		pipe(lip,lip+Y*.036,.196,CAST,12)
		# Short exhaust duct leaves the back of the fan case.
		var port:=stack+Y*1.218
		var elbow:=port+Z*.477
		pipe(port,elbow,.102,IRON)
		# The left elbow lands on the feed. The right meets the
		# fan through its rear casing, clear of the cooling slats.
		pipe(elbow+Y*.032,elbow-Y*(.597 if i==0 else .494),.106,RUST)
		pipe(elbow-Z*.16,elbow-Z*.079,.124,STEEL)
		var brace:=stack+Y*(h-.406)
		beam(brace,Vector3(stack.x+(-.249 if i==0 else .275),.163,.367),.032,.037,IRON)
	var lever:=Vector3(1.231,.759,.826)
	beam(lever,lever+Vector3(.042,.384,-.071),.043,.046,BRASS)
	pipe(lever+Y*.339-Z*.064,lever+Y*.411-Z*.078,.066,RED,8)
	if east:
		_ladder(Vector3(1.004,.158,.822),.976,.142,5)
	else:
		var rail:=Vector3(.932,1.173,.762)
		for s in [-1.,1.]:
			var a:Vector3=rail+X*.371*s
			beam(a-Y*.98,a,.042,.041,IRON)
		beam(rail-X*.394,rail+X*.371,.056,.046,OXIDE)
		lead(rail-X*.359,rail+X*.314,.184,.022)
