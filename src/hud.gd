extends Node2D
const Map = preload("res://src/map.gd")
const Game = preload("res://src/game.gd")
const font = preload("res://art/fonts/barlow-condensed.ttf")
const stencil = preload("res://art/fonts/black-ops-one.ttf")
const INK = Color("211c26")
const DARK = Color("16151d")
const METAL = Color("3b3540")
const EDGE = Color("766058")
const PAPER = Color("fff0ca")
const SUB = Color("d6bda5")
const GOLD = Color("ffc350")
const ORANGE = Color("ff8337")
const ICE = Color("60e1e6")
const TYPES = ["repeater","arc","mortar","winch","flare"]
const TIPS = ["Rapid fire","Slows targets","Area damage","Mark for scrap","Focus beam"]
@onready var app = get_parent()
var controls := {}
var game

func hit(p:Vector2) -> String:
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
	var hot:bool = r.has_point(app.cursor) and app.modal.is_empty()
	slab(r.grow(1),DARK)
	slab(r,PAPER if hot else edge)
	slab(r.grow(-2),face.lightened(.12) if hot else face,4)
	box(r.position.x+6,r.end.y-4,r.size.x-12,2,Color("100e193b"))

func bolt(p:Vector2,c:Color):
	draw_colored_polygon([p+Vector2(-2,-14),p+Vector2(10,-14),p+Vector2(3,-3),
		p+Vector2(10,-3),p+Vector2(-6,15),p+Vector2(-2,3),p+Vector2(-9,3)],c)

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
	label(89,32,"DUSTLINE",29,PAPER,-1,stencil)
	for i in 4:
		var p := Vector2(260+i*9,11)
		draw_line(p,p+Vector2(-10,26),Color("6d4840"),4)

func top_bar():
	box(0,0,1280,65,Color("2c182b70"))
	box(0,0,1280,62,DARK)
	box(0,0,1280,58,INK)
	box(0,57,1280,2,EDGE)
	box(0,59,283,3,ORANGE)
	draw_set_transform(Vector2(3,5))
	logo()
	draw_set_transform(Vector2.ZERO)
	for x in [432,590,741]:
		box(x,12,1,34,EDGE)
	box(310,15,3,30,ORANGE)
	for i in 4:
		for j in 3:
			box(312+i*6,15+j*6,6,6,PAPER if (i+j)%2==0 else Color("a25237"))
	label(348,24,"WAVE",15,SUB)
	label(347,47,"%02d / %d"%[game.wave,Game.WAVES.size()],25)
	var p := Vector2(468,30)
	draw_circle(p+Vector2(0,3),12,ICE)
	draw_colored_polygon([p+Vector2(0,-18),p+Vector2(11,0),p+Vector2(-11,0)],ICE)
	draw_line(p+Vector2(-8,2),p+Vector2(-5,8),PAPER,2)
	label(497,24,"WATER",15,SUB)
	label(496,47,"%02d / 20"%game.water,25,ICE if game.water>5 else ORANGE)
	nut(627,30,16,GOLD)
	label(657,24,"SCRAP",15,SUB)
	label(656,47,str(game.scrap),25,GOLD)
	var tint := ICE if game.lane else ORANGE
	plate("switch",Rect2(760,6,230,47),Color("273d44") if game.lane else Color("503331"),tint.darkened(.28))
	var d := 1 if game.lane else -1
	draw_polyline([Vector2(777,29),Vector2(788,29),Vector2(798,29+10*d)],tint,3)
	draw_polyline([Vector2(787,29+10*d),Vector2(798,29+10*d),Vector2(798,29)],tint,3)
	label(810,27,"FLOODWAY" if game.lane else "FURNACE",18,tint)
	label(810,44,"25% slower" if game.lane else "+4 scrap / kill",15,PAPER)
	box(898,13,1,33,EDGE)
	label(900,35,"SWITCH  R" if game.switch_cd==0 else "%.1f s"%game.switch_cd,16,PAPER,87)
	for i in 5:
		plate(["speed","sound","help","fullscreen","pause"][i],Rect2(1007+53*i,9,46,41),METAL,Color("55494b"))
	label(1007,37,"%dx"%app.speed,22,PAPER,46)
	draw_set_transform(Vector2(258,5))
	draw_colored_polygon([Vector2(815,21),Vector2(819,21),Vector2(826,15),Vector2(826,33),Vector2(819,27),Vector2(815,27)],PAPER)
	if not app.muted:
		for r in [5,9]: draw_arc(Vector2(825,24),r,-.89,.89,9,PAPER,2)
	else:
		draw_line(Vector2(815,34),Vector2(834,14),ORANGE,3)
	draw_set_transform(Vector2.ZERO)
	label(1113,37,"?",23,PAPER,46)
	for sx in [-1,1]:
		for sy in [-1,1]:
			var corner := Vector2(1189+sx*10,29+sy*9)
			draw_polyline([corner-Vector2(sx*7,0),corner,corner-Vector2(0,sy*7)],PAPER,2)
	for x in [1235,1244]: box(x,20,5,19,PAPER)

