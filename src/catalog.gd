extends Control
## The field guide is a view of the profile, never a source of discoveries.
## A closed entry draws only a stamped blank, even in the detail column.
signal finished

const Game=preload("res://src/game.gd")
const HUD=preload("res://src/hud.gd")
const TITLE=HUD.heavy
const BODY=HUD.book
const INK=HUD.INK
const DARK=HUD.DARK
const PAPER=HUD.PAPER
const SUB=HUD.SUB
const GOLD=HUD.GOLD
const AQUA=HUD.AQUA
const EDGE=HUD.EDGE
const IRON=HUD.IRON
const IVORY=HUD.IVORY
const BASE=HUD.BASE
const WELL=HUD.WELL
const TAB_NAMES=["BASICS","VEHICLES","TOWERS","EQUIPMENT"]
const ACCENTS=[IVORY,Color("e29a78"),GOLD,AQUA]
const PANEL=Rect2(134,63,1012,594)
const CENTER=Vector2(640,360)
const VEHICLE_NOTES={
	"bike":["Runs at 4.71 m/s on salt. Passes jams and sprints on the shoulder in later waves.",
		"Cover the outside edge of a bend. A queue alone will not hold a bike."],
	"buggy":["From wave 3, a brake chute opens at the first jam. It can deploy only once.",
		"The chute holds up the line behind it. Catch that pack in a blast."],
	"hauler":["Shunts slower cars. It crushes loose wrecks on contact and leaves one when destroyed.",
		"One wreck at the Pass crossing slows both trips. Collect before a heavy reaches it from either side."],
	"scrapper":["Stops behind a wreck to hook it. After 2 s, or 3 s on Relief, it tows the load away.",
		"Click during the hook. Once attached, destroy the tow vehicle or soak it to free the wreck."],
	"kite":["Takes a shortcut through the air. Ground congestion and standing water cannot stop it.",
		"Cover the flight line with direct fire. Check the high route late in the run."],
	"crawler":["Dives at yellow chevrons. It keeps moving under the soft ground and crushes wrecks.",
		"Place a blast tower near the striped stretch or cover the far end as it surfaces."],
	"boss":["A jam or wreck ahead gives 2 s of warning before a 3 s ram. A crushed wreck restores four plates.",
		"Spill to stop a ram. Drought opens with 2 s to prevent 36 plates and an 8 s rush."],
	"tipper":["Drops a 3 s chalk cloud as it moves. Dust blocks direct ground shots beyond 3 m.",
		"Aim the fan before dispatch. Overhead blasts and shots at air targets ignore dust."],
	"rake":["Blows chalk across both grades near the scales. Spill in the 2.5 s warning to stop it.",
		"Aim the fan at the merge. On Drought, spill on the 2 s opening warning to prevent 36 plates."],
	"flatbed":["Locks one wreck for 2.5 s and rebuilds it into a fresh Buggy. Only that wreck is locked.",
		"Soak or destroy the flatbed, then collect. Each flatbed gets just one attempt."],
	"jack":["Marks a loose wreck for lifting. A successful lift adds eight armor plates.",
		"Bank before lift. On Drought, spill on the 2 s opening warning to prevent 36 plates."],
	"tender":["Passes slow traffic on a flooded shoulder at 5.25 m/s. It waits for room before merging.",
		"Dry the bank before the convoy arrives. Cover the shoulder if the pump is spent."],
	"tug":["The tug floods all banks for 10 s. Spill on it during the 2.5 s warning to keep the gates shut.",
		"Pump a bank. On Drought, spill on the 2 s opening warning to prevent 36 plates."]
}
const BRANCH_NOTES={
	"repeater":["A shorter firing cycle buys more hits on a single target. Keep the bend covered to exploit the high rate.",
		"Prioritizes air targets, hitting them for double damage. The extra 1.4 m of range reaches across shortcuts."],
	"arc":["The spark jumps to a second target within 3 m. Each ground hit slows by 30% instead of 50%.",
		"One ground target loses 65% of its speed for 2.6 s. Aim at the front of the queue."],
	"mortar":["Blast radius grows from 2.4 to 3.6 m. Hit the middle of a jam to catch both ends.",
		"Double the direct hit at the cost of half-strength splash. Set Strongest to keep pressure on the biggest target."],
	"winch":["Heavy marks pay 2 scrap instead of 1 on a kill. A stronger mark replaces a weaker one.",
		"A ground hit strips 60% of the target’s speed for 2 s. Hold one thief before it reaches the next wreck."],
	"flare":["Each hit on the same target adds half the base damage, up to 3.5 times the base hit.",
		"Air targets take triple damage at +2.2 m reach. Ground targets take triple once, then 1.5 times per hit."],
	"axle":["Each heavy crossing advances the count twice. The pulse still triggers at three and keeps any extra count.",
		"The pulse reaches 3 m back along the road behind the triggering vehicle, even beyond the pad."]
}
const TOWER_TIPS={
	"repeater":"Place on the exit of a long bend. Set Weakest to finish damaged vehicles before they break away.",
	"arc":"Catch the head of a convoy just before a blast zone. The first slow bunches the traffic behind it.",
	"mortar":"Jams add 35% damage, or 15% on heavy splash. Striped arcs mean half blast radius behind machinery.",
	"winch":"Press R to toggle the automatic reel. Click first if a heavy is about to crush the load.",
	"flare":"Give the lens a long view of one target. Changing priority breaks its lock.",
	"axle":"A stalled truck counts once. Place before the train gates so new arrivals reach the pad."
}

