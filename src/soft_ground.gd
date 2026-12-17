extends Node3D
## All roadway warnings and spill hardware are part of a single static mesh.
static var Map := preload("res://src/map.gd").new()
const Batch = preload("res://src/props.gd")
const STEEL := Color("373634")
const INK := Color("1f2425")
const AMBER := Color("edb93e")
const PIPE := Color("36596d")
const DARK_BLUE := Color("20444f")
const SLAT := Color("668596")
const DRAIN := Color("315863")
const ENAMEL := Color("eee7cf")
const KERB_TOP := .042
const UP := Vector3.UP
const RIGHT := Vector3.RIGHT
# Tilt each enamel face toward the orthographic camera.
const FACE := preload("res://src/map.gd").EYE
const RISE := Vector3(0,FACE.z,-FACE.y)

var _layout

func _init(layout=Map):
	_layout=layout

# Shared normals at each joint keep the outer rim continuous around bends.
static func edge(i:int,path:Array=Map.road) -> Vector3:
	var a:Vector2 = path[maxi(0,i-1)]
	var b:Vector2 = path[mini(i+1,path.size()-1)]
	return Vector3(b.x-a.x,0,b.y-a.y).normalized().cross(UP)

static func _point(i:int,path:Array=Map.road) -> Vector3:
	var p:Vector2 = path[i]
	return Vector3(p.x,0,p.y)

static func spill_anchor(i:int,layout=Map) -> Vector3:
	# At the final crest the pipe faces uphill. Tuck it closer to the kerb
	# so the entire projected cap still falls inside the spill snap radius.
	var offset := -1.31 if i==layout.SPILL_SITES.back() else 1.49
	if layout.equipment.has("sides"):offset=layout.equipment.get("service_offset",1.39)*layout.equipment.sides[layout.SPILL_SITES.find(i)]
	return _point(i,layout.road)+edge(i,layout.road)*offset

static func warning_anchor(zone:Vector2i,path:Array=Map.road,layout=Map) -> Vector3:
	var p:Vector2=layout.warning_anchor(zone,path)
	return Vector3(p.x,0.,p.y)

func _ready():
	var b := preload("res://src/fieldworks.gd").new()
	if _layout.airfield:
		const Strip=preload("res://src/air_strip.gd")
		Strip.strip(b,_layout,true)
		Strip.strip(b,_layout,false)
	for zone in _layout.SOFT_ZONES:
		_wash(b,zone,_layout.road)
		_warning(b,warning_anchor(zone,_layout.road,_layout))
		if not _layout.lower.is_empty() and _layout.lower[zone.x]!=_layout.road[zone.x]:
			_wash(b,zone,_layout.lower)
			_warning(b,warning_anchor(zone,_layout.lower,_layout))
	for i in _layout.SPILL_SITES:
		_spillway(b,i)
	for i in b.colors.size():
		b.colors[i] = b.colors[i].srgb_to_linear()
	add_child(b.mesh())

