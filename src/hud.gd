extends Node2D
const Map = preload("res://src/map.gd")
const Game = preload("res://src/game.gd")
const font = preload("res://art/fonts/barlow-condensed.ttf")
const heavy = preload("res://art/fonts/barlow-900.ttf")
const book = preload("res://art/fonts/barlow-500.ttf")
const INK = Color("2b1e20")
const DARK = Color("16151d")
const METAL = Color("543736")
const EDGE = Color("916047")
const SCRAP_POSITION := Vector2(178,21)
const PAPER = Color("fff0ca")
const SUB = Color("d6bda5")
const GOLD = Color("ffc350")
const ORANGE = Color("ff8337")
const ICE = Color("90d3cf")
const TYPES = ["repeater","arc","mortar","winch","flare"]
const TIPS = ["Rapid","Slow","Blast","Mark","Heat"]
@onready var app = get_parent()
var controls := {}
var game

var drawn_modal := ""
var drawn_selection := -1

func hit(p:Vector2) -> String:
	# A second input can arrive before the next redraw.
	if drawn_modal!=app.modal or drawn_selection!=app.selected: return ""
	for key in controls:
		if controls[key].has_point(p): return key
	return ""

func box(x,y,w,h,color):
	draw_rect(Rect2(x,y,w,h),color)

func label(x,y,s,size,color=PAPER,width=-1,f=font):
	draw_string(f,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_CENTER if width>0 else HORIZONTAL_ALIGNMENT_LEFT,width,size,color)

func slab(rect:Rect2,color:Color,r:int=5):
	var p := rect.position
	var s := rect.size
	var a := Vector2(r,0)
	var b := Vector2(0,r)
	var w := Vector2(s.x,0)
	var h := Vector2(0,s.y)
	draw_colored_polygon([p+a,p+w-a,p+w+b,p+s-b,p+s-a,p+h+a,p+h-b,p+b],color)

func plate(key:String,r:Rect2,face:Color=METAL,edge:Color=EDGE):
	controls[key] = r
	var hot:bool = r.has_point(app.cursor)
	slab(r.grow(1),DARK)
	slab(r,PAPER if hot else edge)
	slab(r.grow(-2),face.lightened(.12) if hot else face,4)
	box(r.position.x+6,r.end.y-4,r.size.x-12,2,Color("100e193b"))

func nut(x,y,r,c):
	var p := Vector2(x,y)
	var poly := PackedVector2Array()
	for j in 6:
		poly.append((p+Vector2.from_angle(PI*j/3.0)*r).round())
	draw_colored_polygon(poly,c)
	draw_circle(p,r*.45,INK)

func logo():
	# A wheel with a bone-white mask and swept-back vanes.
	for i in 3:
		for s in [-1,1]:
			var p := Vector2(46+s*13,14+i*7)
			var d := Vector2(s*(24-i*5),0)
			draw_colored_polygon([p,p+d,p+d+Vector2(-5*s,5),p+Vector2(0,5)],ORANGE)
	draw_circle(Vector2(46,24),18,DARK)
	draw_arc(Vector2(46,24),16,0,TAU,24,ORANGE,2)
	slab(Rect2(36,13,20,17),PAPER,5)
	box(40,27,12,8,PAPER)
	for x in [43,48]: box(x,31,1,5,INK)
	draw_colored_polygon([Vector2(38,20),Vector2(45,22),Vector2(44,26),Vector2(39,25)],DARK)
	draw_colored_polygon([Vector2(54,20),Vector2(47,22),Vector2(48,26),Vector2(53,25)],DARK)
	box(45,26,2,3,DARK)

