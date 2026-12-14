extends Node2D
const Map = preload("res://src/map.gd")
const Game = preload("res://src/game.gd")
const font = preload("res://art/fonts/barlow-condensed.ttf")
const heavy = preload("res://art/fonts/barlow-900.ttf")
const book = preload("res://art/fonts/barlow-500.ttf")
# Pressed steel, chalk stencils and red lead. Reserve gold for orders
# and payment, and waterline green for the depot and its equipment.
const INK = Color("1a2224")
const DARK = Color("0d1315")
const EDGE = Color("697472")
const PAPER = Color("ebe9df")
const SUB = Color("bdc9c4")
const GOLD = Color("eac05c")
const ORANGE = Color("ef9a7f")
const ICE = Color("a2cec8")
const TIPS = ["Rapid","Trap","Blast","Tow","Focus","Burn","Air","Burst","Spot","Push"]
const CATALOGUE := ["repeater","comb","mortar","winch","sight","pitch","flak","rack","watch","standpipe"]
@onready var app = get_parent()
var controls := {}
var survey:=preload("res://src/route.gd").new()
var game

var drawn_modal := ""
var drawn_selection := -1
var drawn_level := 0
var drawn_repairs := 0
var drawn_scale := 0

# Godot retains drawing commands. Only invalidate the live HUD for a change
# the player can see. Reuse the sample storage, including on still frames.
class Readout:
	var data:=[]
	var index:=0
	var changed:=false

	func begin():
		index=0
		changed=false

	func observe(value):
		if index==data.size():
			data.append(value)
			changed=true
		elif typeof(data[index])!=typeof(value) or data[index]!=value:
			data[index]=value
			changed=true
		index+=1

var _readout:=Readout.new()
var _portraits:=preload("res://src/rigs.gd").PortraitCache.new()
var alarm:=preload("res://src/hud_alert.gd").new()
var _plates:={}
const PLATE_LIMIT:=128
const Plate=preload("res://src/hud_plate.gd")

func refresh():
	# Menus include the animated survey, result gauges and hover controls.
	if app.modal!="" or drawn_modal!="" or game!=app.game:
		queue_redraw()
		return
	var r:=_readout
	r.begin()
	r.observe(game.get_instance_id())
	r.observe(game.wave)
	r.observe(game.phase)
	r.observe(game._cursor)
	r.observe(game.enemies.size())
	r.observe(game.pickups.rebuilt)
	r.observe(game.pickups.saved)
	r.observe(game.scrap)
	r.observe(game.water)
	r.observe(game.repairs)
	r.observe(game.sweep)
	r.observe(game.wrecks.size())
	r.observe(game.charged)
	r.observe(app.prefs.scale)
	r.observe(app.speed)
	r.observe(app.muted)
	r.observe(app.selected)
	r.observe(app.chosen)
	r.observe(app.lifting)
	r.observe(app.spilling)
	r.observe(app.aiming)
	r.observe(app.dragging)
	r.observe(app.lesson)
	r.observe(app.wave_intro)
	r.observe(app.notice)
	r.observe(app.duration>0.)
	r.observe(hit(app.cursor))
	if app.selected>=0:
		var tower:Dictionary=game.tower_at(app.selected)
		if tower:
			r.observe(tower.level)
			r.observe(tower.priority)
			r.observe(tower.reel)
			if tower.type=="standpipe":
				r.observe(ceili(tower.valve))
				r.observe(game.can_surge(app.selected))
			elif tower.type=="comb":
				r.observe(tower.teeth)
				r.observe(tower.retracted)
				r.observe(tower.gate)
				r.observe(tower.deploy>=.999)
	if game.map.equipment.has("tool"):
		r.observe(tool_status())
	alarm.read(game)
	r.observe(alarm.cue)
	r.observe(alarm.left)
	r.observe(alarm.bank)
	if game.fan:r.observe(app.wind.hit(app.cursor))
	# Ground targets, moving wrecks and held reels have live context text.
	var live:bool=app.spilling or app.chosen!="" or (not game.wrecks.is_empty() and app.on_board(app.cursor) and not app.wreck_at(app.cursor).is_empty())
	r.observe(live)
	if live or r.changed or drawn_selection!=app.selected or drawn_scale!=app.prefs.scale:queue_redraw()

func hit(p:Vector2) -> String:
	# A second input can arrive before the next redraw.
	if drawn_modal!=app.modal or drawn_selection!=app.selected or drawn_scale!=app.prefs.scale: return ""
	for key in controls:
		if controls[key].has_point(p): return key
	return ""

# Refit and repair buttons change price in place. Consume a second click
# before redraw without buying the next offer or clicking through to the road.
func current_offer(key: String) -> bool:
	match key:
		"upgrade","alternate","sell":
			return drawn_level == app.game.tower_at(app.selected).get("level", 0)
		"repair":
			return drawn_repairs == app.game.repairs
	return true

func box(x,y,w,h,color):
	draw_rect(Rect2(x,y,w,h),color)

# Canvas stretch handles window density. The per-panel transform is applied
# after text layout, so include that scale only in glyph rasterization.
const JUSTIFY:=TextServer.JUSTIFICATION_KASHIDA|TextServer.JUSTIFICATION_WORD_BOUND
func label(x,y,s,size,color=PAPER,width=-1,f=font):
	draw_string(f,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_CENTER if width>0 else HORIZONTAL_ALIGNMENT_LEFT,width,size,color,
		JUSTIFY,TextServer.DIRECTION_AUTO,TextServer.ORIENTATION_HORIZONTAL,get_viewport().get_oversampling()*_zone.get_scale().x)

func slab(rect:Rect2,color:Color,r:int=5):
	var p := rect.position
	var s := rect.size
	var a := Vector2(r,0)
	var b := Vector2(0,r)
	var w := Vector2(s.x,0)
	var h := Vector2(0,s.y)
	draw_colored_polygon([p+a,p+w-a,p+w+b,p+s-b,p+s-a,p+h+a,p+h-b,p+b],color)

func nut(x,y,r,c):
	var p := Vector2(x,y)
	var poly := PackedVector2Array()
	for j in 6:
		poly.append((p+Vector2.from_angle(PI*j/3.0)*r).round())
	draw_colored_polygon(poly,c)
	draw_circle(p,r*.45,INK,true,-1.,true)

func logo():
	# The water main runs through the flanged depot mark.
	for x in [9,60]:
		box(x,17,19,14,ORANGE)
		box(x,22,19,4,DARK)
	for x in [12,68]:
		box(x,14,7,20,DARK)
		box(x+1,15,5,18,ORANGE)
	draw_texture_rect(preload("res://art/icon.svg"),Rect2(22,2,44,44),false)

# The dry dock's fixed atlas slots are independent of map roster order.
const VEHICLE_SLOT = {"bike":5,"buggy":6,"hauler":7,"scrapper":8,"kite":9,"crawler":10,"boss":11,"tipper":12,"tender":19}
const BOSS_SLOT = {"rake":16,"jack":17,"tug":18}
const LOCAL_VEHICLE = 15
const BEHAVIOR = [
	"Passes jams. Faster on shoulders from wave 6.",
	"From wave 3, a brake chute stalls its first jam.",
	"Leaves a wreck. Shoves traffic and crushes scrap.",
	"Hooks for %.0f s. Destroy it to recover its tow."%Game.HOOK_SECONDS,
	"Skims the lake. Flies the ridge from wave 8.",
	"Enters a gallery. Watch for the inspection cut.",
	"Jam or wreck ahead? %.0f s warning, then a 3 s ram."%Game.WARNING_SECONDS
]

var _zone := Transform2D.IDENTITY
var _summary_time := 0.0
var _summary := {}
const CENTER := Vector2(640,360)
const SCRAP_HUB := Vector2(178,21)
var SCRAP_POSITION:Vector2:
	get: return SCRAP_HUB*ui_zoom()

func ui_zoom() -> float:
	return app.prefs.scale / 100.0

func _large() -> bool:
	return app.prefs.scale>100

func on_board_y(y:float) -> bool:
	return y>=48*ui_zoom() and y<720-70*ui_zoom()

# Each piece of hardware scales around its own bolted corner. World geometry
# stays fixed. Store hits in screen space for input, drag, tests and lessons.
func _space(anchor:=Vector2.ZERO, zoom:=1.0):
	_zone=Transform2D(0,Vector2.ONE*zoom,0,anchor*(1.-zoom))
	draw_set_transform_matrix(_zone)

func _register(id:String,rect:Rect2) -> bool:
	# Project adjoining edges identically at non-integer interface scales.
	var start:=_zone*rect.position
	controls[id]=Rect2(start,_zone*rect.end-start)
	return controls[id].has_point(app.cursor)

func _draw():
	game = app.game
	controls.clear()
	if drawn_modal!=app.modal:
		_summary_time=0.0
		_summary=game.run_summary() if app.modal in ["won","lost"] else {}
	drawn_modal = app.modal
	drawn_selection = app.selected
	drawn_level = game.tower_at(app.selected).get("level", 0) if app.selected >= 0 else 0
	drawn_repairs = game.repairs
	drawn_scale = app.prefs.scale
	_space()
	if app.modal=="menu":
		title()
	elif app.modal in ["route","shop","staff"]:
		survey.draw(self)
	elif app.modal!="":
		box(0,0,1280,720,Color("080f12ac"))
		_space(CENTER,ui_zoom())
		match app.modal:
			"help":
				if not app.guide:guide()
			"ledger": ledger()
			"settings": settings()
			"pause": pause_panel()
			"confirm": confirm()
			"won","lost": outcome()
	else:
		top_bar()
		dock()
		if not app.tutor.practicing():
			_crew()
			if game.mode==0:_preview()
			if not app.lesson:_dispatch()
		elif app.lesson in ["lift","pump","vent"]:_crew()
		if app.lesson=="":hint()
	_portraits.finish()
	_space()