func _wash(b:Batch,zone:Vector2i,path:Array):
	# Old trench margins remain visible, but the replacement surface still
	# carries the road paint, brake scars, aggregate and the underlying repairs.
	var roll := RandomNumberGenerator.new()
	roll.seed = zone.x*97
	_ramp(b,path,zone.x,1.)
	_ramp(b,path,zone.y,-1.)
	var lane := path.slice(zone.x,zone.y+1)
	var wear := preload("res://src/asphalt.gd").new(true)
	wear.tracks(b,lane,.031,Color("504942"),Color("2d2925"),zone.x,true)
	for i in range(zone.x,zone.y):
		var start := _point(i,path)+UP*KERB_TOP
		var end := _point(i+1,path)+UP*KERB_TOP
		var along := start.direction_to(end)
		var n := edge(i,path)
		var m := edge(i+1,path)
		for side in [-1.,1.]:
			var a:Vector3 = start+n*.9*side
			var z:Vector3 = end+m*.9*side
			var outer_a:Vector3 = a+n*.117*side
			var outer_z:Vector3 = z+m*.117*side
			# Sink both cheeks of the casting through the camber so the
			# black band hides its own underside at all three tilts.
			var left:Vector3=a if side>0 else outer_a
			var right:Vector3=outer_a if side>0 else a
			var left_end:Vector3=z if side>0 else outer_z
			var right_end:Vector3=outer_z if side>0 else z
			b.quad(left,left_end,right_end,right,INK)
			b.quad(left-n*.009-UP*.069,left_end-m*.009-UP*.069,left_end,left,STEEL)
			b.quad(right,right_end,right_end+m*.009-UP*.069,right+n*.009-UP*.069,STEEL)
			if i==zone.x:b.quad(left-along*.009-UP*.069,left,right,right-along*.009-UP*.069,STEEL)
			if i==zone.y-1:b.quad(left_end,left_end+along*.009-UP*.069,right_end+along*.009-UP*.069,right_end,STEEL)
			var lift := UP*.003
			var length := a.distance_to(z)
			var count := maxi(1,roundi(length/.38))
			for k in count:
				var t := k/float(count)
				var head := a.lerp(z,t)+lift
				var tail := a.lerp(z,t+roll.randf_range(.36,.65)/count)+lift
				var breadth := roll.randf_range(.081,.111)
				var off_n:Vector3 = n*side*breadth+along*.044
				if side<0.:
					head+=off_n
					tail+=off_n
					off_n=-off_n
				# Abrasion belongs to the end of the stripe. A freestanding
				# dark mark over each casting reads like a loose tile.
				var rub:=roll.randf()
				var heel:=tail+off_n-(tail-head)*maxf(0.,.16-rub)
				b.quad(head,tail,heel,head+off_n,AMBER)
				if rub<.56:
					var worn:=AMBER.darkened(.17+.4*rub)
					b.colors[-4]=worn
					b.colors[-3]=worn
			if roll.randf()<.6:
				var chip:Vector3 = a.lerp(z,roll.randf())-n*side*roll.randf_range(.044,.227)-UP*.011
				b.quad(chip,chip+along*.044,chip+along*.041+n*.018,chip+n*.013,Color("665949"))
			# A pair of short angled bars marks each end of the broken kerb.
			if i in [zone.x,zone.y-1]:
				for j in 2:
					var tip := a.lerp(z,.23+j*.36)+UP*.011
					b.line(tip,tip-n*side*.166+along*.085,.054,Color("e5c58a"))

# Flush sliding lids over each end of the inspection ramp. The dark
# reveal and paired track guides are let into the paving. Surface wheels
# and trailers keep the full width, even through a posted gallery.
func _ramp(b:Batch,path:Array,index:int,sign_dir:float):
	var p:=_point(index,path)+UP*.07
	var n:=edge(index,path)
	var t:=UP.cross(n)*sign_dir
	var hinge:=p+t*.494
	b.line(p-t*.117,hinge+t*.189,1.554,INK)
	for i in 4:
		var seam:=p+t*(.612-i*.126)+UP*.004
		b.line(seam-n*.743,seam+n*.743,.111,STEEL.lightened(.038*i))
	for side:float in [-1.,1.]:
		var a:=p+n*.612*side+UP*.009
		b.line(a,a+t*.64,.034,Color("a99476"))
		for i in 3:
			var tooth:=a+t*.168*i
			b.line(tooth,tooth+t*.079-n*.131*side,.063,AMBER)
		var lamp:=p+n*.798*side
		b.box(lamp,Vector3(.163,.063,.153),STEEL)
		b.box(lamp+UP*.039,Vector3(.113,.019,.101),Color("ffcc71"))
		b.line(p+t*.032+n*.629*side+UP*.018,p+t*.032+n*.139*side+UP*.018,.047,ENAMEL)

# A hand-cut hazard sign, the same symbol at every soft-ground entrance.
func _warning(b:Batch,p:Vector3):
	b.box(p+UP*.046,Vector3(.32,.15,.23),STEEL)
	b.box(p+UP*.35,Vector3(.11,.64,.09),INK)
	b.box(p+UP*.17,Vector3(.132,.09,.1),AMBER)
	var center := p+UP*.67
	for layer in [[0.,.49,INK],[.038,.425,AMBER]]:
		var mid:Vector3 = center+FACE*layer[0]
		var r:float = layer[1]
		b.quad(mid+RISE*r,mid+RIGHT*r,mid-RISE*r,mid-RIGHT*r,layer[2])
	# Chipped lower corners, with two fixing bolts clear of the chevrons.
	for side in [-1.,1.]:
		var pit:Vector3 = center+FACE*.05+RIGHT*.279*side
		var rust := Color("6b472d")
		b.triangle(pit-RISE*.084,pit+RIGHT*.049,pit+RISE*.036,rust)
		var bolt := pit+FACE*.004
		b.quad(bolt+RISE*.017,bolt+RIGHT*.048+RISE*.017,bolt+RIGHT*.048-RISE*.039,bolt-RISE*.039,STEEL)
	for row in 2:
		var v := center+FACE*.06+RISE*(.046-.155*row)
		for side in [-1,1]:
			var arm:Vector3 = v+RIGHT*.19*side+RISE*.11
			b.quad(v,arm,arm-RISE*.095,v-RISE*.095,INK)

