extends Control
const Words=preload("res://src/access/words.gd")
## The field guide is a view of the profile, never a source of discoveries.
## A closed entry draws only a stamped blank, even in the detail column.
signal finished

const Shift=preload("res://src/shift.gd")
const Game=preload("res://src/game.gd")
const HUD=preload("res://src/hud.gd")
const Rigs=preload("res://src/rigs.gd")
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
const TAB_NAMES=["BASICS","HAUL BOARD","CREWS","EQUIPMENT"]
const ENAMEL:=Color("215f59")
const LID:=Color("203235")
const STEEL:=Color("192629")
const ACCENTS=[AQUA,Color("dcb094"),Color("dfc085"),AQUA]
const PANEL=Rect2(80,24,1120,608)
const FOOTER=Rect2(544,656,192,40)
const ROW_HEIGHT=40
const Focus=preload("res://src/menu_focus.gd")
var menu_cursor:=Focus.new()
var drawn_modal:="guide"
var text_probe:Callable
const CENTER=Vector2(640,360)
# A field entry describes the load, its warning, and one useful response.
# Keep Board work orders separate from the union's numbered crew issues.
const OPENING:="On Drought, ARMOUR IN warns of 36 plates and an 8 s rush. Focus fire before it accelerates."
const VEHICLE_NOTES={
	"bike":["The Board sends signed water orders ahead by bike. Riders pass a queue on the shoulder and reach 4.71 m/s on salt.",
		"Watch the outside edge. Riders queue at the Cut’s scale, then pass again."],
	"buggy":["The pipe patrol paces the tankers. From wave 3 its striped tailboard opens on the first jam as the driver brakes.",
		"The pause happens once. Watch the gap close behind the pickup."],
	"hauler":["Empty tankers come for a draw. A Bowser shunts traffic, crushes loose loads and leaves recoverable gear.",
		"Only a Bowser leaves a wreck. At the Pass junction check both approaches before leaving one in the box."],
	"scrapper":["Board mechanics follow the tankers. A Picker stops to hook one wreck for 2 s, or 3 s on Relief.",
		"Collect while the line is slack. Once the tow starts, free the load with a Spillway call or destroy the Picker."],
	"kite":["A pilot carries duplicate orders to the filling clerk. The wing cuts across bends, dry ground and flooded banks.",
		"Trace the flight line to the landing strip. A stopped convoy cannot hold a wing."],
	"crawler":[Game.AUGER_ROLE,Game.AUGER_COUNTER+" Watch its dust trail. It surfaces before the depot."],
	"boss":["The first crush deploys four guard plates once. At RAM IN, keep firing before the 3 s rush.",OPENING],
	"tipper":["The quarry sends road stone under a split cover. Chalk hangs for 3 s and slows long shots.",
		"Keep direct fire within 3 m or use a Stovepipe to shoot over the dust."],
	"rake":["At CHALK IN, dust covers both grades after 2.5 s. Cover the merge with a close post.",OPENING],
	"flatbed":["The yard crew claims a wreck for 2.5 s. After the bed drops, the same cab leaves as a Buggy with its damage intact.",
		"Soak the truck or destroy it, then collect the load. Each flatbed gets one attempt."],
	"jack":["One loose load 1.65–3.1 m ahead fills the rack. At LIFT NOW, bank it within 2.5 s to deny eight plates.",OPENING],
	"tender":["Harbour pilots carry the gate key. Their launch tractor passes traffic at 5.25 m/s on flooded banks and waits to merge.",
		"Dry the bank before the convoy arrives. A Tender already afloat needs a clear space to rejoin."],
	"tug":["At FLOOD IN, the gates open after 2.5 s and flood every bank for 10 s. Pump one bank to hold it dry.",OPENING]
}