# Listed in convoy order so the counts, portraits and guide share a key.
const NAMES = ["Runner","Buggy","Bowser","Picker","Glider","Auger","Toll collector"]
const BEHAVIOR = [
	"Passes on the shoulder. Faster from wave six.",
	"Gets trapped in queues. Vulnerable to blasts.",
	"Leaves a wreck. Shoves traffic and crushes scrap.",
	"Hooks for %.0f s. Destroy it to recover its tow."%Game.HOOK_SECONDS,
	"Cuts corners. Follows the ridge from wave eight.",
	"Burrows at yellow stripes. Blasts reach it there.",
	"Jam or wreck ahead? %.0f s warning, then a 3 s ram."%Game.WARNING_SECONDS
]

# Read the values from the same snapshots used in simulation.
func _draw():
	game = app.game
	controls.clear()
	drawn_modal = app.modal
	drawn_selection = app.selected
	if app.modal=="menu":
		title()
	elif app.modal!="":
		box(0,0,1280,720,Color("160f20af"))
		match app.modal:
			"help": guide()
			"ledger": ledger()
			_: pause_panel()
	else:
		top_bar()
		dock()
		hint()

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
	label(166,138,"D E A D W A T E R     P A S S",19,PAPER)
	for y in [10,5,0]:
		draw_set_transform_matrix(Transform2D(Vector2.RIGHT,Vector2(-.145,1),Vector2(64,284+y)))
		label(0,0,"DUSTLINE",153,[PAPER,Color("bb4726"),DARK][y/5],-1,heavy)
	draw_set_transform(Vector2.ZERO)
	box(66,305,458,4,ORANGE)
	for i in 7:
		var p := Vector2(534+12*i,305)
		draw_line(p,p+Vector2(-5,4),ORANGE,5)
	for i in 3:
		var key:String = ["play","help","quit"][i]
		var y := 372+i*66
		var hot:bool = Rect2(66,y,281,54).has_point(app.cursor)
		plate(key,Rect2(66,y,281,54),GOLD if i==0 else Color("251f29f0"),PAPER if i==0 else EDGE)
		label(86,y+36,["DEFEND THE PASS","FIELD GUIDE","QUIT"][i],26,DARK if i==0 else PAPER,-1,heavy)
		if i==0 or hot:
			var p := Vector2(316+(4 if hot else 0),y+27)
			draw_colored_polygon([p+Vector2(-4,-10),p+Vector2(8,0),p+Vector2(-4,10)],DARK if i==0 else GOLD)
	plate("sound",Rect2(66,634,109,35),INK,EDGE)
	label(66,657,"SOUND   "+("OFF" if app.muted else "ON"),16,PAPER,109)
	label(185,657,"/    V0.4",16,SUB)

func portrait(index:int,x,y,size,branch:=-1,level:=2):
	var source := Rect2(index*100,0,100,100) if branch<0 else Rect2((index*2+branch)*120,100+(level-2)*116,120,116)
	draw_texture_rect_region(app.rigs.portraits.get_texture(),Rect2(x,y,size,size),source)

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

const STAMP = Color("332022")
const BASE = Color("302124")
const IRON = Color("4f3530")
const BRASS = Color("c08955")
const IVORY = Color("f0c987")
const CHALK = Color("fff0ca")
const WELL = Color("22181a")
const RUST = Color("98402c")
const AQUA = Color("83d7d4")
const PAINT = [Color("f1492d"),Color("55ddd2"),Color("f4e1b5"),Color("ffb726"),Color("b48bff")]

func _stud(x,y):
	box(x-2,y-2,5,6,Color("130e11"))
	box(x-1,y-2,3,5,BRASS)
	box(x-2,y-1,5,3,BRASS)
	box(x-1,y-1,2,1,CHALK)
	draw_line(Vector2(x-1,y+1),Vector2(x+2,y-1),BASE,1)