func tool_status() -> String:
	return game.rules.call("tool_status",game)

func _crew():
	# Orders stay bolted below the depot at every scale and on every stop.
	# During hands-on drills expose just the piece of kit being taught.
	_space(Vector2.ZERO,ui_zoom())
	var y:=50
	var practice:bool=app.tutor.practicing()
	var x:=7
	if not practice:
		var r:=Rect2(x,y,130,30)
		if game.restriction=="manual":
			slab(r,WELL,3)
			label(x,y+21,"%d / %d BY HAND"%[game.pickups.saved,game.map.equipment.quota],16,GOLD,130,heavy)
		else:
			_key("sweep",r,IRON,game.sweep)
			label(x,y+21,"[V]  CREW   "+("ON" if game.sweep else "OFF"),16,STAMP if game.sweep else PAPER,130,heavy)
	x+=135
	if game.fan or game.map.equipment.has("tool"):
		var state:String
		var nameplate:String
		if game.fan:
			state="SET" if app.aiming else "AIM" if game.phase=="build" else "RUNNING"
			if game.restriction=="fixed":state="FIXED"
			nameplate="[G]   FAN"
		else:
			var tool:Dictionary=game.map.equipment.tool
			state="PICK" if app.lifting else tool_status()
			nameplate="[%s]  %s"%[tool.key,tool.label]
		var ready:=state in ["AIM","SET","READY","PICK"]
		var active:bool=app.lifting or app.aiming
		_key("aim" if game.fan else "tool",Rect2(x,y,150,30),IRON,active)
		label(x+9,y+21,nameplate,16,STAMP if active else CHALK,-1,heavy)
		slab(Rect2(x+77,y+4,68,21),WELL,3)
		label(x+77,y+20,state,15,GOLD if ready else SUB,68,heavy)
		x+=155
	if not practice and game.wave>=Game.REPAIR_WAVE:_repair_plate(x,y)
	_space()

func repair_status() -> String:
	if game.repairs>=game.repair_limit():return "USED"
	if game.water>=game.starting_water():return "FULL"
	return str(game.repair_cost())

func repair_hint() -> String:
	if game.repairs>=game.repair_limit():return "All depot repairs used this run."
	if game.water>=game.starting_water():return "J    /    Spend scrap to restore 1 water. Depot full at %d."%game.starting_water()
	var cost:int=game.repair_cost()
	var text:="Repair %d of %d    /    Spend %d scrap to restore 1 water"%[game.repairs+1,game.repair_limit(),cost]
	if game.scrap<cost:text+="    /    Need %d more scrap"%(cost-game.scrap)
	return text

func _repair_plate(x:int,y:int):
	var ready:bool=game.can_repair()
	_key("repair",Rect2(x,y,165,30),AQUA if ready else IRON)
	label(x+8,y+21,"[J]  +1 WATER",16,STAMP if ready else SUB,-1,heavy)
	slab(Rect2(x+101,y+4,59,21),WELL,3)
	var status:=repair_status()
	if status.is_valid_int():
		nut(x+113,y+14,7,GOLD if ready else SUB)
		label(x+122,y+20,status,16,GOLD if ready else ORANGE,36,heavy)
	else:label(x+101,y+20,status,15,SUB,59,heavy)

func _preview():
	var group:String=game.preview_train()
	if group.is_empty() or app.lesson!="":return
	_space(Vector2(1280,0),ui_zoom())
	var pitch:=mini(27,212/group.length())
	var x:=1273-58-group.length()*pitch
	_enamel(Rect2(x,50,1273-x,30),BASE)
	label(x+9,71,"NEXT",15,GOLD,-1,heavy)
	for i in group.length(): portrait(vehicle_slot(game.convoy[group[i]]),x+52+pitch*i,65-pitch/2,pitch)
	_space()

func _dispatch():
	# The launch card gives way to the next deadline. Keep this space
	# clear of commands at 115% and clear of the Relief train on the right.
	alarm.read(game)
	var text:String=alarm.text(game)
	var opening:bool=app.wave_intro>0 and game.phase=="wave" and alarm.cue in ["","tide"]
	var tint:=ORANGE
	var y:=50.
	if opening:
		var slide:=sin(PI*.5*clampf(minf(app.wave_intro,1.55-app.wave_intro)/.24,0,1))
		y=45.+slide*5.
		if y<=45:return
		text="WAVE  %02d    /    %s    /    %d INBOUND"%[game.wave,game.waves[game.wave-1].name.to_upper(),_dispatch_size]
		tint=GOLD
	elif not text:return
	elif alarm.cue=="tide":tint=GOLD if alarm.left<=3 else AQUA
	elif alarm.cue=="surge":tint=AQUA
	var width:=heavy.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+38
	var zoom:=minf(ui_zoom(),380./width)
	_space(Vector2(734,0),zoom)
	var x:=734.-width*.5
	slab(Rect2(x,y,width,30),WELL)
	for side in [-1,1]:
		box(732+side*(width/2-7),y+7,4,16,tint)
	label(x,y+21,text,17,tint,width,heavy)
	_space()

func title():
	# An angled wash behind the print lets the convoy roll under the lettering.
	for i in 70:
		var p := Vector2(i*12,0)
		var a := Vector2(12,0)
		var b := Vector2(-110,720)
		draw_colored_polygon([p,p+a,p+a+b,p+b],Color(DARK,.94*pow(1-i/70.,1.32)))
	draw_set_transform(Vector2(54,100),0,Vector2(1.26,1.26))
	logo()
	draw_set_transform(Vector2.ZERO)
	label(166,138,"T H E     W A T E R     M A I N",19,PAPER)
	for y in [10,5,0]:
		draw_set_transform_matrix(Transform2D(Vector2.RIGHT,Vector2(-.145,1),Vector2(64,284+y)))
		label(0,0,"DUSTLINE",153,[PAPER,Color("95513c"),DARK][y/5],-1,heavy)
	draw_set_transform(Vector2.ZERO)
	box(66,305,458,4,ORANGE)
	for i in 7:
		var p := Vector2(534+12*i,305)
		draw_line(p,p+Vector2(-5,4),ORANGE,5,true)
	_space(Vector2(66,510),ui_zoom())
	var actions:=["route","play","help","settings","quit"]
	var titles:=["CAMPAIGN","QUICK PLAY","FIELD GUIDE","SETTINGS","QUIT"]
	if app.has_save:
		actions.insert(0,"continue")
		titles.insert(0,"CONTINUE")
	elif app.profile.first_launch():
		actions[0]="play"
		actions[1]="route"
		titles[0]="BEGIN AT DEADWATER"
		titles[1]="CAMPAIGN"
	var y:=350
	for i in actions.size():
		var key:String=actions[i]
		var r:=Rect2(66,y,270,41)
		_key(key,r,BASE,i==0)
		label(83,y+29,titles[i],23,DARK if i==0 else PAPER,-1,heavy)
		if key=="help":label(230,y+27,"[L]",17,GOLD,58)
		if key=="continue" and app.save_wave>0:
			var site:String=["PASS","CUT","SALT","WORKS"][app.profile.checkpoint.get("stop",0)]
			label(184,y+27,"%s  /  WAVE %02d"%[site,app.save_wave],15,DARK,110)
		if i==0 or controls[key].has_point(app.cursor):
			_triangle(Vector2(306+(5 if controls[key].has_point(app.cursor) else 0),y+20),10,DARK if i==0 else GOLD)
		y+=46
	_key("sound",Rect2(66,y+9,101,32),BASE)
	label(66,y+31,"[M]   "+("UNMUTE" if app.muted else "MUTE"),15,PAPER,101)
	_key("credits",Rect2(177,y+9,159,32),BASE)
	label(177,y+31,"ENDING  /  CREDITS" if app.profile.seen_ending else "CREDITS",15,PAPER,159)
	slab(Rect2(338,355,112,28),Color(DARK,.86),4)
	label(338,375,"SPACE    /    ENTER",16,PAPER,112)
	slab(Rect2(338,y+9,72,28),Color(DARK,.86),4)
	label(338,y+29,"1.3 STUDY",16,SUB,72)
	if app.profile.checkpoint_notice:
		box(66,y+54,502,39,BASE)
		box(66,y+54,5,39,ORANGE)
		label(81,y+80,app.profile.checkpoint_notice,19,PAPER)
	survey.badge(self)

static func vehicle_slot(spec:Dictionary)->int:
	if spec.type=="boss":return BOSS_SLOT.get(spec.get("machine",""),VEHICLE_SLOT.boss)
	return VEHICLE_SLOT.get(spec.type,LOCAL_VEHICLE)

static func vehicle_name(spec:Dictionary)->String:
	return spec.get("name",Game.LEAK_NAMES.get(spec.type,spec.type.capitalize()))

# Slots 5–19 are reserved for vehicles and tools. Branch rows use the
# catalogue index directly. A loadout position never selects the model.
static func tower_slot(index:int,branch:int=-1)->int:
	return index+15 if index>=5 and branch<0 else index

