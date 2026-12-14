extends Node2D
## Limekiln's fan and chalk share the traffic clock. Everything in the wedge,
## including the cursor bearing, goes through the board's ground projection.
const Map=preload("res://src/map.gd")
const Game=preload("res://src/game.gd")
const FONT=preload("res://art/fonts/barlow-condensed.ttf")
const HEAVY=preload("res://art/fonts/barlow-900.ttf")
const INK:=Color("1a1d2a")
const LIME:=Color("d5f765")
const ICE:=Color("98faff")
const CHALK:=Color("fff6ce")
const SLATE:=Color("504453")
const HIT_RADIUS:=42.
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

func hit(screen_point:Vector2)->bool:
	if app.game.restriction=="fixed":return false
	if app.game.fan.is_empty() or app.game.phase!="build" or app.modal!="": return false
	if app.aiming or app.chosen!="": return false
	var p:=to_local(screen_point)
	var base:=Map.screen(_origin())
	var rotor:=base-Vector2(0,24)-.166*Map.SCALE*Vector2.from_angle(app.game.fan.angle)
	return _tag(base).has_point(p) or minf(p.distance_to(base),p.distance_to(rotor))<=HIT_RADIUS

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
	if g.phase=="build" and g.dust:
		_dust(g.dust)
		_scour(p,tint)
	if g.phase=="build" and app.chosen=="":
		if not app.tutor.practicing() and app.selected<0:_manifest(g.waves[g.wave-1])
		var a:float=angle(app.cursor) if app.aiming else g.fan.angle
		var hot:=hit(app.cursor)
		var active:bool=app.aiming or hot
		if active:
			_projection(p,a,tint)
			_road_marks(a,tint)
		if active or app.selected<0:
			_chevrons(p,a,tint)
		if g.restriction!="fixed":_tag_paint(_tag(p),active,tint)
	elif g.phase=="wave":
		_dust(g.dust)
		_gusts(p,g.fan.angle,tint)
		_scour(p,tint)

func _manifest(wave:Dictionary):
	for i in 2:
		var count:=0
		var tippers:=0
		for n in wave.grades.length():
			if wave.grades[n]!=str(i) or wave.formation[n]=="k":continue
			count+=1
			if wave.formation[n]=="t":tippers+=1
		var p:=Vector2(10,353 if i else 165)
		var tint:=ICE if i else Color("ffbc52")
		var width:=185 if tippers else 110
		draw_rect(Rect2(p,Vector2(width,27)),Color("181e2bf2"))
		draw_rect(Rect2(p,Vector2(4,27)),tint)
		draw_string(HEAVY,p+Vector2(10,19),("RAIL" if i else "HIGH")+"   %02d"%count,HORIZONTAL_ALIGNMENT_LEFT,-1,17,tint)
		if tippers:draw_string(FONT,p+Vector2(93,19),"%d TIPPER"%tippers+("S" if tippers!=1 else ""),HORIZONTAL_ALIGNMENT_LEFT,-1,16,CHALK)
		draw_polyline([p+Vector2(width-13,8),p+Vector2(width-8,13),p+Vector2(width-13,18)],tint,3)

func _tag_paint(r:Rect2,hot:bool,tint:Color):
	var p:=r.get_center()
	var z:float=app.prefs.scale/100.
	var ink:=INK if hot else tint
	draw_rect(r.grow(2),INK)
	draw_rect(r,tint if hot else Color("243138"))
	draw_rect(Rect2(r.position,Vector2(2,r.size.y)),tint)
	draw_rect(Rect2(r.end-Vector2(2,r.size.y),Vector2(2,r.size.y)),tint)
	draw_colored_polygon([Vector2(p.x-6,r.end.y),Vector2(p.x+6,r.end.y),Vector2(p.x,r.end.y+6)],INK)
	if not app.aiming:
		var key:=r.position+Vector2(6,3)*z
		draw_rect(Rect2(key,Vector2(22,20)*z),ink)
		draw_string(HEAVY,key+Vector2(0,16)*z,"G",HORIZONTAL_ALIGNMENT_CENTER,22*z,roundi(16*z),tint if hot else INK)
		draw_string(HEAVY,r.position+Vector2(29,19)*z,"AIM FAN",HORIZONTAL_ALIGNMENT_CENTER,72*z,roundi(17*z),ink)
	else:
		draw_string(HEAVY,r.position+Vector2(0,19)*z,"CLICK TO SET",HORIZONTAL_ALIGNMENT_CENTER,r.size.x,roundi(16*z),ink)

