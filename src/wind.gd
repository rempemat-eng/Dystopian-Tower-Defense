extends Node2D
const Words=preload("res://src/access/words.gd")
## Limekiln's fan and chalk share the traffic clock. Everything in the wedge,
## including the cursor bearing, goes through the board's ground projection.
const Map=preload("res://src/map.gd")
const Kiln=preload("res://src/kiln_rigs.gd")
const Game=preload("res://src/game.gd")
const FONT=preload("res://art/fonts/barlow-condensed.ttf")
const HEAVY=preload("res://art/fonts/barlow-900.ttf")
const INK:=Color("191f20")
const LIME:=Color("e9c975")
const ICE:=Color("9cdbd9")
const CHALK:=Color("e7e3d4")
const SLATE:=Color("495153")
const HIT_RADIUS:=42.
const Cut=preload("res://src/maps/limekiln.gd")
var _lettering:=Rect2()

static func service_plate()->Rect2:
	var c:=Map.screen(Cut.SWITCH+Vector2(Cut.PLATE_CENTER.x,Cut.PLATE_CENTER.z))-Map.lift(Cut.PLATE_CENTER.y)
	var span:=Map.pixels()*Vector2(Cut.PLATE_X.x,Cut.PLATE_Z.z)-Map.lift(Cut.PLATE_Z.y)
	return Rect2(c-span,span*2.).grow(3.)

@onready var app=get_parent()
# FX reserves these rectangles before placing optional HP and payout labels.
var markers: Array[Rect2] = []
var _silhouettes: Array[Rect2] = []
var _previous := PackedVector2Array()

func _origin()->Vector2:
	return Vector2(app.game.fan.x,app.game.fan.z)

func _tag(at:Vector2)->Rect2:
	var size:Vector2=(Vector2(107,26)*(app.prefs.scale/100.)).round()
	return Rect2((at-Vector2(size.x*.5,48+size.y)).round(),size)

# Project the actual spindle on its raised turntable, not a fixed pixel
# offset. The same bearing is used by Fan.advance on a paused dispatch.
static func rotor(base:Vector2,bearing:float)->Vector2:
	var spindle:=Kiln.SEAT+Kiln.AXIS.rotated(Vector3.UP,-bearing)
	return base+Vector2(spindle.x,spindle.z)*Map.pixels()-Map.lift(spindle.y)

func hit(screen_point:Vector2)->bool:
	if app.game.line_contract>=0 or app.game.restriction=="fixed":return false
	if app.game.fan.is_empty() or app.game.phase!="build" or app.modal!="": return false
	if app.aiming or app.chosen!="": return false
	var p:=to_local(screen_point)
	var base:=Map.screen(_origin())
	return minf(p.distance_to(base),p.distance_to(rotor(base,app.game.fan.angle)))<=HIT_RADIUS

func angle(screen_point:Vector2)->float:
	var offset:=Map.ground(to_local(screen_point))-_origin()
	return offset.angle() if offset.length_squared()>.00001 else app.game.fan.angle

func _draw():
	_previous.clear()
	for marker in markers:
		if marker.size.x<=28: _previous.append(marker.get_center())
	markers.clear()
	_silhouettes.clear()
	var g=app.game
	if g.fan.is_empty() or app.modal!="": return
	var p:=Map.screen(_origin())
	var tint:=ICE if app.prefs.colorblind else LIME
	if g.phase=="build" and g.line_contract>=0 and app.tutor.practicing():
		_dust(g.dust)
		_gusts(p,g.fan.angle,tint)
		_scour(p,tint)
		return
	if g.phase=="build" and g.dust:
		_dust(g.dust)
		_scour(p,tint)
	if g.phase=="build" and app.chosen=="":
		if not app.tutor.practicing() and app.selected<0:_manifest(g.dispatch())
		var a:float=angle(app.cursor) if app.aiming else g.fan.angle
		var hot:bool=hit(app.cursor) or app.overlay.hit(app.cursor)=="aim"
		var active:bool=app.aiming or hot
		if active:
			_projection(p,a,tint)
			_road_marks(a,tint)
		if active or app.selected<0:
			_chevrons(p,a,tint)
		if app.aiming:_tag_paint(_tag(p),tint)
	elif g.phase=="wave":
		_dust(g.dust)
		_gusts(p,g.fan.angle,tint)
		_scour(p,tint)