func _wear(r:Rect2):
	# Nicks on the rolled edges and short bare-metal streaks in the paint.
	var x:=r.position.x
	var y:=r.position.y
	var w:=r.size.x
	var h:=r.size.y
	var grit:=Color("2b10144c")
	var bright:=Color("fff4bc4c")
	for i in 7:
		var d:=fmod(i*19.0+x*1.7+y*.63,w-21)
		var left:=int(x+6+d)
		var width:=2+i%4
		box(left,y+(i%3),width,1,grit)
		box(left-1,y+h-4+i%3,width+1,1,bright)
		if i%2==0:
			box(left+3,y+h-3,i+1,1,grit)
			box(left+1,y+2,i+2,1,bright)
	for i in 3:
		var p := Vector2(x+9+fmod(i*26.+y*.77+x*.69,w-28),y+5+fmod(6+i*7.55+x*1.8,h-12)).round()
		draw_line(p,p+Vector2(5-i,-2),Color("1d131820"),1)
		box(p.x-2,p.y+1,1,1,grit)

func _enamel(r:Rect2,paint:Color,notch:int=5):
	slab(Rect2(r.position+Vector2(0,3),r.size),DARK,notch)
	slab(r,paint.darkened(.49),notch)
	slab(Rect2(r.position,r.size-Vector2(0,2)),paint.lightened(.41),notch)
	slab(Rect2(r.position+Vector2(1,1),r.size-Vector2(2,3)),paint,notch-1)
	box(r.position.x+notch,r.end.y-5,r.size.x-2*notch,2,Color("4e151817"))
	_wear(r)

func _key(id:String,r:Rect2,paint:Color,active:=false):
	controls[id]=r
	var hot:=r.has_point(app.cursor)
	if active:
		_enamel(r,GOLD.lightened(.15) if hot else GOLD)
	else:
		_enamel(r,paint.lightened(.13) if hot else paint)

func _triangle(center:Vector2,size:int,c:Color):
	draw_colored_polygon([center+Vector2(-size*.56,-size),center+Vector2(size*.87,0),center+Vector2(-size*.56,size)],c)

func _drop(center:Vector2,paint:Color):
	draw_circle(center+Vector2(0,2),9,paint)
	draw_colored_polygon([center+Vector2(0,-14),center+Vector2(8,-1),center+Vector2(-8,-1)],paint)
	draw_line(center+Vector2(-5,1),center+Vector2(-3,6),CHALK,2)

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
					draw_line(p+Vector2(3,-4*d),p+Vector2(11,4*d),ORANGE,2)
			else:
				for radius in [6,11]:
					draw_arc(p,radius,-.8,.8,7,paint,2)
		"help":
			# Open field guide, a center fold and ruled pages.
			for d in [-1,1]:
				draw_colored_polygon([p+Vector2(d,-6),p+Vector2(d*6,-8),p+Vector2(d*12,-8),
					p+Vector2(d*12,6),p+Vector2(d*6,6),p+Vector2(d,8)],paint)
				for i in [-3,1]:
					draw_line(p+Vector2(d*4,i),p+Vector2(d*10,i-1),IRON,1)
		"pause":
			for x in [-7,2]: box(p.x+x,p.y-8,5,16,paint)

func _counter(x:int,caption:String,value:int,tint:Color):
	box(x,7,63,28,WELL)
	box(x+1,34,61,1,Color("906251"))
	box(x+1,8,61,11,Color("8e653223"))
	label(x,29,"%02d"%value,24,tint,62,heavy)
	label(x-52,27,caption,16,IVORY)

# Keep the same portrait slots when a type runs out. Units already on the
# road and entries waiting at the gate both count toward the live total.
func lineup_counts() -> Dictionary:
	var counts:={}
	var pending:String=Game.WAVES[game.wave-1].formation.substr(game._cursor)
	for key in Game.CONVOY:
		counts[Game.CONVOY[key].type]=pending.count(key)
	for unit in game.enemies:
		counts[unit.type]+=1
	return counts