func _projection(origin:Vector2,a:float,tint:Color):
	var rim:=PackedVector2Array()
	for i in 41:
		var dir:=Vector2.from_angle(a+Game.FAN_HALF*(i/20.-1.))
		rim.append(origin+Game.FAN_RANGE*dir*Map.SCALE)
	var edge:=PackedVector2Array([origin+1.2*Map.SCALE*Vector2.from_angle(a-Game.FAN_HALF)])
	edge.append_array(rim)
	edge.append(origin+1.2*Map.SCALE*Vector2.from_angle(a+Game.FAN_HALF))
	draw_colored_polygon(edge,Color(tint,.13))
	draw_polyline(edge,Color(INK,.85),4)
	draw_polyline(edge,tint,2)
	for i in range(0,41,2):
		var scale:=.96 if i%10==0 else .98
		draw_line(rim[i],origin.lerp(rim[i],scale),tint,2)
	if not app.aiming: return
	var cursor:=to_local(app.cursor)
	draw_arc(cursor,12,0,TAU,20,INK,4)
	draw_arc(cursor,12,0,TAU,20,tint,2)
	for i in 4:
		var dir:=Vector2.from_angle(i*PI*.5)
		draw_line(cursor+dir*9,cursor+dir*17,INK,4)
		draw_line(cursor+dir*9,cursor+dir*17,tint,2)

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
			draw_line(start,end,Color(tint,.28),32)
			for bank in [side,-side]:
				draw_line(start+bank,end+bank,INK,4)
				draw_line(start+bank,end+bank,tint,2)
		for i in range(0,path.size(),3):
			if grade and i<upper.size() and path[i]==upper[i]: break
			if not app.game.fan_covers(path[i],a): continue
			var center:=Map.screen(path[i]).round()
			draw_circle(center,4,INK)
			draw_rect(Rect2(center-Vector2(2,2),Vector2(4,4)),tint)

func _chevrons(p:Vector2,a:float,tint:Color):
	var step:=Vector2.from_angle(a)*Map.SCALE
	var across:=Vector2.from_angle(a).orthogonal()*Map.SCALE
	for i in 2:
		var tip:=p+step*(1.95+i*.46)
		var back:=tip-step*.32
		var arm:=across*.36
		var line:=PackedVector2Array([back+arm,tip,back-arm])
		draw_polyline(line,INK,7)
		draw_polyline(line,tint,3)

func _gusts(origin:Vector2,a:float,tint:Color):
	# Thin bursts spread from the outlet and settle toward the road.
	var time:float=app.clock
	for i in 7:
		var t:=fmod(time*(.75+.057*i)+i*.371,1.43)
		if t<=.02 or t>=.98: continue
		var dir:=Vector2.from_angle(a+Game.FAN_HALF*(.76*sin(i*3.71)+.09*sin(time*4+i)))
		var step:=Map.SCALE*dir
		var side:=step.orthogonal().normalized()
		var arc:=sin(t*PI)
		var nose:=origin+step*lerpf(1.3,Game.FAN_RANGE,t)-Vector2(0,21*(1.-t))
		if not _silhouettes.is_empty() and _blocked(Rect2(nose-Vector2(8,6),Vector2(16,12))): continue
		var tail:=nose-step*arc*(1.3+.21*i)
		var elbow:=nose.lerp(tail,.33)+side*(1.5*arc)
		draw_colored_polygon([tail,elbow+side*1.6,nose,elbow-side*1.6],Color(tint if i%2 else ICE,.90*arc))
		draw_rect(Rect2(nose.round(),Vector2(3,2)),Color(CHALK,.92*arc))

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
			draw_rect(Rect2(next.round(),Vector2(4,3)),Color(CHALK,1.-t))
			if i%3==0:
				draw_line(next-axis*(6.+27.*sin(PI*t)),next,Color(tint,1.-t),2)