@onready var app=get_parent()
var controls:={}
var page:=0
var selected:=""
var pages:=[[],[],[],[]]
var entries:={}
var _view:=Transform2D.IDENTITY
var _cursor:=Vector2(-1,-1)
var _closed:=false

# The list uses small atlas thumbnails. For a close-up, reframe that same
# model with one orthographic camera per detail cell. Both views share the
# atlas world and render once, only on a new selection or a physical resize.
class Detail extends Sprite2D:
	var cell:=SubViewport.new()
	var camera:=Camera3D.new()
	var last_slot:=Rect2()

	func _init(atlas:SubViewport,finish:ShaderMaterial):
		cell.world_3d=atlas.find_world_3d()
		cell.render_target_update_mode=SubViewport.UPDATE_DISABLED
		cell.transparent_bg=true
		add_child(cell)
		camera.environment=atlas.get_camera_3d().environment
		camera.keep_aspect=Camera3D.KEEP_WIDTH
		camera.projection=Camera3D.PROJECTION_ORTHOGONAL
		cell.add_child(camera)
		texture=cell.get_texture()
		texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		material=finish
		centered=false
		hide()

	func frame(atlas:SubViewport,slot:Rect2,area:Rect2,density:float):
		var pixels:=Vector2i((area.size*density).round()).max(Vector2i.ONE)
		position=(area.position*density).round()/density
		scale=Vector2.ONE/density
		show()
		if slot==last_slot and pixels==cell.size:return
		last_slot=slot
		cell.size=pixels
		var source:=atlas.get_camera_3d()
		var unit:=source.size/atlas.size.x
		var offset:=(slot.get_center()-Vector2(atlas.size)*.5)*unit
		camera.transform=source.transform.translated_local(Vector3(offset.x,-offset.y,0))
		camera.size=slot.size.x*unit
		cell.render_target_update_mode=SubViewport.UPDATE_ONCE

var _details:Array[Detail]=[]

func _ready():
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	_index()
	get_window().size_changed.connect(queue_redraw)
	for i in 2:
		var detail:=Detail.new(app.rigs.portraits,app.ink)
		add_child(detail)
		_details.append(detail)
	queue_redraw()

func _insert(group:int,key:String,data:Dictionary):
	if key in pages[group]:return
	pages[group].append(key)
	if app.profile.knows(key):
		entries[key]=data

