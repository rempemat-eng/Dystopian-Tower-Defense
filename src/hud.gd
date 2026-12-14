extends Node2D
const Map = preload("res://src/map.gd")
const Game = preload("res://src/game.gd")
const font = preload("res://art/fonts/barlow-condensed.ttf")
const heavy = preload("res://art/fonts/barlow-900.ttf")
const book = preload("res://art/fonts/barlow-500.ttf")
const INK = Color("211c26")
const DARK = Color("16151d")
const METAL = Color("3b3540")
const EDGE = Color("766058")
const SCRAP_POSITION := Vector2(164,23)
const PAPER = Color("fff0ca")
const SUB = Color("d6bda5")
const GOLD = Color("ffc350")
const ORANGE = Color("ff8337")
const ICE = Color("60e1e6")
const TYPES = ["repeater","arc","mortar","winch","flare"]
const TIPS = ["Rapid fire","Slow","Blast","Mark for scrap","Heat"]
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

# Listed in convoy order so the counts, portraits and guide share a key.
const NAMES = ["Runner","Buggy","Bowser","Picker","Glider","Auger","Toll collector"]
const BEHAVIOR = [
	"Weaves past a jam on the shoulder.",
	"Gets trapped in queues. Worth marking for scrap.",
	"Leaves a wreck. Shoves traffic and crushes scrap.",
	"Hooks for %.0f s. Destroy it to recover its tow."%Game.HOOK_SECONDS,
	"Ignores jams and slows. Only Stovepipe misses it.",
	"Burrows at yellow stripes. Blasts reach it there.",
	"After %.0f s, rams for 3 s. Wrecks restore 4 plates."%Game.WARNING_SECONDS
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

func top_bar():
	box(0,0,1280,51,Color("33152255"))
	box(0,0,1280,48,INK)
	box(0,46,1280,2,EDGE)
	box(0,46,128*game.wave,2,ORANGE)
	var p := Vector2(26,23)
	draw_circle(p+Vector2(0,3),10,ICE)
	draw_colored_polygon([p+Vector2(0,-14),p+Vector2(9,0),p+Vector2(-9,0)],ICE)
	draw_line(p+Vector2(-6,1),p+Vector2(-3,7),PAPER,2)
	label(44,30,"WATER",17,SUB)
	label(99,32,"%02d"%game.water,26,ICE if game.water>5 else ORANGE)
	controls.ledger=Rect2(143,0,153,46)
	if controls.ledger.has_point(app.cursor): box(143,0,153,46,METAL)
	nut(SCRAP_POSITION.x,SCRAP_POSITION.y,13,GOLD)
	label(184,30,"SCRAP",17,SUB)
	label(234,32,str(game.scrap),26,GOLD)
	for x in [141,296,413,972]:
		box(x,9,1,28,EDGE)
	label(312,30,"WAVE",17,SUB)
	label(357,32,"%02d"%game.wave,26)
	label(382,30,"/ %d"%Game.WAVES.size(),17,SUB)
	label(430,29,"INBOUND" if game.phase=="build" else "LINEUP",17,GOLD)
	var formation:String = Game.WAVES[game.wave-1].formation
	var x:=495
	for i in Game.CONVOY.size():
		var key:String=Game.CONVOY.keys()[i]
		var count:int=formation.count(key)
		if count==0: continue
		controls["enemy"+str(i)]=Rect2(x,0,68,46)
		if controls["enemy"+str(i)].has_point(app.cursor): box(x,0,68,45,METAL)
		portrait(i+5,x,0,45)
		label(x+44,30,str(count),19)
		x+=68
	for i in 4:
		var left := 985+i*72
		plate(["speed","sound","help","pause"][i],Rect2(left,7,66,32),METAL if i!=0 or app.speed==1 else Color("7c4328"),EDGE)
		label(left,29,["%dx"%app.speed,"MUTE" if not app.muted else "UNMUTE","GUIDE","PAUSE"][i],16,PAPER,66)

func dock():
	box(0,629,1280,91,Color("28132270"))
	box(0,632,1280,88,INK)
	box(0,632,1280,2,EDGE)
	var selected:Dictionary = game.tower_at(app.selected)
	if selected:
		workshop(selected)
	else:
		for i in TYPES.size():
			var key:String=TYPES[i]
			var spec:Dictionary=Game.TYPES[key]
			var active:bool=app.chosen==key
			var x:=10+185*i
			plate(key,Rect2(x,642,179,70),Color("354b4b") if active else METAL,ICE if active else EDGE)
			box(x+3,645,53,64,Color("28222f"))
			portrait(i,x-5,642,67)
			label(x+63,665,spec.name.to_upper(),18)
			label(x+63,683,TIPS[i],16,SUB,-1,book)
			nut(x+70,698,7,GOLD)
			label(x+82,704,str(spec.cost),18,GOLD if game.scrap>=spec.cost else ORANGE)
			label(x+148,704,str(i+1),15,SUB,24)
	var ready_now:bool = can_spill()
	plate("spill",Rect2(940,642,142,70),Color("704329") if app.spilling else METAL,GOLD if ready_now else EDGE)
	label(940,670,"SPILLWAY",19,GOLD if ready_now else SUB,142)
	label(940,695,spill_status(),16,PAPER,142)
	if game.phase=="build":
		plate("launch",Rect2(1090,642,180,70),GOLD,PAPER)
		label(1090,674,"START WAVE",24,DARK,180,heavy)
		label(1090,697,Game.WAVES[game.wave-1].name.to_upper(),16,DARK,180)
	else:
		slab(Rect2(1090,642,180,70),DARK)
		label(1090,674,"%02d   /   %02d"%[game.remaining,Game.WAVES[game.wave-1].formation.replace(" ","").length()],25,PAPER,180)
		label(1090,697,Game.WAVES[game.wave-1].name.to_upper(),16,SUB,180)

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
	return "T cycles targets    /    "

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
	var name:String=Game.TYPES[t.type].name
	var index:=TYPES.find(t.type)
	portrait(index,5,640,73,t.branch,t.level)
	label(75,660,name.to_upper()+"   /   L%d"%t.level,19,PAPER,-1,heavy)
	label(75,680,performance(t),16,SUB,-1,book)
	plate("priority",Rect2(74,685,180,28))
	label(74,704,"[T]   TARGET    "+t.priority.to_upper(),16,GOLD,180)
	for i in (2 if t.level==1 else 1):
		var branch:int = i if t.level==1 else t.branch
		var path:Dictionary = Game.BRANCHES[t.type][branch]
		var x:=270+285*i
		var w:=279 if t.level==1 else 564
		if t.level<3:
			plate("alternate" if i else "upgrade",Rect2(x,641,w,72),METAL,EDGE)
		else:
			slab(Rect2(x,641,w,72),DARK)
		portrait(index,x,644,65,branch,mini(3,t.level+1))
		var choice:String="[%s]  "%("I" if i else "U")+path.name.to_upper()
		if t.level>1:
			choice=("[U]  " if t.level==2 else "MAX    /    ")+path.cap_name.to_upper()+"    /    "+path.name.to_upper()
		label(x+64,664,choice,18,ICE)
		if t.level<3:
			nut(x+w-45,658,7,GOLD)
			label(x+w-34,664,str(t.upgrade_cost),17,GOLD if game.scrap>=t.upgrade_cost else ORANGE)
		var detail:String = path.description
		if t.level>1: detail=path.cap_description
		label(x+64,684,detail,15,PAPER,-1,book)
		label(x+64,703,performance(Game.stats(t.type,mini(3,t.level+1),branch)),16,SUB,-1,book)
	plate("sell",Rect2(841,641,87,34),Color("62373a"),EDGE)
	label(841,664,"SELL  +%d"%t.refund,16,PAPER,87)
	plate("close",Rect2(841,679,87,34))
	label(841,702,"BACK",16,PAPER,87)

func hint():
	var key:=hit(app.cursor)
	var msg: String = ""
	var tint:=PAPER
	var wreck:Dictionary = app.wreck_at(app.cursor)
	if key.begins_with("enemy"):
		var id:=int(key.right(1))
		var spec:Dictionary=Game.CONVOY.values()[id]
		msg="%s    /    %d in wave    /    %d HP    /    %d water      •      %s"%[NAMES[id],Game.WAVES[game.wave-1].formation.count(Game.CONVOY.keys()[id]),roundi(spec.hp*Game.WAVES[game.wave-1].scale),spec.damage,BEHAVIOR[id]]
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
	elif key=="priority":
		var t:Dictionary=game.tower_at(app.selected)
		msg=priority_hint(t)+"First, last, strongest or weakest by current HP"
	elif key=="launch":
		msg="Space    /    Send wave %02d    •    %s"%[game.wave,Game.WAVES[game.wave-1].name]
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
		if app.on_board(app.cursor) and not Map.spill_site(Map.ground(app.cursor)):
			msg="Choose a point on the road    /    Esc to cancel"
			tint=ORANGE
	elif wreck and not app.dragging:
		msg=wreck_hint(wreck)
		tint=GOLD
	elif app.chosen!="" and app.on_board(app.cursor):
		var point:=Map.ground(app.cursor)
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
		slab(Rect2(640-w/2,591,w,33),Color("1b1821f2"))
		label(0,614,msg,18,tint,1280)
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
	box(x+15,y,70,4,ORANGE)
	label(x+24,y+45,heading,32,PAPER,-1,heavy)
	box(x+24,y+60,w-48,1,EDGE)

func button(key,x,y,w,msg,primary:=false):
	plate(key,Rect2(x,y,w,40),GOLD if primary else METAL,PAPER if primary else EDGE)
	label(x,y+27,msg,19,DARK if primary else PAPER,w)

func field_notes() -> Array:
	return [
		["PROTECT THE DEPOT","Hold %d waves. At zero water the depot falls."%Game.WAVES.size(),
			"Kills, marks and wrecks earn scrap. Each clear","before the final convoy pays %d more."%Game.CLEAR_BONUS],
		["READ THE QUEUE","Jams add %d%% blast damage. Heavy vehicles"%roundi((Game.JAM_MULTIPLIER-1)*100),
			"shunt traffic. After %.0f s of delay, vehicles resist slows."%Game.DELAY_LIMIT],
		["SALVAGE","Wrecks start at %d. Light ground traffic adds %d"%[Game.WRECK_BASE,Game.WRECK_STEP],
			"per pass, up to %d. Click before a heavy crushes"%Game.WRECK_CAP,
			"it. Surviving wrecks pay out at wave end."],
		["SPILLWAY    /    B","Spend 1 water once per wave. Click the road",
			"to cut tow lines and slow ground traffic 70%","within %.0f m for %.0f s. Keep your last water."%[Game.SPILL_RADIUS,Game.SPILL_SECONDS]],
		["BUILD    /    1–5","Click a tower. T cycles targets. U or I selects",
			"a branch. U again adds the final fitting."]
	]

func guide():
	frame(175,36,930,648,"FIELD GUIDE     /     DEADWATER PASS")
	button("resume",963,48,118,"BACK",true)
	for i in NAMES.size():
		var y:=107+i*72
		var spec:Dictionary=Game.CONVOY.values()[i]
		if i%2==0: box(196,y,456,69,DARK)
		portrait(5+i,196,y,69)
		var heading:String=NAMES[i].to_upper()
		label(270,y+23,heading,19,ICE if spec.type=="kite" else GOLD)
		label(525,y+23,"-%d WATER"%spec.damage,15,SUB,108)
		label(270,y+44,BEHAVIOR[i],17,PAPER,-1,book)
		if spec.type=="boss": label(270,y+63,"Each plate blocks a hit. Spillway stops the ram.",16,SUB,-1,book)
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