func _blocked(box: Rect2) -> bool:
	for actor in _silhouettes:
		if box.intersects(actor): return true
	for other in markers:
		if box.intersects(other): return true
	return false

func _keep_clear() -> void:
	for e in app.game.enemies:
		var p:=Map.screen(Vector2(e.x,e.z))
		if e.type=="kite": p.y-=38
		if e.type=="boss":
			_silhouettes.append(Rect2(p-Vector2(54,88),Vector2(108,103)))
		else:
			_silhouettes.append(Rect2(p-Vector2(21,42),Vector2(42,53)))
	for t in app.game.towers:
		var p:=Map.screen(Vector2(t.x,t.z))
		_silhouettes.append(Rect2(p-Vector2(22,52),Vector2(44,77)))
	for w in app.game.wrecks:
		var p:=Map.screen(Vector2(w.x,w.z))
		_silhouettes.append(Rect2(p-Vector2(22,18),Vector2(44,38)))
		if w.owner>=0: _silhouettes.append(Rect2(p-Vector2(41,65),Vector2(82,30)))

# Pin one crossed eye to the clearest visible edge of each connected
# deposit. Try another puff in the same trail before covering a cab.
func _pin(group: Array) -> Vector2:
	var best:=Vector2.INF
	var cost:=INF
	for cloud in group:
		var side:=0.
		for offset in [Vector2(0,34),Vector2(-29,28),Vector2(29,28),Vector2(-47,6),Vector2(47,6),Vector2(0,-39)]:
			var at:Vector2=(cloud.at+offset).round()
			var box:=Rect2(at-Vector2(14,14),Vector2(28,28))
			# Keep an eye on a clear, still-present puff until another
			# candidate is noticeably better. Avoid flicker at ties.
			var score:float=cloud.score+side-(.16 if at in _previous else 0.)
			if score<cost and Rect2(4,54,1272,559).encloses(box) and not _blocked(box):
				best=at
				cost=score
			side+=.09
	return best

func _dust(clouds:Array):
	if clouds.is_empty(): return
	var packed:bool=app.game.enemies.size()+app.game.wrecks.size()>=5
	if packed: _keep_clear()
	# Join intersecting deposits. One crossed sight marker per trail and a
	# density cap keep overlapping drops from painting over a queue.
	var extent:=4.*Game.DUST_RADIUS*Game.DUST_RADIUS
	var centers:=PackedVector2Array()
	var groups:=PackedInt32Array()
	var overlap:=PackedFloat32Array()
	for i in clouds.size():
		var origin:=Vector2(clouds[i].x,clouds[i].z)
		centers.append(origin)
		groups.append(i)
		overlap.append(1.)
		for j in i:
			var d2:=origin.distance_squared_to(centers[j])
			if d2>extent: continue
			var weight:=1.-d2/extent
			overlap[i]+=weight
			overlap[j]+=weight
			if groups[i]==groups[j]: continue
			var old:=groups[j]
			for k in i:
				if groups[k]==old: groups[k]=groups[i]
	var trails:={}
	for i in clouds.size():
		var t:=clampf(1.-clouds[i].time/Game.DUST_TIME,0.,1.)
		var p:=Map.screen(centers[i])
		var cover:=1.
		if packed:
			cover=_opacity(p)
		else:
			for e in app.game.enemies:
				var cab:=Map.screen(Vector2(e.x,e.z))-Vector2(0,12)
				cover=minf(cover,.47+.53*smoothstep(10.,43.,cab.distance_to(p)))
		_cloud(p,t,cover/overlap[i])
		var group:=groups[i]
		if not trails.has(group): trails[group]=[]
		trails[group].append({"score":absf(t-.55),"at":p})
	for trail in trails.values():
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
	# Preserve a visible haze over the road without bleaching the truck.
	return cover*(1.-.49*smoothstep(1.,4.,weight))