func top_bar():
	# Three separate pieces of hardware, screwed into the upper sill.
	if _run_id!=game.get_instance_id(): snap_counters()
	_enamel(Rect2(-5,-7,333,52),IRON,8)
	_stud(8,8)
	_stud(317,8)
	_stud(317,34)
	_drop(Vector2(26,21),AQUA)
	_counter(94,"WATER",_display.x,AQUA if _display.x>5 else ORANGE)
	for j in 20:
		box(42+j*5,36,4,2,AQUA if j<game.water else WELL)
	controls.ledger=Rect2(163,0,146,42)
	if controls.ledger.has_point(app.cursor):
		slab(controls.ledger,Color("ffd07c29"))
	nut(SCRAP_POSITION.x,SCRAP_POSITION.y,12,GOLD)
	_counter(246,"SCRAP",_display.y,GOLD)
	var wave:Dictionary=Game.WAVES[game.wave-1]
	var lineup:=[]
	var remaining:=lineup_counts()
	for i in Game.CONVOY.size():
		var code:String=Game.CONVOY.keys()[i]
		if code in wave.formation:
			lineup.append([i,remaining[Game.CONVOY[code].type]])
	# Roll out just enough sheet metal for the vehicles in this wave.
	var left:=335+(Game.CONVOY.size()-lineup.size())*36
	var width:=202+lineup.size()*72
	_enamel(Rect2(left,-7,width,52),BASE,8)
	slab(Rect2(left+3,-4,169,46),Color("b95632"))
	_wear(Rect2(left+4,-2,164,43))
	box(left+17,6,4,27,IVORY)
	label(left+30,18,"WAVE  %02d / %02d"%[game.wave,Game.WAVES.size()],15,CHALK,-1,heavy)
	label(left+30,36,wave.name.to_upper(),17,CHALK,-1,heavy)
	for j in Game.WAVES.size():
		box(left+116+j*5,9,3,7,GOLD if j<game.wave else STAMP)
	var x:=left+187
	for entry in lineup:
		var id:String="enemy"+str(entry[0])
		controls[id]=Rect2(x,0,72,43)
		if controls[id].has_point(app.cursor): box(x,0,72,42,IRON)
		portrait(entry[0]+5,x,-2,46)
		if entry[1]==0: box(x,0,46,42,Color(BASE,.66))
		label(x+46,29,str(entry[1]),19,CHALK if entry[1] else BRASS,-1,heavy)
		x+=72
	_stud(left+180,21)
	_stud(left+width-10,21)
	_enamel(Rect2(1047,-7,240,52),BASE,8)
	_control_glyph("speed",Rect2(1052,4,65,35))
	_control_glyph("sound",Rect2(1121,4,48,35))
	_control_glyph("help",Rect2(1173,4,48,35))
	_control_glyph("pause",Rect2(1225,4,48,35))

func _valve(x:int,y:int,available:bool):
	var p:=Vector2(x,y)
	var color:=Color("fc6137") if available else Color("976152")
	draw_circle(p,18,WELL)
	draw_arc(p,14,0,TAU,20,color,4)
	for i in 5: draw_line(p,p+Vector2.from_angle(i*TAU/5-.35)*14,color,3)
	nut(x,y,6,IVORY)

func _build_card(i:int):
	var key:String=TYPES[i]
	var t:Dictionary=Game.TYPES[key]
	var active:bool=app.chosen==key
	var available:bool=t.cost<=game.scrap
	var x:=8+i*184
	var y:=655
	var r:=Rect2(x,y,181,58)
	_key(key,r,IVORY if available else Color("bd926c"),active)
	var c:Color=PAINT[i]
	# Dark mounting recess with a chassis-specific paint stripe and key tab.
	draw_colored_polygon([Vector2(x+1,y+6),Vector2(x+6,y+1),Vector2(x+63,y+1),
		Vector2(x+50,y+55),Vector2(x+5,y+55),Vector2(x+1,y+51)],BASE)
	draw_line(Vector2(x+62,y+2),Vector2(x+50,y+55),c,3)
	portrait(i,x-3,y-6,64)
	box(x+2,y+38,15,17,c)
	label(x+2,y+52,str(i+1),15,STAMP if i!=0 else CHALK,15,heavy)
	label(x+67,y+23,t.name.to_upper(),18,STAMP,-1,heavy)
	var paint:=STAMP if available else Color("762216")
	nut(x+69,y+39,7,paint)
	draw_circle(Vector2(x+69,y+39),3,IVORY)
	label(x+80,y+46,str(t.cost),19,paint,-1,heavy)
	label(x+117,y+45,TIPS[i],16,STAMP,-1,font)
	if active:
		box(x+6,y-3,169,3,GOLD)
	_stud(x+170,y+43)