func portrait(index:int,x,y,size,branch:=-1,level:=2):
	var source := Rect2(index*100,0,100,100) if branch<0 else Rect2((index*2+branch)*120,100+(level-2)*116,120,116)
	_portraits.draw(self,app.rigs.portraits,source,Rect2(x,y,size,size),_zone,app.rigs.size.x/1280.)

# Odometers update over a short, fixed interval. Affordability always checks
# the simulation's balance, even on the first frame of a transaction.
var _run_id := -1
var _source := Vector2.ZERO
var _target := Vector2.ZERO
var _display := Vector2i.ZERO
var _tick := 0.0
const TICK_TIME := .23

func snap_counters():
	_run_id = app.game.get_instance_id()
	_target = Vector2(app.game.water,app.game.scrap)
	_source = _target
	_display = Vector2i(_target)
	_tick = TICK_TIME

func _process(delta):
	if app.modal in ["won","lost"] and _summary_time<1.:
		_summary_time=minf(1.,_summary_time+delta)
		queue_redraw()
	if _run_id!=app.game.get_instance_id() or app.modal!="":
		snap_counters()
		return
	var actual := Vector2(app.game.water,app.game.scrap)
	if actual!=_target:
		_source = Vector2(_display)
		_target = actual
		_tick = 0
	if _tick>=TICK_TIME: return
	_tick = minf(_tick+delta,TICK_TIME)
	_display = Vector2i(_source.lerp(_target,1.-pow(1.-_tick/TICK_TIME,2.)).round())
	queue_redraw()

const STAMP = Color("141b1c")
const BASE = Color("263134")
const IRON = Color("354345")
const BRASS = Color("c4a37c")
const IVORY = Color("c4cdc4")
const CHALK = Color("ebe9df")
const WELL = Color("12191b")
const RUST = Color("814034")
const AQUA = Color("85d4c5")
const PAINT = [Color("ab4934"),Color("83beae"),Color("c1b8a5"),Color("dda453"),Color("adc4cf"),Color("e59b74"),
	Color("92bbcf"),Color("cfac8b"),Color("c4c790"),Color("8ed1bd")]

func _stud(x,y):
	box(x-2,y-2,5,6,Color("0f1618"))
	box(x-1,y-2,3,5,BRASS)
	box(x-2,y-1,5,3,BRASS)
	box(x-1,y-1,2,1,CHALK)
	draw_line(Vector2(x-1,y+1),Vector2(x+2,y-1),BASE,1,true)

func _enamel(r:Rect2,paint:Color,notch:int=5):
	draw_mesh(plate_mesh(r,paint,notch),null)

# The field guide has its own Control but shares this material cache.
func plate_mesh(r:Rect2,paint:Color,notch:int)->ArrayMesh:
	# A fixed vocabulary of plate sizes, keyed by local position rather
	# than screen coordinates. Zoom, window size and wave do not add copies.
	var style:=(paint.to_rgba32()<<8)|notch
	if not _plates.has(r):
		if _plates.size()>=PLATE_LIMIT:_plates.clear()
		_plates[r]={}
	var options:Dictionary=_plates[r]
	if not options.has(style):
		options[style]=Plate.new().make(r,paint,notch)
	return options[style]

func _key(id:String,r:Rect2,paint:Color,active:=false):
	var hot:=_register(id,r)
	if active:
		_enamel(r,GOLD.lightened(.15) if hot else GOLD)
	else:
		_enamel(r,paint.lightened(.09) if hot else paint)

func _triangle(center:Vector2,size:int,c:Color):
	draw_colored_polygon([center+Vector2(-size*.56,-size),center+Vector2(size*.87,0),center+Vector2(-size*.56,size)],c)

func _drop(center:Vector2,paint:Color):
	draw_circle(center+Vector2(0,2),9,paint,true,-1.,true)
	draw_colored_polygon([center+Vector2(0,-14),center+Vector2(8,-1),center+Vector2(-8,-1)],paint)
	draw_line(center+Vector2(-5,1),center+Vector2(-3,6),CHALK,2,true)

func _control_glyph(id:String,r:Rect2):
	var p:=r.get_center().round()-Vector2(0,1)
	var paint:=CHALK
	_key(id,r,RUST if id=="pause" else IRON,id=="speed" and app.speed==2)
	match id:
		"speed":
			if app.speed==2: paint=STAMP
			_triangle(p-Vector2(16,0),7,paint)
			_triangle(p-Vector2(6,0),7,paint)
			label(p.x+3,p.y+7,"%dx"%app.speed,19,paint,-1,heavy)
		"sound":
			box(p.x-11,p.y-4,5,9,paint)
			draw_colored_polygon([p+Vector2(-8,-3),p+Vector2(-1,-9),p+Vector2(-1,9),p+Vector2(-8,3)],paint)
			if app.muted:
				for d in [-1,1]:
					draw_line(p+Vector2(3,-4*d),p+Vector2(11,4*d),ORANGE,2,true)
			else:
				for radius in [6,11]:
					draw_arc(p,radius,-.8,.8,7,paint,2,true)
		"help":
			# Open field guide, a center fold and ruled pages.
			for d in [-1,1]:
				draw_colored_polygon([p+Vector2(d,-6),p+Vector2(d*6,-8),p+Vector2(d*12,-8),
					p+Vector2(d*12,6),p+Vector2(d*6,6),p+Vector2(d,8)],paint)
				for i in [-3,1]:
					draw_line(p+Vector2(d*4,i),p+Vector2(d*10,i-1),IRON,1,true)
		"pause":
			for x in [-7,2]: box(p.x+x,p.y-8,5,16,paint)

func _counter(x:int,caption:String,value:int,tint:Color):
	box(x,7,63,28,WELL)
	box(x+1,34,61,1,Color("637576"))
	box(x+1,8,61,11,Color("8eaaa81c"))
	label(x,29,"%02d"%value,24,tint,62,heavy)
	label(x-52,27,caption,16,IVORY)

# Keep the same portrait slots when a type runs out. Units already on the
# road and entries waiting at the gate both count toward the live total.
var _convoy:=[]
var _codes:=[]
var _pending:={}
var _traffic:={}
var _lineup:=PackedInt32Array()
var _formation:=""
var _dispatch_index:=-1
var _manifest_id:=-1
var _dispatch_size:=0
var _remaining:=0

func _read_counts():
	# Lessons swap boards before the next draw. Count the active manifest.
	var live=app.game
	var formation:String=live.waves[live.wave-1].formation
	if _manifest_id!=live.get_instance_id() or _convoy.size()!=live.convoy.size():
		_manifest_id=live.get_instance_id()
		_convoy=live.convoy.values()
		_codes=live.convoy.keys()
		_dispatch_index=-1
		_pending.clear()
		_traffic.clear()
		_lineup.resize(_codes.size())
	if _formation!=formation or _dispatch_index!=live._cursor:
		_formation=formation
		_dispatch_index=live._cursor
		_dispatch_size=0
		for i in _codes.size():
			var code:String=_codes[i]
			_pending[_convoy[i].type]=formation.count(code,_dispatch_index)
			_dispatch_size+=formation.count(code)
	for type in _pending:_traffic[type]=_pending[type]
	if not app.tutor.practicing():
		for unit in live.enemies:_traffic[unit.type]+=1

func lineup_counts() -> Dictionary:
	_read_counts()
	return _traffic.duplicate()

func top_bar():
	_space(Vector2.ZERO,ui_zoom())
	# Three separate pieces of hardware, screwed into the upper sill.
	if _run_id!=game.get_instance_id(): snap_counters()
	_enamel(Rect2(-5,-7,333,52),IRON,8)
	_stud(8,8)
	_stud(317,8)
	_stud(317,34)
	_drop(Vector2(26,21),AQUA)
	_counter(94,"WATER",_display.x,AQUA if _display.x>5 else ORANGE)
	var capacity:int=game.starting_water()
	for j in capacity:
		var left:=roundi(100.*j/capacity)
		box(42+left,36,roundi(100.*(j+1)/capacity)-left-1,2,AQUA if j<game.water else WELL)
	var receipt:=Rect2(163,0,146,42)
	if _register("ledger",receipt):
		slab(receipt,Color("c2be9d29"))
	nut(SCRAP_HUB.x,SCRAP_HUB.y,12,GOLD)
	_counter(246,"SCRAP",_display.y,GOLD)
	var wave:Dictionary=game.waves[game.wave-1]
	_read_counts()
	var total:=0
	_remaining=0
	for i in _codes.size():
		var amount:int=_traffic[_convoy[i].type]
		_remaining+=amount
		if _codes[i] in wave.formation or amount>0:
			_lineup[total]=i
			total+=1
	# Keep the full roster legible at maximum size by tightening the spacing.
	_space(Vector2(688,0),ui_zoom())
	var pitch:=(48 if _large() else 66) if total==8 else (54 if _large() else 72)
	var span:=159 if _large() else 202
	var width:int=span+total*pitch
	var left:int=688-width/2
	_enamel(Rect2(left,-7,width,52),BASE,8)
	_enamel(Rect2(left+3,-4,span-33,46),Color("833f30"))
	var start:=left+(13 if _large() else 30)
	if not _large():
		box(left+17,6,4,27,IVORY)
		for j in game.waves.size():
			box(left+116+j*5,9,3,7,GOLD if j<game.wave else STAMP)
	label(start,18,"WAVE  %02d / %02d"%[game.wave,game.waves.size()],15,CHALK,-1,heavy)
	label(start,36,wave.name.to_upper(),16 if _large() else 17,CHALK,-1,heavy)
	var x:=left+span-15
	for j in total:
		var index:=_lineup[j]
		var amount:int=_traffic[_convoy[index].type]
		var id:String="enemy"+str(index)
		if _register(id,Rect2(x,0,pitch,43)): box(x,0,pitch,42,IRON)
		var size:=(28 if _large() else 41) if total==8 else (33 if _large() else 46)
		portrait(vehicle_slot(_convoy[index]),x,21-size/2,size)
		if amount==0: box(x,0,size,42,Color(BASE,.66))
		label(x+size,29,str(amount),17 if _large() else 19,CHALK if amount else BRASS,-1,heavy)
		x+=pitch
	_stud(left+span-22,21)
	_stud(left+width-10,21)
	_space(Vector2(1280,0),ui_zoom())
	_enamel(Rect2(1047,-7,240,52),BASE,8)
	_control_glyph("speed",Rect2(1052,4,65,35))
	_control_glyph("sound",Rect2(1121,4,48,35))
	_control_glyph("help",Rect2(1173,4,48,35))
	_control_glyph("pause",Rect2(1225,4,48,35))