const TOWER_TIPS={
	"repeater":"The old checkpoint still has two guards on shift. Give their watch deck a long view down the queue.",
	"comb":"The crossing gang works from a verge. Put the reel beside the stretch where the queue should start.",
	"mortar":"Behind cover the blast radius halves and reloading takes longer. Follow the brake lights to find a queue.",
	"winch":"Press R to reel in %s s. Manual salvage disables reeling. Quick winch takes 1 s and pays up to %d scrap per load."%[Game.REEL_SECONDS,Game.WRECK_BASE],
	"sight":"Surveyors need a clear view. A wall or a curtain of chalk can cost the crew its hold.",
	"pitch":"The kiln crew draws heating oil from a bowser. Lift a loose load before the first scorch takes a quarter of its value.",
	"flak":"At the Pass, sign out Cloudburst at the register. Both flights cross the junction, even after the wind shifts.",
	"rack":"The rail fitters sign for each port delivery. A burst spent on an escort leaves an empty rack for the next tanker.",
	"watch":"The watch calls sightings through chalk. Put the lamp where the next crew loses its view.",
	"standpipe":"Wash water returns to the sump. Press S for a surge. The valve resets after 4 s and locks at one water."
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

# List cells and inspection panes share the dock's geometry and lighting.
# Only the inspection panes receive the full-screen colour grade.
var _portraits:=Rigs.PortraitCache.new()

class Detail extends Sprite2D:
	var cell:Rigs.PortraitCell
	var camera:Camera3D

	func _init(atlas:SubViewport,finish:ShaderMaterial):
		cell=Rigs.PortraitCell.new(atlas)
		camera=cell.camera
		add_child(cell)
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
		cell.frame(atlas,slot,pixels)

var _details:Array[Detail]=[]
var _reserve:="water"

func _ready():
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	if app.guide_origin in ["","pause"]: _reserve=app.game.reserve_id
	elif app.guide_origin=="route": _reserve=app.reserve_id
	_index()
	get_window().size_changed.connect(queue_redraw)
	for i in 2:
		var detail:=Detail.new(app.rigs.portraits,app.ink)
		add_child(detail)
		_details.append(detail)
	add_child(menu_cursor)
	draw.connect(menu_cursor._refresh)
	queue_redraw()

func _insert(group:int,key:String,data:Dictionary):
	if key in pages[group]:return
	pages[group].append(key)
	if app.profile.knows(key):
		entries[key]=data

func _index():
	var unit:=HUD.Reserve.unit(_reserve)
	var cost:="1 "+unit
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
				"stats":[["BASE HP",str(v.hp)],["BASE SPEED","%s m/s"%v.speed],["KILL SCRAP","+%d"%v.reward],[HUD.Reserve.short_name(_reserve)+" LOST",str(v.damage)]],
				"head":"ON THE ROAD","text":notes[0].replace("water orders",unit+" orders"),"sub":"COUNTER","tip":notes[1]})
	# Loadout order changes every run. The inspector always uses roster
	# order so even an unequipped discovery keeps its correct portrait.
	var registry:=Game.new()
	var on_line:bool=app.game!=null and app.game.line_contract>=0
	if on_line:
		registry.line_contract=app.game.line_contract
		registry.postings=app.game.postings
	var types:=Game.TYPES.keys()
	for i in types.size():
		var key:String=types[i]
		var spec:=registry.tower_spec(key)
		var stock:=registry.tower_stats(key,1)
		var title:String=spec.name
		var tip:String=TOWER_TIPS[key]
		if key=="comb" and on_line:tip="A strip resets after three vehicles. Q1 refills in any gap and stops Pinch cabs sprinting."
		if key=="winch" and on_line:tip="Cover the same bend with a Ratchet. Slowing the Bowser gives the gun more time."
		var rows:=[["BUILD","%d scrap"%spec.cost],["RANGE","%s m"%stock.range],
			["BASE HIT",str(stock.base_damage)],["CYCLE","%s / s"%stock.rate]]
		if key=="watch":rows[2]=["SIGHTING","+30% / +40%" if on_line else "+30%"]
		if key=="comb":
			rows[2]=["CROSSINGS","3"]
			rows[3]=["RESET","1 s gap"]
		_insert(2,"t:"+key,{"title":title,"tag":"Crew %02d    /    %s"%[i+1,Shift.source(i)],"slot":HUD.tower_slot(i),
			"stats":rows,"head":"AS ISSUED" if on_line else "AS ISSUED     /     LEVEL 1","text":spec.description.replace("one water","one "+unit),
			"sub":"SHIFT NOTES","tip":tip.replace("one water","one "+unit)})
		for branch in 2:
			var path:Dictionary=registry.tower_paths(key)[branch]
			var second:=registry.field_stats(key,4,branch) if on_line else registry.tower_stats(key,2,branch)
			var third:=registry.field_stats(key,6,branch) if on_line else registry.tower_stats(key,3,branch)
			var first_label:="QE"[branch]+"1" if on_line else "LEVEL 2"
			var last_label:="QE"[branch]+"3" if on_line else "LEVEL 3"
			var effect:=["BASE HIT","%d / %d"%[second.base_damage,third.base_damage]]
			if key=="watch":effect=["SIGHTINGS","%s / %s per s"%[second.rate,third.rate]]
			if key=="comb":
				effect=["CROSSINGS","%d / %d%s"%[second.crossings,third.crossings," heavy" if branch==1 else ""]]
			var second_note:String=HUD.FieldPerks.describe(key,branch,false) if on_line else path.description
			var third_note:String=HUD.FieldPerks.describe(key,branch,true) if on_line else path.cap_description
			if key=="winch" and branch==0 and not on_line:
				second_note+=". Safety cable limits High line to one mark."
				third_note+=" Safety cable adds 1.5 s to Picker hooks in reach."
			_insert(2,"b:%s:%d"%[key,branch],{"title":path.name,"tag":title+"   /   "+"QE"[branch],
				"slot":HUD.tower_slot(i,branch),"branch":branch,
				"stats":[[first_label,"%d scrap"%(second.stage_cost if on_line else stock.upgrade_cost)],
					[last_label,"%d scrap"%(third.stage_cost if on_line else second.upgrade_cost)],
					["RANGE","%s / %s m"%[second.range,third.range]],effect],
				"head":first_label+"    /    "+path.name,"text":second_note,
				"sub":last_label+"    /    "+path.cap_name,"tip":third_note})
	_equipment("Spillway","Spillway","All stops","B","28 s cooldown","60 scrap","Slows traffic",
		"Press B and click anywhere on the road to slow traffic, break a tow or stop a repair.",
		"A flood can also stop a ram. Backflush doubles the duration and the scrap cost.")
	if app.game and app.game.line_contract>=0:
		_equipment("CREW","Wreck salvage","All stops","Click","During a wave","No cost","Up to 42 scrap",
			"Click to take the current price. A light cab crossing a wreck can raise its value. Pickers and heavy trucks can cost you the load.",
			"Loose wrecks pay at wave clear. Only clicks count toward Hand salvage.")
	else:
		_equipment("CREW","Auto scrap","All stops","V","Take or toggle","No cost","3 clear seconds",
			"V takes loose wrecks between waves. Otherwise V toggles automatic collection. Hand collection challenges disable both.",
			"Pickers, flatbeds and heavies within 5 m behind stop the clock. In chalk, crews stay inside the fan arc.")
		_equipment("REPAIR","Depot repair","All stops","J","From wave 5","3 in stock","+"+cost,
			"Patch a damaged tank before or during a wave. The depot cannot hold more than its starting supply.",
			"Stock costs %d, %d, then %d. Overtime adds a %d-scrap seal after waves 15, 20, 25… Portable kit once, Crew van none."%(Game.REPAIR_PRICES+[Game.RETURN_REPAIR]))
	_equipment("FAN","Crosswind fan","Limekiln Cut","Auto","Each wave","No cost","5.2 s sweep",
		"The fan sweeps between the high and rail grades, clearing chalk at the scales.",
		"Cover the grade away from the wind. Fixed bearing keeps the fan on the high grade.")
	_equipment("CRANE","Yard crane","Salt Exchange","C","Once a wave","No cost","%d scrap"%Game.WRECK_CAP,
		"Select the crane, then click a loose wreck. Lift before a crush. A scorched load has already lost value.",
		"Free a claimed load first. Gates close south to north. Freight waits for cabs and trailers on the tracks.")
	_equipment("PUMP","Sump pump","Low Tide Works","C","Once a wave","No cost","16 seconds",
		"Keep one bank dry, even before a rise. The pump leaves Spillway water in the road.",
		"Pump bank 2 to close the passing lane under the bridge. The tide never reaches the upper deck.")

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