# A single foundry pattern for all eight stops. The drop is stencilled
# on the flush centre plate, never on a shoulder fitting or a tyre strip.
const BLUE:=Color("397eb0")
const LIP:=Color("669ac1")
const DROP:=Color("e0eddf")
const BED:=.054
static func grate(b:Batch,layout,i:int):
	var p:=_point(i,layout.road)+UP*BED
	var n:=edge(i,layout.road)
	var t:=n.cross(UP)
	b.line(p-n*1.05,p+n*1.05,.918,INK)
	for s:float in [-1.,1.]:
		var stop:=p+n*.989*s+UP*.004
		b.line(stop-t*.443,stop+t*.443,.115,BLUE)
		var rim:=p+t*.372*s+UP*.005
		b.line(rim-n*.94,rim+n*.94,.148,BLUE)
		b.line(rim-n*.93+t*.051*s+UP*.002,rim+n*.93+t*.051*s+UP*.002,.026,LIP)
		# Exposed cast iron on two scuffed sections of the painted edge.
		for x:float in [-.66,.47]:
			var chip:=rim+n*(x*s)+UP*.004
			b.line(chip+t*.025*s,chip+n*(.086+.032*s)+t*.035*s,.037,STEEL)
		for k in 6:
			var bar:=p+n*(.216+.13*k)*s+UP*.006
			b.line(bar-t*.3,bar+t*.3,.081,DRAIN)
			b.line(bar-t*.279+UP*.002,bar+t*.279+UP*.002,.038,SLAT)
		for end:float in [-1.,1.]:
			var pin:=stop+t*.338*end+UP*.006
			b.line(pin-t*.025,pin+t*.025,.048,SLAT)
	var hub:=p+UP*.011
	b.line(hub-n*.301,hub+n*.301,.631,STEEL)
	hub+=UP*.003
	b.line(hub-n*.268,hub+n*.268,.574,BLUE)
	# Point the stencil north on every casting, including the hairpins.
	var stencil:=PackedVector3Array([hub+UP*.003-Vector3.BACK*.252])
	for k in 11:
		var a:=lerpf(-.52,PI+.52,k/10.)
		stencil.append(hub+UP*.003+Vector3(.144*cos(a),0.,.045+.166*sin(a)))
	b.cap(stencil,DROP)

# Thin inspection lights let through a trace of blue along the two wet
# channels. One depth-tested batch sits outside the baked scenery so it
# can go dark immediately on release, even on Low. No screen-space halo.
static func ready_lights(layout)->MeshInstance3D:
	var b:=Batch.new()
	for i in layout.SPILL_SITES:
		var p:=_point(i,layout.road)+UP*(BED+.012)
		var n:=edge(i,layout.road)
		var t:=n.cross(UP)
		for s:float in [-1.,1.]:
			var a:=p+t*.356*s-n*.924
			var z:=a+n*1.848
			var light:=Color("80cdf8").srgb_to_linear()
			light.a=.85
			for sign_:float in [-1.,1.]:
				var offset:=t*.114*sign_
				b.quad(a,z,z+offset,a+offset,light)
				for vertex in [-4,-3,-2]:b.colors[vertex].a=0.
	var lamps:=b.mesh()
	lamps.name="SpillwayReady"
	lamps.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lamps.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	lamps.material_override.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	lamps.hide()
	return lamps

func _spillway(b:Batch,i:int):
	grate(b,_layout,i)
	var p:=_point(i,_layout.road)
	var pipe:=spill_anchor(i,_layout)
	var side:=p.direction_to(pipe)
	var along:=side.cross(UP)
	# A flush rectangular inspection plate with a recessed lifting key.
	# This is permanent road furniture, independent of a deployed strip.
	var end:=p+side*1.014
	b.line(end+UP*.064,pipe+UP*.064,.263,STEEL)
	b.line(end+UP*.071,pipe+UP*.071,.153,PIPE)
	var cap:=pipe+UP*.066
	b.line(cap-side*.24,cap+side*.24,.67,INK)
	cap+=UP*.005
	b.line(cap-side*.195,cap+side*.195,.602,DARK_BLUE)
	cap+=UP*.004
	for sign_x in [-1,1]:
		for sign_y in [-1,1]:
			var bolt:Vector3=cap+along*.261*sign_x+side*.152*sign_y
			b.line(bolt-along*.024,bolt+along*.024,.048,SLAT)
	for slot in range(-2,3):
		var rib:=cap+along*slot*.085
		if slot:
			b.line(rib-side*.143,rib+side*.143,.042,PIPE)
		else:
			b.line(rib-side*.092,rib+side*.092,.061,INK)
			b.line(rib+UP*.003-along*.041,rib+UP*.003+along*.041,.028,SLAT)