func _valve(x:int,y:int,available:bool):
	var p:=Vector2(x,y)
	var color:=Color("d9674b") if available else Color("796c61")
	draw_circle(p,18,WELL,true,-1.,true)
	draw_arc(p,14,0,TAU,20,color,4,true)
	for i in 5: draw_line(p,p+Vector2.from_angle(i*TAU/5-.35)*14,color,3,true)
	nut(x,y,6,IVORY)

# Fit six keys into the same strip as five. Leave the Spillway and wave
# controls in place so the pointer targets stay fixed across stops.
func card_layout(count:int)->Vector3i:
	if count==6:
		return Vector3i(131,40,14) if _large() else Vector3i(153,48,16)
	return Vector3i(158,49,17) if _large() else Vector3i(184,63,18)

# A slash across an empty nut also flags unaffordable orders in greyscale.
func _cost_mark(x,y,paint:Color,available:bool,active:=false):
	nut(x,y,7,paint)
	if not available:draw_line(Vector2(x-6,y+6),Vector2(x+6,y-6),paint,2,true)
	elif active:draw_circle(Vector2(x,y),3,GOLD,true,-1.,true)

func _build_card(i:int,key:String,layout:Vector3i):
	var t:Dictionary=game.tower_spec(key)
	var active:bool=app.chosen==key
	var available:bool=t.cost<=game.scrap
	var text:=STAMP if active else CHALK
	var pitch:=layout.x
	var x:=8+i*pitch
	var y:=655
	var r:=Rect2(x,y,pitch-3,58)
	_key(key,r,IRON if available else BASE,active)
	var index:=CATALOGUE.find(key)
	var c:Color=PAINT[index]
	# Dark mounting recess with a chassis-specific paint stripe and key tab.
	var span:=layout.y
	draw_colored_polygon([Vector2(x+1,y+6),Vector2(x+6,y+1),Vector2(x+span,y+1),
		Vector2(x+span-13,y+55),Vector2(x+5,y+55),Vector2(x+1,y+51)],WELL)
	draw_line(Vector2(x+span-1,y+2),Vector2(x+span-13,y+55),c,3,true)
	portrait(tower_slot(index),x-2,y+27-span/2,span)
	box(x+2,y+38,15,17,c)
	label(x+2,y+52,str(i+1),15,STAMP if index!=0 else CHALK,15,heavy)
	var at:=x+span
	label(at+3,y+23,t.name.to_upper(),layout.z,text,-1,heavy)
	var paint:=STAMP if active else (GOLD if available else ORANGE)
	_cost_mark(at+6,y+39,paint,available,active)
	label(at+17,y+46,str(t.cost),19,paint,-1,heavy)
	label(at+(47 if pitch<158 else 54),y+45,t.get("tip",TIPS[index]),16,STAMP if active else SUB,-1,font)
	if active:
		box(x+6,y-3,pitch-15,3,GOLD)
	if pitch==184: _stud(x+170,y+43)

func dock():
	var wide:=_large()
	_space(Vector2(0 if wide else 640,720),ui_zoom())
	var selected:Dictionary=game.tower_at(app.selected)
	_enamel(Rect2(2,650,797 if wide else 927,69),BASE,7)
	if selected:
		workshop(selected)
	else:
		var types:Array=game.tower_types()
		var layout:=card_layout(types.size())
		for i in types.size(): _build_card(i,types[i],layout)
	var available:=can_spill()
	var x:=804 if wide else 936
	var left:=x+(40 if wide else 47)
	_key("spill",Rect2(x,651,139 if wide else 152,65),IRON,app.spilling)
	_valve(x+21 if wide else x+26,682,available)
	label(left,678,"[B]  SPILLWAY",17,STAMP if app.spilling else CHALK,95,heavy)
	label(left,698,spill_status(),15,STAMP if app.spilling else (GOLD if available else IVORY),95,font)
	x=949 if wide else 1095
	var w:=160 if wide else 180
	if app.tutor.practicing():
		_enamel(Rect2(x,651,w,65),IRON)
		label(x,681,"FAN DRILL" if game.fan else ("PUMP DRILL" if game.rules.has_method("pump") else "CRANE DRILL" if game.map.equipment.has("tool") else "TOW DRILL"),22,CHALK,w,heavy)
		label(x,700,"PRACTICE",15,GOLD,w)
	elif game.phase=="build":
		var unclaimed:bool=not game.wrecks.is_empty()
		_key("launch",Rect2(x,651,w,65),ORANGE if unclaimed else GOLD)
		for j in 2:
			var p:=Vector2(x+14+j*10,683)
			draw_polyline([p+Vector2(0,-10),p+Vector2(8,0),p+Vector2(0,10)],STAMP,4,true)
		label(x+34,681,"START WAVE",22,STAMP,w-34,heavy)
		label(x+34,700,"LOSE %d SCRAP"%unclaimed_value() if unclaimed else "SPACE",15,STAMP,w-34)
	else:
		_enamel(Rect2(x,651,w,65),IRON)
		var count:=_dispatch_size
		slab(Rect2(x+9,660,w-18,33),WELL)
		label(x+11,684,"%02d / %02d"%[_remaining,count],22,CHALK,80,heavy)
		label(x+88,682,"REMAIN",15,IVORY,w-99)
		for i in 20:
			var pitch:=7 if wide else 8
			box(x+11+i*pitch,699,pitch-2,6,GOLD if i*count<_remaining*20 else WELL)

func can_spill() -> bool:
	return game.phase=="wave" and game.charged and game.water>game.spill_cost()

func spill_status() -> String:
	if game.water<=game.spill_cost(): return "LAST WATER"
	if game.phase!="wave": return "IN WAVE"
	if not game.charged: return "SPENT"
	return "AIM AT ROAD" if app.spilling else ("FREE" if game.free_spill else "%d WATER"%game.spill_cost())

func priority_hint(t:Dictionary) -> String:
	match t.type:
		"winch":
			if t.level==3 and t.branch==1: return "Active Pickers, then new marks    /    "
			return "Unmarked heavies first    /    "
		"repeater":
			if t.level==3 and t.branch==1:return "Second crew tracks Gliders first    /    "
		"rack": return "Boss warnings first    /    " if t.branch==1 else "Heavy traffic first    /    "
		"flak": return "Gliders first    /    "
		"sight": return "Changing priority breaks focus    /    "
		"watch": return "Active Pickers first    /    " if t.branch==1 else "Current sighting first    /    "
	return "Targets in range    /    "

func wreck_hint(wreck:Dictionary) -> String:
	var note:=""
	if wreck.get("scorched",false):note+="Scorched −25%    /    "
	elif wreck.get("cooled",false):note+="Cooled    /    "
	if wreck.get("protected",false):note+="One crush blocked    /    "
	return note+_claim_hint(wreck)

func _claim_hint(wreck:Dictionary) -> String:
	if wreck.get("hooked",false):
		return "In tow    /    Destroy the Picker or cut its line with the Spillway to recover %d scrap"%wreck.value
	if wreck.get("owner",-1)>=0:
		if not game.rules.can_collect(game,wreck):return "Rebuilding    /    Use water or stop the flatbed before the load is lost"
		return "Picker attaching    /    Click now for %d scrap or break the hook with the Spillway"%wreck.value
	if wreck.get("reeling",-1)>=0: return "Reeling    /    %.1f s left    •    Click to take %d scrap now"%[game.reel_seconds()-wreck.wound,wreck.value]
	if game.sweep and game.phase=="wave":
		if game.contested(wreck):return "Crew waiting    /    Click now for %d scrap"%wreck.value
		return "Crew arriving in %.1f s    /    Click for %d scrap"%( [(Game.SWEEP_SECONDS-wreck.get("safe_time",0.)),wreck.value] )
	var gross:int= wreck.get("gross",wreck.value)
	var limit:=Game.WRECK_CAP
	var next_val:int=gross+Game.crossing_gain(gross)
	if wreck.get("scorched",false):
		next_val=Game.scorched_price(next_val)
		limit=Game.scorched_price(limit)
	var payout:="Full value" if wreck.value>=limit else "Next light crossing adds %d    /    Limit %d"%[next_val-wreck.value,limit]
	return "Salvage %d scrap    /    %s    /    Heavy vehicles crush wrecks"%[wreck.value,payout]

