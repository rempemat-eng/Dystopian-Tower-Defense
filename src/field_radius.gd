extends RefCounted
## One distance survey for both controllers. Solid chalk is the ground
## limit. A second broken arc is drawn only when aircraft can be hit
## beyond cover. Hatching means a mortar shell loses blast width there.
const Map=preload("res://src/map.gd")
const Game=preload("res://src/game.gd")
const Survey=preload("res://src/survey.gd")
const STEPS:=120
const GOLD:=Color("eac05c")

static func sample(map,origin:Vector2,job:String,stats:Dictionary)->Dictionary:
	var r:float=stats.range
	var level:int=stats.get("level",1)
	var branch:int=stats.get("branch",-1)
	var lob:=job=="mortar"
	var air:=job in ["repeater","watch","flak"] or (job=="nest" and level==3 and branch==0)
	var air_only:=job=="flak" and not (level==3 and branch==1)
	var points:=PackedVector2Array()
	var nominal:=PackedVector2Array()
	var hatch:=PackedVector2Array()
	var blind:=PackedVector2Array()
	var blocked:=false
	for i in STEPS+1:
		var ray:=Vector2.from_angle(TAU*i/STEPS)
		var outer:=Map.screen(origin+ray*r)
		var limit:float=r if air_only or job=="comb" else map.sight_limit(origin,ray,r)
		if air:nominal.append(outer)
		if limit<r:
			var edge:=Map.screen(origin+ray*limit)
			if lob:
				if i%2==0:
					hatch.append(edge)
					hatch.append(outer)
			else:
				blocked=true
				points.append(edge)
				continue
		points.append(outer)
	if lob:
		var dead:float=Game.BLIND+stats.get("practice",{}).get("blind",0.)
		for i in 65:blind.append(Map.screen(origin+Vector2.from_angle(TAU*i/64.)*dead))
	if not blocked:nominal.clear()
	return {"points":points,"sky":nominal,"hatch":hatch,"blind":blind}

static func draw(canvas:CanvasItem,map,origin:Vector2,job:String,stats:Dictionary,ink:Color,safe:bool,invalid:=false):
	var ring:=sample(map,origin,job,stats)
	var line:=Color("ffe256") if safe else GOLD
	if safe:ink=Color("ffb536") if invalid else Color.WHITE
	if ring.hatch and not invalid:
		canvas.draw_multiline(ring.hatch,Color("171d20",.7),2.6)
		canvas.draw_multiline(ring.hatch,line,1.)
	if ring.sky:canvas.draw_multiline(Survey.dash(ring.sky,2.),Color(ink,.56),1.)
	Survey.boundary(canvas,ring.points,ink,safe)
	if ring.blind:Survey.boundary(canvas,ring.blind,line,safe)