func _index():
	# Use the first road carrying a stock tower or vehicle for its card.
	# Local variants are distinct even though all four cabs share type boss.
	for stop in Game.Map.MAPS.size():
		var g:=Game.new(stop)
		for v in g.convoy.values():
			var kind:String=v.get("machine",v.type)
			var key:="v:"+kind
			if key in pages[1]:continue
			var notes:Array=VEHICLE_NOTES.get(kind,[v.get("hint",""),""])
			var location:String=g.map.title if v.type=="boss" or stop>0 else "All stops"
			_insert(1,key,{"title":HUD.vehicle_name(v),"tag":location,"slot":HUD.vehicle_slot(v),
				"stats":[["BASE HP",str(v.hp)],["BASE SPEED","%s m/s"%v.speed],["KILL SCRAP","+%d"%v.reward],["WATER LOST",str(v.damage)]],
				"head":"ON THE ROAD","text":notes[0],"sub":"COUNTER","tip":notes[1]})
		var types:=g.tower_types()
		for i in types.size():
			var key:String=types[i]
			if "t:"+key in pages[2]:continue
			var spec:=g.tower_spec(key)
			var stock:=g.tower_stats(key,1)
			var title:String=spec.name
			var rows:=[["BUILD","%d scrap"%spec.cost],["RANGE","%s m"%stock.range],
				["BASE HIT",str(stock.base_damage)],["FIRE RATE","%s / s"%stock.rate]]
			if stock.get("detector",false):
				rows[2]=["PULSE",str(stock.damage)]
				rows[3]=["TRIGGER","3 arrivals"]
			_insert(2,"t:"+key,{"title":title,"tag":"Tower   /   %d"%(i+1),"slot":HUD.tower_slot(i),
				"stats":rows,"head":"LEVEL 1","text":spec.description,
				"sub":"PLACEMENT","tip":TOWER_TIPS[key]})
			for branch in 2:
				var path:Dictionary=g.tower_paths(key)[branch]
				var second:=g.tower_stats(key,2,branch)
				var third:=g.tower_stats(key,3,branch)
				var desc:String=BRANCH_NOTES[key][branch]
				_insert(2,"b:%s:%d"%[key,branch],{"title":path.name,"tag":title,"slot":i,"branch":branch,
					"stats":[["LEVEL 2","%d scrap"%stock.upgrade_cost],["LEVEL 3","%d scrap"%second.upgrade_cost],
						["RANGE","%s / %s m"%[second.range,third.range]],["BASE HIT","%d / %d"%[second.base_damage,third.base_damage]]],
					"head":"LEVEL 2    /    "+path.name,"text":desc,
					"sub":"LEVEL 3    /    "+path.cap_name,"tip":path.cap_description})
	_equipment("Spillway","Spillway","All stops","B","Once a wave","1 water","4 m   /   5 s",
		"Click the road to slow traffic by 70% and break a tow, repair or ram. At the bridge only the lane below gets wet.",
		"Blue grates extend the pool to 5.5 m for 10 s. Keep one water in the depot. Values shown use stock fittings.")
	_equipment("CREW","Road crew","All stops","V","Toggle","No cost","3 clear seconds",
		"Automatically collects a wreck after 3 clear seconds. An approaching threat resets the clock.",
		"Pickers, flatbeds and heavies within 5 m behind can delay collection. Click early if the gap is closing.")
	_equipment("REPAIR","Depot repair","All stops","J","Waves 7–10","3 per run","+1 water",
		"Patch a damaged tank before or during a wave. The depot cannot hold more than its starting supply.",
		"Repairs cost 80, 125 and 180 scrap. Check the ledger before committing to the next one.")
	_equipment("FAN","Crosswind fan","Limekiln Cut","G","Build phase","No cost","9.5 m reach",
		"Select the fan and click the road to set its bearing. The arc stays fixed during the wave.",
		"Aim where the two grades join above the hairpins. The arc clears chalk and stops shoulder sprints.")
	_equipment("CRANE","Yard crane","Salt Exchange","C","Once a wave","No cost","42 scrap",
		"Select the crane, then click a loose wreck. It pays full value even if no traffic has crossed it.",
		"Free a claimed load first. Gates close south to north. Freight waits for cabs and trailers on the tracks.")
	_equipment("PUMP","Sump pump","Low Tide Works","C","Once a wave","No cost","16 seconds",
		"Keep one bank dry, even before a rise. The pump leaves Spillway water in the road.",
		"Pump bank 2 to close the passing lane under the bridge. The upper deck stays dry even during a surge.")