static func fit_size(text:String,face:Font,size:int,width:int)->int:
	while size>12 and face.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>width:size-=1
	return size

func performance(stats:Dictionary) -> String:
	if stats.has("summary"):return stats.summary
	var floor_damage:int=stats.get("min_damage",stats.damage)
	var damage:=str(floor_damage)
	if stats.max_damage>floor_damage: damage+="-"+str(stats.max_damage)
	return "%s hit   %.2f/s   %.1f m" % [damage,stats.rate,stats.range]

func strip_state(t:Dictionary)->String:
	if t.retracted:return "FLOODED   /   FOLDED"
	if t.level==3 and t.branch==1:return "HEAVY NEXT" if t.teeth else "WAITING FOR GAP"
	if not t.teeth:return "WAITING FOR GAP"
	var state:="READY" if t.deploy>=.999 else "LAYING"
	if t.gate>=0:state="INBOUND"
	return "%s    /    %d LEFT"%[state,t.teeth]

func surge_state(t:Dictionary)->String:
	if game.water<=1:return "LAST WATER"
	if t.valve>0:return "%d s"%ceili(t.valve)
	if game.phase!="wave":return "IN WAVE"
	if not game.can_surge(t.id):return "NO TARGET"
	return "1 WATER"

func workshop(t:Dictionary):
	var wide:=_large()
	var index:int=CATALOGUE.find(t.type)
	var spec:Dictionary=game.tower_spec(t.type)
	var left:=55 if wide else 74
	var start:=220 if wide else 263
	portrait(tower_slot(index,t.branch),3,652,44 if wide else 65,t.branch,t.level)
	label(left,669,spec.name.to_upper()+"   /   L%d"%t.level,18,CHALK,-1,heavy)
	label(left,686,performance(t),16,IVORY,-1,book)
	var target_x:=9 if wide else left
	var select_width:=start-target_x-8
	if t.type=="winch" and game.restriction!="manual":
		select_width-=85
		_key("reel",Rect2(start-89,689,81,28),ICE if t.reel else IRON)
		label(start-89,708,"[R] REEL "+("ON" if t.reel else "OFF"),14,STAMP if t.reel else CHALK,81)
	if t.type=="standpipe":
		var ready:bool=game.can_surge(t.id)
		var x:=start-106
		select_width=x-target_x-4
		_key("surge",Rect2(x,689,101,28),AQUA if ready else IRON)
		label(x,708,"[S] "+("SURGE  −1" if ready else surge_state(t)),14,STAMP if ready else CHALK,101)
	if t.type=="comb":
		label(target_x,708,strip_state(t),15,GOLD,select_width)
	elif t.get("detector",false):
		label(target_x,708,spec.get("hint","%.1f m range"%t.range),15,GOLD,select_width)
	else:
		_key("priority",Rect2(target_x,689,select_width,28),GOLD)
		var caption:String="[T]   "+("" if t.type in ["winch","standpipe"] else "TARGET    ")+t.priority.to_upper()
		label(target_x,708,caption,14 if select_width<100 else 16,STAMP,select_width)
	var step:=245 if wide else 288
	for i in (2 if t.level==1 else 1):
		var branch:int = i if t.level==1 else t.branch
		var path:Dictionary = game.tower_paths(t.type)[branch]
		var x:=start+step*i
		var w:=step-4 if t.level==1 else 2*step-4
		var box_rect:=Rect2(x,652,w,64)
		var available:bool=t.upgrade_cost<=game.scrap
		if t.level<3:
			_key("alternate" if i else "upgrade",box_rect,IRON if available else BASE)
		else:
			_enamel(box_rect,BASE)
		var size:=43 if wide and t.level==1 else 65
		portrait(index,x,683-size/2,size,branch,mini(3,t.level+1))
		var choice:String="[%s]  "%("I" if i else "U")+path.name.to_upper()
		if t.level>1:
			choice=("[U]  " if t.level==2 else "MAX    /    ")+path.cap_name.to_upper()+"    /    "+path.name.to_upper()
		label(x+size,671,choice,17,PAPER,-1,heavy)
		if t.level<3:
			var paint:=GOLD if available else ORANGE
			_cost_mark(x+w-46,665,paint,available)
			label(x+w-34,671,str(t.upgrade_cost),17,paint,-1,heavy)
		var detail:String = path.cap_description if t.level>1 else path.description
		if game.fitting==2 and t.type=="winch" and t.level>1 and t.branch==0:
			detail+="   /   +1.5 s to hook"
		label(x+size,690,detail,fit_size(detail,book,15,w-size-5),PAPER,-1,book)
		label(x+size,708,performance(game.tower_stats(t.type,mini(3,t.level+1),branch)),16,SUB)
	var at:=start+step*2
	_key("sell",Rect2(at,653,84,28),RUST)
	label(at,673,"SELL  +%d"%t.refund,16,CHALK,84)
	_key("close",Rect2(at,686,84,28),IRON)
	label(at,706,"ESC  BACK",16,CHALK,84)

func unclaimed_value() -> int:
	var total:=0
	for w in game.wrecks: total+=w.value
	return total

func vehicle_hint(id:int)->String:
	# Rebuilds exchange a flatbed for a Buggy mid-wave. The dispatch
	# sheet is no longer an upper bound for a live vehicle count.
	var spec:Dictionary=game.convoy.values()[id]
	var wave:Dictionary=game.waves[game.wave-1]
	return "%s    /    %d left    /    %d HP    /    %d water      •      %s"%[vehicle_name(spec),lineup_counts()[spec.type],roundi(spec.hp*wave.scale),spec.damage,behavior(id)]

func equipment_hint()->String:
	if game.fan:
		if game.restriction=="fixed":return "Challenge    /    Fixed fan. Its wind still clears dust and stops bike sprints."
		if app.aiming:return "Click to set the fan    /    Cover the road to clear dust and stop bike sprints. Esc cancels."
		return "G    /    Aim between waves. Wind clears dust and stops bike sprints in the highlighted area."
	if game.restriction=="dry":return "Challenge    /    No sump pump. The Spillway stays available."
	if game.rules.has_method("pump"):
		return "C    /    Dry one numbered bank for 16 s each wave. The Spillway still works there."
	return "C    /    Once per wave, lift one loose wreck for up to %d scrap. Lifting clears the jam."%Game.WRECK_CAP