func navigate(event:InputEvent,main:=false)->bool:
	return menu_cursor.handle(self,event,main)

func _input(event):
	if _closed:return
	if navigate(event):return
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
			KEY_LEFT,KEY_PAGEUP:turn(page-1)
			KEY_RIGHT,KEY_PAGEDOWN:turn(page+1)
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
	draw_mesh(app.overlay.plate_mesh(r,paint,5,_visible_plates),null)

func _txt(x,y,text:String,px:int,paint:=PAPER,face:Font=TITLE,width:=-1.):
	text=Words.text(text)
	if text_probe.is_valid():text_probe.call(face,Vector2(x,y),text,HORIZONTAL_ALIGNMENT_CENTER if width>0 else HORIZONTAL_ALIGNMENT_LEFT,width,px,_view)
	draw_string(face,Vector2(x,y),text,HORIZONTAL_ALIGNMENT_CENTER if width>0 else HORIZONTAL_ALIGNMENT_LEFT,width,px,paint,
		HUD.JUSTIFY,TextServer.DIRECTION_AUTO,TextServer.ORIENTATION_HORIZONTAL,get_viewport().get_oversampling()*_view.get_scale().x)

func _rivet(p:Vector2):
	draw_circle(p,4,DARK,true,-1.,true)
	draw_circle(p-Vector2(0,1),3,EDGE,true,-1.,true)
	draw_line(p-Vector2(2,0),p+Vector2(2,-2),IVORY,1,true)

