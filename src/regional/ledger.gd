extends "res://src/hud.gd"
## Same metalwork, manifest, valve, counters, roster and stamped notices as
## the route. Local control bindings and the six borrowed positions belong
## to a district only. The inland desk still uses the full campaign controls.
var driver
var _cargo:=""
var last_hover:={}
const KEYS:={"speed":KEY_X,"sound":KEY_M,"help":KEY_H,"pause":KEY_P,
	"spill":KEY_W,"launch":KEY_SPACE,"ledger":KEY_L,"priority":KEY_TAB,
	"upgrade":KEY_Q,"alternate":KEY_E,"reel":KEY_R,"surge":KEY_S,"sell":KEY_DELETE,"close":KEY_ESCAPE}
const SIGNS:={"ROAD BOSS":"CHIEF","LAST DRAW":"DRAW","SKIN CART":"SKIN","ICE RUNNER":"ICE RUN.","PONTOON VAN":"RAFT","TOLL":"DREDGE","CHAIN TRACTOR":"CHAIN","LOCK DREDGER":"DREDGE","COVERED DRAY":"DRAY",
	"PATCH BALLOON":"BALLOON","FELT PRESS":"PRESS","PINCH CAB":"PINCH","FELT CARRIER":"FELT",
	"SERVICE VAN":"SERVICE","TRAVELLING BOILER":"BOILER","SLING CARRIER":"SLING","FLOATING WORKSHOP":"SHOP"}
const TRADES:={"blade":"Cut","nest":"Split","decant":"Bleed","grit":"Grit","capstan":"Moor","gang":"Cut","bell":"Relay","sorter":"Peel","block":"Brake","condenser":"Cool","scale":"Weigh"}

func _unit()->String:return driver.unit() if driver else super._unit()

func _ready():
	if driver:app=driver

func _unhandled_input(event):
	if driver:driver.command(event)

func _process(delta):
	if driver and (not driver.g or not driver.live):return
	super._process(delta)

func _draw():
	if not driver:
		super._draw()
		return
	if not driver.g:return
	_visible_plates.clear()
	controls.clear()
	game=driver.g
	last_hover.clear()
	_space()
	driver.draw_hud()

func reset_order():
	_summary_time=0.
	_loss_left=0.
	_fatal.clear()
	snap_counters()

func _register(id:String,r:Rect2)->bool:
	var hit_=super._register(id,r)
	_cargo=""
	if id.begins_with("enemy"):
		var spec:Dictionary=_convoy[int(id.trim_prefix("enemy"))]
		_cargo=spec.get("machine",spec.type)
		if hit_:last_hover=spec
	elif driver and KEYS.has(id):
		driver.buttons.append([controls[id],KEYS[id]])
	elif driver and id in game.tower_types():
		driver.buttons.append([controls[id],KEY_1+game.tower_types().find(id)])
	return hit_

func keycap(x,y,key:String):
	super.keycap(x,y,"W" if driver and key=="B" else key)

func label(x,y,s,size,color=PAPER,width=-1,f=font):
	if y==40 and width>0 and size==12:
		s=SIGNS.get(s,s)
		size=fit_size(s,f,size,width-1)
	super.label(x,y,s,size,color,width,f)

func _register_icon(cell:int,center:Vector2,span:int,opacity:=1.):
	if _cargo not in ["breaker","chief","draw","bladder","sled","raft","chain","dredger","dray","service","press","pinch","carrier","flush","boiler","sling","shop"]:
		super._register_icon(cell,center,span,opacity)
		return
	glyph(_cargo,center,span,opacity)