func _equipment(id:String,title:String,place:String,key:String,when_:String,cost:String,effect:String,text:String,tip:String):
	_insert(3,"e:"+id,{"title":title,"tag":place,"part":id,
		"stats":[["KEY",key],["USE",when_],["LIMIT / COST",cost],["EFFECT",effect]],
		"head":"OPERATION","text":text,"sub":"TIMING","tip":tip})

func _count(group:int)->int:
	var n:=0
	for key in pages[group]:
		if entries.has(key):n+=1
	return n

func turn(group:int):
	page=wrapi(group,0,TAB_NAMES.size())
	selected=""
	for key in pages[page]:
		if key in entries:
			selected=key
			break
	queue_redraw()

func cycle(dir:int):
	var keys:Array=pages[page]
	var index:=keys.find(selected)
	if index<0:return
	for i in keys.size():
		index=wrapi(index+dir,0,keys.size())
		if keys[index] in entries:
			selected=keys[index]
			queue_redraw()
			return

func hit(p:Vector2)->String:
	for key in controls:
		if controls[key].has_point(p):return key
	return ""

func _close():
	if _closed:return
	_closed=true
	finished.emit()

func _input(event):
	if _closed:return
	get_viewport().set_input_as_handled()
	if event is InputEventMouse:
		_cursor=event.position
		queue_redraw()
	if event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_LEFT:
				var key:=hit(_cursor)
				if key!="":app.sound.play("select")
				if key=="back":_close()
				elif key.begins_with("tab"):turn(int(key.right(1)))
				elif key in entries and key in pages[page]:selected=key
			MOUSE_BUTTON_RIGHT:_close()
			MOUSE_BUTTON_WHEEL_UP:cycle(-1)
			MOUSE_BUTTON_WHEEL_DOWN:cycle(1)
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_ESCAPE,KEY_L,KEY_H:_close()
			KEY_LEFT:turn(page-1)
			KEY_RIGHT:turn(page+1)
			KEY_TAB:turn(page+(-1 if event.shift_pressed else 1))
			KEY_1,KEY_2,KEY_3,KEY_4:turn(event.keycode-KEY_1)
			KEY_UP:cycle(-1)
			KEY_DOWN:cycle(1)

# Painted controls share a single inverse-free projection with their hitboxes.
func _control(id:String,r:Rect2)->bool:
	var start:=_view*r.position
	controls[id]=Rect2(start,_view*r.end-start)
	return controls[id].has_point(_cursor)

func _slab(r:Rect2,paint:Color,cut:=5):
	var p:=r.position
	var q:=r.end
	draw_colored_polygon([Vector2(p.x+cut,p.y),Vector2(q.x-cut,p.y),Vector2(q.x,p.y+cut),
		Vector2(q.x,q.y-cut),Vector2(q.x-cut,q.y),Vector2(p.x+cut,q.y),Vector2(p.x,q.y-cut),Vector2(p.x,p.y+cut)],paint)

func _plate(r:Rect2,paint:Color):
	draw_mesh(app.overlay.plate_mesh(r,paint,5),null)

func _txt(x,y,text:String,px:int,paint:=PAPER,face:Font=TITLE,width:=-1.):
	draw_string(face,Vector2(x,y),text,HORIZONTAL_ALIGNMENT_CENTER if width>0 else HORIZONTAL_ALIGNMENT_LEFT,width,px,paint)

func _rivet(p:Vector2):
	draw_circle(p,4,DARK)
	draw_circle(p-Vector2(0,1),3,EDGE)
	draw_line(p-Vector2(2,0),p+Vector2(2,-2),IVORY,1)