func dock():
	var selected:Dictionary=game.tower_at(app.selected)
	_enamel(Rect2(2,650,927,69),BASE,7)
	if selected:
		workshop(selected)
	else:
		for i in TYPES.size(): _build_card(i)
	var available:=can_spill()
	_key("spill",Rect2(936,651,152,65),IRON,app.spilling)
	_valve(962,682,available)
	label(983,678,"SPILLWAY",19,STAMP if app.spilling else CHALK,95,heavy)
	label(983,698,spill_status(),15,STAMP if app.spilling else (GOLD if available else IVORY),95,font)
	if game.phase=="build":
		_key("launch",Rect2(1095,651,180,65),GOLD)
		for j in 2:
			var p:=Vector2(1114+j*10,683)
			draw_polyline([p+Vector2(0,-10),p+Vector2(8,0),p+Vector2(0,10)],STAMP,4)
		label(1135,681,"START WAVE",22,STAMP,133,heavy)
		label(1135,700,"SPACE",15,STAMP,133)
	else:
		_enamel(Rect2(1095,651,180,65),IRON)
		var count:int=Game.WAVES[game.wave-1].formation.replace(" ","").length()
		slab(Rect2(1104,660,162,33),WELL)
		label(1109,684,"%02d / %02d"%[game.remaining,count],22,CHALK,80,heavy)
		label(1190,682,"REMAIN",15,IVORY,69)
		for i in 20:
			box(1106+i*8,699,6,6,GOLD if i*count<game.remaining*20 else WELL)

func can_spill() -> bool:
	return game.phase=="wave" and game.charged and game.water>1

func spill_status() -> String:
	if game.water<=1: return "LAST WATER"
	if game.phase!="wave": return "IN WAVE"
	if not game.charged: return "SPENT"
	return "AIM AT ROAD" if app.spilling else "B    /    1 WATER"

func priority_hint(t:Dictionary) -> String:
	match t.type:
		"winch":
			if t.level==3 and t.branch==1: return "Active Pickers, then new marks    /    "
			return "New marks first    /    "
		"repeater":
			if t.branch==1: return "Gliders first    /    "
		"flare": return "Changing priority breaks the lock    /    "
	return "Targets in range    /    "

func wreck_hint(wreck:Dictionary) -> String:
	if wreck.get("hooked",false):
		return "In tow    /    Destroy the Picker or cut its line with the Spillway to recover %d scrap"%wreck.value
	if wreck.get("owner",-1)>=0:
		return "Picker attaching    /    Click now for %d scrap or break the hook with the Spillway"%wreck.value
	return "Salvage %d scrap    /    Light ground vehicles add %d per pass    /    Heavy vehicles crush wrecks"%[wreck.value,Game.WRECK_STEP]

func performance(stats:Dictionary) -> String:
	var floor_damage:int=stats.get("min_damage",stats.damage)
	var damage:=str(floor_damage)
	if stats.max_damage>floor_damage: damage+="-"+str(stats.max_damage)
	return "%s hit     %.2f/s     %.1f m" % [damage,stats.rate,stats.range]