func _lock(p:Vector2,paint:Color):
	draw_arc(p-Vector2(0,2),5,PI,TAU,9,paint,2,true)
	draw_rect(Rect2(p-Vector2(8,2),Vector2(16,11)),paint)
	draw_circle(p+Vector2(0,3),2,WELL,true,-1.,true)

var _visible_plates:Array[ArrayMesh]=[]

func _draw():
	_visible_plates.clear()
	for detail in _details:detail.hide()
	controls.clear()
	draw_rect(HUD.Frame.bounds(),Color("080e11ce"))
	var scale_:float=app.overlay.menu_zoom()
	_view=Transform2D(0,Vector2.ONE*scale_,0,CENTER*(1.-scale_))
	draw_set_transform_matrix(_view)
	_slab(PANEL.grow(6),DARK,13)
	_slab(PANEL.grow(3),EDGE,11)
	_slab(PANEL,INK,10)
	_plate(Rect2(88,32,1104,48),LID)
	HUD.stationery(self,Vector2(128,56),16)
	_txt(160,66,"FIELD GUIDE",28,PAPER)
	var edition:="QUICK PLAY"
	if app.guide_origin in ["","pause"]:edition=app.game.map.title.to_upper()
	_txt(360,63,edition+"    /    WATERWORKS UNION",17,AQUA)
	var count:int=pages[1].size()+pages[2].size()+pages[3].size()
	_txt(912,64,"%02d    /    %02d    RECORDED"%[entries.size(),count],18,SUB,TITLE,264)
	for i in TAB_NAMES.size():
		var r:=Rect2(96+272*i,88,264,ROW_HEIGHT)
		var hot:=_control("tab"+str(i),r)
		var active:=i==page
		_slab(r,ENAMEL if active else (IRON if hot else STEEL),3)
		var p:=r.position
		draw_rect(Rect2(p+Vector2(9,8),Vector2(26,26)),WELL)
		_txt(p.x+9,p.y+27,str(i+1),17,AQUA if active else IVORY,TITLE,26)
		_txt(p.x+46,p.y+29,TAB_NAMES[i],21,PAPER if active else IVORY)
		if i:_txt(p.x+184,p.y+27,"%02d / %02d"%[_count(i),pages[i].size()],16,PAPER if active else SUB,TITLE,63)
		if active or hot:draw_rect(Rect2(p.x+1,r.end.y-2,r.size.x-2,2),AQUA)
	if page==0:_basics()
	else:
		_roster()
		if selected in entries:_detail(entries[selected])
		else:_sealed()
	draw_line(Vector2(96,592),Vector2(1176,592),EDGE,1)
	for i in 4:
		var hint:String=["1–4    SECTIONS","LEFT / RIGHT    CHANGE SECTION","UP / DOWN    BROWSE" if page else "H / L    CLOSE GUIDE","TAB    FOCUS     /     ENTER    SELECT"][i]
		_txt(96+272*i,616,hint,16,IVORY,TITLE,264)
	_plate(FOOTER,ENAMEL if _control("back",FOOTER) else IRON)
	_txt(FOOTER.position.x,FOOTER.position.y+26,"ESC    /    BACK",17,PAPER,TITLE,FOOTER.size.x)
	_portraits.finish()