func _lock(p:Vector2,paint:Color):
	draw_arc(p-Vector2(0,2),5,PI,TAU,9,paint,2)
	draw_rect(Rect2(p-Vector2(8,2),Vector2(16,11)),paint)
	draw_circle(p+Vector2(0,3),2,WELL)

func _draw():
	for detail in _details:detail.hide()
	controls.clear()
	draw_rect(Rect2(0,0,1280,720),Color("080e11ce"))
	var scale_:float=app.prefs.scale*.01
	_view=Transform2D(0,Vector2.ONE*scale_,0,CENTER*(1.-scale_))
	draw_set_transform_matrix(_view)
	_slab(PANEL.grow(6),DARK,13)
	_slab(PANEL.grow(3),EDGE,11)
	_slab(PANEL,INK,10)
	_plate(Rect2(143,71,994,53),IVORY)
	for x in [154,1125]:_rivet(Vector2(x,98))
	_txt(172,109,"FIELD GUIDE",35,INK)
	for i in 5:
		var p:=Vector2(382+i*10,85)
		draw_line(p,p+Vector2(-10,24),INK,6)
	var count:int=pages[1].size()+pages[2].size()+pages[3].size()
	_txt(446,105,"%02d / %02d   ENTRIES FOUND"%[entries.size(),count],20,INK)
	var back:=Rect2(947,79,161,37)
	_plate(back,HUD.RUST if _control("back",back) else IRON)
	_txt(947,104,"BACK    /    ESC",17,PAPER,TITLE,161)
	for i in TAB_NAMES.size():
		var r:=Rect2(150+246*i,138,241,42)
		var hot:=_control("tab"+str(i),r)
		var active:=i==page
		_plate(r,ACCENTS[i] if active else (IRON.lightened(.09) if hot else IRON))
		var p:=r.position
		_slab(Rect2(p+Vector2(9,8),Vector2(26,26)),WELL,3)
		_txt(p.x+9,p.y+27,str(i+1),17,ACCENTS[i],TITLE,26)
		_txt(p.x+46,p.y+29,TAB_NAMES[i],21,INK if active else PAPER)
		if i:_txt(p.x+173,p.y+27,"%02d / %02d"%[_count(i),pages[i].size()],16,INK if active else SUB,TITLE,63)
	if page==0:_basics()
	else:
		_roster()
		if selected in entries:_detail(entries[selected])
		else:_sealed()
	draw_line(Vector2(157,608),Vector2(1123,608),EDGE,1)
	_txt(158,636,"1–4    SECTIONS",16,IVORY)
	_txt(295,636,"LEFT / RIGHT    OR    TAB    CHANGE SECTION",16,IVORY)
	if page:
		_txt(610,636,"UP / DOWN    BROWSE",16,IVORY)
		_txt(805,636,"BASE VALUES",16,SUB)
	_txt(942,636,"L / H    CLOSE GUIDE",16,IVORY)
	for x in [147,1132]:_rivet(Vector2(x,641))