func workshop(t:Dictionary):
	var index:=TYPES.find(t.type)
	portrait(index,3,650,67,t.branch,t.level)
	label(74,669,Game.TYPES[t.type].name.to_upper()+"    /    L%d"%t.level,18,CHALK,-1,heavy)
	label(74,686,performance(t),16,IVORY,-1,book)
	_key("priority",Rect2(73,690,180,25),GOLD)
	label(73,708,"[T]   TARGET    "+t.priority.to_upper(),16,STAMP,180)
	for i in (2 if t.level==1 else 1):
		var branch:int = i if t.level==1 else t.branch
		var path:Dictionary = Game.BRANCHES[t.type][branch]
		var x:=263+288*i
		var w:=284 if t.level==1 else 572
		var box_rect:=Rect2(x,652,w,64)
		var available:bool=t.upgrade_cost<=game.scrap
		if t.level<3:
			_key("alternate" if i else "upgrade",box_rect,IVORY if available else Color("bd926c"))
		else:
			_enamel(box_rect,Color("d9b67e"))
		portrait(index,x-1,651,65,branch,mini(3,t.level+1))
		var choice:String="[%s]  "%("I" if i else "U")+path.name.to_upper()
		if t.level>1:
			choice=("[U]  " if t.level==2 else "MAX    /    ")+path.cap_name.to_upper()+"    /    "+path.name.to_upper()
		label(x+65,671,choice,17,STAMP,-1,heavy)
		if t.level<3:
			var paint:=STAMP if available else Color("762216")
			nut(x+w-46,665,7,paint)
			draw_circle(Vector2(x+w-46,665),3,IVORY)
			label(x+w-34,671,str(t.upgrade_cost),17,paint,-1,heavy)
		var detail:String = path.cap_description if t.level>1 else path.description
		label(x+65,690,detail,15,STAMP,-1,book)
		label(x+65,708,performance(Game.stats(t.type,mini(3,t.level+1),branch)),16,STAMP)
	_key("sell",Rect2(840,653,84,28),RUST)
	label(840,673,"SELL  +%d"%t.refund,16,CHALK,84)
	_key("close",Rect2(840,686,84,28),IRON)
	label(840,706,"BACK",16,CHALK,84)