# Prefer the uphill verge. At square Fit, both entries run just under
# the header. Trace the full width of the plate before using the low side.
static func manifest_rect(map:Map,grade:int,tippers:int,ui:float) -> Rect2:
	var lane:=map.route(grade)
	var entry:=Map.screen(lane[10])
	var width:=185 if tippers else 110
	var p:=(entry-Vector2(width if grade else 0,31.+1.54*Map.pixels().y)).round()
	var top:=ceilf(84.*ui-preload("res://src/window_frame.gd").extra)
	var bottom:=720.+preload("res://src/window_frame.gd").extra-70.*ui
	if p.x<4 or p.x+width>1276 or entry.y<top or entry.y>bottom:return Rect2()
	p.y=maxf(p.y,top)
	if p.y+27.+Map.pixels().y>=entry.y:
		var low:=entry.y
		for j in range(11,lane.size()):
			var verge:=Map.screen(lane[j])
			low=maxf(low,verge.y)
			if absf(verge.x-entry.x)>=width+6.:break
		p.y=ceilf(low+1.43*Map.pixels().y+3.)
		if p.y+27.>bottom:return Rect2()
	return Rect2(p,Vector2(width,27))

func _manifest(wave:Dictionary):
	for i in 2:
		var count:=0
		var tippers:=0
		for n in wave.grades.length():
			if wave.grades[n]!=str(i) or wave.formation[n]=="k":continue
			count+=1
			if wave.formation[n]=="t":tippers+=1
		var plate:=manifest_rect(app.game.map,i,tippers,app.overlay.ui_zoom())
		if not plate.has_area():continue
		var p:=plate.position
		var tint:=ICE if i else Color("efbe67")
		var text:=p+Vector2(24 if i else 10,19)
		var tail:=p+Vector2(13 if i else plate.size.x-13,13)
		var tip:=tail+Vector2(-5 if i else 5,0)
		draw_rect(plate,Color("171f21f2"))
		draw_rect(Rect2(p+Vector2(plate.size.x-4 if i else 0,0),Vector2(4,27)),tint)
		draw_string(HEAVY,text,Words.text("RAIL" if i else "HIGH")+"   "+Words.text("%02d"%count),HORIZONTAL_ALIGNMENT_LEFT,-1,17,tint)
		if tippers:draw_string(FONT,text+Vector2(80,0),Words.count("{count} TIPPER","{count} TIPPERS",tippers),HORIZONTAL_ALIGNMENT_LEFT,-1,16,CHALK)
		draw_polyline([tail-Vector2(0,5),tip,tail+Vector2(0,5)],tint,3,true)

func _tag_paint(r:Rect2,tint:Color):
	var p:=r.get_center()
	var z:float=app.prefs.scale/100.
	draw_rect(r.grow(2),INK)
	draw_rect(r,tint)
	draw_colored_polygon([Vector2(p.x-6,r.end.y),Vector2(p.x+6,r.end.y),Vector2(p.x,r.end.y+6)],INK)
	draw_string(HEAVY,r.position+Vector2(0,19)*z,Words.text("CLICK TO SET"),HORIZONTAL_ALIGNMENT_CENTER,r.size.x,roundi(16*z),INK)