func hint():
	var key:=hit(app.cursor)
	var msg: String = ""
	var tint:=PAPER
	var wreck:Dictionary = app.wreck_at(app.cursor)
	if key.begins_with("enemy"):
		var id:=int(key.right(1))
		msg=vehicle_hint(id)
	elif key in game.tower_types():
		var t:Dictionary=game.tower_spec(key)
		msg=t.description+"     /     "+performance(game.tower_stats(key,1))
		if t.cost>game.scrap:
			msg+="     /     Need %d more scrap"%(t.cost-game.scrap)
			tint=GOLD
	elif key in ["upgrade","alternate"]:
		var t:Dictionary=game.tower_at(app.selected)
		var branch:int=t.branch if t.level>1 else int(key=="alternate")
		var b:Dictionary=game.tower_stats(t.type,t.level+1,branch)
		if b.has("summary"):
			msg="Level %d    /    %s"%[t.level+1,b.summary]
		else:
			msg="Level %d    /    %d opening hit    /    %.2f shots/s    /    %.1f m"%[t.level+1,b.damage,b.rate,b.range]
		if t.level==1:
			msg+="    •    Level 3    /    "+game.tower_paths(t.type)[branch].cap_name
		if t.upgrade_cost>game.scrap: msg+="     /     Need %d more scrap"%(t.upgrade_cost-game.scrap)
	elif key in ["aim","tool"] or (game.fan and (app.aiming or app.wind.hit(app.cursor))):
		msg=equipment_hint()
		tint=GOLD
	elif key=="sweep":
		msg="V   /   Crew banks a wreck after 3 clear seconds. Click if a Picker or heavy is within 5 m behind."
		if game.map.equipment.has("piled"):
			msg="V   /   Crew waits for 3 clear seconds. Pickers, flatbeds and heavies within 5 m behind stop the clock."
	elif key=="repair":
		msg=repair_hint()
		tint=AQUA if game.can_repair() else GOLD
	elif key=="ledger":
		msg="Open scrap ledger"
	elif key=="speed":
		msg="F    /    Return to normal speed" if app.speed==2 else "F    /    Double speed"
	elif key=="sound":
		msg="M    /    Restore sound" if app.muted else "M    /    Mute sound"
	elif key=="pause":
		msg="P    /    Pause and settings"
	elif key=="help":
		msg="H    /    Quick help    •    L    /    Field guide"
	elif key=="reel":
		msg="R    /    Quick winch    •    1 s for 18 scrap. Click first for full value." if game.fitting==4 else "R    /    Reel in one loose wreck in 2.25 s. Pickers interrupt. Click early to beat a crush."
	elif key=="surge":
		msg="S    /    Surge costs 1 water    /    Push traffic into open road    /    "+surge_state(game.tower_at(app.selected))
		tint=AQUA
	elif key=="priority":
		var t:Dictionary=game.tower_at(app.selected)
		msg=priority_hint(t)+"Then first, last, strongest or weakest by current HP"
	elif key=="launch":
		msg="Space    /    Send wave %02d    •    %s"%[game.wave,game.waves[game.wave-1].name]
		if game.wrecks:
			msg="Starting now discards %d scrap. Click each wreck to recover it first."%unclaimed_value()
			tint=ORANGE
	elif key=="spill":
		msg="B    /    One spill per wave    /    Cut cables, stop rams, slow traffic 70%%    /    %s s on road, %s s on blue grates"%[game.spill_seconds(false),game.spill_seconds(true)]
		if game.water<=game.spill_cost(): msg="Keep the last water in the depot"
		elif not game.charged: msg="Spillway recharges next wave"
		tint=GOLD
	elif key=="sell":
		msg="Recover 65% of the tower and its upgrades, rounded down"
	elif app.lifting:
		msg="Sump pump    /    Choose bank 1, 2 or 3 to dry for 16 s. Spillway stays active." if game.rules.has_method("pump") else "Yard crane    /    Choose a loose wreck to bank    /    Lifting clears the jam"
	elif app.spilling:
		var point:=Map.ground(app.cursor-app.layer.position)
		msg=("Click the road for a free spill" if game.free_spill else "Click the road to release %d water"%game.spill_cost())+"    /    Esc to cancel"
		tint=GOLD
		if app.on_board(app.cursor):
			if game.map.valve(point)>=0:
				msg="Valve    /    %s m for %s s    /    Click to open    •    Esc to cancel"%[game.spill_radius(true),game.spill_seconds(true)]
				tint=ICE
			elif game.map.spill_site(point):
				var tip:="Aim at blue grates for %s m and %s s"%[game.spill_radius(true),game.spill_seconds(true)]
				if game.map.id=="coast":tip="Spills miss the raised bridge deck"
				msg="Road    /    %s m for %s s    /    %s    •    Esc to cancel"%[game.spill_radius(false),game.spill_seconds(false),tip]
			else:
				msg="Choose a point on the road    /    Esc to cancel"
				tint=ORANGE
	elif wreck and not app.dragging:
		msg=wreck_hint(wreck)
		tint=GOLD
	elif app.chosen!="" and app.on_board(app.cursor):
		var point:=Map.ground(app.cursor-app.layer.position)
		if app.chosen=="comb" and game.can_build(point) and game.comb_site(game.rules.snap(game.map,point)).is_empty():
			msg="Road comb    /    Place beside an open stretch of ground-level road"
			tint=ORANGE
		elif game.can_build(point):
			var spec:Dictionary=game.tower_spec(app.chosen)
			msg="Place %s    /    %d scrap    •    Esc to cancel"%[spec.name,spec.cost]
			if app.chosen=="mortar":msg+="    •    Stripes halve blast radius"
			if app.chosen=="standpipe":msg+="    •    S surges for 1 water"
			tint=ICE
		else:
			msg=game.map.reason(game.rules.snap(game.map,point))
			if not msg: msg="Pad occupied" if game.map.equipment.has("piled") else "Too close to another tower"
			tint=ORANGE
	elif game.phase=="build" and game.wrecks:
		msg="Click the wrecks to recover %d scrap before the next wave."%unclaimed_value()
		tint=GOLD
	elif app.duration>0:
		msg=app.notice
		tint=GOLD
	elif game.mode==2 and game.wave==10 and game.charged and app.selected<0:
		msg="Drought    /    Spill on the first boss warning to prevent %d extra plates."%Game.DROUGHT_PLATES
	elif game.phase=="build" and game.wave==1 and game.towers.size()<=1 and app.selected<0:
		msg="Cover both grades.   G aims the fan between waves." if game.fan else "Protect the water depot.   Drag a tower onto open ground to build."
		if game.map.equipment.has("piled"):msg="%d foundations    /    Drag a tower to a numbered pad."%game.map.sites.size()
		if game.challenge:msg="Challenge    /    "+preload("res://src/route.gd").ORDERS[game.map.id]
	if msg:
		var w:=font.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+40
		_space(Vector2(640,720),minf(ui_zoom(),1240./w))
		slab(Rect2(640-w/2,606,w,33),Color("0c1417f7"))
		label(0,629,msg,18,tint,1280)

func frame(x,y,w,h,heading):
	slab(Rect2(x-3,y,w+6,h+6),DARK,9)
	slab(Rect2(x,y,w,h),EDGE,8)
	slab(Rect2(x+2,y+2,w-4,h-4),INK,6)
	_enamel(Rect2(x+8,y+7,w-16,54),IVORY)
	label(x+24,y+45,heading,32,STAMP,-1,heavy)
	box(x+24,y+60,w-48,1,EDGE)

func button(key,x,y,w,msg,primary:=false):
	_key(key,Rect2(x,y,w,40),IRON,primary)
	label(x,y+27,msg,19,DARK if primary else PAPER,w)

const ROAD_NOTES:={
	"deadwater":"A wreck in the crossing slows both passes.",
	"limekiln":"Watch the two grades join above the hairpins.",
	"salt":"Gates close south to north. Freight may wait.",
	"coast":"Bank 2 floods below. Spills miss the bridge deck."
}

func field_notes() -> Array:
	var pads:bool=game.map.equipment.has("piled")
	var binding:="G aims wind to clear dust and stop bike sprints." if game.fan else "U or I picks a branch. R toggles the Tow reel."
	if game.map.equipment.has("tool"):
		var tool:Dictionary=game.map.equipment.tool
		binding="%s    /    %s"%[tool.key,tool.get("guide",tool.label)]
	match game.restriction:
		"manual":binding="Collect %d by hand. Crew and reels are off."%game.map.equipment.quota
		"fixed":binding="The fan stays fixed through all ten waves."
		"dry":binding="No pump. Cover the flooded banks."
	return [
		["PROTECT THE DEPOT","Hold %d waves. Kills, marks and salvage earn scrap."%game.waves.size(),
			"Waves 1–%d pay %d each. Keep water above zero."%[game.waves.size()-1,Game.CLEAR_BONUS],
			ROAD_NOTES[game.map.id]],
		["READ THE QUEUE","Jam +%d%% blast. Heavy splash gets +15%%."%roundi((Game.JAM_MULTIPLIER-1)*100),
			"Amber below HP tracks lost time. At %.0f s, heat"%Game.DELAY_LIMIT,
			"signals slow immunity. Hover to check the limit."],
		["SALVAGE","Wrecks start at %d. Light traffic adds 6 on the"%Game.WRECK_BASE,
			"first two, then 3 up to %d. Heavies crush them."%Game.WRECK_CAP,
			"The next wave or the end of the run clears it."],
		["SPILLWAY    /    B","Click the road once per wave to cut cables",
			"and slow ground traffic 70%% in %s m for %s s."%[game.spill_radius(false),game.spill_seconds(false)],
			"Aim at blue grates for %s m and %s s."%[game.spill_radius(true),game.spill_seconds(true)]],
		["BUILD    /    1–%d"%game.tower_types().size(),
			"Only numbered pads carry towers." if pads else "Machinery blocks direct shots. Stripes mark",
			"Choose a pad near the rail queue." if pads else "half blast radius. T cycles target priority.",
			binding]
	]

func behavior(i:int) -> String:
	var spec:Dictionary=game.convoy.values()[i]
	if spec.type=="boss" and game.mode==2:return "Spill on first warning or face %d extra plates."%Game.DROUGHT_PLATES
	if spec.has("hint"): return spec.hint
	if spec.type=="kite" and game.fan: return "Cuts over the kilns. Flies high from wave %d."%game.map.high_from
	if spec.type=="tipper": return "Dust blocks direct ground shots beyond 3 m."
	if spec.type=="scrapper": return "Hooks in %s s. Break its cable to free the load."%game.hook_seconds
	if spec.type=="bike": return "Passes jams. Faster on shoulders from wave %d."%game.map.shoulder_run
	return BEHAVIOR[vehicle_slot(spec)-5] if vehicle_slot(spec)<12 else ""

func guide_behavior(index:int)->String:
	var spec:Dictionary=game.convoy.values()[index]
	if not app.profile.knows("v:"+spec.get("machine",spec.type)):return ""
	return behavior(index)

func guide():
	frame(175,58,930,603,"QUICK HELP     /     "+game.map.title.to_upper())
	button("catalog",734,71,219,"L    /    FIELD GUIDE")
	button("resume",963,71,118,"ESC   BACK")
	var step:=58 if game.convoy.size()==8 else 66
	for i in game.convoy.size():
		var y:int=124+i*step
		var spec:Dictionary=game.convoy.values()[i]
		if i%2==0: box(196,y,456,step-1,WELL)
		var note:=guide_behavior(i)
		if not note:
			label(270,y+36,"NOT YET SEEN",16,SUB)
			continue
		portrait(vehicle_slot(spec),196,y,step-1)
		var heading:=vehicle_name(spec).to_upper()
		label(270,y+23,heading,19,ICE if spec.type=="kite" else GOLD)
		label(525,y+23,"-%d WATER"%spec.damage,15,SUB,108)
		label(270,y+44,note,17,PAPER,-1,book)
		if spec.type=="boss" and step==66: label(270,y+63,"Wrecks refill 4 one-hit plates. Spillway stops rams.",16,SUB,-1,book)
	var y:=143
	for row in field_notes():
		label(680,y,row[0],19,ORANGE)
		for j in range(1,row.size()):
			y+=21
			label(680,y,row[j],18,PAPER,-1,book)
		y+=29
	box(197,594,880,1,EDGE)
	label(0,614,"Space   Start wave       F   Speed       P   Pause       M   Sound       H   Quick help       F11   Full screen       F3   Performance",17,PAPER,1280)
	label(0,633,"%s     /     Esc   Pause or cancel     /     Right-click or Ctrl + click on Mac to cancel"%("Manual salvage only" if game.restriction=="manual" else "V   Auto-collect safe wrecks"),17,SUB,1280)
	label(0,652,"Pan   /   Arrows, middle drag or two-finger scroll       Zoom   /   + −, wheel or pinch       Home or 0   /   Whole map",17,GOLD,1280)