func _basics():
	# The general rules stay available even on a brand new profile.
	var notes=[
		["HOLD THE DIESEL DEPOT","Each raider takes diesel. Keep one drum to the end. Standpipe surges use diesel. Spells cost scrap."] if _reserve=="fuel" else ["HOLD THE WATER DEPOT","Raiders take water at the depot. Stop every convoy. Lose the last water and the pumps stop."],
		["STAFF THE ROAD","Choose crews before departure. Build during a wave or take your time between convoys. Inspect a crew to pick its refit."],
		["READ THE QUEUE","The strongest slow wins. After %d seconds lost, a hot engine resists slows. Arrows point to threats off screen."%Game.DELAY_LIMIT],
		["SALVAGE","Light traffic raises wrecks to %d scrap. Click before a heavy or Picker arrives. Safe wrecks pay at wave clear."%Game.WRECK_CAP],
		["KEEP A RECORD","Meet vehicles, place crews and fit each branch to record it here. Discoveries stay with the union across shifts."]]
	if app.guide_origin in ["","pause"] and app.game.line_contract>=0:
		var unit:=HUD.Reserve.unit(_reserve)
		var goal:="Hold %d waves."%app.game.waves.size() if not app.game.overtime else "Hold as long as you can."
		notes[0][1]="Raiders take %s at the depot. %s At zero you lose."%[unit,goal]
	if app.guide_origin in ["","pause"] and app.game.spell_count>1:
		var spells:="B slows a queue. A blasts a group."
		if app.game.spell_count>2:spells+=" Z blocks one lane."
		notes[4]=["OPTIONAL SPELLS",spells+" Press the key and click the road. Each use costs scrap."]
	for i in notes.size():
		var y:=144+i*88
		_txt(104,y+20,"%02d"%(i+1),18,EDGE)
		_txt(144,y+20,notes[i][0],19,GOLD)
		_paragraph(144,y+46,notes[i][1],512,17)
		if i<notes.size()-1:draw_line(Vector2(144,y+76),Vector2(656,y+76),IRON)
	_slab(Rect2(680,144,496,436),WELL)
	_txt(704,176,"CONTROLS",21,IVORY)
	var keys=[
		["1–6","Choose a crew from the dock"],["SPACE","Start the next convoy"],["T","Cycle target priority"],
		["Q / E","Choose a refit"],["B","Spend scrap to slow traffic or cut a tow"],
		["F","Toggle speed"],["M","Toggle sound"],
		["P","Pause or resume"],["H","Open quick help"],["ESC","Cancel or go back"],
		["PAN","Arrows, middle drag or two-finger scroll"],
		["ZOOM","Wheel, pinch, + − or click %"],["HOME / 0","Return to the whole map"]]
	for i in keys.size():
		var y:=192+i*26
		_slab(Rect2(704,y,96,24),IRON,3)
		_txt(704,y+18,keys[i][0],15,PAPER,TITLE,96)
		_txt(816,y+18,keys[i][1],17,PAPER,BODY)
	_txt(704,558,"Inspect a crew with a click. Right-click or Control-click to cancel.",16,SUB,BODY)

func _paragraph(x:int,y:int,text:String,width:int,px:=18):
	text=Words.text(text)
	draw_multiline_string(BODY,Vector2(x,y),text,HORIZONTAL_ALIGNMENT_LEFT,width,px,3,PAPER,
		TextServer.BREAK_MANDATORY|TextServer.BREAK_WORD_BOUND,HUD.JUSTIFY,TextServer.DIRECTION_AUTO,
		TextServer.ORIENTATION_HORIZONTAL,get_viewport().get_oversampling()*_view.get_scale().x)