func _projection(origin:Vector2,a:float,tint:Color):
	var rim:=PackedVector2Array()
	for i in 41:
		var dir:=Vector2.from_angle(a+Game.FAN_HALF*(i/20.-1.))
		rim.append(origin+Game.FAN_RANGE*dir*Map.pixels())
	var edge:=PackedVector2Array([origin+1.2*Map.pixels()*Vector2.from_angle(a-Game.FAN_HALF)])
	edge.append_array(rim)
	edge.append(origin+1.2*Map.pixels()*Vector2.from_angle(a+Game.FAN_HALF))
	preload("res://src/survey.gd").boundary(self,edge,tint,false)
	for i in range(0,41,2):
		var scale:=.96 if i%10==0 else .98
		draw_line(rim[i],origin.lerp(rim[i],scale),tint,1.2,true)
	if not app.aiming: return
	var cursor:=to_local(app.cursor)
	for i in 4:
		var dir:=Vector2.from_angle(i*PI*.5)
		draw_line(cursor+dir*9,cursor+dir*17,INK,2.7,true)
		draw_line(cursor+dir*9,cursor+dir*17,tint,1.2,true)

func _road_marks(a:float,tint:Color):
	# Shared samples after the weighbridge are already on the upper route.
	var upper:Array=app.game.map.road
	for grade in 2:
		var path:Array=app.game.map.lower if grade else upper
		for i in range(1,path.size()):
			if grade and path[i-1]==upper[i-1]:break
			if not app.game.fan_covers(path[i],a) or not app.game.fan_covers(path[i-1],a):continue
			var start:=Map.screen(path[i-1])
			var end:=Map.screen(path[i])
			var side:=start.direction_to(end).orthogonal()*16.
			draw_line(start,end,Color(tint,.17),32,true)
			for bank in [side,-side]:
				draw_line(start+bank,end+bank,INK,4,true)
				draw_line(start+bank,end+bank,tint,2,true)
		for i in range(0,path.size(),3):
			if grade and i<upper.size() and path[i]==upper[i]: break
			if not app.game.fan_covers(path[i],a): continue
			var center:=Map.screen(path[i]).round()
			draw_circle(center,4,INK)
			draw_rect(Rect2(center-Vector2(2,2),Vector2(4,4)),tint)

func _chevrons(p:Vector2,a:float,tint:Color):
	var step:=Vector2.from_angle(a)*Map.pixels()
	var across:=Vector2.from_angle(a).orthogonal()*Map.pixels()
	for i in 2:
		var tip:=p+step*(1.95+i*.46)
		var back:=tip-step*.32
		var arm:=across*.36
		var line:=PackedVector2Array([back+arm,tip,back-arm])
		draw_polyline(line,INK,7,true)
		draw_polyline(line,tint,3,true)

var _edge:=preload("res://src/particle_edge.gd").new(4)
var _ribbon:=PackedVector2Array([Vector2.ZERO,Vector2.ZERO,Vector2.ZERO,Vector2.ZERO])
func _gusts(origin:Vector2,a:float,tint:Color):
	_edge.half_pixel=.5/maxf(.5,get_screen_transform().get_scale().x)
	# Thin bursts spread from the outlet and settle toward the road.
	var time:float=app.clock
	for i in 7:
		var t:=fmod(time*(.75+.057*i)+i*.371,1.43)
		if t<=.02 or t>=.98: continue
		var dir:=Vector2.from_angle(a+Game.FAN_HALF*(.76*sin(i*3.71)+.09*sin(time*4+i)))
		var step:=Map.pixels()*dir
		var side:=step.orthogonal().normalized()
		var arc:=sin(t*PI)
		var nose:=origin+step*lerpf(1.3,Game.FAN_RANGE,t)-Map.lift(Kiln.SEAT.y*(1.-t))
		if not _silhouettes.is_empty() and _blocked(Rect2(nose-Vector2(8,6),Vector2(16,12))): continue
		var tail:=nose-step*arc*(1.3+.21*i)
		var elbow:=nose.lerp(tail,.33)+side*(1.5*arc)
		_ribbon[0]=tail
		_ribbon[1]=elbow+side*1.6
		_ribbon[2]=nose
		_ribbon[3]=elbow-side*1.6
		_edge.paint(self,_ribbon,Color(CHALK if i%2 else ICE,.64*arc))
		draw_line(nose,nose-dir*2.45,Color(tint,.87*arc),1.65,true)