# The running ledger and the final accounts share one signed breakdown.
func ledger_rows() -> Array:
	var d:Dictionary=game.ledger
	return [["Opening stock",Game.START_SCRAP],["Kill bounties",d.bounty],
		["Tow hook marks",d.tags],["Wreck salvage",d.salvage],["Cleared roads",d.waves],
		["Tower sales",d.sales],["Builds and refits",-d.spent],
		["Depot repairs    /    %d of %d"%[game.repairs,game.repair_limit()],-d.repairs]]

func _accounts(x:int,right:int,start:int,pitch:int,size:int):
	var lines:=ledger_rows()
	for i in lines.size():
		var y:=start+pitch*i
		var amount:int=lines[i][1]
		label(x,y,lines[i][0],size,PAPER,-1,book)
		label(right,y,"%+d"%amount if amount else "0",size,ORANGE if amount<0 else IVORY,94)

static func loss_line(summary:Dictionary) -> String:
	var abandoned:int=summary.lost-summary.crushed-summary.stolen-summary.rebuilt
	return "%d STOLEN     /     %d REBUILT     /     %d CRUSHED     /     %d LEFT BEHIND"%[
		summary.stolen,summary.rebuilt,summary.crushed,abandoned]

func ledger():
	frame(407,76,466,568,"SCRAP LEDGER")
	_accounts(436,750,171,28,20)
	box(436,381,408,1,EDGE)
	label(436,412,"AVAILABLE",23,GOLD)
	nut(755,404,10,GOLD)
	label(750,412,str(game.scrap),23,GOLD,94,heavy)
	slab(Rect2(433,426,414,50),WELL)
	_drop(Vector2(457,452),AQUA)
	var cost:="All repairs used" if game.repairs>=game.repair_limit() else "Next repair    /    %d scrap for 1 water"%game.repair_cost()
	label(481,457,cost,19,AQUA)
	label(432,502,"[J]   Repair before or during waves %d–%d."%[Game.REPAIR_WAVE,game.waves.size()],17,SUB,416,book)
	box(436,518,408,1,EDGE)
	var w:Dictionary=game.pickups
	label(432,543,"WRECKS    /    %d SAVED    /    %d STOLEN    /    %d REBUILT"%[w.saved,w.stolen,w.rebuilt],17,IVORY,416)
	label(432,564,"%d CRUSHED    /    %d LEFT BEHIND"%[w.crushed,w.discarded],17,SUB,416)
	button("resume",436,582,408,"ESC    /    BACK",true)