func bottom_bar():
	box(0,609,1280,111,DARK)
	box(0,611,1280,109,INK)
	box(0,611,1280,2,EDGE)
	var selected:Dictionary = game.tower_at(app.selected)
	if selected:
		upgrade_panel(selected)
	else:
		for i in TYPES.size():
			var type:String = TYPES[i]
			var x := 12+i*166
			var tower = Game.TYPES[type]
			var chosen:bool = app.chosen==type
			var can:bool = game.scrap>=tower.cost
			plate(type,Rect2(x,624,159,83),Color("325556") if chosen else METAL,ICE if chosen else EDGE)
			slab(Rect2(x+3,627,61,77),Color("262631"),4)
			draw_texture_rect_region(app.rigs.portraits.get_texture(),Rect2(x,634,67,68),Rect2(i*100+4,3,92,94))
			box(x+4,628,15,17,DARK)
			label(x+4,642,str(i+1),14,SUB,15)
			label(x+67,651,tower.name.to_upper(),17,PAPER if can else SUB)
			label(x+67,670,TIPS[i],15,SUB)
			nut(x+76,688,8,GOLD if can else EDGE)
			label(x+89,695,str(tower.cost),19,GOLD if can else Color("ed9070"))
	var charged:bool = game.charged and game.phase=="wave"
	var active:bool = game.overdrive>0
	var color := ICE if charged or active else Color("92b7bb")
	plate("boost",Rect2(851,624,169,83),Color("20505c") if charged or active else Color("29333e"),color.darkened(.35))
	draw_circle(Vector2(878,665),19,DARK)
	draw_arc(Vector2(878,665),19,-PI/2,TAU*(game.overdrive/5 if active else 1.0)-PI/2,36,color,2)
	bolt(Vector2(878,665),color)
	label(905,660,"OVERDRIVE",19,color)
	var sub := "Once per wave"
	if active: sub = "%.1fs left" % game.overdrive
	elif not game.charged: sub = "Recharging"
	elif charged: sub = "[B]  Double fire"
	label(905,683,sub,16,PAPER)
	if game.phase=="build":
		plate("launch",Rect2(1034,624,233,83),Color("ff9335"),Color("ffce70"))
		for i in 2:
			var p := Vector2(1053+i*11,663)
			draw_polyline([p+Vector2(-4,-10),p+Vector2(4,0),p+Vector2(-4,10)],INK,5)
		label(1078,662,"START WAVE",23,INK,181,stencil)
		label(1078,686,"%d RAIDERS    /    SPACE"%game.remaining,16,INK,181)
	else:
		slab(Rect2(1034,624,233,83),Color("553738"))
		label(1034,662,"WAVE  %02d"%game.wave,24,ORANGE,233,stencil)
		label(1034,686,"%d RAIDERS LEFT"%game.remaining,17,PAPER,233)