func _scour(origin:Vector2,tint:Color):
	# A load blown clear shears sideways into grains, without making a cloud.
	for event in app.effects:
		if event.kind!="scour" or event.age>=.54: continue
		var t:float=event.age/.54
		var p:=Map.screen(Vector2(event.x,event.z))
		var axis:=origin.direction_to(p)
		if axis==Vector2.ZERO: continue
		var side:=axis.orthogonal()
		for i in 10:
			var travel:=t*(60.+i%3*17.)
			var next:=p+axis*travel+side*((5.+21.*t)*sin(i*4.8))-Vector2(0,14*sin(PI*t))
			draw_line(next,next+axis*3.4+side*sin(i*2.),Color(CHALK,1.-t),2.3,true)
			if i%3==0:
				draw_line(next-axis*(6.+27.*sin(PI*t)),next,Color(tint,1.-t),2,true)

func _blocked(box: Rect2) -> bool:
	for actor in _silhouettes:
		if box.intersects(actor): return true
	for other in markers:
		if box.intersects(other): return true
	return false

func _keep_clear() -> void:
	var scale:=maxf(1.,Map.model_scale())
	for e in app.game.enemies:
		var p:=Map.actor(e)
		if e.type=="kite": p.y-=Map.glider_lift(e.get("flight",1.))
		if e.type=="boss":
			_silhouettes.append(Rect2(p-Vector2(54,88)*scale,Vector2(108,103)*scale))
		else:
			_silhouettes.append(Rect2(p-Vector2(21,42)*scale,Vector2(42,53)*scale))
	for t in app.game.towers:
		var p:=Map.screen(Vector2(t.x,t.z))
		_silhouettes.append(Rect2(p-Vector2(22,52)*scale,Vector2(44,77)*scale))
	for w in app.game.wrecks:
		var p:=Map.actor(w)
		_silhouettes.append(Rect2(p-Vector2(22,18),Vector2(44,38)))
		if w.owner>=0: _silhouettes.append(Rect2(p-Vector2(41,65),Vector2(82,30)))

# Pin one crossed eye to the clearest visible edge of each connected
# deposit. Try another puff in the same trail before covering a cab.
const ANCHORS:=[Vector2(0,34),Vector2(-29,28),Vector2(29,28),Vector2(-47,6),Vector2(47,6),Vector2(0,-39)]
func _pin(group: int) -> Vector2:
	var best:=Vector2.INF
	var cost:=INF
	for i in _groups.size():
		if _groups[i]!=group:continue
		var side:=0.
		for offset:Vector2 in ANCHORS:
			var at:=(_screen[i]+offset).round()
			var box:=Rect2(at-Vector2(14,14),Vector2(28,28))
			# Keep an eye on a clear, still-present puff until another
			# candidate is noticeably better. Avoid flicker at ties.
			var score:float=_scores[i]+side-(.16 if at in _previous else 0.)
			if score<cost and Rect2(4,54,1272,559).encloses(box) and not box.intersects(_lettering) and not _blocked(box):
				best=at
				cost=score
			side+=.09
	return best