func hint():
	var key:=hit(app.cursor)
	var msg: String = ""
	var tint:=PAPER
	var wreck:Dictionary = app.wreck_at(app.cursor)
	if key.begins_with("enemy"):
		var id:=int(key.right(1))
		var spec:Dictionary=Game.CONVOY.values()[id]
		var wave:Dictionary=Game.WAVES[game.wave-1]
		msg="%s    /    %d of %d left    /    %d HP    /    %d water      •      %s"%[NAMES[id],lineup_counts()[spec.type],wave.formation.count(Game.CONVOY.keys()[id]),roundi(spec.hp*wave.scale),spec.damage,BEHAVIOR[id]]
	elif key in TYPES:
		var t:Dictionary=Game.TYPES[key]
		msg=t.description+"     /     "+performance(Game.stats(key,1))
		if t.cost>game.scrap:
			msg+="     /     Need %d more scrap"%(t.cost-game.scrap)
			tint=GOLD
	elif key in ["upgrade","alternate"]:
		var t:Dictionary=game.tower_at(app.selected)
		var branch:int=t.branch if t.level>1 else int(key=="alternate")
		var b:Dictionary=Game.stats(t.type,t.level+1,branch)
		msg="Level %d    /    %d opening hit    /    %.2f shots/s    /    %.1f m"%[t.level+1,b.damage,b.rate,b.range]
		if t.level==1:
			msg+="    •    Level 3    /    "+Game.BRANCHES[t.type][branch].cap_name
		if t.upgrade_cost>game.scrap: msg+="     /     Need %d more scrap"%(t.upgrade_cost-game.scrap)
	elif key=="ledger":
		msg="Open scrap ledger"
	elif key=="speed":
		msg="F    /    Return to normal speed" if app.speed==2 else "F    /    Double speed"
	elif key=="sound":
		msg="M    /    Restore sound" if app.muted else "M    /    Mute sound"
	elif key=="pause":
		msg="P    /    Pause and settings"
	elif key=="help":
		msg="H    /    Field guide"
	elif key=="priority":
		var t:Dictionary=game.tower_at(app.selected)
		msg=priority_hint(t)+"Then first, last, strongest or weakest by current HP"
	elif key=="launch":
		msg="Unclaimed wrecks will be lost" if game.wrecks else "Space    /    Send wave %02d    •    %s"%[game.wave,Game.WAVES[game.wave-1].name]
	elif key=="spill":
		msg="Spend 1 water once per wave    /    Cut cables, stop rams and slow ground traffic 70%% within %.0f m for %.0f s"%[Game.SPILL_RADIUS,Game.SPILL_SECONDS]
		if game.water<=1: msg="Keep the last water in the depot"
		elif not game.charged: msg="Spillway recharges next wave"
		tint=GOLD
	elif key=="sell":
		msg="Recover 65% of the tower and its upgrades, rounded down"
	elif app.spilling:
		msg="Click the road to release 1 water    /    Esc to cancel"
		tint=GOLD
		if app.on_board(app.cursor) and not Map.spill_site(Map.ground(app.cursor-app.layer.position)):
			msg="Choose a point on the road    /    Esc to cancel"
			tint=ORANGE
	elif wreck and not app.dragging:
		msg=wreck_hint(wreck)
		tint=GOLD
	elif app.chosen!="" and app.on_board(app.cursor):
		var point:=Map.ground(app.cursor-app.layer.position)
		if game.can_build(point):
			msg="Place %s    /    %d scrap    •    Esc to cancel"%[Game.TYPES[app.chosen].name,Game.TYPES[app.chosen].cost]
			tint=ICE
		else:
			msg=Map.reason(point)
			if not msg: msg="Too close to another tower"
			tint=ORANGE
	elif app.duration>0:
		msg=app.notice
		tint=GOLD
	elif game.phase=="build" and game.wave==1 and game.towers.size()<=1 and app.selected<0:
		msg="Protect the water depot.   Drag a tower onto open ground to build."
	if msg:
		var w:=font.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+40
		slab(Rect2(640-w/2,606,w,33),Color("1b1821f2"))
		label(0,629,msg,18,tint,1280)
	if app.wave_intro>0 and game.phase=="wave":
		var slide:=sin(PI*.5*clampf(minf(app.wave_intro,1.55-app.wave_intro)/.24,0,1))
		var y:float=-6+slide*68
		if y<=45:return
		var wave:Dictionary = Game.WAVES[game.wave-1]
		var caption:="WAVE  %02d    /    %s    /    %d VEHICLES"%[game.wave,wave.name.to_upper(),wave.formation.replace(" ","").length()]
		var width:=font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x+52
		slab(Rect2(640-width/2,y,width,36),INK)
		for side in [-1,1]:
			box(638+side*(width/2-7),y+8,4,20,ORANGE)
		label(0,y+25,caption,20,GOLD,1280)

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

func field_notes() -> Array:
	return [
		["PROTECT THE DEPOT","Hold %d waves. At zero water the depot falls."%Game.WAVES.size(),
			"Kills, marks and wrecks earn scrap. Each clear","before the final convoy pays %d more."%Game.CLEAR_BONUS],
		["READ THE QUEUE","Jams add %d%% blast damage. Heavy vehicles"%roundi((Game.JAM_MULTIPLIER-1)*100),
			"shunt traffic. After %.0f s of delay, vehicles resist slows."%Game.DELAY_LIMIT],
		["SALVAGE","Wrecks start at %d. Light ground traffic adds %d"%[Game.WRECK_BASE,Game.WRECK_STEP],
			"per pass, up to %d. Click before a heavy crushes"%Game.WRECK_CAP,
			"it or the next wave clears the road."],
		["SPILLWAY    /    B","Spend 1 water once per wave. Click the road",
			"to cut tow lines and slow ground traffic 70%","within %.0f m for %.0f s. Keep your last water."%[Game.SPILL_RADIUS,Game.SPILL_SECONDS]],
		["BUILD    /    1–5","Click a tower. T cycles targets. U or I selects",
			"a branch. U again adds the final fitting."]
	]

