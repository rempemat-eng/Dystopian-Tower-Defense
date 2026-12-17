extends "res://src/regional/site.gd"
## The one copper roof that still has its lead flashing is the cold store.
## The other courts have lost their glass. Keep the arcade open to the sky.
const Quarter=preload("res://src/regional/draw/quarter.gd")
const B=preload("res://src/fieldworks.gd")
const Shutter=preload("res://test/concepts/shutter.gd")
const Ward=preload("res://test/concepts/salvage.gd")
const Board=preload("res://src/map.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const SLATE:=Color("515759")
const DARK:=Color("323539")
const STONE:=Color("928571")
const EDGE:=Color("b6aa91")
const SOOT:=Color("60564d")
const IRON:=Color("654735")
const COBBLE:=Color("72695d")
const TILE:=Color("925f49")
const BRASS:=Color("c8a25d")
const GREEN:=Color("47706b")
const CREAM:=Color("e0d8b6")
var fleet:={}
var racks:=[]
var generator:=RandomNumberGenerator.new()

func light(sun,camera):
	sun.position=Vector3(17.3,10.6,5.7)
	sun.light_color=Color("ffdeba")
	sun.light_energy=1.074
	camera.environment.ambient_light_color=Color("a5bace")
	camera.environment.ambient_light_energy=.489

func stock_pin()->Vector3:return Vector3(3.,2.22,.42)

# Rain breaks at first light. Drips still disturb the water beside the
# stalls. These stay below road level, so even an extreme angle cannot
# put white rain streaks through a raised screen or the clinic roof.
var ripples:Array[MeshInstance3D]=[]
var fans:Array[MeshInstance3D]=[]
var alarms:Array[MeshInstance3D]=[]
var previous:=20
var flash:=-99.
const DAMP:=Color("494844")
const WATER:=Color("556060")
const MIST:=Color("848a83")

func _runoff(b:B,p:Vector3,radius:Vector2,seed_:float):
	var ring:=PackedVector3Array()
	for j in 36:
		var t:=TAU*j/36.
		var scale_:=1.+.124*sin(t*3.+seed_)+.073*cos(t*11.-seed_)+generator.randf_range(-.054,.054)
		ring.append((X*radius.x*cos(t)+Z*radius.y*sin(t))*scale_)
	for j in ring.size():
		var q:=ring[(j+1)%ring.size()]
		b.quad(p+ring[j],p+ring[j]*1.15,p+q*1.15,p+q,DAMP)
		b.triangle(p,p+ring[j],p+q,WATER.darkened(.04+.05*cos(j*.1745+seed_)))
		if j in [8,9,13,14,15,16,29]:
			var n:=Y*.002
			b.quad(p+n+ring[j]*.958,p+n+ring[j]*.998,p+n+q*.998,p+n+q*.958,MIST)
	for i in 13:
		var q:=p+Y*.003+X*generator.randf_range(-.39,.28)*radius.x+Z*generator.randf_range(-.68,.63)*radius.y
		var end:=q+X*radius.x*generator.randf_range(.071,.328)
		b.line(q,end,.014,MIST if i%3 else DAMP)
	var drip:=B.new()
	for i in range(22):
		var theta:=i*TAU/22.
		var a:=X.rotated(Y,theta)
		var c:=X.rotated(Y,theta+TAU/22.)
		drip.quad(a*.942,c*.942,c,a,MIST if i<15 else WATER)
	var wet:=drip.finish("Runoff")
	wet.position=p+Y*.005
	wet.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fixed_surface.add_child(wet)
	ripples.append(wet)

func _surface(b:B):
	for run in [[-22.13,-4.418,.79,.227],[-22.597,3.163,1.146,.399],[-14.976,-1.08,.603,.247],
			[-14.627,8.063,1.346,.292],[-9.2,1.896,.454,.688],[-5.088,5.614,1.59,.418],
			[-6.411,-4.11,.671,.311],[-.243,-4.949,.798,.401],[2.447,-4.088,.736,.348],
			[4.966,-7.12,.296,1.062],[6.057,-2.756,.467,.881],[6.267,3.127,.489,.321],
			[14.488,2.746,1.29,.48],[18.524,3.43,1.177,.237],[16.46,9.364,.961,.384],
			[-7.12,8.413,.402,.967],[-2.32,10.932,.871,.218]]:
		_runoff(b,Vector3(run[0],-.018,run[1]),Vector2(run[2],run[3]),run[0])
	# Water marks along the rear loading aisles. Warm paving of the old
	# court gives way to the city's newer grey repair concrete.
	for row in [[-16.12,6.7,5.11],[-6.57,4.131,2.031],[14.076,3.299,2.51],[15.05,5.174,2.572],[17.407,-6.091,1.41],[2.241,-5.339,1.321]]:
		var p:=Vector3(row[0],-.022,row[1])
		var palette:=[DAMP,SLATE,SOOT,COBBLE,DAMP,SOOT]
		var count:=ceili(row[2]/.228)
		for k in count:
			for j in 4:
				var a:=p+X*(k-count*.5)*.225+Z*.111*j
				b.quad(a,a+X*.211,a+X*.211+Z*.103,a+Z*.103,palette[generator.randi_range(0,5)].lightened(.076))
	# Burnishing on turns van tyres take to the freight bay. It stays
	# above the dry surface but below standing water and the road.
	for set_ in [[1.997,-8.919,5.34,-7.132,5.24,-5.2],[.42,4.071,.216,5.93,-1.819,6.164],
			[21.267,4.614,23.04,4.416,24.041,3.633],[-10.42,9.402,-10.518,7.287,-12.918,6.55]]:
		var a:=Vector3(set_[0],-.02,set_[1])
		var mid:=Vector3(set_[2],-.02,set_[3])
		var end:=Vector3(set_[4],-.02,set_[5])
		for side:float in [-1.,1.]:
			var last:=a
			for i in range(0,26):
				var u:=i/25.
				var l:=a.lerp(mid,u)
				var r:=mid.lerp(end,u)
				var next:=l.lerp(r,u)+l.direction_to(r).cross(Y)*(.289+generator.randf_range(-.018,.02))*side
				if i>0 and generator.randf()>.23:b.line(last,next,generator.randf_range(.063,.116),SOOT.lightened(u*.115))
				last=next

func _blower(b:B,at:Vector3):
	var fan:=B.new()
	b.pipe(at+Y*.06,at+Y*.132,.241,DARK,24)
	for j in 6:
		var a:=X.rotated(Y,j*PI/3.)
		var v:=a.cross(Y)
		fan.quad(a*.021,a*.188-v*.055,a*.203+v*.068,a*.037+v*.027,STONE.darkened(.18 if j%2 else .01))
	fan.pipe(-Y*.016,Y*.019,.039,BRASS,10)
	var rig:=fan.finish("ColdStoreFan")
	rig.position=at+Y*.145
	fixed_surface.add_child(rig)
	fans.append(rig)
	for i in 20:
		var p:=at+Y*.171
		b.pipe(p+X.rotated(Y,TAU*i/20.)*.23,p+X.rotated(Y,TAU*(i+1)/20.)*.23,.014,EDGE,6)
	for i in range(-3,4):
		var j:=at+Y*.173+X*i*.068
		var stop:=sqrt(.0532-i*i*.068*.068)
		b.beam(j-Z*stop,j+Z*stop,.014,.019,EDGE)

func _door_light(b:B,at:Vector3):
	b.beam(at-X*.087,at+X*.087,.094,.076,SLATE)
	b.box(at+Z*.062,Vector3(.127,.049,.043),BRASS)
	var lamp:=B.new()
	lamp.block(Vector3.ZERO,Vector3(.133,.056,.049),.014,Color("ffad4e"))
	var prism:=lamp.finish("ClinicBell",true)
	prism.position=at+Z*.075
	prism.visible=false
	fixed_surface.add_child(prism)
	alarms.append(prism)

func advance(t:float):
	for j in fans.size():fans[j].rotation.y=(6.7+.73*j)*t+.531*cos(t*1.119+j)
	for i in ripples.size():
		var splash:=fposmod(t*(.347+.013*(i%9))+i*.381+.089*sin(t*.941+i),1.)
		ripples[i].visible=splash<.303
		if splash<.303:ripples[i].scale=Vector3.ONE*(.041+.428*sqrt(splash))
	for lamp in alarms:lamp.visible=t>=flash and t-flash<.924 and sin((t-flash)*21.)>0.

func _paving(b:B):
	# Limestone setts in the former market. Concrete to the east, patched
	# service lines along the joints. Roads sit on top of both materials.
	b.box(Vector3(0,-.22,0),Vector3(68.,.34,40.),Color("615b53"))
	for x in range(-17,17):
		for z in range(-13,13):
			var p:=Vector3(x*2.+1.,-.028,z*1.50+.75)
			var col:=Color("837568") if x<0 else Color("696d6e")
			if z>=5:col=col.lerp(COBBLE,.4)
			var tint:=col.darkened(generator.randf_range(.027,.089)+.033*cos(x+z*.67))
			b.quad(p-X*.991-Z*.74,p+X*.991-Z*.74,p+X*.991+Z*.74,p-X*.991+Z*.74,tint)
			if generator.randf()<.17:
				var a:=p-X*.98+Y*.001+Z*generator.randf_range(-.45,.37)
				for n in 4:
					var end:=a+X*generator.randf_range(.08,.41)+Z*generator.randf_range(-.14,.14)
					b.line(a,end,.018,SOOT)
					a=end
	# Curb remnants outside the playable ground follow the old block line.
	for k in range(-30,30):
		for side:float in [-1.,1.]:
			if side<0. and k in range(19,24):continue
			if k in range(6,10):continue
			var pos:=Vector3(k+.47,-.014,side*12.71)
			b.block(pos,Vector3(.94,.21,.34),.04,STONE)
			if generator.randf()<.33:b.block(pos+Z*side*.24+Y*.157,Vector3(.92,.37,.32),.05,SOOT)

func _island(b:B,c:Vector3,size:Vector2,height:float,paint:Color):
	var x:=size.x
	var z:=size.y
	b.block(c,Vector3(2.*x,.19,2.*z),.14,SLATE)
	b.block(c+Y*(height*.5),Vector3(x*2.-.16,height,z*2.-.16),.09,paint)
	for y:float in [.18,height-.11]:
		b.block(c+Y*y,Vector3(x*2.-.078,.125,z*2.-.078),.09,EDGE.darkened(.16))
	for side:float in [-1.,1.]:
		for v:float in [-1.,1.]:
			var foot:=c+X*(x-.18)*side+Z*(z-.18)*v
			b.box(foot+Y*height*.5,Vector3(.26,height,.26),STONE)
			b.box(foot+Y*height,Vector3(.27,.16,.27),EDGE)

func _hoarding(b:B,p:Vector3,width:float,col:Color):
	b.box(p-Y*.3,Vector3(width,.65,.09),DARK)
	for i in 5:
		var lane:=p-X*(.39*width)+X*(.195*width*i)
		b.box(lane-Y*.31+Z*.039,Vector3(width*.18,.58,.06),col.darkened(.032*i))
		b.beam(lane-Y*.04+Z*.061,lane-Y*.59+Z*.061,.022,.049,SLATE)
	b.beam(p-X*width*.57,p+X*width*.57,.128,.16,SLATE)
	b.beam(p-X*width*.51-Y*.609,p+X*width*.51-Y*.609,.057,.188,STONE)

func _block(b:B,centre:Vector3,halves:Vector2,k:int):
	var h:=1.46+.23*(k%4)
	var x:=halves.x
	var z:=halves.y
	var tint:Color=[STONE,COBBLE,TILE,SOOT][k%4]
	_island(b,centre,halves,h,tint.darkened(.2))
	var frontage:=maxi(1,int(x*1.3))
	var bay:float=(x*2.-.68)/frontage
	for j in frontage:
		var q:=centre+X*(bay*(.5+j)-x+.34)+Z*(z-.071)
		_hoarding(b,q+Y*.96,bay*.81,tint if j%3 else EDGE)
		if j%3==0:
			for n in 3:b.beam(q+X*.355*bay+Z*.07-Y*.02+Y*n*.089,q+X*.43*bay+Z*.07-Y*.02+Y*n*.089,.032,.04,IRON)
			var prop:=Z*.143
			b.beam(q+Y*1.06+prop-X*bay*.37,q+Y*1.06+prop+X*bay*.37,.22,.064,GREEN)
	for side:float in [-1.,1.]:
		var p:=centre+X*(x-.068)*side
		for j in maxi(1,int(z)):
			var offset:=p+Y*.38+Z*(-z+.48+j*1.9)
			b.pipe(offset-X*side*.022,offset+X*side*.041,.138,SLATE,10)
			b.pipe(offset+X*side*.041,offset+X*side*.047,.102,DARK,10)
	Quarter.front(b,k,centre+Z*(z-.072),x*2.-.404,h)
	var top:=centre+Y*(h+.04)
	if k in [7,9,10]:
		for s:float in [-1.,1.]:
			var apex:=top+Z*s*(z-.135)
			b.triangle(apex-X*(x-.119)*s-Y*.046,apex+Y*.375,apex+X*(x-.119)*s-Y*.046,COBBLE)
			for side:float in [-1.,1.]:b.beam(apex+Y*.357,apex+side*X*(x-.11)+Y*.045,.081,.078,STONE)
			var cover:Array=[SLATE,TILE,SOOT,IRON,SLATE] if k==7 else ([GREEN,SOOT,SLATE] if k==9 else [TILE,IRON,STONE,COBBLE,TILE,TILE,SOOT])
			b.roof(top+Y*.374,X*(x-.11)*s-Y*.32,2.*z-.26,cover,s>0.)
	else:
		# The old roofs have open light wells and broken coping.
		b.block(top,Vector3(2.*x-.22,.151,2.*z-.22),.07,SLATE)
		for side:float in [-1.,1.]:
			b.beam(top+X*(x-.143)*side-Z*(z-.2),top+X*(x-.143)*side+Z*(z-.2),.138,.46,STONE)
			b.beam(top-X*(x-.181)+Z*(z-.16)*side,top+X*(x-.181)+Z*(z-.16)*side,.116,.47,COBBLE)
		if k in [2,5,6]:_cistern(b,top+Y*.076+X*(x-.92))
		Quarter.roof(b,k,top+Y*.076)

func _rail(b:B,centre:Vector3):
	for side:float in [-1.,1.]:
		var foot:=centre+X*side*.848+Z*2.35
		for n in 28:b.box(foot-Z*n*.318,Vector3(1.24,.087,.13),SOOT)
		for s:float in [-1.,1.]:
			var rail:=foot+X*.357*s+Y*.06
			b.beam(rail,rail-Z*8.9,.068,.126,SLATE)
			b.beam(rail+Y*.069,rail-Z*8.9+Y*.069,.052,.014,STONE)
			b.beam(rail,rail+Y*.439,.128,.109,IRON)
			b.beam(rail-Z*.492,rail+Y*.347,.094,.086,IRON)
		b.beam(foot-X*.602+Y*.5,foot+X*.602+Y*.5,.123,.146,BRASS)

	Quarter.railcar(b,centre+X*.848-Z*.026)

func _arcade(b:B,c:Vector3):
	Quarter.arcade(b,c)
	for side:float in [-1.,1.]:
		var row:=c+X*side*.971
		for n in 4:
			var base:=row+Z*(n*1.18-1.77)
			var h:=2.07 if n<2 else (.73 if n==2 else 1.42)+.23*side
			b.block(base+Y*.12,Vector3(.53,.27,.51),.04,STONE)
			b.block(base+Y*h*.5,Vector3(.33,h,.37),.025,COBBLE)
			b.block(base+Y*h,Vector3(.45,.2,.45),.028,EDGE)
			if n>1:
				for d:float in [-1.,1.]:
					var rod:=base+X*d*.092+Y*h
					b.pipe(rod,rod+Y*.28+Z*d*.092,.019,IRON)
		b.beam(row-Z*1.91+Y*2.24,row-Z*.37+Y*2.24,.381,.176,SOOT)
		for n in 3:b.block(row+Z*(n*1.18-1.18)+Y*.192,Vector3(.183,.422,1.),.04,STONE)
	for n in 34:
		var q:=c+X*generator.randf_range(-.54,.54)+Z*generator.randf_range(-1.6,1.6)
		var h:=.14+.61*(1.-absf(q.z-c.z)/1.68)
		b.block(q+Y*generator.randf_range(0.,h*.27),Vector3(.49,h,.38),.07,STONE.darkened(generator.randf_range(0.,.22)),generator.randf_range(-.86,.86))
	b.beam(c+X*.87+Y*1.98-Z*1.76,c-X*.87+Y*1.98-Z*1.76,.32,.24,SOOT)

func _clinic(b:B,c:Vector3):
	# Opposite faces have true open bays. Clear the lift cages even as a
	# long front bumper crosses the delivery threshold on the last tick.
	b.block(c,Vector3(3.74,.042,5.16),.118,SLATE)
	b.block(c+X*.752+Y*.814-Z*.69,Vector3(2.117,1.646,3.687),.14,GREEN)
	b.block(c-X*1.14+Y*.82+Z*1.94,Vector3(1.33,1.64,1.22),.069,STONE)
	b.box(c-X*1.104+Y*.864-Z*2.047,Vector3(1.36,1.706,.89),COBBLE)
	for s:float in [-1.,1.]:
		var west:=c-X*1.76-Z*.345+Z*s*1.224
		var south:=c+Z*2.41+X*.384+X*s*1.317
		for foot in [west,south]:
			b.box(foot+Y*.83,Vector3(.185,1.71,.186),DARK)
			b.block(foot+Y*.315,Vector3(.215,.644,.216),.03,BRASS)
		b.beam(west+Y*1.61,west+Y*1.61+X*1.61,.11,.198,EDGE)
		b.beam(south+Y*1.61,south+Y*1.61-Z*1.17,.11,.198,EDGE)
	var roof:=c+Y*1.806
	b.block(roof,Vector3(3.76,.382,5.19),.082,GREEN)
	b.block(roof+Y*.221,Vector3(3.78,.118,5.21),.061,SLATE)
	b.block(roof+Y*.318,Vector3(3.691,.13,5.108),.05,GREEN)
	for i in 10:
		var q:=roof+X*(i*.351-1.58)+Y*.389
		b.beam(q+Z*2.48,q-Z*2.48,.025,.032,GREEN.lightened(.13))
	var badge:=roof+Y*.425-Z*.32
	b.box(badge,Vector3(2.32,.038,.712),CREAM)
	b.box(badge+Y*.005,Vector3(.712,.042,2.32),CREAM)
	for f:float in [-1.,1.]:
		var fan:=roof+X*1.39*f-Z*1.87+Y*.431
		b.block(fan,Vector3(.596,.177,.78),.046,STONE)
		_blower(b,fan)
		_door_light(b,c+X*(.384+1.317*f)+Z*2.525+Y*1.364)
	# Four five-case bays, visibly depleted in the order the raiders
	# load them. Raiders empty the four rows from front to back.
	for i in 20:
		var box:=B.new()
		var at:=c+X*(i%5*.555-1.11)+Z*1.242+Z*.313*(i/5)+Y*2.316
		box.block(at,Vector3(.52,.226,.287),.023,CREAM)
		box.block(at+Y*.109,Vector3(.52,.059,.293),.015,STONE)
		box.beam(at-X*.244+Y*.149,at+X*.244+Y*.149,.075,.013,IRON)
		for side:float in [-1.,1.]:
			var belt:=at+X*.153*side
			box.box(belt+Y*.136,Vector3(.039,.025,.302),DARK)
			box.box(belt+Z*.147,Vector3(.039,.262,.011),DARK)
		var rack:=box.finish("ColdCase")
		racks.append(rack)
		fixed_surface.add_child(rack)

# Roof tanks take the place of broken water mains. Each has a tie-down,
# a fill neck and a downpipe returning through the tar, inside the coping.
func _cistern(b:B,foot:Vector3):
	var centre:=foot+Y*.178
	b.block(foot+Y*.089,Vector3(1.126,.178,1.113),.078,COBBLE)
	b.pipe(centre,centre+Y*.873,.49,GREEN.darkened(.18),19)
	for h:float in [.008,.279,.746,.861]:
		b.pipe(centre+Y*h,centre+Y*(h+.04),.513,IRON,19)
	b.pipe(centre+Y*.902,centre+Y*1.051,.493,STONE,19,.133)
	b.pipe(centre+Y*1.046,centre+Y*1.124,.129,DARK,10)
	var elbow:=centre+Y*.201
	b.pipe(elbow+X*.42,elbow+X*.603,.052,BRASS)
	b.pipe(elbow+X*.56,foot+X*.56,.048,GREEN)
	for n in 5:
		var a:=centre+Vector3(cos(n*.46),0.,sin(n*.46))*.487
		b.pipe(a+Y*.82,a+Y*.506,.012,IRON,5)

func _barrow(b:B,p:Vector3,load_id:=0):
	var centre:=p+Y*.258
	for s:float in [-1.,1.]:
		var rail:=centre+Z*s*.205
		b.beam(rail-X*.436,rail+X*.731,.046,.042,IRON)
		b.beam(rail+X*.656,rail+X*.656+Y*.247,.034,.039,IRON)
		for sign_x:float in [-1.,1.]:
			var hub:=rail+X*sign_x*.303-Y*.155
			b.beam(hub,hub+Y*.143,.059,.06,SLATE)
			b.pipe(hub-Z*.039,hub+Z*.044,.099,DARK,10)
			b.pipe(hub-Z*.044,hub+Z*.049,.059,STONE,10)
	b.block(centre+Y*.035,Vector3(.978,.07,.541),.02,STONE)
	# Crated supplies, rolled blankets or cylinders. One cart at the market
	# is on its return journey, with only a pair of empty straps left.
	match load_id:
		1:
			for j in 3:
				var end:=centre-X*.412+Z*(j-1)*.141+Y*(.255 if j==1 else .151)
				b.pipe(end,end+X*.816,.085,EDGE if j==0 else GREEN,10)
				b.pipe(end-X*.003,end+X*.01,.049,IRON)
			for s:float in [-1.,1.]:
				b.beam(centre+X*.246*s-Z*.199+Y*.197,centre+X*.246*s+Y*.35,.041,.012,SOOT)
				b.beam(centre+X*.246*s+Z*.199+Y*.197,centre+X*.246*s+Y*.35,.041,.012,SOOT)
				for edge:float in [-1.,1.]:
					b.beam(centre+X*.246*s+Z*.199*edge+Y*.197,centre+X*.246*s+Z*.255*edge+Y*.05,.041,.012,SOOT)
		2:
			for j in 2:
				var base:=centre+X*(j-.5)*.429+Y*.071
				b.pipe(base,base+Y*.375,.191,TILE if j else IRON,12)
				for h:float in [.033,.27,.362]:
					b.pipe(base+Y*h,base+Y*(h+.02),.196,SLATE,12)
				b.pipe(base+Y*.383+X*.053,base+Y*.41+X*.053,.046,BRASS)
		3:
			for s:float in [-1.,1.]:
				b.line(centre+X*.337*s+Z*.258+Y*.071,centre+X*.209*s-Z*.138+Y*.071,.038,DARK)
		_:
			for j in 2:
				var crate:=centre+X*(j-.5)*.424+Y*.215
				b.block(crate,Vector3(.393,.29,.443),.023,TILE if j else EDGE)
				for s:float in [-1.,1.]:
					b.box(crate+X*s*.103+Y*.151,Vector3(.037,.019,.461),SLATE)
					b.box(crate+X*s*.103+Z*.226,Vector3(.037,.307,.018),SLATE)
	b.beam(centre+X*.656+Y*.249+Z*.23,centre+X*.656+Y*.249-Z*.23,.048,.056,GREEN)

func _counter(b:B,c:Vector3,paint:Color,width:float):
	# Canvas relief stalls with a sagging seam, a boarded counter and
	# weighted feet. No tall shed between a player and either approach.
	for sx:float in [-1.,1.]:
		for sz:float in [-1.,1.]:
			var p:=c+Z*.484*sz+X*sx*(width-.095)
			b.block(p+Y*.046,Vector3(.169,.149,.158),.02,STONE)
			b.pipe(p,p+Y*.904,.029,IRON)
			b.beam(p+Y*.504,p+Y*.895-X*sx*.249,.035,.038,COBBLE)
		b.beam(c+X*sx*(width-.095)+Y*.896-Z*.574,c+X*sx*(width-.095)+Y*.896+Z*.574,.042,.065,IRON)
		b.beam(c+Z*.504*sx-X*width+Y*.891,c+Z*.504*sx+X*width+Y*.891,.034,.031,IRON)
		b.beam(c+X*sx*(width-.095)+Y*.903,c+X*sx*(width-.095)+Y*1.073,.04,.04,IRON)
		b.block(c+X*sx*width*.382+Y*.141,Vector3(.531,.311,.612),.025,TILE)
	b.beam(c+Y*1.073-X*width,c+Y*1.073+X*width,.04,.041,IRON)
	b.block(c+Y*.324,Vector3(width*1.87,.071,.667),.029,STONE)
	for j in 7:
		var a:=c+Y*1.104+X*width*(-1.+j*2./7.)
		var edge:=X*(width*2./7.)
		var dye:=paint.darkened(.025*(j%3)) if j!=4 else EDGE
		var near:=Z*.583-Y*.193
		var far:=-Z*.571-Y*.192
		b.quad(a,a+edge,a+edge+near,a+near,dye)
		b.quad(a+far,a+far+edge,a+edge,a,dye.darkened(.058))
		var drop:=Y*generator.randf_range(.089,.151)
		b.quad(a+near,a+near+edge,a+near+edge-drop,a+near-drop,dye.darkened(.17))

func _depots(b:B,store:Callable):
	# Market crews can fold or wheel every loose piece off a build site.
	# Shared yard_stock clears each object with the actual post footprint.
	for spec in [[-24.76,-1.16,GREEN,1.32],[-21.17,.223,TILE,1.276],[-25.523,3.32,COBBLE,1.11],
			[-13.948,-8.754,COBBLE,1.68],[-8.785,5.39,TILE,1.51]]:
		var p:=Vector3(spec[0],-.024,spec[1])
		_counter(store.call(),p,spec[2],spec[3])
	var loads:=[Vector2(-23.792,2.3),Vector2(-14.55,-7.036),Vector2(-8.428,6.694),
			Vector2(.775,2.491),Vector2(2.32,-6.875),Vector2(10.91,-6.302),Vector2(18.453,4.74)]
	for i in loads.size():
		var q:Vector2=loads[i]
		_barrow(store.call(),Vector3(q.x,-.019,q.y),[2,1,3,0,1,2,0][i])
	# Ambulance turnaround, supply yard and the loading slip at the railhead.
	for row in [[.442,4.25,-1.524,0,CREAM],[21.233,4.659,.13,1,GREEN],[13.091,-6.218,3.101,2,STONE],[-10.419,9.37,-1.68,3,SOOT],[1.88,-8.869,-.33,2,TILE]]:
		var p:=Vector3(row[0],-.023,row[1])
		var front:=X.rotated(Y,row[2])
		for s:float in [-1.,1.]:
			var end:=p+Z.rotated(Y,row[2])*.679*s
			b.line(end-front*1.263,end+front*1.144,.058,EDGE.darkened(.18))
		var truck:B=store.call()
		truck.park(p,row[2],row[3],row[4])
	# Dray loading edges to one side of the track buffers, clear of the road.
	for x in [7.3,9.]:
		var p:=Vector3(x,-.021,-6.602)
		b.line(p-X*.649,p+X*.649,.118,STONE)
		for s:float in [-1.,1.]:b.line(p+X*.649*s,p+X*.649*s+Z*1.12,.071,STONE)
		if x<8.:_barrow(store.call(),p+Z*.484)

func _threshold(b:B,c:Vector3,dir:Vector3,length:float):
	# A short reinforced loading sill under the recessed ambulance door.
	var cross:=Y.cross(dir)
	b.beam(c-Y*.013,c+dir*length-Y*.013,2.305,.082,COBBLE)
	for s:float in [-1.,1.]:
		var a:=c+cross*s*.936+Y*.029
		b.line(a,a+dir*length,.044,STONE)
		var turn:=c+cross*s*.494+Y*.0285
		b.line(turn,turn+dir*length,.218,SOOT)
	b.line(c+Y*.031+cross,c+Y*.031-cross,.048,SLATE)

func build_site(map):
	generator.seed=87031
	var b:=B.new()
	b.fixed_upright=true
	_paving(b)
	_surface(b)
	_threshold(b,Vector3(.749,0.,-1.144),X,.572)
	_threshold(b,Vector3(3.353,0.,2.56),-Z,.957)
	for i in map.SCENERY.size():
		var row:Array=map.SCENERY[i]
		var p:=Vector3(row[1].x,0.,row[1].y)
		match row[0]:
			"clinic":_clinic(b,p)
			"arcade":_arcade(b,p)
			"rail":_rail(b,p)
			_:_block(b,p,row[2],i)
	_yard_stock(b,_depots)
	fixed_surface.add_child(b.finish("ArcadeCourt"))

func _raise(rig,e:Dictionary):
	var rise:=smoothstep(0.,.59,e.screen)
	rig.lift.position.y=.49+.489*rise
	for i in 3:rig.wings[i].position.x=(i-1)*.847*smoothstep(.373,.66,e.screen)
	rig.roll(e.age,e.distance)

func _burst(rig,e:Dictionary):
	rig.roll(e.distance,e.age)
	rig.hull.rotation.z=.004*sin(e.age*7.98)
	for i in 2:
		var impact:float=e.get("net_%d"%i,-1.)
		var age:float=e.age-impact if impact>=0. else -1.
		var lifted:=smoothstep(.3+i*.23,1.3+i*.28,e.age)
		rig.screens[i].rotation.z=lerpf(-1.485,.22,lifted*(1.-smoothstep(0.,.38,age)))
		rig.ash[i].visible=age>=0. and age<.144
		rig.ash[i].scale=Vector3.ONE*clampf(.25+age*5.,.1,1.)

func sync_local(g,_time:float):
	if g.water<previous:flash=_time
	previous=g.water
	_clear_stock(g.towers)
	for i in racks.size():racks[i].visible=g.water>i
	var seen:={}
	for e in g.enemies:
		if e.type!="shutter" and e.get("machine","")!="ward":continue
		seen[e.id]=true
		var rig=fleet.get(e.id)
		if rig and rig.get_meta("unit")!=e.type:
			rig.queue_free()
			rig=null
		if not rig:
			rig=Shutter.new() if e.type=="shutter" else Ward.new()
			rig.set_meta("unit",e.type)
			add_child(rig)
			fleet[e.id]=rig
		var at:=Board.anchor(e)
		rig.position=Vector3(at.x,.028+e.height+.005*sin(e.distance*7.),at.y)
		rig.basis=Basis(Y,-e.angle)
		if e.type=="shutter":
			# The study's cold cases open to the kerb on the other side.
			# Reverse the bodywork laterally, leaving wheel travel intact.
			rig.basis=rig.basis*Basis.FLIP_Z
			_raise(rig,e)
		else:_burst(rig,e)
	for id in fleet.keys():
		if not seen.has(id):
			fleet[id].queue_free()
			fleet.erase(id)