func _roster():
	# Keep every discovery on the page. Issue and both refits are the
	# same size, with one family per row, even when still locked.
	var items:Array=pages[page]
	var columns:=3 if page==2 else 2
	var step:=480/columns
	for i in items.size():
		var row:=int(i/columns)
		var col:=i%columns
		var r:=Rect2(96+col*step,144+row*(ROW_HEIGHT+4),step-8,ROW_HEIGHT)
		_row(items[i],r,page==2 and col!=0)
	if page!=2:
		var start:=144+int((items.size()+1)/2)*44+16
		draw_line(Vector2(96,start),Vector2(568,start),IRON)
		_txt(96,start+32,"FIELD RECORD",17,AQUA)
		_paragraph(96,start+60,"A vehicle is filed the first time it joins a convoy." if page==1 else "Equipment is filed when you reach the stop that issues it.",464,18)

func _row(key:String,r:Rect2,compact:bool):
	var p:=r.position
	var center:=r.get_center()
	if not entries.has(key):
		var light:=Color("879a96")
		draw_rect(r,STEEL if not compact else LID)
		if compact:_lock(center,light)
		else:
			_lock(Vector2(p.x+24,center.y),light)
			_txt(p.x+48,center.y+6,"UNSEEN",15,light)
		return
	var item:Dictionary=entries[key]
	var active:=selected==key
	var hot:=_control(key,r)
	draw_rect(r,ENAMEL if active else (IRON if hot else (LID if compact else STEEL)))
	if hot or active:
		draw_rect(Rect2(r.position,Vector2(3,r.size.y)),AQUA)
	var title:String=item.title.to_upper()
	if compact:
		var px:=HUD.fit_size(title,TITLE,16,int(r.size.x)-16)
		_txt(p.x+8,center.y+6,title,px,PAPER if active else SUB,TITLE,r.size.x-16)
	else:
		_art(item,Vector2(p.x+24,center.y),36)
		var px:=HUD.fit_size(title,TITLE,17,int(r.size.x)-56)
		_txt(p.x+48,center.y+6,title,px,PAPER)

func _sealed():
	var center:=Vector2(880,304)
	_drawing_ground(Rect2(584,144,592,436),center)
	draw_circle(center,44,IRON,true,-1.,true)
	draw_circle(center,39,WELL,true,-1.,true)
	_lock(center,SUB)
	_txt(584,432,"NO ENTRIES YET",25,PAPER,TITLE,592)
	var line:String=["","Entries open when a vehicle reaches the road.","Place a crew or fit a branch to record it.","Encounter equipment on the line to record it."][page]
	_txt(584,464,line,19,SUB,BODY,592)

func _drawing_ground(r:Rect2,hub:=Vector2.ZERO):
	_slab(r,WELL)
	for i in range(12,int(r.size.x),20):
		draw_line(r.position+Vector2(i,6),r.position+Vector2(i,r.size.y-6),Color("2a3537"))
	for i in range(12,int(r.size.y),20):
		draw_line(r.position+Vector2(6,i),r.position+Vector2(r.size.x-6,i),Color("2a3537"))
	var c:=r.get_center() if hub==Vector2.ZERO else hub
	for i in 4:
		var angle:=i*PI/2
		draw_arc(c,78,angle+.08,angle+1.49,30,EDGE,1,true)
		draw_line(c+Vector2.from_angle(angle)*72,c+Vector2.from_angle(angle)*85,EDGE)
	for p in [r.position+Vector2(10,10),r.end-Vector2(10,10)]:_rivet(p)

func _detail(item:Dictionary):
	var accent:Color=ACCENTS[page]
	var title:String=item.title.to_upper()
	var tag:String=item.tag.to_upper()
	_txt(592,176,title,HUD.fit_size(title,TITLE,27,336),PAPER)
	draw_rect(Rect2(592,184,112,2),accent)
	_txt(936,176,tag,HUD.fit_size(tag,TITLE,17,240),accent,TITLE,240)
	_drawing_ground(Rect2(592,200,272,184))
	if item.has("branch"):
		_art(item,Vector2(664,272),124,2)
		_art(item,Vector2(792,272),124,3)
		_txt(600,368,"LEVEL 2",16,IVORY,TITLE,128)
		_txt(728,368,"LEVEL 3",16,IVORY,TITLE,128)
	else:
		_art(item,Vector2(728,292),172)
	for i in 4:
		var stat:Array=item.stats[i]
		var y:=200+i*48
		_txt(880,y+26,stat[0],16,SUB)
		_txt(1016,y+26,stat[1],19,accent,TITLE,160)
		draw_line(Vector2(880,y+40),Vector2(1176,y+40),IRON)
	_txt(592,416,item.head.to_upper(),18,accent)
	_paragraph(592,440,item.text,576)
	_txt(592,504,item.sub.to_upper(),18,accent)
	_paragraph(592,528,item.tip,576)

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
		_portraits.draw(self,app.rigs.portraits,src,box,_view,app.rigs.size.x/1280.)