func _basics():
	# The general rules stay available even on a brand new profile.
	var notes=[
		["HOLD THE DEPOT","Keep water above zero for ten waves. Build during a wave or take your time between convoys."],
		["READ THE ROAD","Hover a portrait to inspect the convoy. When zoomed in, click an edge warning to find the vehicle or wreck."],
		["USE THE QUEUE","Blast hits deal 35% more in a jam, or 15% on heavy splash. After 12 seconds lost, a hot engine resists further slows."],
		["SALVAGE","Click a loose wreck for scrap. Light traffic raises its value up to 42. A heavy crossing or the next wave clears it."],
		["FILL THE GUIDE","Meet vehicles on the road, build towers and fit branches. Each discovery stays in your guide across runs."]]
	for i in notes.size():
		var y:=201+i*80
		_txt(161,y+16,"%02d"%(i+1),18,EDGE)
		_txt(202,y+16,notes[i][0],19,GOLD)
		_paragraph(202,y+39,notes[i][1],480,17)
		if i<notes.size()-1:draw_line(Vector2(202,y+67),Vector2(676,y+67),IRON)
	_slab(Rect2(700,198,422,394),WELL)
	_txt(721,229,"CONTROLS",21,IVORY)
	var keys=[
		["1–6","Choose a build card"],["SPACE","Start the next convoy"],["T","Cycle target priority"],
		["U / I","Choose a refit"],["F","Toggle speed"],["M","Toggle sound"],
		["P","Pause or resume"],["H","Open quick help"],["ESC","Cancel or go back"],
		["PAN","Arrows, middle drag or two-finger scroll"],
		["ZOOM","Wheel, pinch or + −"],["HOME / 0","Return to the whole map"]]
	for i in keys.size():
		var y:=238+i*26
		_slab(Rect2(721,y,76,23),IRON,3)
		_txt(721,y+17,keys[i][0],15,PAPER,TITLE,76)
		_txt(812,y+17,keys[i][1],16,PAPER,BODY)
	_txt(721,562,"Click a tower to inspect it. Right-click or",17,SUB,BODY)
	_txt(721,582,"Control-click on Mac to cancel.",17,SUB,BODY)

func _paragraph(x:int,y:int,text:String,width:int,px:=18):
	draw_multiline_string(BODY,Vector2(x,y),text,HORIZONTAL_ALIGNMENT_LEFT,width,px,3,PAPER,
		TextServer.BREAK_MANDATORY|TextServer.BREAK_WORD_BOUND)

func _roster():
	_slab(Rect2(150,194,409,403),WELL)
	var items:Array=pages[page]
	for i in items.size():
		var r:Rect2
		var compact:=false
		if page==2:
			var col:=i%3
			var x:float=[156,348,452][col]
			r=Rect2(x,202+int(i/3)*65,188 if col==0 else 100,60)
			compact=col!=0
		elif page==1:
			r=Rect2(157+(i%2)*199,202+int(i/2)*56,195,51)
		else:
			r=Rect2(157+(i%2)*199,202+int(i/2)*130,195,124)
		_row(items[i],r,compact)