func upgrade_panel(tower:Dictionary):
	label(20,647,"%s  /  LV %d" % [Game.TYPES[tower.type].name.to_upper(),tower.level],21,ICE)
	label(20,671,"%d DMG    %.1f/s    %.1f RANGE"%[tower.damage,tower.rate,tower.range],15,PAPER)
	var branches:Array = Game.BRANCHES[tower.type]
	label(20,695,"Choose a specialty" if tower.level==1 else branches[tower.branch].name.to_upper(),16,SUB)
	if tower.level==1:
		for i in 2:
			var x := 220+i*222
			var branch = branches[i]
			plate("alternate" if i else "upgrade",Rect2(x,624,214,83),METAL,EDGE)
			label(x+12,649,branch.name.to_upper(),19,GOLD)
			label(x+12,670,branch.description,15)
			label(x+12,695,"%d SCRAP   [%s]"%[tower.upgrade_cost,"I" if i else "U"],16,GOLD if game.scrap>=tower.upgrade_cost else Color("e6937d"))
	elif tower.level==2:
		var stats = Game.stats(tower.type,3,tower.branch)
		plate("upgrade",Rect2(220,624,436,83))
		label(220,660,"LEVEL 3   /   %d SCRAP   [U]"%tower.upgrade_cost,20,GOLD,436)
		label(220,685,"%d DMG    %.1f/s    %.1f RANGE"%[stats.damage,stats.rate,stats.range],16,PAPER,436)
	else:
		label(220,661,"MAX LEVEL",20,GOLD,436)
		label(220,685,branches[tower.branch].description,16,PAPER,436)
	plate("sell",Rect2(668,624,94,83))
	label(668,660,"SELL",18,PAPER,94)
	label(668,684,"+%d"%tower.refund,19,GOLD,94)
	plate("close",Rect2(773,624,59,83))
	label(773,672,"X",23,PAPER,59)

const INTEL = [
	"Bikes   /   Fast, fragile. Each costs 1 water.",
	"Buggies   /   Standard raiders. Each costs 2 water.",
	"Haulers   /   Leave wrecks worth 30 scrap. Each costs 3 water.",
	"Scrappers   /   Steal nearby wrecks. Each costs 2 water.",
	"Gliders   /   Immune to slows and mortars. Each costs 1 water.",
	"Crawlers   /   Mortars can hit them underground. Each costs 3 water.",
	"War Rig   /   Lose all 20 water if it reaches your tank."
]

func scout() -> String:
	var formation:String = Game.WAVES[game.wave-1].formation
	var x := 1265
	var tip := ""
	for i in range(Game.CONVOY.size()-1,-1,-1):
		var count := formation.count(Game.CONVOY.keys()[i])
		if count==0: continue
		x -= 66
		var hovered := Rect2(x,563,66,46).has_point(app.cursor)
		if hovered: tip = INTEL[i]
		slab(Rect2(x,564,65,44),METAL if hovered else INK)
		draw_texture_rect_region(app.rigs.portraits.get_texture(),Rect2(x+1,565,44,44),Rect2(500+i*100,0,100,100))
		label(x+43,593,str(count),18,GOLD)
	slab(Rect2(x-93,564,92,44),INK)
	label(x-93,591,"INCOMING",17,SUB,92)
	return tip

func hint():
	var text := ""
	var hover := hit(app.cursor)
	var intel := ""
	var planning:bool = game.phase=="build" and app.chosen=="" and app.selected==-1 and app.modal==""
	if planning: intel = scout()
	if intel: text = intel
	elif app.duration>0: text = app.notice
	elif hover in TYPES: text = Game.TYPES[hover].description
	elif hover=="boost": text = "Double fire rate for 5 seconds, once per wave."
	elif hover=="switch": text = "Reroute the next arrivals. Traffic past the fork stays on its road."
	elif hover in ["fullscreen","sound","pause","help","speed"]:
		text = {"fullscreen":"Toggle fullscreen","sound":"Toggle sound   [M]","pause":"Pause   [P]","help":"Field guide   [H]","speed":"Toggle 1x / 2x speed   [F]"}[hover]
	elif app.chosen!="":
		text = Game.TYPES[app.chosen].description+"    Click clear ground to build."
		if app.on_board(app.cursor) and not game.can_build(Map.ground(app.cursor)):
			text = Map.reason(Map.ground(app.cursor))
			if not text: text = "Too close to another tower"
	elif app.selected>=0:
		text = "Click either upgrade to specialize this tower." if game.tower_at(app.selected).get("level",0)==1 else "Click open ground to return to construction."
	elif game.phase=="build":
		text = [
			"Deadwater Pass    /    Choose a tower below, then click open ground.",
			"Haulers leave wrecks. Collect 30 scrap now or let the wreck slow traffic.",
			"Scrappers steal wrecks. Salvage before the purple truck arrives.",
			"Gliders ignore slows and mortar blasts. Try a Skywatch repeater.",
			"Burrowing crawlers can still be hit by mortars.",
			"Switch routes during battle to split a convoy.",
			"A Winch tags raiders for bonus scrap. Pair it with a fast tower.",
			"Upgrade your best towers. Click one to choose a specialty.",
			"Gliders incoming. Check your air defenses.",
			"Last convoy! The War Rig drains all 20 water if it reaches the depot."
		][game.wave-1]
	elif game.wrecks: text = "Salvage a wreck for 30 scrap, or leave it to slow traffic."
	if text!="":
		var w := font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+36
		var left:float = 15.0 if planning else 640-floorf(w/2)
		slab(Rect2(left,570,w,34),Color("201926f5"))
		label(left+18,593,text,17,PAPER)