# Painted machinery plates use the same 100-unit cells as the vehicle atlas.
func _bar(a:Vector2,b:Vector2,width:float,paint:Color):
	draw_line(a,b,DARK,width+3,true)
	draw_line(a,b,paint,width,true)
	var rim:=a.direction_to(b).orthogonal()*width*.28
	draw_line(a+rim,b+rim,paint.lightened(.4),width*.18,true)

func _wheel(p:Vector2,r:float,paint:Color):
	draw_circle(p,r+2,DARK,true,-1.,true)
	draw_circle(p,r,paint,true,-1.,true)
	draw_circle(p,r*.67,IRON,true,-1.,true)
	for i in 5:
		var v:=Vector2.from_angle(i*TAU/5-.4)
		draw_line(p,p+v*r*.8,paint,r*.19,true)
	draw_circle(p,r*.32,DARK,true,-1.,true)
	draw_circle(p,r*.18,IVORY,true,-1.,true)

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
				for y in [55,76]:draw_circle(Vector2(x,y),2,INK,true,-1.,true)
			_wheel(Vector2(49,37),25,RED)
			for p in [Vector2(86,80),Vector2(94,74)]:
				draw_colored_polygon([p-Vector2(4,0),p-Vector2(0,9),p+Vector2(4,0)],AQUA)
				draw_circle(p,4,AQUA,true,-1.,true)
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
			draw_arc(Vector2(70,26),12,-.15,4.75,18,DARK,12,true)
			draw_arc(Vector2(70,26),12,-.15,4.75,18,STEEL,8,true)
			_bar(Vector2(14,48),Vector2(30,20),17,IRON)
			_slab(Rect2(9,59,83,26),DARK)
			_slab(Rect2(11,61,79,22),RED,4)
			for i in 4:draw_line(Vector2(24+17*i,61),Vector2(14+17*i,80),GOLD,6,true)
			for x in [17,84]:_rivet(Vector2(x,73))
		"CRANE":
			_bar(Vector2(11,83),Vector2(55,83),13,STEEL)
			_bar(Vector2(27,77),Vector2(27,24),16,RED)
			_bar(Vector2(28,42),Vector2(69,22),6,STEEL)
			_bar(Vector2(11,23),Vector2(91,23),14,GOLD)
			for i in 5:draw_line(Vector2(18+i*14,29),Vector2(25+i*14,17),INK,5,true)
			_slab(Rect2(20,44,34,25),DARK)
			_slab(Rect2(22,46,30,21),GOLD)
			draw_rect(Rect2(30,49,18,10),TEAL)
			draw_rect(Rect2(31,49,16,3),AQUA)
			for x in [75,81]:
				draw_line(Vector2(x,30),Vector2(x,59),STEEL,2,true)
			_wheel(Vector2(78,52),7,RED)
			draw_arc(Vector2(76,66),8,-PI*.5,PI*.98,14,WHITE,4,true)
		"PUMP":
			_bar(Vector2(13,81),Vector2(83,81),10,STEEL)
			_bar(Vector2(51,55),Vector2(93,55),15,TEAL)
			_bar(Vector2(23,55),Vector2(23,19),15,TEAL)
			_bar(Vector2(15,21),Vector2(32,21),6,STEEL)
			_slab(Rect2(48,27,35,48),IRON)
			for y in [34,44,54,64]:_bar(Vector2(49,y),Vector2(81,y),6,RED)
			_wheel(Vector2(37,52),27,GOLD)
			_wheel(Vector2(37,52),11,STEEL)
			draw_arc(Vector2(37,52),20,PI*.95,PI*1.42,8,WHITE,2,true)
