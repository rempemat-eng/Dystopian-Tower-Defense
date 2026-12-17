extends "res://src/regional/site.gd"
## Curtains of wet sand and silt follow the two recovery aprons. The
## settling basins and the river occupy distinct levels below the footings.
const Wash=preload("res://src/regional/beds/wash.gd")
const Stop=preload("res://src/regional/beds/register.gd")
const Pond=preload("res://src/regional/beds/clarifier.gd")
const Bank=preload("res://src/regional/beds/basins.gd")
const West=preload("res://src/regional/west_plant.gd")
const Kit=preload("res://src/regional/regions/site_kit.gd")
const Steel=preload("res://src/yard_steel.gd")
const Store=preload("res://src/regional/workyards.gd")
const B=preload("res://src/fieldworks.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const IRON:=Color("383d3c")
const LICHEN:=Color("777947")
const WASH:=Color("396b68")
const OX:=Color("8d4931")
const CORK:=Color("ac8751")
const GALV:=Color("767a6f")
const STEP:=Color("a5a08d")
const LIMESTONE:=Color("776f61")
const WATER:=Color("56a29a")
const GLASS:=Vector3(21.412,.012,1.89)
const HALF_DECK:=1.485
const LADDER_ANGLE:=.857
const FEED_X:=23.963
var rakes:Array[MeshInstance3D]=[]
var gates:Array[MeshInstance3D]=[]
var fill:MeshInstance3D
var red:MeshInstance3D
var liquid:=ShaderMaterial.new()
var prior:=20
var alarm:=-10.
var overflow:=Vector2.ZERO
var rain:=RandomNumberGenerator.new()

func light(sun,camera):
	preload("res://src/regional/return/fleet/field_light.gd").light(13,camera,sun)
func stock_pin()->Vector3:return GLASS+Y*1.32
func _mark_road(p:Vector3)->bool:
	return p.x<10.81 or p.x>13.62

func _fd_pave(batch,path:Array,layer:float):
	var first:int=batch.verts.size()
	# Keep the first vehicles on an approach instead of exposing a
	# transverse cut through the road at the widest camera setting.
	var row:Array=[]
	var entry:Vector2=path.front()
	var out:Vector2=path[1].direction_to(entry)
	for j in range(60,0,-1):row.append(entry+out*.16*j)
	row.append_array(path)
	super._fd_pave(batch,row,layer)
	for i in range(first,batch.verts.size()):
		var v:Vector3=batch.verts[i]
		if v.y>.025:continue
		var src:Color=batch.colors[i]
		var damp:=smoothstep(6.3,8.82,absf(v.z))
		batch.colors[i]=src.lerp(Color(.32,.334,.287,src.a),.14+.18*damp if v.y>.012 else .68)

func _retaining(b:B):
	# The outer strips form a single U with the pump apron. Only one
	# concrete surface at each x,z, including the two angled corners.
	var shape:=PackedVector2Array([Vector2(-17.91,-7.43),Vector2(4.94,-7.84),
		Vector2(8.78,-5.17),Vector2(10.97,.05),Vector2(6.,5.61),Vector2(3.74,7.51),
		Vector2(-17.91,7.63),Vector2(-17.91,4.25),Vector2(.12,4.25),
		Vector2(.12,-4.25),Vector2(-17.91,-4.25)])
	for j in range(-7,7):
		for i in range(-11,7):
			var a:=Vector2(1.814*i+.359*(j%2),1.278*j+.025)
			var u:=Vector2(1.814,0.)
			var v:=Vector2(0.,1.278)
			for part in Geometry2D.intersect_polygons(shape,PackedVector2Array([a,a+u,a+u+v,a+v])):
				var tri:=Geometry2D.triangulate_polygon(part)
				var tint:=STEP.lerp(GALV,rain.randf_range(.025,.28)).darkened(rain.randf_range(.013,.134))
				for t in range(0,tri.size(),3):
					var p:Vector2=part[tri[t]]
					var q:Vector2=part[tri[t+1]]
					var r:Vector2=part[tri[t+2]]
					b.triangle(Vector3(p.x,-.006,p.y),Vector3(q.x,-.006,q.y),Vector3(r.x,-.006,r.y),tint)
				for t in part.size():
					var p:Vector2=part[t-1]
					var q:Vector2=part[t]
					var c:=Vector3(p.x,-.004,p.y)
					var d:=Vector3(q.x,-.004,q.y)
					b.line(c,d,.017,LIMESTONE)
					if rain.randf()>.39 or d.distance_to(c)<.52:continue
					var m:=c.lerp(d,.52)
					b.triangle(m,c.lerp(d,.68),m+X*.062-Z*.036,tint.darkened(.17))
	for j in shape.size():
		var a:=Vector3(shape[j-1].x,-.041,shape[j-1].y)
		var c:=Vector3(shape[j].x,-.041,shape[j].y)
		b.beam(a,c,.049,.076,LIMESTONE)
	for code in ["SILT","SAND"]:
		var z:float=-5.18 if code=="SILT" else 5.18
		Steel._stamp(b,Vector3(-16.23,.003,z),X*.824,-Z*.163,code)
	for i in 2:
		var side:float=2.*i-1.
		# Splitter valve by the bed, well below the sightline, and a
		# hinged shutter on the west sill of the recovery channel.
		var foot:=Vector3(-18.411,-.064,5.89*side)
		b.block(foot+Y*.099,Vector3(.747,.223,.818),.07,LIMESTONE)
		b.block(foot+Y*.342,Vector3(.409,.341,.471),.044,IRON)
		b.pipe(foot+Y*.514,foot+Y*.826,.069,B.ZINC)
		b.pipe(foot+Y*.73,foot+Y*.782,.132,OX)
		var hand:=B.new()
		for j in 16:
			var a:=X.rotated(Y,TAU*j/16.)*.327
			var c:=a.rotated(Y,TAU/16.)
			hand.pipe(a,c,.026,CORK)
			if j%4==0:hand.pipe(a,Vector3.ZERO,.022,IRON)
		hand.pipe(-Y*.036,Y*.072,.053,B.BRASS)
		var node:=hand.finish("Wash handle")
		node.position=foot+Y*.837
		gates.append(node)
		add_child(node)
		b.pipe(foot+Z*.38*side+Y*.344,foot+Y*.344,.084,WASH)
		var down:=foot+Z*.38*side
		b.pipe(down,down+Y*.393,.103,WASH)

func _apron(b:B,water:B,path:Array,side:float):
	# Flush gutters beneath the removable tread. End each at a screened
	# sump before the bed bends inwards. Keep the paved road dry.
	var last:=[]
	for i in range(1,path.size()-1):
		var p:Vector2=path[i]
		if p.x< -18.43:continue
		if p.x>4.1:break
		var dir:Vector2=path[i-1].direction_to(path[i+1])
		var edge:=Vector3(dir.y*side,0.,-dir.x*side)
		var q:=Vector3(p.x,.013,p.y)
		var row:=[q+edge*1.073,q+edge*1.392]
		if last:
			water.quad(last[0],last[1],row[1],row[0],Color.WHITE)
			for j in 2:b.beam(last[j],row[j],.034,.03,IRON)
		if (not last) or p.x>3.94 or i%3==0:
			b.beam(row[0]+Y*.019,row[1]+Y*.019,.035,.029,OX if i%6 else GALV)
		last=row

func _bridge(b:B):
	var midpoint:=Vector3(15.83,0.,.04)
	b.block(midpoint-Y*.102,Vector3(4.09,.211,3.161),.07,LIMESTONE)
	for side:float in [-1.,1.]:
		var abut:=midpoint+X*(side*1.583)
		b.block(abut-Y*.42,Vector3(.61,.432,3.36),.048,IRON)
		b.block(abut-Y*.277,Vector3(.483,.141,3.26),.038,STEP)
		b.beam(abut-Z*1.2+Y*.041,abut+Z*1.2+Y*.041,.032,.008,IRON)
		var corner:=midpoint+Z*side*HALF_DECK
		b.beam(corner-X*1.992,corner+X*1.992,.193,.148,GALV)
		b.beam(corner-X*1.707-Y*.172,corner+X*1.707-Y*.172,.132,.183,IRON)
		for i in 6:
			var post:=corner+X*(i-2.5)*.74
			b.block(post+Y*.084,Vector3(.126,.058,.169),.008,OX)
			b.beam(post,post+Y*.513,.065,.069,IRON)
			if i in [0,5]:
				b.block(post+Y*.481,Vector3(.099,.082,.091),.014,STEP)
		for h:float in [.264,.465]:
			var rail:=corner+Y*h
			b.beam(rail-X*1.927,rail+X*1.926,.066,.085,OX if h<.3 else GALV)
		# The filtered main passes across on saddles under the deck.
		var hanger:=corner+Z*.161*side-Y*.157
		b.pipe(hanger-X*1.98,hanger+X*1.98,.086,WASH,12)
		for j in 5:
			var collar:=hanger+X*(j-2)*.84
			b.pipe(collar-X*.041,collar+X*.041,.104,IRON)
			b.beam(collar,collar-Z*.21*side,.051,.05,IRON)

func _depot(b:B):
	var tank:=Vector3(Stop.WORKS[0][1].x,0.,Stop.WORKS[0][1].y)
	# Shipping apron beyond the last axle. Both hose ends terminate in
	# the wall of the vessel, at the side of the reversing bay.
	b.block(tank-X*2.636-Y*.049,Vector3(2.432,.104,2.36),.13,LIMESTONE)
	b.pipe(tank-Y*.095,tank+Y*.217,2.016,LIMESTONE,38)
	b.pipe(tank+Y*.212,tank+Y*.263,1.944,IRON,40)
	b.pipe(tank+Y*.226,tank+Y*2.287,1.764,WASH,44)
	for j in 30:
		var n:=X.rotated(Y,j*TAU/30.)
		var tangent:=n.cross(Y)
		var seam:=tank+n*1.76
		b.beam(seam+Y*.281,seam+Y*2.302,.019,.027,WASH.darkened(.221))
		for h:float in [.379,1.254,2.175]:
			var weld:=seam+Y*h
			b.pipe(weld,weld+n*.038,.025,IRON,6)
		if j%4==2:
			var top:=seam+n*.022+Y*2.218
			b.triangle(top,top+tangent*.14,top+tangent*.06-Y*(.18+.11*sin(j)),OX)
	for h:float in [.306,1.163,2.223]:
		b.pipe(tank+Y*h,tank+Y*(h+.071),1.791,GALV,46)
	b.pipe(tank+Y*2.259,tank+Y*2.318,1.812,B.PATINA,46)
	b.pipe(tank+Y*2.318,tank+Y*2.459,1.39,OX,32,1.219)
	for j in 16:
		var d:=X.rotated(Y,TAU*j/16.)
		b.beam(tank+d*1.396+Y*2.32,tank+d*1.219+Y*2.465,.031,.023,IRON)
	West.cap(b,tank,1.764,2.46,.46,"13",WASH)
	Kit.tank_access(b,tank,1.764,2.315,LADDER_ANGLE,.213,IRON)
	var vent:=tank+Y*2.41+Z*.119+X*.89
	b.pipe(vent,vent+Y*.194,.077,IRON,12)
	b.pipe(vent+Y*.19,vent+Y*.294,.148,CORK,16,.036)
	b.block(GLASS-Y*.036,Vector3(.71,.108,.549),.021,LIMESTONE)
	fill=West.meter(b,GLASS,tank+Vector3(-.44,0.,1.41),WATER)
	Kit.cage(b,GLASS+Y*1.32)
	red=Kit.light().finish("Low level",true)
	red.position=GLASS+Y*1.32
	red.hide()
	add_child(red)
	add_child(fill)
	var s:=Vector3(20.492,-.027,-1.53)
	b.block(s+Y*.146,Vector3(.61,.318,.57),.031,LIMESTONE)
	b.pipe(s+Y*.257,s+Y*.95,.134,WASH,14)
	for h in [.313,.751,.923]:
		b.pipe(s+Y*h,s+Y*(h+.035),.181,IRON,12)
	var end:=tank+Vector3(-1.38,.884,-.84)
	b.pipe(s+Y*.911,end,.129,WASH,14)
	b.pipe(s+Y*.95,s+Y*1.204,.041,B.BRASS,8)
	for j in 12:
		var d:=X.rotated(Y,TAU*j/12.)*.205
		b.pipe(s+Y*1.189+d,s+Y*1.189+d.rotated(Y,TAU/12.),.017,OX)
		if j%3==0:b.pipe(s+Y*1.189,s+Y*1.189+d,.013,OX)
	Steel._stamp(b,Vector3(20.58,.013,.218),X*.442,-Z*.108,"FILL")

func _works(b:B):
	var works:=Vector3(18.31,-.046,-9.08)
	var shed:=Vector3(-22.68,-.046,1.05)
	var plant:=Vector3(20.42,-.046,6.73)
	West.drive(b,[Vector2(-37.,3.56),Vector2(-23.,3.33),Vector2(-19.4,3.43),Vector2(-19.12,6.16),Vector2(-19.7,8.09)],251,LIMESTONE,-.022,.746)
	West.drive(b,[Vector2(18.54,-.87),Vector2(18.97,-4.64),Vector2(19.46,-6.73),Vector2(24.21,-6.92),Vector2(37.,-7.07)],271,LIMESTONE,-.021,.697)
	West.drive(b,[Vector2(37.,9.84),Vector2(24.34,9.08),Vector2(20.,9.14),Vector2(17.64,8.53),Vector2(18.02,3.4),Vector2(18.61,2.6),Vector2(18.89,.86)],173,LIMESTONE,-.026,.684)
	b.bay(shed,[LIMESTONE,OX,IRON,OX,B.ZINC,LIMESTONE])
	Kit.plate(b,shed-X*1.035+Z*1.101+Y*1.267,"RAW",.96,.213,IRON,.127)
	# Drive shaft housing, extractor and a pair of intakes by the flume.
	b.block(works+Y*.166,Vector3(5.39,.416,3.1),.153,LIMESTONE)
	b.block(works+Y*1.043,Vector3(4.974,1.571,2.81),.082,WASH.darkened(.17))
	for j in 32:
		var v:=works+X*(j-15.5)*.151+Z*1.398
		b.beam(v+Y*.331,v+Y*1.816,.092,.071,WASH.darkened(.215*.5*(1.+cos(j))))
	for dx:float in [-1.,1.]:
		var panel:=works+X*dx*2.48
		for j in 17:
			var rib:=panel+Z*(j-8)*.161
			b.beam(rib+Y*.373,rib+Y*1.81,.067,.064,IRON)
		var ridge:=works+Y*2.357
		b.roof(ridge,Z*dx*1.664-Y*.536,5.533,[B.RUST,IRON,GALV,WASH,IRON,GALV,WASH,OX],dx>0.)
		b.triangle(ridge+X*dx*2.492,panel+Z*1.454+Y*1.84,panel-Z*1.454+Y*1.84,B.PATINA)
	var face:=works+Z*1.49
	var door:=face+X*.776
	b.block(door+Y*1.012,Vector3(2.16,1.349,.081),.025,IRON)
	for j in 16:
		var shutter:=door+Y*(.401+j*.081)+Z*.044
		b.beam(shutter-X*1.008,shutter+X*1.008,.032,.068,GALV)
	for j in 4:
		b.block(door+Z*(.095+j*.115)+Y*(.27-j*.081),Vector3(2.066,.15,.174),.026,LIMESTONE)
	for j in 4:
		var pane:=face+Y*1.28+X*(j*.339-2.012)
		b.block(pane,Vector3(.364,.543,.06),.014,IRON)
		b.block(pane+Z*.038,Vector3(.296,.437,.021),.01,Color("485c57"))
	Kit.plate(b,face+Z*.063+Y*.745-X*1.584,"WASH 13",1.223,.244,IRON,.162)
	Store.vent(b,works+Y*2.315+X*.68,1.357)
	b.bay(plant,[B.RUST,OX,IRON,B.PATINA,IRON,LIMESTONE])
	Kit.plate(b,plant-X*.894+Z*1.096+Y*1.251,"CLEAR",.969,.21,B.PATINA,.146)
	b.supply(Vector3(-20.85,.193,.24),Vector3(-17.12,.179,.24),.157,-.058,WASH)
	b.supply(Vector3(21.624,.34,5.947),Vector3(FEED_X,.35,5.941),.13,-.058,WASH)
	b.supply(Vector3(FEED_X,.35,5.941),Vector3(FEED_X,.343,1.327),.127,-.058,WASH)
	b.supply(Vector3(16.129,.619,-9.06),Vector3(14.31,.584,-9.06),.144,-.046,WASH)
	b.pipe(Vector3(14.31,.606,-9.06),Vector3(14.31,-.315,-9.06),.149,IRON,10)
	b.fence(Vector3(24.44,0.,-5.379),Vector3(24.654,0.,-3.016),2)
	b.fence(Vector3(17.089,0.,3.64),Vector3(16.841,0.,8.092),3)
	b.park(Vector3(22.91,-.051,-4.624),-.114,2,Color("60634b"))
	Store.skid(b,Vector3(-19.37,-.061,-1.57),1.43,.851)
	for j in 6:
		var axis:=Vector3(-19.37,-.061,-1.57)+Z*(j%3-1)*.253+Y*(.277+int(j/3)*.203)
		b.pipe(axis-X*.744,axis+X*.744,.114,OX if j%2 else WASH,12)
		b.pipe(axis+X*.738,axis+X*.763,.086,IRON,12)

# Filter screens, spare pump lids, coagulant barrels and the low
# backwash manifolds ride on skids. Move a skid if its bay is occupied.
func _stores(fixed:B,store:Callable):
	for at:Vector3 in [Vector3(.96,0.,-3.08),Vector3(5.09,0.,3.46),Vector3(1.82,0.,2.68)]:
		var b:B=store.call()
		Store.skid(b,at,1.37,.94)
		if at.z>3.:
			for j in 2:
				var c:=at+X*(j-.5)*.586+Y*.168
				var hue:=WASH if j else OX
				b.pipe(c,c+Y*.534,.251,hue,16)
				for y in [.014,.294,.518]:
					b.pipe(c+Y*y,c+Y*(y+.027),.258,IRON,16)
				b.pipe(c+Y*.544,c+Y*.559,.235,hue.lightened(.1),16)
				b.pipe(c+Y*.555-X*.156,c+Y*.609-X*.156,.041,CORK,10)
			continue
		if at.z<0.:
			for x:float in [-.51,.51]:
				for side:float in [-1.,1.]:
					var foot:=at+X*x+Z*.321*side
					b.beam(foot+Y*.163,at+X*x+Y*.869,.066,.079,IRON)
			b.pipe(at-X*.624+Y*.86,at+X*.624+Y*.86,.042,OX)
			for side:float in [-1.,1.]:
				var seat:=at+Z*.369*side+Y*.176
				var head:=at+Z*.071*side+Y*.817
				b.beam(seat-X*.67,seat+X*.67,.073,.072,GALV)
				b.beam(head-X*.67,head+X*.67,.065,.076,GALV)
				for j in 16:
					var dx:=X*(j-7.5)*.078
					b.beam(seat+dx,head+dx,.044,.05,WASH if j%3 else GALV)
		else:
			for i in 3:
				var p:=at+Z*(i-1)*.311+Y*.318
				b.pipe(p-X*.701,p+X*.701,.127,OX if i==0 else GALV,12)
				for dir:float in [-1.,1.]:
					var tip:=p+X*.625*dir
					b.pipe(tip,tip+X*.062*dir,.153,IRON,12)
					b.pipe(tip+X*.072*dir,tip+X*.077*dir,.089,Color("282727"),12)
			for pos:float in [-.4,.4]:
				b.beam(at+X*pos-Z*.46+Y*.45,at+X*pos+Z*.46+Y*.45,.04,.02,CORK)
				for s:float in [-1.,1.]:
					var stud:=at+X*pos+Z*.46*s
					b.beam(stud+Y*.163,stud+Y*.459,.043,.022,CORK)
	# The bays drain through a pair of tapered slots between the two rakes.
	for dx:float in [-.06,.06]:
		var a:=Vector3(-8.705+dx,-.002,-4.198)
		fixed.beam(a,a+Z*8.396,.063,.019,IRON)
	for j in 52:
		var c:=Vector3(-8.705,.009,(j-25.5)*.16)
		fixed.beam(c-X*.13,c+X*.13,.045,.03,GALV)
	for v:Vector3 in [Vector3(2.23,-.004,-.417),Vector3(-12.03,-.004,5.8),Vector3(-1.14,-.004,-5.96)]:
		fixed.block(v,Vector3(1.425,.019,.81),.019,LIMESTONE)
		for j in 8:
			var c:=v+Z*(j-3.5)*.079+Y*.009
			fixed.beam(c-X*.611,c+X*.612,.037,.01,IRON)
		for dx:float in [-.441,.441]:
			fixed.beam(v+X*dx-Z*.378+Y*.021,v+X*dx+Z*.378+Y*.021,.065,.016,GALV)

# One batch for the whole yard used to submit both outer works even
# with just the central filters in view. Keep complete triangles in the
# original coordinate system. Godot culls each group independently for
# the camera *and* the shadow pass, including while panning or tilting.
static func _sections(terrain:B)->Array[B]:
	var sections:Array[B]=[B.new(),B.new(),B.new()]
	var points:=terrain.verts
	var start:=0
	var current:=0
	for i in range(0,points.size()+1,3):
		var next:=-1
		if i<points.size():
			var a:=points[i].x
			var b:=points[i+1].x
			var c:=points[i+2].x
			next=1 if maxf(a,maxf(b,c))< -17.2 else 2 if minf(a,minf(b,c))>17.2 else 0
		if next==current:continue
		if i>start:
			var piece:=sections[current]
			piece.verts.append_array(points.slice(start,i))
			piece.normals.append_array(terrain.normals.slice(start,i))
			piece.colors.append_array(terrain.colors.slice(start,i))
		current=next
		start=i
	return sections

func build_site(map):
	rain.seed=713521
	var terrain:=B.new()
	var water:=B.new()
	terrain.fixed_upright=true
	Bank.new().draw(terrain,water)
	_retaining(terrain)
	_apron(terrain,water,map.road,-1.)
	_apron(terrain,water,map.lower,1.)
	for px:float in [-13.11,-4.3]:
		var rake:=Pond.basin(terrain,water,Vector3(px,0.,0.),px< -8.7)
		add_child(rake)
		rakes.append(rake)
	_bridge(terrain)
	_works(terrain)
	_yard_stock(terrain,_stores)
	_depot(terrain)
	var sections:=_sections(terrain)
	for i in sections.size():
		fixed_surface.add_child(sections[i].finish(["Water filters","Raw water bank","Depot bank"][i]))
	var flow:=water.finish("Wetland")
	flow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	liquid.shader=preload("res://src/regional/beds/wash.gdshader")
	flow.material_override=liquid
	add_child(flow)

func sync_local(g,t:float):
	_clear_stock(g.towers)
	var wash=g.rules
	for i in 2:
		var remaining:float=wash.until-wash.clock if wash.bank==i else 0.
		var tip:=smoothstep(0.,.51,remaining)*smoothstep(0.,.76,Wash.DURATION-remaining)
		overflow[i]=tip
		gates[i].rotation.y=tip*2.84*(1.-2.*i)
	fill.scale.y=clampf(g.water/20.,.001,1.)
	if raided(g,prior):alarm=t
	prior=g.water
	red.visible=g.water<=4 or t-alarm<.93
	liquid.set_shader_parameter("overflow",overflow)

func advance(time:float):
	liquid.set_shader_parameter("clock",time)
	if rakes.size()==2:
		rakes[0].rotation.y=.73+.092*time+.013*sin(.52*time)
		rakes[1].rotation.y=1.56-.071*time+.018*cos(.472*time)