# Enamel fascia with pressed screws and a folded hazard stripe. The sill is
# shared by the scale selector, pause controls and the end of a shift.
func stamp_width(stamp:String) -> int:
	return maxi(162,ceili(heavy.get_string_size(stamp,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x)+6)

func _fascia(r:Rect2,heading:String,stamp:String,paint:Color=IVORY):
	var x:=r.position.x
	var y:=r.position.y
	var w:=r.size.x
	var h:=r.size.y
	slab(r.grow(5),DARK,13)
	slab(r.grow(2),BRASS,11)
	slab(r,INK,10)
	_enamel(Rect2(x+7,y+7,w-14,67),paint,8)
	var type_color:=CHALK if paint==RUST else STAMP
	label(x+29,y+54,heading,39,type_color,-1,heavy)
	var space:=stamp_width(stamp)
	for i in 5:
		var p:=Vector2(r.end.x-101-space+i*11,y+27)
		draw_line(p,p+Vector2(-12,25),type_color,6,true)
	label(r.end.x-40-space,y+47,stamp,18,type_color,space,heavy)
	for corner in [x+17,r.end.x-18]:
		_stud(corner,y+18)
		_stud(corner,y+59)
		_stud(corner,y+h-17)
	box(x+32,y+h-17,w-64,1,IRON)

func _star(point:Vector2,radius:float,earned:bool):
	var shape:=PackedVector2Array()
	for i in 10:
		var dir:=Vector2.from_angle(-PI/2+i*PI/5)
		shape.append((point+dir*radius*(.49 if i%2 else 1.)).round())
	draw_colored_polygon(shape,GOLD if earned else WELL)
	shape.append(shape[0])
	draw_polyline(shape,IVORY if earned else BRASS,2,true)
	if earned: draw_line(shape[0],point+Vector2(0,2),CHALK,2,true)

func _meter(key:String,y:int,title_text:String):
	var value:int=app.prefs[key]
	label(300,y+27,title_text,21,PAPER,-1,heavy)
	label(437,y+27,"%d%%"%value,22,GOLD,78)
	var track:=Rect2(578,y,340,42)
	var hot:=_register(key,track)
	slab(track,WELL)
	for i in 20:
		var lit:=i*5<value
		var col:=GOLD if lit else IRON
		var h:=22 if i%5==4 else 18
		box(589+i*16,y+21-h/2,12,h,col.lightened(.2) if hot else col)
		if lit: box(589+i*16,y+21-h/2,12,2,CHALK)
	_adjuster(key,y,524,930)

func volume_at(key:String,point:Vector2) -> int:
	var track:Rect2=controls[key]
	var fraction:=clampf((point.x-track.position.x)/track.size.x,0,1)
	# A click lights the selected segment. The left gutter selects zero.
	return 5*clampi(ceili((fraction*340.-10.01)/16.),0,20)

func _adjuster(key:String,y:int,left:int,right:int):
	var bounds:=Vector2i(90,115) if key=="scale" else Vector2i(0,100)
	for up in [false,true]:
		var x:=right if up else left
		var limit:bool=app.prefs[key]==(bounds.y if up else bounds.x)
		_key(key+("_up" if up else "_down"),Rect2(x,y,42,42),BASE if limit else IRON)
		box(x+13,y+18,16,4,EDGE if limit else CHALK)
		if up: box(x+19,y+12,4,16,EDGE if limit else CHALK)

func _switch(key:String,y:int,enabled:bool):
	_key(key,Rect2(783,y,189,42),IRON,enabled)
	label(820,y+28,"ON" if enabled else "OFF",20,STAMP if enabled else CHALK,109,heavy)
	box(796,y+10,21,20,WELL)
	if enabled:
		draw_polyline([Vector2(800,y+20),Vector2(805,y+25),Vector2(814,y+14)],CHALK,3,true)

const PRESETS:=["LOW","MEDIUM","HIGH"]
const DETAIL:=[
	"Native    /    2× MSAA    /    Reduced effects",
	"Native    /    2× MSAA    /    Contact shadows",
	"Native    /    4× MSAA    /    Optional cast shadows"
]

func settings():
	_fascia(Rect2(257,60,766,600),"SETTINGS",game.map.title.to_upper())
	_meter("music",146,"MUSIC")
	_meter("effects",194,"EFFECTS")
	button("sound",300,243,159,"M    /    UNMUTE" if app.muted else "M    /    MUTE ALL")
	label(480,270,"Muted    /    Your levels are saved" if app.muted else "Click a meter or use the step buttons.",18,SUB,-1,book)
	box(300,291,672,1,EDGE)
	label(300,327,"FULL SCREEN",21,PAPER,-1,heavy)
	label(486,326,"F11",18,SUB)
	_switch("fullscreen",299,app.prefs.fullscreen)
	label(300,374,"INTERFACE SCALE",21,PAPER,-1,heavy)
	_adjuster("scale",346,783,930)
	label(825,374,"%d%%"%app.prefs.scale,21,GOLD,105,heavy)
	label(300,421,"COLOR-BLIND MARKERS",21,PAPER,-1,heavy)
	label(530,420,"High-contrast range and health cues",17,SUB,-1,book)
	_switch("colorblind",393,app.prefs.colorblind)
	box(300,444,672,1,EDGE)
	label(300,482,"GRAPHICS",21,PAPER,-1,heavy)
	for i in PRESETS.size():
		button("graphics"+str(i),506+157*i,454,152,PRESETS[i],app.prefs.graphics==i)
	var tier:int=app.quality.tier
	var note:String=DETAIL[tier]
	label(300,521,"RUNNING    /    "+PRESETS[tier],17,AQUA,-1,heavy)
	label(506,521,note,18,IVORY,-1,book)
	label(300,561,"AUTO STEP DOWN",21,PAPER,-1,heavy)
	label(300,582,"Reduces detail if frames stay above 20 ms. Keeps the HUD sharp.",17,SUB,-1,book)
	_switch("auto_graphics",537,app.prefs.auto_graphics)
	box(300,592,672,1,EDGE)
	label(300,627,"Changes save automatically.",18,SUB,-1,book)
	button("resume",783,601,189,"ESC    /    BACK",true)

func _gauge(p:Vector2,amount:int,progress:float):
	# Match the depot's capacity, including the smaller Drought supply.
	var capacity:int=game.starting_water()
	var tick:=PI*1.5/capacity
	var fill:=AQUA if amount>5 else ORANGE
	draw_circle(p,82,DARK,true,-1.,true)
	draw_circle(p,78,EDGE,true,-1.,true)
	draw_circle(p,73,WELL,true,-1.,true)
	draw_circle(p,66,BASE,true,-1.,true)
	for i in capacity:
		var angle:=PI*.75+i*tick
		var paint:=fill if i<amount*progress else EDGE
		draw_arc(p,60,angle+.026,angle+tick-.035,4,paint,7,true)
		if i%5==0:
			var spoke:=Vector2.from_angle(angle)
			draw_line(p+spoke*67,p+spoke*71,CHALK,2,true)
	_drop(p-Vector2(0,32),fill)
	label(p.x-50,p.y+13,"%02d"%amount,42,PAPER,100,heavy)
	label(p.x-40,p.y+37,"WATER",16,SUB,80)
	var needle:=Vector2.from_angle(PI*.75+amount*progress*tick)
	draw_line(p+needle*51,p+needle*72,CHALK,3,true)
	for s in [-1,1]: _stud(p.x+43*s,p.y+45)

func objective_line()->String:
	if game.challenge:
		if game.restriction=="manual":return "CHALLENGE    /    %d OF %d BY HAND"%[game.pickups.saved,game.map.equipment.quota]
		return "CHALLENGE    /    "+survey.ORDERS[game.map.id].to_upper()
	var status:="ON TRACK" if game.challenge_met() else "MISSED"
	if game.map.goal>0:status="%d SAVED"%game.pickups.saved
	elif game.fan and game.wave<game.waves.size()-1:status="PENDING"
	elif game.map.equipment.has("rebuild_limit"):status="%d REBUILT"%game.pickups.rebuilt
	return "WATER GOAL    %d       •       %s    /    %s"%[game.map.star_water,game.map.objective,status]

func pause_panel():
	_fascia(Rect2(286,127,708,466),"PAUSED",game.map.title.to_upper())
	var wave:Dictionary=game.waves[game.wave-1]
	var status:="BUILD" if game.phase=="build" else "%d LEFT"%game.remaining
	label(311,243,"WAVE  %02d     /     %s"%[game.wave,status],18,IVORY,279)
	label(311,276,wave.name.to_upper(),29,CHALK,279,heavy)
	_gauge(Vector2(450,376),game.water,1.)
	nut(382,487,12,GOLD)
	label(405,495,"%d   SCRAP"%game.scrap,22,GOLD)
	box(604,223,1,294,EDGE)
	button("resume",632,226,325,"P    /    RESUME",true)
	button("settings",632,275,325,"SETTINGS")
	button("help",632,324,325,"L    /    FIELD GUIDE")
	if app.quality.tier==2:
		button("shadows",632,373,325,"CAST SHADOWS     /     "+("ON" if app.rigs.sun.shadow_enabled else "OFF"))
	else:
		_enamel(Rect2(632,373,325,40),WELL)
		label(632,400,"CAST SHADOWS     /     HIGH ONLY",18,SUB,325)
	button("restart",632,422,325,"RETRY")
	button("route",632,471,159,"CAMPAIGN")
	button("menu",798,471,159,"MAIN MENU")
	box(323,530,634,1,EDGE)
	var copy:="Continue restores the start of this wave." if game.phase=="wave" else "Continue restores your latest build."
	label(286,550,objective_line(),17,GOLD,708)
	label(286,571,copy,18,SUB,708,book)

func _best_tower(best:Dictionary):
	var hub:=Vector2(536,301)
	# The medal carries the actual chassis and fitted branch of the lead tower.
	draw_circle(hub,66,WELL,true,-1.,true)
	draw_circle(hub,62,IRON,true,-1.,true)
	for i in 24:
		var dir:=Vector2.from_angle(TAU*i/24.)
		draw_line(hub+dir*40,hub+dir*58,EDGE,2,true)
	draw_circle(hub,49,BASE,true,-1.,true)
	if best.is_empty():
		label(421,308,"NO SCORE",21,SUB,230)
		return
	var name:String=game.tower_spec(best.type).name
	if best.level>1:
		var path:Dictionary=game.tower_paths(best.type)[best.branch]
		name+= "    /    "+(path.cap_name if best.level==3 else path.name)
	portrait(tower_slot(CATALOGUE.find(best.type),best.branch),480,245,112,best.branch,best.level)
	label(407,386,name.to_upper(),17,IVORY,258,heavy)
	if (_zone * Rect2(407,203,252,164)).has_point(app.cursor):
		label(409,406,"1 / HP     •     %d / SECOND HELD"%Game.POINTS_PER_SECOND,16,GOLD,254)
		label(409,426,"%d / MARK SCRAP     •     %d / RESCUE"%[Game.POINTS_PER_MARK,Game.POINTS_PER_RESCUE],15,CHALK,254)
		label(409,446,"%d / REELED SCRAP"%Game.POINTS_PER_SCRAP,16,CHALK,254)
	else:
		label(409,406,"%d DAMAGE   /   %d KILLS"%[best.damage,best.kills],16,CHALK,254)
		label(409,426,"%.1f s HELD   /   %d MARK SCRAP"%[best.braking,best.marks],16,CHALK,254)
		label(409,446,"%d RESCUED   /   %d REELED SCRAP"%[best.rescues,best.salvage],16,CHALK,254)

func _earnings():
	_accounts(694,913,250,22,18)
	box(693,419,314,1,EDGE)
	label(694,444,"SCRAP LEFT",19,GOLD)
	label(913,444,str(game.scrap),21,GOLD,94,heavy)

func _rating(won:bool):
	var goals:=["HOLD THE DEPOT","KEEP %d WATER"%game.map.star_water,game.map.objective]
	var earned:=[won,won and game.water>=game.map.star_water,won and game.challenge_met()]
	for i in 3:
		var x:=240+i*269
		var p:=Vector2(x+29,502)
		var tick:=clampf((_summary_time-.13-i*.16)/.34,0.,1.)
		var raised:bool=earned[i] and tick>0
		_enamel(Rect2(x,476,257,56),IRON if raised else BASE)
		_star(p,17+(5.*sin(tick*PI) if raised else 0.),raised)
		label(x+59,509,goals[i],19,GOLD if raised else SUB,-1,heavy)

func wave_stamp(mode:int,wave:int,total:int) -> String:
	return "%s   /   WAVE %02d OF %02d"%[Game.MODES[mode].to_upper(),wave,total]

func outcome():
	var won:bool=app.modal=="won"
	var caption:="DEPOT HELD" if won else "DEPOT DRY"
	var stamp:String=wave_stamp(game.mode,game.wave,game.waves.size())
	if game.challenge:caption="CHALLENGE CLEAR" if won else "CHALLENGE FAILED"
	_fascia(Rect2(205,73,870,574),caption,stamp,IVORY if won else RUST)
	var line:String="%s    /    %d of 3 stars"%[game.map.title,_summary.stars] if won else "0 stars    /    Last through the gate    /    %s"%_summary.last_leak
	if game.challenge:line=game.map.title+"    /    "+survey.CHALLENGES[game.map.id]
	label(238,181,line,20,CHALK)
	if game.challenge:label(713,181,"CHALLENGE WINS    %d"%app.profile.challenge_wins(game.stop),17,SUB,318)
	else:label(713,181,"WINS   %d     /     BEST WATER   %02d"%[app.record.wins,app.record.best_water],17,SUB,318)
	box(240,194,795,1,EDGE)
	box(663,210,1,240,EDGE)
	label(228,223,"DEPOT",18,IVORY,169)
	var medal:Dictionary = _summary.best
	label(408,223,"BEST TOWER" if medal.is_empty() else "BEST TOWER    /    %d PTS"%medal.score,18,IVORY,258)
	label(694,223,"SCRAP LEDGER",18,IVORY)
	_gauge(Vector2(315,309),game.water,smoothstep(0,.7,_summary_time))
	label(228,410,"1 WRECK SAVED" if _summary.saved==1 else "%d WRECKS SAVED"%_summary.saved,17,IVORY,175,heavy)
	label(228,435,"%d LOST"%_summary.lost,17,CHALK,175)
	_best_tower(_summary.best)
	_earnings()
	box(240,458,795,1,EDGE)
	if game.challenge:
		var detail:String=survey.ORDERS[game.map.id]
		if game.restriction=="manual":detail+="    /    %d banked"%game.pickups.saved
		_enamel(Rect2(240,476,795,56),IRON)
		label(240,511,detail,23,GOLD,795,heavy)
	else:_rating(won)
	label(205,559,loss_line(_summary),17,SUB,870)
	button("menu",241,579,219,"MAIN MENU")
	button("restart",474,579,207,"RETRY")
	button("route",695,579,339,"BACK TO THE LINE",true)

func confirm():
	var previous=app.checkpoint_preview()
	_fascia(Rect2(278,206,724,308),"REPLACE CHECKPOINT?",previous.map.title.to_upper())
	var stage:int=clampi(app.save_wave,1,previous.waves.size())
	label(319,333,"WAVE  %02d     /     %s"%[stage,previous.waves[stage-1].name.to_upper()],25,GOLD,-1,heavy)
	label(319,368,"Starting over replaces this run with a fresh build on wave 1.",21,CHALK,-1,book)
	label(319,396,"Your best results stay on file.",20,SUB,-1,book)
	button("resume",319,433,315,"KEEP CURRENT RUN",true)
	_key("replace",Rect2(646,433,315,40),RUST)
	label(646,460,"START OVER",19,PAPER,315)
