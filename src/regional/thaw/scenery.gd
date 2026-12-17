extends "res://src/regional/site.gd"
## Boiler watch 04. The hard curve around each return pond follows the
## edge of the old cinder bed. Snow carries across the bank from the right.
const Form=preload("res://src/regional/thaw/register.gd")
const Stock=preload("res://src/regional/thaw/stock.gd")
const Steel=preload("res://src/yard_steel.gd")
const Geo=preload("res://src/geology.gd")
const Coat=preload("res://src/traffic_paint.gd")
const B=preload("res://src/fieldworks.gd")
const Local=preload("res://src/regional/regions/site_kit.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const BLACK=Color("222728")
const TAR=Color("343738")
const CAST=Color("575453")
const STONE=Color("69635c")
const SOOT=Color("443836")
const CINDER=Color("65574d")
const RUST=Color("9d4e30")
const BRICK=Color("7e3929")
const COPPER=Color("b66a40")
const AMBER=Color("da9c48")
const LIMESTONE=Color("b9aea1")
const PALE=Color("e1d8bd")
const MILK=Color("d4d8d1")
const ICE=Color("aebac1")
const FROST=Color("8498a3")
const BLUE=Color("455f6b")
const TARN=Color("406161")
const PINE=Color("384c4a")
const WHITE=Color("e0dfd6")
const OIL=Color("c38533")
var field:=Geo.new(1391)
var rng:=RandomNumberGenerator.new()
var gauge:MeshInstance3D
var witness:MeshInstance3D
var plate:MeshInstance3D
var fans:Array=[]
var speeds:=[0.,0.]
var rooms:Array=[]
var open:Array=[]
var spray:Array=[]
var stacks:Array=[]
var latches:Array=[]
var cases:={}
var first_boiler:Node3D
var stain:=Coat.new()
var old_time:=0.
var previous:=0
var warning:=0.
var quality:=2
var duty:=-1

func light(sun,camera):
	sun.position=Vector3(-19.,12.5,9.4)
	sun.light_color=Color("ffe5c7")
	sun.light_energy=1.13
	camera.environment.ambient_light_color=Color("bfd8ef")
	camera.environment.ambient_light_energy=.55

func _fd_finish(batch,path:Array,layer:float):
	_FDWear.new(true).lay(batch,path,.032+layer,FROST,LIMESTONE,829,[127,276,345])

func _r(a:float,d:float)->float:
	return rng.randf_range(a,d)

# Wind comes off the railhead, leaving long streaks on the flat and
# cool, deep snow in the lee of the rock. Cinder is concentrated where
# the plough crosses the boiler apron. Keep the return road readable.
func _snow(p:Vector3,n:float,grain:float)->Color:
	var crosswind:=Vector3(p.x*.23,0.,p.z+.13*p.x+.16*n)
	var drift:=field._grain(crosswind,.514)
	var compact:=smoothstep(-.62,.439,n+.264*grain+.318*drift)
	var c:=Color("737573").lerp(ICE,compact)
	var crown:=smoothstep(-.222,.53,n+.582*drift)
	c=c.lerp(MILK,crown*.7)
	var ash:=1.-smoothstep(1.6,5.87,Vector2(p.x+17.96,(p.z+4.408)*1.67).length()+grain)
	c=c.lerp(CINDER,.534*ash)
	var toe:=smoothstep(10.856,12.797,absf(p.z)+grain*.314)
	return c.lerp(BLUE,.446*toe).darkened(.055)

# Wind lips on the scree. The undercut is anchored below the snow layer.
# No ridge above the heated shoulder, the oil store or a boiler doorway.
func _banks(b:B):
	# Keep the lee bank continuous with the shale behind it. Height
	# follows the fractured shelf, while thin tongues advance over the ice.
	for side:float in [-1.,1.]:
		var row_prev:=[]
		var inward:=-Z*side
		for i in 252:
			var p:=Vector3(-26.+i*.198,-.081,side*12.398)
			var cut:=field._grain(p,.467)
			var pocket:=field._grain(p,.982)
			var drift:=field._grain(p,.126)
			var raised:=smoothstep(-.52,.67,pocket*.38+cut+drift)
			var depth:=.19+.733*raised+cut*.167
			var h:=.127+.246*raised+drift*.12
			# Leave the melted lane and the back of the boiler free.
			if side>0.:depth*=.59
			if p.x>18. and side>0.:break
			var top:=p+Y*h+inward*cut*.097
			var edge:=top+inward*depth*.422-Y*(h*.113+.086*pocket)
			var toe:=p+inward*depth*1.054
			var row:=[top-inward*.816-Y*.057,top,edge,edge.lerp(toe,.612)-Y*.067,toe]
			if row_prev:
				for j in 4:
					var tint:Color=[FROST,ICE,MILK,FROST][j]
					b.quad(row_prev[j],row[j],row[j+1],row_prev[j+1],tint.darkened(.033+.072*pocket))
					for k in range(-6,0):
						var normal:Vector3=b.normals[k]
						b.normals[k]=normal.lerp(Y*signf(normal.y),.683).normalized()
			row_prev=row

# A patrol from the oil meter to the return valve leaves heel and toe
# prints. These lie flush within the surface layers and never mark a site.
func _rounds(b:B):
	var stride:=RandomNumberGenerator.new()
	stride.seed=75381
	for route in [[Vector2(-21.55,-1.54),Vector2(-21.24,-.88),Vector2(-19.41,-.579),Vector2(-18.52,-1.222)],
			[Vector2(-21.582,-.943),Vector2(-22.137,.712),Vector2(-21.46,2.16),Vector2(-21.041,3.133)],
			[Vector2(22.524,.137),Vector2(21.074,.493),Vector2(20.512,1.834),Vector2(17.962,2.244),Vector2(16.071,2.562),Vector2(13.083,2.517),Vector2(12.126,3.065)],
			[Vector2(21.819,.618),Vector2(21.562,1.181),Vector2(21.949,1.852),Vector2(23.191,2.777)]]:
		var side:=1.
		for j in range(1,route.size()):
			var prev:Vector2=route[j-1]
			var dest:Vector2=route[j]
			var along:=prev.direction_to(dest)
			var steps:=maxi(1,roundi(prev.distance_to(dest)/.421))
			for k in steps:
				side=-side
				if stride.randf()<.128:continue
				var mark:=prev.lerp(dest,(k+stride.randf_range(.28,.67))/steps)+along.orthogonal()*side*.103
				var at:=Vector3(mark.x,-.011,mark.y)
				var axis:=Vector3(along.x,0.,along.y).rotated(Y,side*.153)
				var colour:=CAST.lerp(BLUE,stride.randf_range(.07,.721)).lightened(.161)
				b.line(at-axis*.109,at-axis*.039,.081,colour)
				b.line(at-axis*.01,at+axis*.111,.089,colour)
				b.line(at+axis*.111,at+axis*.13,.065,FROST)

# Pressure cracks follow three old ice joins, clear of the far intake.
# The plates and fissures leave as one mesh when that bank is vented.
func _fracture(frozen:B,at:Vector3,n:int):
	var fissure:=RandomNumberGenerator.new()
	fissure.seed=4891+31*n
	var side:float=1. if n==0 else -1.
	for i in 3:
		var head:=at-X*side*(1.503-i*.811)-Z*.916+Y*.024
		for j in 11:
			var tail:=head+Z*fissure.randf_range(.104,.182)+X*fissure.randf_range(-.149,.159)
			frozen.line(head,tail,.042,BLUE)
			frozen.line(head+X*.02,tail+X*.02,.017,ICE)
			if j%4==2:
				var chip:=tail-X*(.187+fissure.randf_range(.013,.144))-Z*.108
				frozen.line(tail,chip,.023,ICE)
			head=tail

func _terrain(b:B):
	# Fractured blue shale under a wind-packed snow field. At the leeward
	# toes the dirty lower layer shows through in streaks of ash.
	var old:Array=[]
	for i in 83:
		var row:Array=[]
		for j in 136:
			var p:=Vector3((j-68)*.47,-.063,(i-41)*.488)
			var n:=field._grain(p,.128)
			var grain:=field._grain(p,.571)
			p.y+=.028*grain
			var tone:=_snow(p,n,grain)
			row.append([p,tone])
			if i and j:
				b.quad(old[j-1][0],old[j][0],p,row[j-1][0],tone)
				b.colors[-6]=old[j-1][1]
				b.colors[-5]=old[j][1]
				b.colors[-2]=row[j-1][1]
				b.colors[-1]=old[j-1][1]
		old=row
	for i in 870:
		var a:=Vector3(_r(-29,29),-.041,_r(-14,14))
		var d:=X*_r(.079,.894)
		var dir:=Z*_r(-.26,.018)
		var pale:=field._grain(a,.128)
		if pale<-.027:continue
		b.triangle(a,a+d+dir,a+d*.47+dir*.41+Z*_r(.016,.109),ICE.lightened(_r(-.09,.1)))
	# Broken north wall, lower foreground shelf. Only the faces below the
	# snow line use the campaign bedding material.
	for side:float in [-1.,1.]:
		var start:=Vector3(-31.*side,-.07,side*12.01)
		var stop:=Vector3(31.*side,-.09,side*12.31)
		field.escarpment(b,start,stop,1.08 if side<0. else .71,[TAR,BLUE,FROST,ICE])
	for i in 99:
		var wall:=Vector3(_r(-28.,28.),.0,(-12.72 if i%2 else 12.65)+_r(-.18,.42))
		var span:=_r(.297,1.272)
		field.stone(b,wall,span,span*.53,span*_r(.3,.96),_r(-.18,.19),CAST,BLUE,MILK)
	for cluster in [[-26.2,9.15,5],[-15.,-12.14,6],[9.2,-12.044,5],[19.1,-11.64,7],[-19.99,8.52,4],[12.,11.84,4]]:
		for i in cluster[2]:
			var p:=Vector3(cluster[0]+_r(-1.32,1.28),-.059,cluster[1]+_r(-.357,.612))
			_spruce(b,p,_r(1.42,3.271))
	for i in 4:
		var a:Vector3=[Vector3(-26.88,0,-.96),Vector3(-26.68,0,8.44),Vector3(-20.,0,9.4),Vector3(-22.,0,10.5)][i]
		for j in 4:
			var at:=a+Vector3(_r(-.8,.73),-.088,_r(-.7,.98))
			var w:=_r(.26,1.176)
			field.stone(b,at,w,w*.63,.774*w,_r(-.51,.74),TAR,FROST,MILK)
	for i in 4:
		var base:=Vector3(-9.65,0,-4.179)
		field.stone(b,base+Vector3(_r(-.72,.89),-.067,_r(-.731,.33)),.661,.483,_r(.437,.718),_r(-.83,1.43),SOOT,STONE,MILK)
	_spruce(b,Vector3(-9.435,-.07,-4.331),2.478)
	_spruce(b,Vector3(-9.07,-.07,-3.563),1.348)
	_banks(b)

func _spruce(b:B,pos:Vector3,h:float):
	# Uneven whorls on a stunted, wind-pruned trunk. Snow on upward
	# fans only. Lower whorls have gaps to show the trunk in silhouette.
	var end:=pos+Vector3(-_r(.014,.181),h,_r(-.118,.168))
	b.pipe(pos-Y*.18,end,.039*h,CINDER,8,.014)
	var phase:=_r(.2,4.78)
	for j in 47:
		var t:=.23+j*.016
		if rng.randf()<.17:continue
		var root:=pos.lerp(end,t)
		var ray:=X.rotated(Y,phase+j*2.39)
		var spread:=(1.-t*.79)*h*_r(.193,.334)
		var tail:=ray.cross(Y)*spread
		var tip:=root+ray*spread-Y*spread*.46
		var m:=tip.lerp(root,.51)
		var high:=m+Y*spread*.21
		var coat:=FROST.lerp(WHITE,_r(.113,.98)) if rng.randf()<.63 else PINE
		for side:float in [-1.,1.]:
			var wing:=m+tail*side*.339-Y*spread*.156
			b.triangle(root,wing,tip,PINE.darkened(.23))
			b.triangle(root,high,wing,coat.darkened(.143))
			b.triangle(tip,high,wing,coat)
			b.triangle(root,tip+tail*side*_r(.1,.26),wing,PINE)

func _thaw_lane(b:B,path:Array):
	var frost:=B.new()
	var old:=[]
	# The ice shoulder has a buried pipe. Remove just its patchy snow
	# cover when the boiler opens the second return.
	for i in range(17*18,23*18+1):
		var p:Vector2=path[i]
		var side:=smoothstep(-13.,-9.,p.x)*(1.-smoothstep(12.,16.,p.x))
		var normal:Vector2=-path[i-1].direction_to(path[i+1]).orthogonal()
		var dir:=Vector3(normal.x,0,normal.y)
		var at:=Vector3(p.x,-.008,p.y)
		var row:=[at+dir*1.17,at+dir*1.56,at+dir*(1.21+side*.967),at+dir*(1.34+side*1.06)]
		if old and side>.011:
			row[1]=row[0].lerp(row[2],.372)
			b.quad(old[0],row[0],row[2],old[2],CAST)
			for j in 2:
				var up:=Y*.016
				frost.quad(old[j]+up,row[j]+up,row[j+1]+up,old[j+1]+up,FROST.lightened(_r(.014,.093)))
			b.quad(old[2],row[2],row[3],old[3],FROST)
			if i%4==0:b.line(at+dir*1.323+Y*.006,at+dir*1.89+Y*.006,.022,BLACK)
		old=row
	plate=Stock.mount(self,frost,"IceShelf",Vector3.ZERO)

func _road(b:B,map):
	_thaw_lane(b,map.road)
	# Grey pavement and two overlapping plough ridges. Keep the melted
	# shoulder free of boulders and hardware through the entire turn.
	for v:float in [-1.,1.]:
		var old:=[]
		for i in range(1,map.road.size()-1):
			var q:Vector2=map.road[i]
			var edge:Vector2=map.road[i-1].direction_to(map.road[i+1]).orthogonal()*v
			var d:=Vector3(edge.x,0,edge.y)
			var a:=Vector3(q.x,0,q.y)
			var push:=.0
			if i>=306 and v<0.:push=smoothstep(-13.,-9.,q.x)*(1.-smoothstep(12.,16.,q.x))*1.12
			var fluff:=field._grain(a,.871)
			var thickness:=smoothstep(-.5,.4,fluff)
			var row:=[a+d*(1.034+push)+Y*.018,
				a+d*(1.284+push+fluff*.071)+Y*(.043+.132*thickness),
				a+d*(1.593+push+fluff*.28)-Y*.081]
			if old:
				var snow:=FROST.lerp(ICE,thickness*.63)
				b.quad(old[0],row[0],row[1],old[1],snow.darkened(.071))
				b.colors[-6]=CAST
				b.colors[-5]=STONE
				b.colors[-1]=CAST
				b.quad(old[1],row[1],row[2],old[2],snow)
				b.colors[-4]=FROST
				b.colors[-3]=FROST
				b.colors[-2]=FROST
				# Smoothing only the dynamic snow lip preserves the hard edge
				# of the asphalt while taking the steps out of the bank.
				for k in range(-12,0):
					var normal:Vector3=b.normals[k]
					b.normals[k]=normal.lerp(Y*signf(normal.y),.781).normalized()
			old=row
	# A hard-packed service link joins west boiler shed and wheel bay.
	for path in [[Vector2(-24.6,-7.36),Vector2(-26.7,-6.84),Vector2(-27.,-.63),Vector2(-24.8,1.27),Vector2(-19.16,1.16),Vector2(-15.53,1.31)],
		[Vector2(17.206,-6.538),Vector2(18.863,-8.311),Vector2(20.27,-9.665),Vector2(26.,-9.769)],
		[Vector2(22.116,4.76),Vector2(22.917,6.17),Vector2(24.621,7.23)]]:
		for side in [-.344,.344]:
			var pts:=[]
			for p in path:pts.append(p+Vector2(side*.417,side))
			_FDWear.new(true).tracks(b,pts,-.018,FROST,TAR,108+int(31*side))

const EDGE=Color("998e84")
func _access(b:B,map):
	# A buried steam return branches from the plenum. Only its covered
	# channels remain above grade on buildable ground.
	for route in [[Vector2(-20.35,1.4),Vector2(-15.27,1.4),Vector2(-8.99,4.7)],
			[Vector2(11.45,3.79),Vector2(10.73,2.52),Vector2(10.73,-3.96),Vector2(8.13,-4.97)]]:
		for i in range(1,route.size()):
			var r0:Vector2=route[i-1]
			var r1:Vector2=route[i]
			var prev:=Vector3(r0.x,-.032,r0.y)
			var extent:=r0.distance_to(r1)
			var count:=ceili(extent/.385)
			for k in range(1,count+1):
				var at:Vector2=r0.lerp(r1,k/float(count))
				var p:=Vector3(at.x,-.032,at.y)
				if map.distance_to_road(at)>1.91:
					var f:=prev.direction_to(p)
					b.line(prev,p,.497,CAST)
					b.line(prev+f*.023+Y*.002,p-f*.014+Y*.002,.452,BLUE.lerp(FROST,_r(.31,.62)))
					b.line(prev+f*.023+Y*.004,p-f*.014+Y*.004,.067,COPPER)
				prev=p
	for row in [[Vector2(-18.05,-6.34),Vector2(-15.93,-6.11),Vector2(-12.29,-6.56),Vector2(-8.91,-6.677),Vector2(-4.45,-5.27),Vector2(.726,-5.94)],
			[Vector2(15.96,-7.12),Vector2(14.86,-6.47),Vector2(11.51,-5.24),Vector2(9.1,-4.81)],
			[Vector2(-8.526,7.36),Vector2(-3.75,7.26),Vector2(-1.26,6.91),Vector2(2.07,5.51),Vector2(8.83,5.48),Vector2(10.563,4.09)],
			[Vector2(14.521,6.66),Vector2(13.956,5.16),Vector2(12.311,4.006)]]:
		for side:float in [-.276,.276]:
			var pts:=[]
			for p in row:pts.append(p+Vector2(-side*.299,side))
			_FDWear.new(true).tracks(b,pts,-.02,DUST,CAST,int((side+row[0].x)*318.))

const DUST=Color("abb3af")
func _yard(b:B,a:Vector3,size:Vector2,n:int,m:int):
	var dx:=X*size.x/n
	var dz:=Z*size.y/m
	b.quad(a,a+dx*n,a+dx*n+dz*m,a+dz*m,CAST)
	for i in n:
		for j in m:
			var p:=a+dx*i+dz*j+Y*.003
			var base:=STONE.lerp(FROST,_r(.21,.771))
			var w:=dx-X*.026
			var h:=dz-Z*.026
			b.quad(p,p+w,p+w+h,p+h,base)
			if rng.randf()<.54:
				var at:=p+dx*_r(.16,.71)+Y*.004
				for f in 7:
					var crack:=at+dx*_r(-.08,.08)+dz*.105
					b.line(at,crack,.012,TAR)
					at=crack

func _ramp(b:B,anchor:Vector3,label:String):
	# Inspection shelter spans an open road with unrestricted headroom.
	# Its first diagonal brace starts outside the ploughed shoulder.
	for s:float in [-1.,1.]:
		var a:=anchor+Z*1.547*s
		b.block(a+Y*.139,Vector3(.354,.412,.362),.049,STONE)
		b.beam(a,a+Y*2.741,.151,.142,BLUE)
		for k in 4:b.beam(a+Y*(.31+k*.382),a+Y*(.504+k*.382),.167,.162,PALE if k%2 else AMBER)
		b.beam(a+Y*2.103,a+Y*2.63-Z*.464*s,.08,.08,BRICK)
	b.beam(anchor-Z*1.693+Y*2.654,anchor+Z*1.687+Y*2.654,.234,.206,BLUE)
	# A small enamel number plate sits on two lugs above the crosshead.
	var sign_=anchor+Y*2.891+Z*.374
	for side:float in [-1.,1.]:
		b.beam(anchor+Z*.374+Y*2.721,sign_+X*.286*side-Z*.033,.046,.043,COPPER)
	Local.plate(b,sign_,label,.937,.216,TAR,.112)
	for i in 3:
		var p:=anchor+X*(.69+.38*i)+Y*.062
		for side in [-1.,1.]:b.line(p-X*.214+Z*.543*side,p,.088,PALE)

func _roof(b:B,p:Vector3,w:float,d:float,h:float,sign_:float):
	# Melt scars follow the purlins nearest the stove. A separate
	# rippled crust sits on the old iron rather than recolouring it.
	var downslope:=Z*d*sign_-Y*h
	b.roof(p,downslope,w,[BRICK,CINDER,CAST,SOOT,RUST,TAR,STONE,BRICK],sign_>0.)
	var reach:=.66
	var d0:=.77
	for j in 35:
		var ratio:=(j+1.)/35.
		var dist:=.618+.138*sin(9.*ratio+11.*p.z)+.082*sin(18.*ratio)+_r(-.041,.057)
		if p.x>0. and sign_>0.:
			# The two day-house stacks open different melt fans.
			dist+=.212*exp(-pow((ratio-.218)*10.,2.))+.125*exp(-pow((ratio-.327)*16.,2.))
		var prev:=p+X*w*(j/35.-.5)+Y*.047
		var next:=p+X*w*(ratio-.5)+Y*.047
		var d1:=clampf(.92+field._grain(next,.631)*.21,.69,.977)
		dist=minf(dist,d1-.022)
		var a:=prev+downslope*reach
		var z:=next+downslope*dist
		var m:=prev+downslope*d0
		var n:=next+downslope*d1
		b.quad(a,z,n,m,ICE.darkened(_r(.0,.036)))
		b.quad(m,n,n-Y*.039,m-Y*.041,FROST)
		b.quad(z,a,a-Y*.041,z-Y*.041,WHITE)
		reach=dist
		d0=d1

# A runoff channel suspended under the facade and bracketed downpipe
# keep icicles away from the loading entrance and the crew stair.
func _melt(b:B,p:Vector3,w:float,d:float,h:float):
	var top:=p+Z*d*.543+Y*(h-.114)
	var end:=top-X*(w*.5-.168)
	var boot:=Vector3(end.x,.154,end.z)
	b.pipe(end+Y*.037,boot,.059,CAST)
	b.pipe(boot,boot+Z*.244-Y*.096,.057,STEEL)
	b.block(boot+Z*.247-Y*.134,Vector3(.379,.067,.381),.036,TAR)
	for i in 5:
		var q:=boot+Z*(.114+i*.068)-Y*.098
		b.beam(q-X*.146,q+X*.146,.031,.021,CAST)
	for side:float in [-1.,1.]:
		var start:=top+X*side*.994
		var eave:=top+X*side*(w*.5-.04)
		b.beam(start,eave,.114,.083,BLUE)
		b.beam(start+Y*.037+Z*.064,eave+Y*.037+Z*.064,.04,.056,RUST)
		for i in 3:
			var arm:=start.lerp(eave,(i+.41)/3.)
			b.beam(arm-Y*.017,arm-Z*.199-Y*.052,.042,.064,CAST)
	# Lateral melt streaks above the windows. The insulated shutter
	# keeps the right-hand drop off the steps.
	for i in 6:
		var point:=end+X*(.13+.109*i)+Z*.061
		var fall:=.109+.123*absf(sin(p.x+i*1.419))
		b.pipe(point,point-Y*fall,.029,ICE,6,.005)
	for y in [.536,1.343]:
		var clamp:=Vector3(end.x,y,end.z)
		b.pipe(clamp,clamp+Y*.063,.078,RUST,8)
		b.beam(clamp,clamp-Z*.192,.055,.066,CAST)

func _hall(b:B,p:Vector3,w:float,d:float,h:float,mark:String):
	_melt(b,p,w,d,h)
	b.block(p+Y*.037,Vector3(w+.233,.262,d+.198),.086,STONE)
	if p.x>0.:
		# Two external boiler flues for the smaller day house.
		for d_:float in [.69,1.364]:
			var stem:=p+X*(d_-2.306)+Z*.537+Y*(h-.211)
			b.pipe(stem,stem+Y*1.153,.183,SOOT,14)
			b.pipe(stem+Y*.921,stem+Y*1.021,.192,COPPER,14)
			b.pipe(stem+Y*1.119,stem+Y*1.174,.21,TAR,11)
			b.pipe(stem+Y*1.166,stem+Y*1.211,.163,BLACK,13)
			_plume(stem+Y*1.179,.75,1.37,true)
	b.block(p+Y*h*.5,Vector3(w,h,d),.043,BRICK)
	var crest:=p+Y*(h+.557)-Z*d*.075
	var front:=p+Z*(d*.5+.013)
	var panes:=10
	for j in panes:
		var sill:=front+X*(w/float(panes)*(j+.5)-w*.5)+Y*(h-.273)
		b.block(sill,Vector3(.442,.417,.027),.018,BLACK)
		for s:float in [-1.,1.]:
			b.block(sill+X*.106*s+Z*.013,Vector3(.186,.326,.026),.019,BLUE.lightened(_r(.01,.17)))
			if p.x<0:
				var pane:=B.new()
				pane.block(Vector3.ZERO,Vector3(.171,.274,.018),.016,Color("ffc76c"))
				rooms.append(Stock.mount(self,pane,"Stove",sill+X*.106*s+Z*.031))
		b.beam(sill-X*.249-Y*.238,sill+X*.249-Y*.238,.156,.085,STONE)
	for sign_:float in [-1.,1.]:
		var edge:=X*w*.5*sign_
		_roof(b,crest,w+.258,(.545+.075*sign_)*d,.539,sign_)
		b.triangle(p+edge+Y*h+Z*d*.5,crest+edge,p+edge+Y*h-Z*d*.5,RUST)
		for j in 10:
			var wall:=p+edge+Z*(j*.099-.451)*d
			b.beam(wall,wall+Y*h,.089,.073,CAST)
	for j in panes+1:
		var foot:=front+X*(w/float(panes)*j-w*.5)
		b.beam(foot,foot+Y*h,.071,.075,TAR)
	var door:=front+Z*.046-X*.339
	b.block(door+Y*.807,Vector3(1.904,1.617,.162),.016,SOOT)
	for j in 15:
		var band:=door+Y*(.177+j*.096)+Z*.084
		b.beam(band-X*.87,band+X*.87,.044,.08,TARN.darkened(_r(.01,.179)))
	for s:float in [-1.,1.]:
		var post:=door+X*.955*s
		b.beam(post,post+Y*1.632,.11,.136,CAST)
		for j in 3:b.beam(post+Y*(.174+.333*j),post+Y*(.324+.333*j),.126,.149,AMBER)
		# The head box projects over the shutter. Fold its ends back
		# into the jambs, below the glazing, to carry the enamel plate.
		b.beam(post+Y*1.59,post+Y*1.742+Z*.085,.087,.093,CAST)
	var lintel:=door+Z*.088+Y*1.802
	b.beam(lintel-X*1.027,lintel+X*1.027,.067,.214,BRICK)
	Local.plate(b,lintel+Z*.049,mark,1.055 if "BOILER" in mark else .734,.195,TAR,.105)
	var wicket:=front+X*w*.314+Z*.095
	b.block(wicket+Y*.757,Vector3(.693,1.317,.16),.017,BLUE)
	b.block(wicket+Y*1.081+Z*.093,Vector3(.477,.336,.042),.028,BLACK)
	b.pipe(wicket+Y*.591+Z*.121-X*.282,wicket+Y*.749+Z*.121-X*.282,.019,AMBER)
	for j in 2:
		var step:=wicket+Y*(.039-j*.07)+Z*(.222+j*.257)
		b.block(step,Vector3(.92,.158,.311),.026,CAST)

func _chimney(b:B,base:Vector3,h:float,r:float):
	b.block(base+Y*.122,Vector3(r*2.88,.417,r*2.88),.083,SOOT)
	b.pipe(base,base+Y*h,r,BRICK,23,.64*r)
	for step in 13:
		var f:=step/13.
		var at:=base+Y*h*f
		b.pipe(at,at+Y*h*.059,r*(1.021-.36*f),PALE if step>8 and step%2 else SOOT,22,r*(1.-.36*f))
	# Galvanised collars around the hot sections. Leave the ladder
	# saddles clear and break the ice on the warm, leeward side.
	for band:float in [.28,.514,.744]:
		var foot:=base+Y*(h*band)
		var radius:=r*(1.044-.36*band)
		b.pipe(foot,foot+Y*.056,radius,FROST,22)
		for i in 6:
			var ray:=X.rotated(Y,i*TAU/6.)
			var stop:=foot+Y*.027+ray*(radius-.018)
			b.pipe(stop,stop+ray*.046,.03,TAR,6)
	b.pipe(base+Y*(h-.106),base+Y*h,.77*r,TAR,24)
	b.pipe(base+Y*h,base+Y*(h+.019),.61*r,BLACK,22)
	# The flue tapers. Follow its pitch, with four pairs of welded
	# saddles landing on the shell behind the uprights.
	var toe:=base+Y*.318+Z*(r+.058)
	var head:=base+Y*(h-.236)+Z*(r*.64+.051)
	for s:float in [-1.,1.]:
		var edge:=X*.135*s
		b.pipe(toe+edge,head+edge,.018,DARK,7)
		for y:float in [.44,h*.371,h*.648,h-.293]:
			var brace:=toe.lerp(head,(y-.318)/(h-.554))+edge
			var shell:=r*(1.-.36*y/h)
			var foot:=base+Y*y+edge+Z*(sqrt(shell*shell-.135*.135)-.021)
			b.pipe(foot,foot+Z*.043,.028,DARK,6)
			b.beam(foot+Z*.023,brace,.038,.024,RUST)
	var steps:=ceili((h-.554)/.176)
	for i in steps:
		var at:=toe.lerp(head,(i+.5)/steps)
		b.pipe(at-X*.135,at+X*.135,.013,EDGE,7)
	_plume(base+Y*(h+.021),1.11,2.351,true)
const DARK=Color("2e3135")

func _tank(b:B,base:Vector3,r:float,h:float,number:String):
	b.pipe(base-Y*.066,base+Y*.168,r+.15,CAST,32)
	Steel._turn(b,base,Y,[[.139,r],[.31,r],[h*.674,r],[h*.781,r],[h,r],[h+.211,.65*r],[h+.299,.316*r],[h+.327,.023*r]],
		[TAR,Color("715344"),OIL,SOOT,STONE,ICE,MILK],36)
	for y in [.21,h*.281,h*.519,h*.67,h*.801,h*.973]:
		b.pipe(base+Y*y,base+Y*(y+.038),r+.028,BLACK,35)
	for j in 12:
		var ray:=X.rotated(Y,j*TAU/12.)
		var p:=base+ray*r
		b.beam(p+Y*.191,p+Y*h,.039,.037,CAST)
		if j%2==0:
			var upper:=p+Y*h+ray*.024
			b.triangle(upper,upper+ray.cross(Y)*.131,upper-Y*_r(.326,.972),SOOT)
	# Sloping radial seams and a bolted service hatch break the cone.
	for j in 17:
		var ray:=X.rotated(Y,TAU*j/17.)
		var rim:=base+Y*(h+.006)+ray*r
		b.beam(rim,base+Y*(h+.221)+ray*r*.65,.024,.021,CAST)
		b.beam(base+Y*(h+.221)+ray*r*.65,base+Y*(h+.313)+ray*r*.216,.023,.02,FROST)
	# Broken snow on the downwind side leaves the ladder visible.
	# Match the shell pitch and close the crust against the iron.
	var last:=[]
	for j in range(3,46):
		var dir:=X.rotated(Y,TAU*j/48.)
		var fleck:=field._grain(base+dir*r,1.14)
		var drift:=.54+.48*sin(TAU*(j-6.)/48.)+.46*fleck
		var depth:=clampf(.716+.218*drift,.683,.942)
		if dir.dot(X.rotated(Y,-Local.OIL_FACE))>.947:depth=minf(depth,.745)
		var root:=base+dir*(r*.65)+Y*(h+.224)
		var drop:=base+dir*r*depth+Y*(h+.221-(depth-.65)*.598)
		var row:=[root,drop,drop-Y*.031]
		if last:
			b.quad(last[0],row[0],row[1],last[1],ICE.lerp(MILK,clampf(drift,.03,.92)))
			b.quad(last[1],row[1],row[2],last[2],FROST)
		last=row
	var top:=base+Y*(h+.282)
	b.pipe(top,top+Y*.143,r*.278,CAST,24)
	b.pipe(top+Y*.136,top+Y*.179,r*.305,BRICK,23)
	b.pipe(top+Y*.178,top+Y*.198,r*.248,STEEL,18)
	b.pipe(top+Y*.165,top+Y*.397,.082,TAR,9)
	b.pipe(top+Y*.388,top+Y*.444,.143,BLACK,13,.059)
	var sign_=base+Z*(r+.064)+Y*h*.472
	for s:float in [-1.,1.]:
		var arm:Vector3=sign_+X*.231*s
		b.beam(arm-Z*.017,arm-Z*.138,.067,.059,CAST)
	Local.plate(b,sign_,number,.636,.258,TAR,.139)
	Local.tank_access(b,base,r,h,Local.OIL_FACE,.168,BRICK)

func _heating(b:B):
	# The fuel comes to the far bank through a sleeved main. Its two
	# above-ground outlets serve the works hall and the next wash bay.
	_yard(b,Vector3(-26.86,-.038,-6.39),Vector2(9.92,12.99),9,12)
	_hall(b,Vector3(-23.103,0,-3.956),5.03,3.319,2.4,"HOT 04")
	for j in 2:
		var stack:=Vector3(-18.436,0,-4.891+j*1.664)
		_chimney(b,stack,4.49-j*.893,.478-j*.061)
		b.pipe(stack-X*.349+Y*1.231,stack-X*2.22+Y*1.231,.201,CAST,12)
		b.pipe(stack-X*.779+Y*1.231,stack-X*.897+Y*1.231,.237,TARN,12)
	var motor:=Vector3(-18.937,0,-1.827)
	b.pump_motor(motor)
	b.pipe(motor+X*.496+Y*.431,motor+X*.834+Y*.431,.087,TARN)
	b.pipe(motor+X*.834+Y*.431,motor+X*.834-Y*.092,.093,BRICK)
	# Enter the side wall behind the wicket steps.
	var turn:=motor-X*1.263+Y*.423
	b.pipe(motor-X*.496+Y*.423,turn,.092,COPPER)
	b.pipe(turn,turn-Z*.883,.092,COPPER)
	b.pipe(turn-Z*.883,turn-Z*.883-X*.474,.092,COPPER)
	var elbow:Vector2=Form.SHOPS[7][1]
	var a:=Vector3(elbow.x+.867,.421,elbow.y)
	var z:=a-X*1.72
	b.sleeve(motor+X*.834,a,CAST,COPPER,-.012)
	b.pipe(a-Y*.478,a,.095,TARN)
	b.pipe(a,z,.087,TARN)
	b.pipe(z-Y*.472,z,.093,COPPER)
	b.sleeve(z,z+Z*2.114,CAST,COPPER,-.012)
	b.bay(Vector3(-23.813,0,3.636),[BLUE,CAST,RUST,CINDER,ICE])
	for i in 3:
		var pile:=Vector3(-20.99,0,3.624+i*.326)
		b.block(pile+Y*.117,Vector3(1.422,.183,.263),.037,SOOT)
		for j in 4:
			var board:=pile+Y*(.239+j*.117)
			b.beam(board-X*.697,board+X*.697,.266,.104,CINDER.lightened(.061*j))
		for s:float in [-1.,1.]:
			var strap:=pile+X*.487*s+Y*.646
			b.beam(strap-Z*.143,strap+Z*.143,.047,.021,CAST)
			for side:float in [-1.,1.]:
				var clip:=strap+Z*.141*side
				b.beam(clip,clip-Y*.55,.047,.021,CAST)
	b.fence(Vector3(-26.084,0,-1.291),Vector3(-26.083,0,-6.112),3)
	b.fence(Vector3(-26.083,0,-6.112),Vector3(-19.634,0,-6.093),5)

func _stores(b:B):
	# North saddle feeds the live oil gate. The short third line drops
	# through an iron casing beneath the haulway into the day tank.
	_yard(b,Vector3(20.24,-.032,-10.212),Vector2(7.78,21.99),7,17)
	_tank(b,Vector3(23.,0,-7.293),1.484,2.839,"04")
	_tank(b,Vector3(24.216,0,-2.681),1.943,3.12,"OIL")
	b.pipe(Vector3(23.,.723,-6.026),Vector3(23.41,.723,-4.011),.181,OIL,12)
	b.pipe(Vector3(23.173,.723,-5.177),Vector3(23.2,.723,-5.042),.217,STEEL,12)
	b.fence(Vector3(20.821,0,-2.38),Vector3(20.82,0,-9.097),5)
	b.fence(Vector3(20.82,0,-9.097),Vector3(26.696,0,-9.112),4)
	# Fill station stands in front of the north portal leg.
	var entry:=Vector3(23.63,0,2.903)
	var stem:=entry+Y*.419
	b.pipe(stem-Z*3.939,stem-Z*3.375,.163,COPPER,10)
	b.supply(stem-Z*3.375,stem,.163,.0,COPPER)
	b.pipe(stem,entry+Y*2.487,.156,STEEL,17)
	b.pipe(entry+Y*2.463,entry+Y*2.463+Z*1.536,.113,RED,13)
	b.pipe(entry+Y*2.486+Z*1.536,entry+Y*2.251+Z*1.536,.154,SOOT,15)
	b.sleeve(entry+Z*.164,entry+Z*4.743,CAST,COPPER,.059)
	b.pipe(entry+Z*4.733-Y*.041,entry+Z*4.733+Y*.521,.115,BRICK)
	b.pipe(entry+Z*4.733+Y*.521,entry+Z*5.51+Y*.521,.105,COPPER,10)
	_hall(b,Vector3(23.246,0,9.669),4.97,2.653,2.126,"BOILER 04")
	var foot:=Vector3(21.907,0.,-.326)
	Local.sight(b,foot,SOOT)
	# Each port returns to the vessel. The legs stay within the bund.
	for y:float in [.275,1.167]:
		var elbow:=foot+Y*y-Z*2.028
		b.pipe(foot+Y*y-Z*.113,elbow,.026,BLUE,8)
		b.pipe(elbow,elbow+X*.456,.026,CAST,8)
		b.pipe(elbow+X*.306,elbow+X*.369,.053,COPPER,10)
	gauge=Stock.mount(self,Local.level(AMBER),"TankLevel",foot+Z*.1+Y*Local.GLASS_Y)
	var cap:=foot+Y*Local.LID
	Local.cage(b,cap)
	witness=Stock.mount(self,Local.light(),"Loss",cap)
	_ramp(b,Vector3(24.32,0,4.446),"OIL 04")
	_ramp(b,Vector3(-25.65,0,-8.659),"RAILHEAD")

const STEEL=Color("555757")
const RED=Color("bb4f32")

func _plume(foot:Vector3,w:float,h:float,dirty:=false)->MeshInstance3D:
	# Vapour is local to the pipe outlets. It leaves the road and the
	# moving models untouched. Drive it from the same clock as the van.
	var part:=MeshInstance3D.new()
	var quad:=QuadMesh.new()
	quad.size=Vector2(w,h)
	part.mesh=quad
	part.position=foot+Vector3(-.054*w,.483*h,-.112*h)
	part.rotation=Vector3(-.22,0.,PI)
	part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://src/regional/thaw/steam.gdshader")
	mat.set_shader_parameter("fleck",Coat.STOCK)
	mat.set_shader_parameter("curl",_r(.71,11.38))
	mat.set_shader_parameter("soot",dirty)
	mat.set_shader_parameter("gain",.54 if dirty else .985)
	part.material_override=mat
	add_child(part)
	if dirty:stacks.append(part)
	return part

func _pool(b:B,n:int):
	# Radiused catchment cut into a pad of old shale. Joining the ice
	# cover into the bank keeps the lip from reading as a concrete oval.
	var sign_:float=1. if n==0 else -1.
	var site:=Form.NORTH if n==0 else Form.SOUTH
	var at:=Vector3(site.x,0,site.y)
	var prev:=[]
	var start:=[]
	for i in 77:
		var theta:=i*TAU/76.
		var r:=Vector3(cos(theta)*3.71,0.,sin(theta)*1.71)
		var grain:=field._grain(at+r,.427)
		var coast:=r*(1.+.094*grain)
		var level:=.149+.066*grain+_r(-.028,.051)
		var strip:=[at+coast*.69,at+coast*_r(.74,.87)+Y*.011,at+coast*.93+Y*level,at+coast+Y*level,at+coast*1.073-Y*.057]
		if i==0:start=strip
		if i==76:strip=start
		if i:
			b.triangle(at,prev[0],strip[0],TARN)
			for j in 4:
				var wash:Color=[TARN.lightened(.084),BLUE,ICE,STONE][j]
				b.quad(prev[j],strip[j],strip[j+1],prev[j+1],wash.lightened(_r(-.084,.089)))
			if i%2==1 and cos(theta)*sign_<.52:
				var scale:=_r(.088,.427)
				field.stone(b,strip[3]-Y*.182,scale,scale*.566,_r(.127,.427),_r(-.42,.51),TAR,BLUE,MILK)
		prev=strip
	for i in 64:
		var a:=at+Vector3(_r(-1.96,2.1),.012,_r(-.981,.969))
		b.line(a,a-X*_r(.121,.55)+Z*.047,_r(.009,.051),BLUE.lerp(ICE,_r(.02,.261)))
	# Cracks and ice floes remain near the shady end as the gate opens.
	var frozen:=B.new()
	for i in 25:
		var root:=at+Vector3(_r(-1.974,1.56),.028+i*.001,_r(-.81,.753))
		var span:=_r(.095,.581)
		var sheet:=PackedVector3Array()
		for j in 7:
			var ray:=X.rotated(Y,TAU*j/7.)
			sheet.append(root+ray*Vector3(1.,0.,.616)*span*_r(.591,1.278))
		frozen.cap(sheet,FROST.lerp(MILK,_r(.121,.791)))
	_fracture(frozen,at,n)
	open.append(Stock.mount(self,frozen,"Ice",Vector3.ZERO))
	# Anchored pump on piles across the tip. Feed riser passes through
	# the sill, pick-up bends down through the water surface.
	var pump:=at+X*3.1*sign_
	for i in [-1.,1.]:
		for j in [-1.,1.]:
			var foot:=pump+Vector3(i*.679,0.,j*.561)
			b.pipe(foot-Y*.12,foot+Y*.343,.083,CAST,10)
	b.block(pump+Y*.312,Vector3(1.745,.165,1.413),.046,CAST)
	b.pump_motor(pump+Y*.39)
	# Both return manifolds face the pool, clear of the sill and guard posts.
	var tee:=pump+Y*.813-X*.692*sign_
	var elbow:=pump+Y*.813-X*1.08*sign_
	b.pipe(pump+Y*.813-X*.496*sign_,elbow,.11,BLUE)
	for h:float in [-1.,1.]:
		var inject:=at+X*1.36*sign_+Z*.536*h
		var knee:=pump-X*.927*sign_+Z*.323*h+Y*.71
		b.pipe(tee,knee,.077,COPPER,10)
		b.pipe(knee,inject+Y*.334,.077,COPPER,10)
		b.pipe(inject+Y*.368,inject-Y*.07,.094,RUST,10)
		b.pipe(inject+Y*.231,inject+Y*.351,.11,TAR,9)
	b.pipe(elbow,elbow-Y*1.031,.106,BLUE)
	for side:float in [-1.,1.]:
		var corner:=pump+X*.783*side+Z*.641
		b.pipe(corner+Y*.396,corner+Y*1.22,.037,COPPER)
		b.pipe(corner+Y*.89,corner+Y*.89-Z*.162,.037,COPPER)
		b.pipe(corner+Y*.89-Z*.162,corner+Y*.396-Z*.162,.037,COPPER)
	var signb:=pump+Y*1.161+Z*.644
	b.beam(signb-X*.795-Z*.023,signb+X*.795-Z*.023,.069,.099,CAST)
	Local.plate(b,signb+Z*.026,"NORTH" if n==0 else "SOUTH",.684,.182,BLUE,.102)
	var blade:=B.new()
	for j in 6:
		var dir:=X.rotated(Z,TAU*j/6)
		blade.pipe(Vector3.ZERO,dir*.182,.017,BRICK)
	Stock._coil(blade,Vector3.ZERO,Z,.176,.021,RED)
	fans.append(Stock.mount(self,blade,"Turn",pump+Y*.718+Z*.681))
	b.pipe(pump+Y*.718+Z*.71,pump+Y*.718,.044,TAR)
	var flag:=B.new()
	flag.block(Y*.033,Vector3(.51,.082,.031),.012,AMBER)
	b.beam(signb-Z*.026,signb-Z*.071+Y*.131,.04,.039,TAR)
	latches.append(Stock.mount(self,flag,"Divert",signb-Z*.071+Y*.128))
	var steam:=[]
	for j in 7:
		var pt:=at+Vector3(-2.202+j*.651,.071,_r(-.314,.548))
		steam.append(_plume(pt,_r(1.721,2.763),_r(2.243,3.239)))
	spray.append(steam)

func _return(b:B):
	var foot:=Vector3(11.45,0,3.8)
	b.block(foot+Y*.047,Vector3(1.62,.231,1.574),.043,STONE)
	for sign_:float in [-1.,1.]:
		var base:=foot+X*.399*sign_+Z*.346
		b.pipe(base,base+Y*.961,.154,SOOT,14)
		b.pipe(base+Y*.768,base+Y*.854,.193,CAST,13)
		b.pipe(base+Y*.951,base+Y*.951-Z*1.134,.14,COPPER)
		b.pipe(base+Y*.963-Z*1.136,base-Z*1.136,.139,TAR)
		b.pipe(base+Y*.784,base+Y*1.302,.046,STEEL)
		b.beam(base+Y*.66+Z*.126,base+Y*.66+Z*.297,.049,.044,TAR)
		Stock._coil(b,base+Y*1.278,Y,.235,.034,RED)
		b.pipe(base+Y*1.282-X*.225,base+Y*1.282+X*.225,.019,BRICK)
	b.pipe(foot+Y*.699+Z*.345-X*.49,foot+Y*.699+Z*.345+X*.49,.119,BRICK,13)
	var tag:=foot+Z*.649+Y*.65
	b.beam(tag-Z*.037-X*.428,tag-Z*.037+X*.428,.054,.069,TAR)
	Local.plate(b,tag,"RETURN",.738,.192,TAR,.085)

func build_site(map):
	Stock.prepare_fleet()
	rng.seed=12152385
	var b:=B.new()
	b.fixed_upright=true
	_terrain(b)
	_road(b,map)
	_access(b,map)
	_rounds(b)
	_heating(b)
	_stores(b)
	_return(b)
	for n in 2:_pool(b,n)
	_windbreak(b)
	_yard_stock(b,preload("res://src/regional/workyards.gd").thaw)
	fixed_surface.add_child(b.finish("CinderRoad"))
	# The packed pattern does not include the moving lookout, heat or
	# district finish. Commission the first boiler before traffic starts.
	first_boiler=Stock.vehicle(true,0)
	first_boiler.hide()
	add_child(first_boiler)
	stain.surface(first_boiler)
	preload("res://src/district_finish.gd").dress(first_boiler,"boiler","thaw")

func set_quality(tier:int):
	quality=tier
	stain.set_detail(tier)

func _model(code:int,job:String,grade:int,branch:int)->Node3D:
	var body:Node3D=cases.get(code)
	var token:=Vector2i(grade,branch)
	if body and (String(body.name)!=job+str(absi(code)) or token!=body.get_meta("fit")):
		body.free()
		body=null
	if not body:
		if job=="boiler" and first_boiler:
			body=first_boiler
			first_boiler=null
			body.show()
		else:
			body=Stock.condenser(grade,branch) if grade else Stock.vehicle(job=="boiler",code)
			add_child(body)
			stain.surface(body)
		body.name=job+str(absi(code))
		body.set_meta("fit",token)
		cases[code]=body
	body.set_meta("shown",true)
	return body

func post_model(_job:String)->Node3D:
	return Stock.condenser(1,-1)

func sync_local(g,time:float):
	_clear_stock(g.towers)
	if duty!=g.get_instance_id():
		old_time=time
		for i in fans.size():
			speeds[i]=0.
			fans[i].rotation.z=0.
		duty=g.get_instance_id()
		previous=g.water
		warning=0.
	var dt:=maxf(time-old_time,0.)
	old_time=time
	_vapour(g,time)
	if raided(g,previous):warning=.89
	warning=maxf(.0,warning-dt)
	previous=g.water
	gauge.scale.y=maxf(.001,float(g.water)/g.starting_water())
	for j in rooms.size():rooms[j].visible=j<ceili(g.water*float(rooms.size())/g.starting_water())
	witness.visible=warning>0. and fmod(warning,.376)<.199 or not g.water
	plate.visible=not g.rules.thaw
	for i in 2:
		var run:bool=i==g.rules.hot or g.rules.surge>0.
		open[i].visible=not run
		latches[i].visible=run
		# Steam routes at once. Only the rotor coasts. Integrate the
		# drive exactly so slow frames do not change the winding angle.
		var demand:=3.784 if run else 0.
		var tau:=.18 if run else .39
		var tail:float=(speeds[i]-demand)*(1.-exp(-dt/tau))
		fans[i].rotation.z-=demand*dt+tail*tau
		speeds[i]-=tail
		for j in spray[i].size():
			var mist:MeshInstance3D=spray[i][j]
			mist.visible=run and (quality>0 or j%2==0)
			if mist.visible:mist.material_override.set_shader_parameter("wind",time)
	for mist in stacks:
		mist.visible=quality>0
		if mist.visible:mist.material_override.set_shader_parameter("wind",time)
	for body in cases.values():body.set_meta("shown",false)
	for t in g.towers:
		if t.type!="condenser":continue
		var rig:=_model(-t.id,t.type,t.level,t.branch)
		preload("res://src/shift_hands.gd").attend(rig,t.type,t.level,t.branch,t,time)
		rig.position=Vector3(t.x,.013,t.z)
		var action:float=t.get("stroke",0.)
		rig.get_node("Impeller").rotation.y-=dt*31.*action
		rig.get_node("Wheel").rotation.z=sin(action*PI/.45)*1.67
		if t.level>1 and t.branch==0:rig.get_node("Level").scale.y=maxf(.008,t.get("water",0.))
	for e in g.enemies:
		if e.type not in ["flush","boiler"]:continue
		var rig:=_model(e.id,e.type,0,0)
		preload("res://src/haul_trim.gd").ride(rig,e,time,g.map.id)
		var engaged:bool=e.get("working",false)
		rig.rotation.y=-e.angle
		rig.position=Vector3(e.x,0.,e.z)
		var bed:=rig.get_node("Bed")
		bed.position.y=.0061*sin(e.distance*6.912+e.id*.679)
		bed.rotation.z=.0063*cos(e.distance*3.409+e.id*.332)-(.019 if e.jammed else 0.)
		for wheel in rig.get_children():
			if wheel is Stock.Crawler:wheel.roll(e.distance)
			elif wheel.has_meta("radius"):
				wheel.rotation.z=-e.distance/wheel.get_meta("radius")
		if e.type=="flush":
			if engaged:
				for reel in bed.get_children():
					if reel.has_meta("drum"):reel.rotation.z-=4.361*dt
		else:
			var damper:=bed.get_node("Damper")
			damper.position.y=1.862+(.103+.032*cos(time*24.) if engaged else .0)
	for id in cases.keys():
		if not cases[id].get_meta("shown"):
			cases[id].free()
			cases.erase(id)

# A short breath behind the cab follows the speed burst. Keep it off
# the windscreen, housings and damage marks. Reuse the jets between trains.
var wisps:=[]
func _vapour(g,time:float):
	var count:=0
	for e in g.enemies:
		if g.line_contract>=0:
			if e.get("steam_time",0.)<=.000001 or e.get("rinse",0.)>0. or e.get("working",false):continue
		elif not g.rules.fogged(e) or g._wet(e):continue
		if count==wisps.size():
			var new_jet:=_plume(Vector3.ZERO,.927,1.52)
			new_jet.material_override.set_shader_parameter("gain",.884)
			wisps.append(new_jet)
		var jet:MeshInstance3D=wisps[count]
		var rear:float=minf(.693,e.length*.32)
		var height:float=.956 if e.type=="boiler" else (.459 if e.type=="bike" else .636)
		jet.visible=true
		jet.position=Vector3(e.x-cos(e.angle)*rear,height+.61,e.z-sin(e.angle)*rear-.08)
		jet.material_override.set_shader_parameter("wind",time+e.id*.273)
		count+=1
	for j in range(count,wisps.size()):wisps[j].hide()

func _windbreak(b:B):
	# Staggered plank snow fence beside the boiler return. Lee drifts
	# taper into the field. No post on a foot, pond or passing shoulder.
	for row in [[Vector3(-11.34,0.,-6.26),5],[Vector3(3.71,0.,5.62),6]]:
		var origin:Vector3=row[0]
		for i in int(row[1]):
			var p:=origin+Vector3(.697*i,0.,.083*sin(2.81*i))
			var q:=p+X*.69+Z*(.083*sin(2.81*(i+1))-.083*sin(2.81*i))
			b.pipe(p-Y*.208,p+Y*(.795+.075*sin(i)),.041,CAST,8)
			for j in 4:
				var top:=Y*(.18+.153*j)
				b.beam(p+top,q+top,.044,.093,BRICK if i%3==1 else CINDER)
			b.beam(p+Y*.689,q+Y*.689,.091,.049,MILK)
			var ridge:=p+Z*.182+Y*(.193+.093*sin(i))
			var crest:=q+Z*.182+Y*(.193+.093*sin(i+1))
			b.quad(p-Y*.153,ridge,crest,q-Y*.153,ICE)
			b.quad(ridge,p+Z*.788-Y*.136,q+Z*.788-Y*.136,crest,MILK)
		var end:Vector3=origin+X*(.697*row[1])
		b.pipe(end-Y*.146,end+Y*.757,.041,CAST,8)
	for pos:Vector3 in [Vector3(-9.745,-.01,-4.163),Vector3(-8.854,-.016,-3.614),Vector3(6.98,-.01,4.196),Vector3(8.204,-.014,5.071)]:
		_spruce(b,pos,1.51+.472*sin(pos.z*3.19))