func _dust(clouds:Array):
	if clouds.is_empty(): return
	_lettering=service_plate()
	var packed:bool=app.game.enemies.size()+app.game.wrecks.size()>=5
	if packed: _keep_clear()
	# Join intersecting deposits. One tracking marker per trail and a
	# density cap keep overlapping drops from painting over a queue.
	var extent:=4.*Game.DUST_RADIUS*Game.DUST_RADIUS
	_prepare_deposits(clouds.size())
	for i in clouds.size():
		var origin:=Vector2(clouds[i].x,clouds[i].z)
		_centers[i]=origin
		_groups[i]=i
		_overlap[i]=1.
		for j in i:
			var d2:=origin.distance_squared_to(_centers[j])
			if d2>extent: continue
			var weight:=1.-d2/extent
			_overlap[i]+=weight
			_overlap[j]+=weight
			if _groups[i]==_groups[j]: continue
			var old:=_groups[j]
			for k in i:
				if _groups[k]==old: _groups[k]=_groups[i]
	# Reuse one position and marker weight per deposit. The first appearance
	# of a linked trail determines its placement order across redraws.
	_leaders.clear()
	for i in clouds.size():
		var t:=clampf(1.-clouds[i].time/Game.DUST_TIME,0.,1.)
		var p:=Map.screen(_centers[i])
		var cover:=1.
		if packed:
			cover=_opacity(p)
		else:
			for e in app.game.enemies:
				var cab:=Map.actor(e)-Map.lift(.44*Map.vehicle_height())
				if e.type=="kite":continue
				cover=minf(cover,.47+.53*smoothstep(10.,43.,cab.distance_to(p)))
		_cloud(i,p,t,cover/_overlap[i])
		_screen[i]=p
		_scores[i]=absf(t-.55)
		if _groups[i] not in _leaders:_leaders.append(_groups[i])
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(),_indices,_points,_colours,_uvs,PackedInt32Array(),PackedFloat32Array(),_flour.get_rid())
	for trail in _leaders:
		var at:=_pin(trail)
		if not at.is_finite():continue
		var compact:=packed and _opacity(at)<.96
		var half:=Vector2.ONE*(11 if compact else 14)
		markers.append(Rect2(at-half,half*2))
		_blind(at,compact)

func _opacity(p:Vector2) -> float:
	var cover:=1.
	var weight:=0.
	for actor in _silhouettes:
		var d:=p.distance_to(actor.get_center())
		cover=minf(cover,.34+.66*smoothstep(15.,60.,d))
		weight+=1.-smoothstep(35.,115.,d)
	# Paint the deposit edges with less opacity where a vehicle is visible.
	return cover*(1.-.49*smoothstep(1.,4.,weight))

# One native canvas batch for the whole trail. The sampler only sees
# the chalk. No screen read, filtered world pass or transparent polygons
# layered like flat stones. The last texel is solid for individual grit.
const PUFFS:=11
const QUAD:=[Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]
const GRAINS:=17
const STRIDE:=(PUFFS+GRAINS)*4
var _uvs:=PackedVector2Array()
static var _flour:ImageTexture

static func dust_ink()->Image:
	var mask:=Image.create(128,128,false,Image.FORMAT_RGBA8)
	for j in 128:
		for i in 128:
			var v:=(Vector2(i,j)-Vector2(63.5,63.5))/63.5
			var grain:=sin(v.x*8.+sin(9.*v.y))*cos(7.*v.y+v.x*2.)
			var r:=v.length()*(1.+.083*grain)
			var thin:=1.-smoothstep(.04,.88,r)
			mask.set_pixel(i,j,Color(1.,.98-.025*v.y,.93-.047*v.y,thin*(.86+.11*grain)))
	mask.fill_rect(Rect2i(125,125,3,3),Color.WHITE)
	return mask

var _centers:=PackedVector2Array()
var _groups:=PackedInt32Array()
var _leaders:Array[int]=[]
var _screen:=PackedVector2Array()
var _scores:=PackedFloat32Array()
var _overlap:=PackedFloat32Array()
var _indices:=PackedInt32Array()
var _points:=PackedVector2Array()
var _colours:=PackedColorArray()

func _prepare_deposits(count:int):
	var old:=_centers.size()
	if count==old:return
	if not _flour:_flour=ImageTexture.create_from_image(dust_ink())
	_centers.resize(count)
	_groups.resize(count)
	_screen.resize(count)
	_scores.resize(count)
	_overlap.resize(count)
	_points.resize(count*STRIDE)
	_colours.resize(count*STRIDE)
	_uvs.resize(count*STRIDE)
	_indices.resize(count*STRIDE*3/2)
	for i in range(old*STRIDE,count*STRIDE,4):
		var chalk:=i%STRIDE<PUFFS*4
		for corner in 4:
			_uvs[i+corner]=(QUAD[corner]*122.+Vector2(2.,2.))/128. if chalk else Vector2(126.,126.)/128.
		for k in 6:
			_indices[i*3/2+k]=i+[0,1,2,0,2,3][k]