func guide():
	frame(175,36,930,648,"FIELD GUIDE     /     DEADWATER PASS")
	button("resume",963,49,118,"BACK")
	for i in NAMES.size():
		var y:=107+i*72
		var spec:Dictionary=Game.CONVOY.values()[i]
		if i%2==0: box(196,y,456,69,WELL)
		portrait(5+i,196,y,69)
		var heading:String=NAMES[i].to_upper()
		label(270,y+23,heading,19,ICE if spec.type=="kite" else GOLD)
		label(525,y+23,"-%d WATER"%spec.damage,15,SUB,108)
		label(270,y+44,BEHAVIOR[i],17,PAPER,-1,book)
		if spec.type=="boss": label(270,y+63,"Wrecks refill 4 one-hit plates. Spillway stops rams.",16,SUB,-1,book)
	var y:=127
	for row in field_notes():
		label(680,y,row[0],19,ORANGE)
		for j in range(1,row.size()):
			y+=22
			label(680,y,row[j],18,PAPER,-1,book)
		y+=39
	box(197,619,880,1,EDGE)
	label(0,644,"Space   Start wave       F   Speed       P   Pause       M   Sound       H   Guide       F11   Full screen",17,PAPER,1280)
	label(0,666,"Esc   Cancel or pause       /       Right-click or Ctrl + click on Mac to cancel",17,SUB,1280)

func ledger():
	frame(435,125,410,470,"SCRAP LEDGER")
	var d:Dictionary=game.ledger
	var lines:=[["Opening stock",Game.START_SCRAP],["Kill bounties",d.bounty],["Tow hook marks",d.tags],["Wreck salvage",d.salvage],["Cleared roads",d.waves],["Sold towers",d.sales],["Built and upgraded",-d.spent]]
	for i in lines.size():
		label(462,219+i*35,lines[i][0],20,PAPER,-1,book)
		label(720,219+i*35,"%+d"%lines[i][1],20,ORANGE if i==6 else SUB,93)
	box(462,450,350,1,EDGE)
	label(462,487,"AVAILABLE",23,GOLD)
	label(720,487,str(game.scrap),23,GOLD,93)
	button("resume",462,526,356,"BACK",true)

func pause_panel():
	var paused:bool=app.modal=="pause"
	var y:=141 if paused else 203
	frame(455,y,370,434 if paused else 310,{"pause":"PAUSED","won":"DEPOT HELD","lost":"DEPOT DRY"}[app.modal])
	label(455,y+91,"WAVE %02d     /     %d WATER     /     %d SCRAP"%[game.wave,game.water,game.scrap],19,SUB,370)
	var at:=y+113
	if paused:
		button("resume",478,at,324,"RESUME",true)
		button("shadows",478,at+49,324,"SHADOWS    /    "+("ON" if app.rigs.sun.shadow_enabled else "OFF"))
		button("fullscreen",478,at+98,324,"TOGGLE FULL SCREEN")
		button("sound",478,at+147,324,"SOUND    /    "+("OFF" if app.muted else "ON"))
		at+=196
	else:
		label(455,at+23,"%d SALVAGED     /     %d FROM MARKS"%[game.ledger.salvage,game.ledger.tags],18,GOLD,370)
		at+=51
	button("restart",478,at,324,"RESTART PASS",not paused)
	button("menu",478,at+49,324,"MAIN MENU")