func _cloud(p:Vector2,t:float,weight:float):
	var seed:=p.x*.237+p.y*.913
	var radius:=Map.SCALE*Game.DUST_RADIUS
	var strength:=weight*(.42+.58*smoothstep(0,.12,t))*(1.-.74*smoothstep(.74,1.,t))
	var swell:=.72+.28*smoothstep(0,.29,t)
	for i in 11:
		var dir:=Vector2.from_angle(seed+i*2.4+t*.53)
		var reach:=.14+.14*(i%5)
		var drift:=Vector2(7,-11)*t
		var center:=(p+radius*dir*(reach*swell)+drift).round()
		var r:=roundf((14+i%4*2.5)*swell)
		var shadow:=Color(SLATE,.19*strength)
		var paint:=Color(CHALK if i%3 else Color("d3e9c4"),(.23+.07*(i%3))*strength)
		var top:=Color("fffadd")
		draw_set_transform(center,0,Vector2(r,r*.8))
		draw_colored_polygon([Vector2(-1,.12),Vector2(1,0),Vector2(.8,.97),Vector2(-.44,1.2),Vector2(-.93,.64)],shadow)
		draw_colored_polygon([Vector2(-1,.12),Vector2(-.67,-.68),Vector2(.2,-1),Vector2(.92,-.48),Vector2(1,.34),Vector2(.28,.86),Vector2(-.74,.63)],paint)
		draw_colored_polygon([Vector2(-.92,-.17),Vector2(-.67,-.68),Vector2(.2,-1),Vector2(.84,-.49),Vector2(.2,-.66)],Color(top,.36*strength))
		draw_set_transform(Vector2.ZERO)
		var chip:=(p+radius*dir*(.72+.19*sin(seed+i+t*5))+drift).round()
		draw_rect(Rect2(chip,Vector2(2+i%3,2)),Color(CHALK,.96*strength))
		if i%2==0: draw_rect(Rect2(chip+Vector2(4,-3),Vector2(2,2)),Color(CHALK,.71*strength))

func _blind(p:Vector2,compact:bool):
	# Occupy the near edge, leaving the health bars above the trucks.
	var at_world:=p
	if compact:
		draw_set_transform(p,0,Vector2(.76,.76))
		p=Vector2.ZERO
	var eye:=PackedVector2Array([p-Vector2(9,0),p-Vector2(3,5),p+Vector2(3,-5),p+Vector2(9,0),p+Vector2(3,5),p+Vector2(-3,5),p-Vector2(9,0)])
	draw_circle(p,13,Color(INK,.9))
	draw_polyline(eye,CHALK,2)
	draw_circle(p,3,CHALK)
	var slash:=Vector2(8,8)
	draw_line(p-slash,p+slash,INK,5)
	draw_line(p-slash,p+slash,Color("ffa944"),2)
	if compact:
		draw_set_transform(Vector2.ZERO)
		p=at_world
	if to_local(app.cursor).distance_to(p)<15:
		var at:=Vector2(clampf(p.x-140,8,992),minf(p.y+19,596.))
		var tip:=Rect2(at,Vector2(280,24))
		markers.append(tip)
		draw_rect(tip,INK)
		draw_string(FONT,at+Vector2(0,18),"DUST   /   Blocks direct ground shots past %.0f m"%Game.DUST_REACH,HORIZONTAL_ALIGNMENT_CENTER,280,16,CHALK)