func _print_at(offset:int,center:Vector2,span:Vector2,paint:Color):
	var start:=center-span*.5
	for k in 4:
		_points[offset+k]=start+QUAD[k]*span
		_colours[offset+k]=paint

func _cloud(index:int,p:Vector2,t:float,weight:float):
	var seed:=_centers[index].x*5.42+_centers[index].y*15.65
	var radius:=Map.pixels()*Game.DUST_RADIUS
	var strength:=weight*(.34+.66*smoothstep(0,.12,t))*(1.-smoothstep(.73,1.,t))
	var swell:=.71+.29*smoothstep(0,.29,t)
	var drift:=Vector2(7,-11)*t
	var chip_at:=index*STRIDE+PUFFS*4
	for i in PUFFS:
		var dir:=Vector2.from_angle(seed+i*2.4+t*.53)
		var center:=p+radius*dir*((.14+.14*(i%5))*swell)+drift
		var span:=Vector2(1.,.64+.09*(i%3))*(49.+(i%4)*7.)*swell
		var paint:=Color(CHALK if i%3 else Color("b3bebd"),(.30+.055*(i%3))*strength)
		_print_at(index*STRIDE+i*4,center,span,paint)
		var chip:=(p+radius*dir*(.72+.19*sin(seed+i+t*5))+drift).round()
		_print_at(chip_at,chip,Vector2(2+i%3,1.1),Color(CHALK,.68*strength))
		chip_at+=4
		if i%2==0:
			_print_at(chip_at,chip+Vector2(4,-3),Vector2(1.,1.),Color(CHALK,.49*strength))
			chip_at+=4

func _blind(p:Vector2,compact:bool):
	# Occupy the near edge, leaving the health bars above the trucks.
	var at_world:=p
	if compact:
		draw_set_transform(p,0,Vector2(.76,.76))
		p=Vector2.ZERO
	if app.game.line_contract>=0:
		# A short wait for a sight picture, not a blocked shot.
		var dial:=PackedVector2Array([p+Vector2(-5,-6),p+Vector2(5,-6),p+Vector2(-5,6),p+Vector2(5,6),p+Vector2(-5,-6)])
		draw_polyline(dial,Color(INK,.92),4.3,true)
		draw_polyline(dial,CHALK,1.4,true)
		draw_line(p+Vector2(-2,4),p+Vector2(2,4),LIME,2,true)
	else:
		var eye:=PackedVector2Array([p-Vector2(9,0),p-Vector2(3,5),p+Vector2(3,-5),p+Vector2(9,0),p+Vector2(3,5),p+Vector2(-3,5),p-Vector2(9,0)])
		draw_polyline(eye,Color(INK,.92),4.5,true)
		draw_polyline(eye,CHALK,1.4,true)
		draw_circle(p,3,INK)
		var slash:=Vector2(8,8)
		draw_line(p-slash,p+slash,INK,5,true)
		draw_line(p-slash,p+slash,Color("efac51"),2,true)
	if compact:
		draw_set_transform(Vector2.ZERO)
		p=at_world
	if to_local(app.cursor).distance_to(p)<15:
		var at:=Vector2(clampf(p.x-140,8,992),minf(p.y+19,596.))
		var tip:=Rect2(at,Vector2(280,24))
		markers.append(tip)
		draw_rect(tip,INK)
		var caption:="CHALK   /   Slower tracking until the fan passes" if app.game.line_contract>=0 else "DUST   /   Blocks direct ground shots past %.0f m"%Game.DUST_REACH
		draw_string(FONT,at+Vector2(0,18),Words.text(caption),HORIZONTAL_ALIGNMENT_CENTER,280,16,CHALK)