func glyph(kind:String,p:Vector2,span:float,alpha:=1.):
	if kind in PaintCode.DEPTS:
		PaintCode.draw(self,kind,p,span,alpha)
		return
	# Deliberately broad cuts. A vehicle stamp is 21 to 36 logical pixels.
	var ink:=Color(IVORY,alpha)
	var trim:=Color(GOLD,alpha)
	var dark:=Color(WELL,alpha)
	draw_set_transform_matrix(_zone*Transform2D(0,Vector2.ONE*span/32.,0,p.round()))
	match kind:
		"gang","sorter","block","bell","scale","condenser","decant","grit","capstan","blade","nest":
			box(-14,10,28,2,ink)
			match kind:
				"blade":
					for i in 10:
						var ray:=Vector2.RIGHT.rotated(i*TAU/10.)
						draw_line(ray*8.,ray*12.,ink,3.,true)
					draw_circle(Vector2.ZERO,9,trim,true,-1,true)
					draw_circle(Vector2.ZERO,3,dark,true,-1,true)
				"nest":
					for j in [-9,0,9]:
						draw_circle(Vector2(j,-4),4.2,trim,true,-1,true)
						box(j-3,1,6,6,ink)
					box(-14,8,28,3,trim)
				"decant":
					box(-9,-9,3,19,ink)
					box(6,-9,3,19,ink)
					box(-12,-12,24,4,ink)
					draw_line(Vector2(0,-9),Vector2(0,0),trim,3,true)
					draw_arc(Vector2(0,0),4,0,PI,12,trim,2.,true)
				"grit":
					draw_colored_polygon([Vector2(-12,-11),Vector2(12,-11),Vector2(4,1),Vector2(-4,1)],ink)
					for x in [-7,0,7]:box(x-1,4,3,3,trim)
				"capstan":
					box(-6,-12,12,21,ink)
					for y in [-11,-3,2,7]:box(-10,y,20,2,trim)
					draw_line(Vector2(6,-4),Vector2(15,4),trim,2.,true)
				"gang":
					box(-13,-12,3,23,ink)
					box(-11,-12,24,3,ink)
					draw_line(Vector2(-11,-2),Vector2(-1,-10),ink,2,true)
					draw_line(Vector2(10,-11),Vector2(10,1),trim,1.8,true)
					draw_arc(Vector2(7,2),3,0,PI,9,trim,2,true)
					for h in [7,3]:draw_circle(Vector2(-4,3),h,ink if h==7 else dark,true,-1,true)
				"bell":
					box(-10,-12,3,22,ink)
					box(7,-12,3,22,ink)
					box(-12,-12,24,3,ink)
					draw_colored_polygon([Vector2(-2,-8),Vector2(2,-8),Vector2(6,3),Vector2(-6,3)],trim)
					draw_circle(Vector2(0,5),2,trim,true,-1,true)
				"sorter":
					for x in [-7,6]:
						box(x-2,1,4,10,ink)
						draw_circle(Vector2(x,-2),6,trim,true,-1,true)
						draw_circle(Vector2(x,-2),2,dark,true,-1,true)
					draw_polyline([Vector2(-13,-9),Vector2(-1,-9),Vector2(2,5),Vector2(14,5)],ink,2,true)
				"block","scale":
					box(-12,5,24,3,trim)
					box(-10,-4,4,10,ink)
					draw_circle(Vector2(-8,-6),6,ink,true,-1,true)
					draw_line(Vector2(-8,-5),Vector2(-5,-9),dark,2,true)
					if kind=="block":draw_polyline([Vector2(11,4),Vector2(1,-5),Vector2(1,4)],ink,3,true)
					else:box(-2,-2,15,3,ink)
				"condenser":
					for x in [-11,-5,1,7]:box(x,-7,4,15,ink)
					box(-12,-11,24,2,trim)
					box(-11,1,22,2,trim)
		"service":
			draw_circle(Vector2(0,-5),8.7,ink,true,-1,true)
			draw_arc(Vector2(4,-5),9.,2.04,4.24,12,trim,1.8,true)
			for side in [-1.,1.]:
				draw_line(Vector2(6.*side,0),Vector2(2.*side,8.),ink,1.7,true)
			slab(Rect2(-4,7,8,5),trim,1)
		_:
			box(-14,4,28,3,ink)
			for x in [-9,9]:draw_circle(Vector2(x,8),3,ink,true,-1,true)
			slab(Rect2(7,-4,8,7),ink,2)
			match kind:
				"bladder":
					slab(Rect2(-14,-8,19,11),trim,4)
					for x in [-10,0]:box(x,-8,2,11,dark)
				"sled":
					draw_polyline([Vector2(-14,-2),Vector2(-9,-9),Vector2(2,-9),Vector2(9,-2)],ink,3.,true)
					draw_polyline([Vector2(-15,10),Vector2(12,10),Vector2(16,6)],trim,2.,true)
				"raft":
					slab(Rect2(-11,-9,15,10),ink,2)
					slab(Rect2(-16,1,32,6),trim,3)
				"pinch":
					box(-8,-3,10,6,trim)
					draw_line(Vector2(4,4),Vector2(1,-7),ink,2.4,true)
				"flush":
					slab(Rect2(-14,-8,19,11),ink,2)
					box(-6,-7,3,9,dark)
					box(-9,-4,9,3,dark)
					box(-7,-12,6,3,trim)
				"breaker":box(11,-9,4,16,trim)
				"chief":
					box(-8,-10,14,4,ink)
					for i in 3:box(-7+i*5,-4,2,5,dark)
				"draw":
					for x in [-10,0]:
						draw_circle(Vector2(x,-4),5,trim,true,-1,true)
						box(x-1,-9,2,10,dark)
				"dray","carrier","boiler":
					slab(Rect2(-14,-7,19,10),ink,3)
					for x in [-10,0]:box(x,-7,2,10,dark)
					if kind=="boiler":box(-11,-13,4,7,trim)
					elif kind=="carrier":box(-13,-11,18,3,trim)
				"press","chain":
					for x in [-10,0]:
						draw_circle(Vector2(x,-2),5,trim,true,-1,true)
						draw_circle(Vector2(x,-2),2,dark,true,-1,true)
					if kind=="press":box(-14,-11,19,3,ink)
				"dredger","sling","shop":
					draw_polyline([Vector2(-13,3),Vector2(-8,-10),Vector2(10,-10),Vector2(10,-6)],ink,2.4,true)
					box(-9,-4,13,7,trim)
					if kind=="shop":box(-4,-14,5,4,trim)
	draw_set_transform_matrix(_zone)