func _row(key:String,r:Rect2,compact:bool):
	var p:=r.position
	var center:=r.get_center()
	if not entries.has(key):
		_slab(r,Color("263033"),4)
		var light:=Color("a4b0ac")
		if compact:
			_lock(center,light)
		elif page==3:
			_lock(center-Vector2(0,11),light)
			_txt(p.x,center.y+23,"UNSEEN",15,light,TITLE,r.size.x)
		else:
			_lock(Vector2(p.x+25,center.y),light)
			_txt(p.x+49,center.y+6,"UNSEEN",16,light)
		return
	var item:Dictionary=entries[key]
	var active:=selected==key
	var hot:=_control(key,r)
	_slab(r,ACCENTS[page] if active else (IRON.lightened(.1) if hot else BASE))
	var ink:=INK if active else PAPER
	if page==3:
		_art(item,center-Vector2(0,12),90)
		_txt(p.x,r.end.y-11,item.title.to_upper(),18,ink,TITLE,r.size.x)
	elif compact:
		_art(item,center-Vector2(0,7),42,2)
		_txt(p.x,r.end.y-4,item.title.to_upper(),13,ink,TITLE,r.size.x)
	else:
		_art(item,Vector2(p.x+26,center.y),49)
		var name:String=item.title.to_upper()
		var px:=17 if TITLE.get_string_size(name,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x<133 else 15
		_txt(p.x+55,center.y+6,name,px,ink)

func _sealed():
	var center:=Vector2(851,329)
	_drawing_ground(Rect2(574,194,555,402),center)
	draw_circle(center,44,IRON)
	draw_circle(center,39,WELL)
	_lock(center,SUB)
	_txt(574,452,"NO ENTRIES YET",25,PAPER,TITLE,555)
	var line:String=["","Entries open when a vehicle reaches the road.","Place a tower or fit a branch to record it.","Encounter equipment on the line to record it."][page]
	_txt(574,486,line,19,SUB,BODY,555)

func _drawing_ground(r:Rect2,hub:=Vector2.ZERO):
	_slab(r,WELL)
	for i in range(12,int(r.size.x),20):
		draw_line(r.position+Vector2(i,6),r.position+Vector2(i,r.size.y-6),Color("2a3537"))
	for i in range(12,int(r.size.y),20):
		draw_line(r.position+Vector2(6,i),r.position+Vector2(r.size.x-6,i),Color("2a3537"))
	var c:=r.get_center() if hub==Vector2.ZERO else hub
	for i in 4:
		var angle:=i*PI/2
		draw_arc(c,78,angle+.08,angle+1.49,30,EDGE,1)
		draw_line(c+Vector2.from_angle(angle)*72,c+Vector2.from_angle(angle)*85,EDGE)
	for p in [r.position+Vector2(10,10),r.end-Vector2(10,10)]:_rivet(p)

func _detail(item:Dictionary):
	var accent:Color=ACCENTS[page]
	_txt(578,222,item.title.to_upper(),27,PAPER)
	_txt(922,220,item.tag.to_upper(),17,accent,TITLE,205)
	_drawing_ground(Rect2(577,237,257,180))
	if item.has("branch"):
		_art(item,Vector2(641,321),124,2)
		_art(item,Vector2(769,321),124,3)
		_txt(582,406,"L2",16,IVORY,TITLE,119)
		_txt(709,406,"L3",16,IVORY,TITLE,119)
	else:
		_art(item,Vector2(705,327),172)
	for i in 4:
		var stat:Array=item.stats[i]
		var y:=245+i*43
		_txt(854,y+23,stat[0],16,SUB)
		_txt(970,y+24,stat[1],19,accent,TITLE,154)
		draw_line(Vector2(856,y+34),Vector2(1120,y+34),IRON)
	_txt(579,447,item.head.to_upper(),18,accent)
	_paragraph(579,470,item.text,538)
	_txt(579,531,item.sub.to_upper(),18,accent)
	_paragraph(579,554,item.tip,538)

func _art(item:Dictionary,p:Vector2,size_:float,level:=2):
	if item.has("part") and item.part!="FAN":
		var unit:=size_*.01
		draw_set_transform_matrix(_view*Transform2D(0.,Vector2.ONE*unit,0.,p-Vector2.ONE*size_*.5))
		_part(item.part)
		draw_set_transform_matrix(_view)
		return
	var slot:int=item.get("slot",13)
	var src:=Rect2(slot*100,0,100,100)
	if item.has("branch"):src=Rect2((slot*2+item.branch)*120,100+(level-2)*116,120,116)
	var box:=Rect2((p-Vector2.ONE*(size_*.5)).round(),Vector2.ONE*size_)
	if size_>=120:
		var density:float=app.rigs.size.x/1280.
		var area:=Rect2(p-box.size*.5,box.size)
		_details[level-2].frame(app.rigs.portraits,src,_view*area,density)
	else:
		draw_texture_rect_region(app.rigs.portraits.get_texture(),box,src)

# Painted machinery plates use the same 100-unit cells as the vehicle atlas.
func _bar(a:Vector2,b:Vector2,width:float,paint:Color):
	draw_line(a,b,DARK,width+3)
	draw_line(a,b,paint,width)
	var rim:=a.direction_to(b).orthogonal()*width*.28
	draw_line(a+rim,b+rim,paint.lightened(.4),width*.18)

func _wheel(p:Vector2,r:float,paint:Color):
	draw_circle(p,r+2,DARK)
	draw_circle(p,r,paint)
	draw_circle(p,r*.67,IRON)
	for i in 5:
		var v:=Vector2.from_angle(i*TAU/5-.4)
		draw_line(p,p+v*r*.8,paint,r*.19)
	draw_circle(p,r*.32,DARK)
	draw_circle(p,r*.18,IVORY)

func _part(id:String):
	const STEEL=Color("819fa0")
	const WHITE=Color("e1dfd0")
	const RED=Color("b8563a")
	const TEAL=Color("49867e")
	match id:
		"Spillway":
			_bar(Vector2(9,66),Vector2(89,66),21,TEAL)
			_bar(Vector2(48,23),Vector2(48,75),24,STEEL)
			for x in [14,78]:
				_bar(Vector2(x,51),Vector2(x,81),9,STEEL)
				for y in [55,76]:draw_circle(Vector2(x,y),2,INK)
			_wheel(Vector2(49,37),25,RED)
			for p in [Vector2(86,80),Vector2(94,74)]:
				draw_colored_polygon([p-Vector2(4,0),p-Vector2(0,9),p+Vector2(4,0)],AQUA)
				draw_circle(p,4,AQUA)
		"REPAIR":
			_bar(Vector2(24,59),Vector2(24,84),14,IRON)
			_bar(Vector2(76,59),Vector2(76,84),14,IRON)
			_bar(Vector2(33,28),Vector2(33,46),13,STEEL)
			_wheel(Vector2(33,24),11,RED)
			_slab(Rect2(8,35,84,44),DARK,11)
			_slab(Rect2(10,37,80,40),TEAL,10)
			draw_rect(Rect2(15,42,70,5),AQUA)
			draw_rect(Rect2(14,66,72,6),Color("2e5055"))
			for x in [23,77]:_bar(Vector2(x,35),Vector2(x,79),6,STEEL)
			_slab(Rect2(36,44,28,27),DARK,5)
			draw_rect(Rect2(47,47,6,21),WHITE)
			draw_rect(Rect2(40,54,20,7),WHITE)
		"CREW":
			_bar(Vector2(17,66),Vector2(86,66),21,RED)
			_bar(Vector2(27,37),Vector2(76,68),13,GOLD)
			_bar(Vector2(26,66),Vector2(64,32),13,STEEL)
			draw_arc(Vector2(70,26),12,-.15,4.75,18,DARK,12)
			draw_arc(Vector2(70,26),12,-.15,4.75,18,STEEL,8)
			_bar(Vector2(14,48),Vector2(30,20),17,IRON)
			_slab(Rect2(9,59,83,26),DARK)
			_slab(Rect2(11,61,79,22),RED,4)
			for i in 4:draw_line(Vector2(24+17*i,61),Vector2(14+17*i,80),GOLD,6)
			for x in [17,84]:_rivet(Vector2(x,73))
		"CRANE":
			_bar(Vector2(11,83),Vector2(55,83),13,STEEL)
			_bar(Vector2(27,77),Vector2(27,24),16,RED)
			_bar(Vector2(28,42),Vector2(69,22),6,STEEL)
			_bar(Vector2(11,23),Vector2(91,23),14,GOLD)
			for i in 5:draw_line(Vector2(18+i*14,29),Vector2(25+i*14,17),INK,5)
			_slab(Rect2(20,44,34,25),DARK)
			_slab(Rect2(22,46,30,21),GOLD)
			draw_rect(Rect2(30,49,18,10),TEAL)
			draw_rect(Rect2(31,49,16,3),AQUA)
			for x in [75,81]:
				draw_line(Vector2(x,30),Vector2(x,59),STEEL,2)
			_wheel(Vector2(78,52),7,RED)
			draw_arc(Vector2(76,66),8,-PI*.5,PI*.98,14,WHITE,4)
		"PUMP":
			_bar(Vector2(13,81),Vector2(83,81),10,STEEL)
			_bar(Vector2(51,55),Vector2(93,55),15,TEAL)
			_bar(Vector2(23,55),Vector2(23,19),15,TEAL)
			_bar(Vector2(15,21),Vector2(32,21),6,STEEL)
			_slab(Rect2(48,27,35,48),IRON)
			for y in [34,44,54,64]:_bar(Vector2(49,y),Vector2(81,y),6,RED)
			_wheel(Vector2(37,52),27,GOLD)
			_wheel(Vector2(37,52),11,STEEL)
			draw_arc(Vector2(37,52),20,PI*.95,PI*1.42,8,WHITE,2)