func dialog():
	controls.clear()
	box(0,0,1280,720,Color("100f1bd9"))
	var mode:String = app.modal
	var title = {"help":"FIELD GUIDE","pause":"PAUSED","won":"PASS SECURED","lost":"DEPOT LOST"}[mode]
	var message := "Deadwater Pass   /   Wave %02d   /   %d water left"%[game.wave,game.water]
	if mode=="won": message = "The last convoy fell. You saved %d water."%game.water
	if mode=="lost": message = "The raiders drained your last tank on wave %d."%game.wave
	var help:bool = mode=="help"
	var y := 63 if help else (204 if mode=="pause" else 239)
	slab(Rect2(275,y,730,720-2*y),EDGE,10)
	slab(Rect2(277,y+2,726,716-2*y),INK,9)
	label(275,y+55,title,33,ORANGE,730,stencil)
	if help:
		var lines := [
			["HOLD THE PASS","Stop ten convoys. The final War Rig takes all 20 water."],
			["BUILD   1-5","Select a tower and click clear ground. Red means blocked."],
			["UPGRADE   U / I","Click a tower to specialize it or sell it for 65%."],
			["SWITCH   R","Use the fork to reroute incoming traffic every 4 seconds."],
			["FURNACE","Take the north road for 4 extra scrap per kill there."],
			["FLOODWAY","Take the south road to slow ground traffic by 25%."],
			["WRECKS","Wrecks slow traffic. Click for 30 scrap or get 15 after 8s."],
			["SCRAPPERS","Purple trucks steal wrecks. Cash in before they arrive."],
			["GLIDERS","Fly above traffic and dodge mortars. Try Skywatch."],
			["CRAWLERS","Only mortar blasts reach them while they burrow."],
			["OVERDRIVE   B","Double the fire rate for 5 seconds, once per wave."],
			["CONTROLS","Space  Start      F  Speed      P  Pause      M  Sound"],
			["","Esc  Deselect or pause       H  Field guide       R  Switch"]
		]
		for i in lines.size():
			label(317,161+32*i,lines[i][0],18,ICE)
			label(505,161+32*i,lines[i][1],18)
	else: label(275,y+103,message,22,PAPER,730)
	if mode=="pause":
		plate("shadows",Rect2(485,341,310,44))
		label(485,370,"DYNAMIC SHADOWS    /    "+("ON" if app.rigs.sun.shadow_enabled else "OFF"),19,ICE,310)
	var keys := ["resume"] if help else (["resume","restart","quit"] if mode=="pause" else ["restart","quit"])
	for i in keys.size():
		var x := 640-92*keys.size()+i*184
		var key:String = keys[i]
		var r := Rect2(x+5,720-y-83,174,49)
		plate(key,r,ORANGE if i==0 else METAL,PAPER if r.has_point(app.cursor) else EDGE)
		label(x,720-y-51,"GOT IT" if help else key.to_upper(),20,INK if i==0 else PAPER,184)

func _draw():
	game = app.game
	controls.clear()
	top_bar()
	bottom_bar()
	hint()
	if app.modal!="": dialog()
	var hot := hit(app.cursor)!=""
	if app.modal=="" and not hot:
		hot = app.tower_at_pixel(app.cursor)!=-1 or app.cursor.distance_to(Map.screen(Vector2(-6,0)))<25
		for w in game.wrecks:
			if app.cursor.distance_to(Map.screen(Vector2(w.x,w.z)))<22: hot = true
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if hot else Input.CURSOR_ARROW)