func _build_card(i:int,key:String,layout:Vector3i):
	if key in CATALOGUE:
		super._build_card(i,key,layout)
		return
	var spec:Dictionary=game.tower_spec(key)
	var x:=8+i*layout.x
	var active:bool=app.chosen==key
	var stocked:bool=spec.cost<=game.scrap
	_key(key,Rect2(x,656,layout.x-4,57),PaintCode.wash(key,BASE if stocked else INK),active)
	var span:=mini(layout.y,48)
	slab(Rect2(x+3,660,span-1,47),PaintCode.tint(key).darkened(.29),4)
	PaintCode.draw(self,key,Vector2(x+3+span/2,677),minf(span-1,32.))
	keycap(x+3,692,str(i+1))
	var left:=x+span+6
	var title_text:String=spec.name.to_upper()
	label(left,678,title_text,fit_size(title_text,heavy,16,x+layout.x-left-7),STAMP if active else CHALK,-1,heavy)
	var ink:=STAMP if active else GOLD if stocked else ORANGE
	_cost_mark(left+6,695,ink,active)
	label(left+15,701,str(spec.cost),18,ink,-1,heavy)
	var sep:=left+(43 if layout.x<150 else 48)
	box(sep,688,1,12,EDGE)
	var hint_text:String=TRADES[key]
	label(sep+5,700,hint_text,fit_size(hint_text,font,14,x+layout.x-sep-11),STAMP if active else SUB)

func workshop(t:Dictionary):
	if not driver:
		super.workshop(t)
		return
	var spec:Dictionary=game.tower_spec(t.type)
	var index:=CATALOGUE.find(t.type)
	if index<0:glyph(t.type,Vector2(37,680),42)
	else:_register_icon(index,Vector2(38,681),42)
	var title_text:String=spec.name.to_upper()+"    /    L%d"%t.level
	label(70,671,title_text,fit_size(title_text,heavy,18,177),CHALK,-1,heavy)
	label(70,687,"%s    •    %.2f/s"%[reach_text(t.range),t.rate],15,IVORY)
	if t.type=="comb":label(70,708,strip_state(t),15,GOLD,177)
	else:
		var tow:bool=t.type=="winch"
		var surge:bool=t.type=="standpipe"
		var width:=94 if tow or surge else 174
		var text:String=("TAB  " if tow or surge else "TAB   /   ")+t.priority.to_upper()
		_key("priority",Rect2(70,691,width,23),GOLD)
		label(70,707,text,fit_size(text,heavy,14,width-4),STAMP,width,heavy)
		if tow:
			_key("reel",Rect2(168,691,76,23),ICE if t.reel else IRON)
			label(168,707,"R  REEL "+("ON" if t.reel else "OFF"),14,STAMP if t.reel else CHALK,76,heavy)
		elif surge:
			var ready:bool=game.can_surge(t.id)
			_key("surge",Rect2(168,691,76,23),AQUA if ready else IRON)
			var action_text:="S  "+("SURGE −1" if ready else surge_state(t))
			label(168,707,action_text,fit_size(action_text,heavy,14,73),STAMP if ready else CHALK,76,heavy)
	var options:Array=game.tower_paths(t.type)
	for i in 2 if t.level==1 else 1:
		var side:int=t.branch if t.level>1 else i
		var path:Dictionary=options[side]
		var x:=254+289*i
		var w:=285 if t.level==1 else 574
		var r:=Rect2(x,654,w,61)
		var heading:String=(path.cap_name if t.level>1 else path.name).to_upper()
		var detail:String=path.cap_description if t.level>1 else path.description
		if t.level<3:
			_key("alternate" if side else "upgrade",r,IRON if game.scrap>=t.upgrade_cost else BASE)
			keycap(x+8,662,"E" if side else "Q")
			var ink:=GOLD if t.upgrade_cost<=game.scrap else ORANGE
			_cost_mark(x+w-46,671,ink)
			label(x+w-35,677,str(t.upgrade_cost),16,ink,-1,heavy)
		else:
			_enamel(r,BASE,4)
			heading="MAX   /   "+heading
		label(x+36,677,heading,fit_size(heading,heavy,17,w-99),PAPER,-1,heavy)
		label(x+10,699,detail,fit_size(detail,font,17,w-20),SUB)
	_key("sell",Rect2(836,654,90,27),RUST)
	var price:="DEL  SELL +%d"%t.refund
	label(836,673,price,fit_size(price,heavy,15,84),CHALK,90,heavy)
	_key("close",Rect2(836,686,90,28),IRON)
	label(836,705,"ESC   BACK",15,CHALK,90)

func spill_status()->String:
	return "DRY SHIFT" if driver and game.challenge else super.spill_status()
