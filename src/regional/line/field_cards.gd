extends "res://src/regional/ledger.gd"
## Main 06 field book. The station supplies already-issued identifiers only.
## Keep the stable crew or vehicle key separate from call signs and wave codes.
signal closed

# Title, field observation, response, practical limit or timing cue.
# One action on first sight. The observations and exceptions stay in the guide.
const Aid=preload("res://src/spell_notes.gd")
const SPELLS=Aid.CARDS
const FIRST:={
	"v:breaker":"Clear the lead before the Breaker shoves a jam forward.",
	"v:chief":"Stop the black car before it waves an escort past the queue.",
	"v:draw":"Break off the trailers before they take diesel.",
	"v:bike":"Put a Ratchet near the exit to catch bikes that slip past queues.",
	"v:buggy":"Aim Stovepipe at a bend where Buggies bunch up.",
	"v:hauler":"Collect wrecks before the tanker crushes them.",
	"v:scrapper":"Stop the Picker before it tows your scrap away.",
	"v:kite":"Cover the flight path with Cloudburst.",
	"v:crawler":"Fit the Listening set to hit the Auger when it digs at "+Game.AUGER_THRESHOLD+".",
	"v:boss":"Keep the last bend under fire while the ram charges.",
	"v:tipper":"Aim the fan across the road to clear the dust.",
	"v:rake":"Clear the dust where the two roads join.",
	"v:chain":"Use Line gang to cut off the water carts.",
	"v:dredger":"Take the loose load on the west bank before the dredger grabs it.",
	"v:dray":"Open the blinds as the covered cab passes.",
	"v:service":"Use Cloudburst to stop the flying mechanic from repairing a truck.",
	"v:press":"Strip the felt with Rag picker before the press turns the corner.",
	"v:flatbed":"Take wrecks before this truck turns one into a Buggy.",
	"v:jack":"Clear the road so the jack cannot use wrecks for armour.",
	"v:tender":"Pump a bank dry to stop this truck going round a jam.",
	"v:tug":"Keep the pump ready for a flood across all three banks.",
	"v:sling":"Open the sling before the ferry delivers an armoured load.",
	"v:shop":"Strip the plates as the workshop pauses at the lift.",
	"v:flush":"Stop the van before it opens the steam valve.",
	"v:boiler":"Keep the boiler from thawing a shortcut for the bikes.",
	"v:pinch":"Use Stop block to prevent a sprint out of the queue.",
	"v:carrier":"Use Rag picker to uncover the cab behind this one.",
	"v:bladder":"Drain the spare water bags with Stand scale.",
	"v:raft":"Pull down its floats with Mooring post.",
	"v:sled":"Strip the skis with Gritter before the rider reaches steam.",
	"t:repeater":"Catch fast bikes one at a time with Ratchet.",
	"t:comb":"Lay a strip where slowing the first truck will hold up the rest.",
	"t:mortar":"Cover a bend so one blast hits several trucks.",
	"t:winch":"Hold a truck or pull in a wreck with the same cable.",
	"t:sight":"Give Long sight a clear view of a heavy truck.",
	"t:pitch":"Burn a queue at a bend but collect the wrecks first.",
	"t:flak":"Cover the flight path to bring down Gliders.",
	"t:rack":"Break heavy armour so faster crews can finish the job.",
	"t:watch":"Light up hidden vehicles for nearby crews.",
	"t:standpipe":"Push riders back into the queue.",
	"t:gang":"Cut the water carts off a Chain tractor.",
	"t:bell":"Ring the bell so a nearby crew can see a hidden cab.",
	"t:scale":"Open the sling before the load reaches the ferry.",
	"t:condenser":"Clear steam so nearby crews can see.",
	"t:block":"Stop a Pinch cab before it sprints through the crossing.",
	"t:sorter":"Pull off the felt to expose the cab.",
	"t:decant":"Drain extra water bags before the cart reaches the depot.",
	"t:capstan":"Pull down a van’s floats to slow it.",
	"t:grit":"Strip the skis from an Ice runner before the next steam cloud.",
	"t:blade":"Cut armour where heavy trucks slow down.",
	"t:nest":"Cover a group of light vehicles with several gunners."
}
const CARDS:={
	"v:breaker":["Breaker","The convoy crew salvaged a rail buffer. After 1 s in a jam it shoves the cab ahead.","Aim a Stovepipe at the queue before the shove.","Leave a post beyond the bend to catch a cab that gets pushed through."],
	"v:chief":["Road boss","The road boss waves one escort past a jam. Look for a flag on the black car.","Cover the far end of the queue to catch passing escorts.","Each car can give the signal once."],
	"v:draw":["Last Draw","The Board sent a train for diesel. Every attached tank lets the cab haul more.","Bring down the cab or strip off a trailer.","Only the last tank is exposed. Detached tanks leave scrap."],
	"v:bike":["Runner","A courier on a light bike carries the first draw order. Riders pass queues on the shoulder.","A Ratchet can follow a bike around a bend.","Cover the outside of the turn. A queue alone will not stop a rider."],
	"v:buggy":["Buggy","The tanker escort brakes hard in a jam. From wave 3 its striped tailboard lifts at the first stop.","A Stovepipe can hit the whole queue.","The brake opens once. Watch for the next cab to catch up."],
	"v:hauler":["Bowser","An empty tanker shoves cabs ahead and crushes loose wrecks. Stop it to get a wreck of your own.","A Tow hook buys a Ratchet more time on the same cab.","Collect the scrap before the next heavy arrives, or keep the wreck to slow riders."],
	"v:scrapper":["Picker","A recovery truck stops to hook a loose wreck. When it pulls away, the scrap goes with it.","Click the wreck within 2 s, or 3 s on Relief. Once in tow, stop the Picker.","Destroy the Picker to drop the wreck, or spend scrap on a Spillway to cut its tow."],
	"v:kite":["Glider","A pilot carries orders over dry ground and open water. No queue can hold a wing.","A Ratchet or Cloudburst can hit Gliders.","Follow the flight line across the bend. Two wings together suit Cloudburst."],
	"v:crawler":["Auger",Game.AUGER_ROLE,Game.AUGER_COUNTER,"Watch the dust trail. It waits for clear road to dig and surfaces before the depot."],
	"v:boss":["Toll collector","The Board collects its toll with a heavy ram. The first wreck it crushes gives it four plates.","Take loose wrecks before the cab arrives.","Keep crews on the final approach. A Spillway can also interrupt the ram."],
	"v:tipper":["Lime tipper","Chalk leaks from the quarry bed. For 3 s it hides the convoy from distant posts.","Aim the fan across the weighbridge before the wave.","A crew within 3 m can still see the cab."],
	"v:rake":["Kiln rake","The quarry machine blows chalk across both approaches at once.","Aim the fan through the merge before dispatch.","Place a crew near the road so it can still see through the chalk."],
	"v:chain":["Chain tractor","Two water carts shield a tractor. Each adds four plates and room for more water.","Hire a Line gang west of the lock.","Bank the cart for scrap or leave it on the road to hold traffic."],
	"v:dredger":["Lock dredger","A loose load on the west bank gives the dredger a tow across the cut in just 1 s.","Take the marked load within 2.5 s.","With the west bank clear, save the capstan to hold the crossing."],
	"v:dray":["Covered dray","A covered cab that slips through a closed row stays hidden until the junction.","Open its row once while it passes the blinds.","If you miss the window, a Spillway can strip the cover."],
	"v:service":["Patch balloon","A mill fitter drifts over queues and strips under sewn felt. One repair restores 34% of a Bowser’s health.","Cloudburst and Full gallery hit the balloon.","Knock off interrupts the repair. A Spillway can also break the line."],
	"v:press":["Felt press","The press can wrap itself in four layers of felt behind the court blinds.","Open the court before the press arrives.","If the wrap holds, use rapid hits to tear through it."],
	"v:flatbed":["Recovery flatbed","The truck claims one wreck. After 2.5 s the load drives on as a Buggy with the same damage.","Stop the flatbed or collect the wreck before it arrives.","There is only one rebuild attempt per truck."],
	"v:jack":["Rail jack","A loose wreck ahead of the jack can fill its rack with eight plates.","Lift the marked wreck with the yard crane.","You have 2.5 s from the lift warning. Keep a crane call in hand."],
	"v:tender":["Amphibious tender","The tender takes to flooded ground to pass a queue. It needs space to merge back in.","Pump the bank before it arrives.","If the tender is already afloat, cover the road where it rejoins."],
	"v:tug":["Gate tug","The harbour crew can force every bank under water for 10 s.","Cover the ends of the flooded banks to catch passing Tenders.","If the gates open, pump one bank dry to close that passing route."],
	"v:sling":["Sling carrier","The sling screens the truck on the way down. A sealed load lands with six plates and takes 4 diesel.","Inspect it with a Checkweigher before landing.","The lift brake also opens a sling. An open sling takes just 2 diesel."],
	"v:shop":["Floating workshop","The harbour crew bolts on twelve plates while the cradle stops. Its tanks can drain a full wave’s diesel.","Keep the ferry brake for the 2 s stop.","Set a Checkweigher to Strongest to catch the same warning."],
	"v:flush":["Service van","The fitter stops on the north road. If the valve opens, both ponds steam for 6.4 s.","Stop the van during its 2.2 s pause.","Keep Backwash ready. A Spillway can also interrupt the van."],
	"v:boiler":["Travelling boiler","The boiler stops on the middle road. A thaw gives Runners a fast lane along the south bank.","Stop the boiler during its 3.2 s pause.","Keep a heavy hitter on the middle road and cover the south lane with a Ratchet."],
	"v:pinch":["Pinch cab","Lock pilots built short cabs to fit the crossing. If held in a queue, a cab sprints off the far end.","A Stop block can prevent the sprint.","Cover the far road too. The sprint lasts 2.4 s."],
	"v:carrier":["Felt carrier","The mill crew unrolls felt over a following cab. Direct fire loses sight of it for 3 s.","A Rag picker strips the roll from the carrier.","Keep a Stovepipe in reach. Its blast can still hit the covered cab."],
	"v:bladder":["Skin cart","A jam gives the crew time to unfold spare skins. The cart takes 4 water instead of 2.","A Stand scale drains the cart down to 1 water.","Place it before the queue. The open skins hide the driver from Ratchets."],
	"v:raft":["Pontoon van","Raised floats shield this van on flooded banks at the Works and from the ferry lift to the last bend at the dock.","A Stovepipe can still reach a shielded van.","Pump a bank dry or use a Mooring post to fold the floats down."],
	"v:sled":["Ice runner","A courier on skis kicks up snow. Steam makes the rider faster. Spray blinds Ratchets beyond 4 m.","A Gritter strips the skis for good.","A jam or a wash stops the spray for a shorter time."],
	"t:repeater":["Ratchet","A salvaged gate sensor follows one cab at a time.","Runners on the shoulder and Gliders over the road.","Give the crew a long view. Switching targets slows its fire."],
	"t:comb":["Road comb","A passing axle trips the strip. The reel pulls it back to reset.","The front cab in a fast convoy. Slow it to hold up the rest.","Choose a bend already covered by another post. The strip needs a gap after three hits."],
	"t:mortar":["Stovepipe","Quarry crews plot one blast across a patch of road. It takes time to land.","Packed vehicles in a slow queue.","Cover halves the blast radius. Choose the Listening set to hit Augers underground."],
	"t:winch":["Tow hook","Recovery fitters use the same cable to hold a moving truck or pull in a wreck.","Bowsers on the move and Pickers closing on your scrap.","Fully upgrade the second branch to slow trucks while collecting wrecks."],
	"t:sight":["Long sight","Surveyors track a heavy cab along a clear stretch of road.","Bowsers that stay in view for at least three hits.","A switch costs focus. Gliders pass above its reach."],
	"t:pitch":["Pitch pot","Kiln hands sweep the verge with a burner. The flame reaches a short stretch of lane.","Riders packed into a turn.","Collect loose scrap first. A scorched wreck loses a quarter of its value."],
	"t:flak":["Cloudburst","Paired listening cups follow aircraft over the road and beyond it.","Gliders and Patch balloons.","Place under the flight line. The crew ignores road traffic until Low pass."],
	"t:rack":["Bottle rack","Rail fitters fire in pairs to break heavy plating. Each hit strips up to four plates.","Armoured tankers and final machines.","Set Strongest. An escort can waste both hits and the reload is long."],
	"t:watch":["Night watch","A signal crew sees through dust and marks cabs so other posts hit 30% harder.","Truck columns screened by chalk.","Put the lamp where two posts can share the target. It deals no damage on its own."],
	"t:standpipe":["Standpipe","The pump crew taps the main to push riders back into traffic.","Light vehicles slipping away from a jam.","Plates resist the push. A surge costs one unit from the depot."],
	"t:gang":["Line gang","Rope makers cut carts off Chain tractors before they reach the lock. Each cut saves 2 water.","Loaded tractors west of the lock.","Away from home they can free a tow or cut a Bowser strap for scrap."],
	"t:bell":["Shift bell","A mill porter calls a hidden cab through the blinds to one nearby crew.","Traffic inside a closed row at the mill.","Keep a partner nearby. At other stops the called crew hits 25% harder."],
	"t:scale":["Checkweigher","A loaded balance opens slings and stops incoming plates before the ferry lands.","Sling carriers and the Floating workshop.","Cover the lift and set Strongest. On other roads it brakes cabs and weighs Bowsers."],
	"t:condenser":["Condenser","A steam-driven fan clears the air so another crew can see the cab.","Cabs on a steaming bend.","Pair with a Ratchet. Away from the ponds, the crew clears chalk and brakes traffic."],
	"t:block":["Stop block","An axle trip sets a brake to stop a Pinch cab from sprinting.","Pinch cabs, Runners and Buggies.","Cover the approach or the exit. The shoe misses heavy traffic and the transfer table."],
	"t:sorter":["Rag picker","Mill hands strip loose felt from a carrier, a covered dray or a layer on the press.","A carrier about to cover the following cab.","Take the wrap before the blinds. A bare Buggy or Bowser can be exposed to harder hits."],
	"t:decant":["Stand scale","The weigh crew drains spare skins, cutting a Skin cart’s draw to 1 water.","Skin carts before they reach a queue.","The scales can also seal one Bowser tank. Leave tractors to the Line gang."],
	"t:capstan":["Mooring post","Harbour hands pull down a Pontoon van’s side floats and brake the cab.","Vans on the ferry lift or crossing a flooded bank.","Keep the cradle in reach. The crew can also brake Runners and Tenders."],
	"t:grit":["Gritter","The winter road crew strips skis from Ice runners, ending their spray and steam sprints.","Ice runners speeding through steam.","It also brakes Runners and Buggies. Keep another post for the boiler."],
	"t:blade":["Blade crew","A Ropewalk fitter salvaged a quarry saw. The boom winds up before dropping on one truck.","Plated trucks and slow road trains.","Cut three plates or deal a heavy hit. Use Road comb to hold a truck in reach. Aircraft fly clear."],
	"t:nest":["Gun nest","Three hands guard the quarry grades from a sandbagged scaffold. They spread out in a group.","Runners and Buggies arriving together.","Cover the merge. Shots bounce off plate. Only Full gallery can reach aircraft."]}

# Share the training camera and the depot kits. Seven slots cover the
# open page and the index, even after browsing the entire archive.
const Photo=preload("res://src/regional/line/training_plate.gd")
var photos:={}
const ROWS:=6
const INDEX_WIDTH:=320
const PANEL_WIDTH:=720
const PANEL_HEIGHT:=528
const CLOSE_RECT:=Rect2(544,656,192,40)
const COPY_X:=192
const SHELF_Y:=128
const PITCH:=48
const ROW_HEIGHT:=40
const FACES:=[20,20,19]
const TEXT_WIDTH:=[496,496,496]
const TAB:=["CREWS","VEHICLES","SPELLS"]
const TAB_WIDTH:=80

const ENDS:=["boss","rake","jack","tug","dredger","press","shop","boiler"]
var archive:=false
var issued:=[]
var sections:=[[],[],[]]
var listing:=[]
var section:=0
var current:=0
var hover_key:=""
var held_key:=""
var sheet_origin:=Vector2.ZERO
var _prefix:=""
var _typed_at:=0

func _init():
	hide()
	z_index=1024
	set_process(false)
	set_process_unhandled_input(false)

func _ready():
	get_window().size_changed.connect(queue_redraw)

func _process(_delta:float):pass
func _unhandled_input(_event):pass

static func record(id:String)->Array:
	return SPELLS[id] if id in SPELLS else CARDS[id]

func show_cards(ids:Array,browse:bool=false):
	if menu_cursor:menu_cursor.clear()
	archive=browse
	sections=[[],[],[]]
	issued=[]
	for id in ids:
		if not id is String or (id not in CARDS and id not in SPELLS) or id in issued:continue
		issued.append(id)
		sections[2 if id in SPELLS else int(id.begins_with("v:"))].append(id)
	for i in 2:
		sections[i].sort_custom(func(a,b):return CARDS[a][0]<CARDS[b][0])
	# Keep the three keys in dock order even on a restored profile.
	sections[2].sort_custom(func(a,b):return Aid.Rules.IDS.find(a.substr(2))<Aid.Rules.IDS.find(b.substr(2)))
	section=0
	for i in sections.size():
		if sections[i]:
			section=i
			break
	listing=sections[section] if archive else issued
	current=0
	_prefix=""
	hover_key=""
	held_key=""
	_layout()
	show()
	queue_redraw()

func dismiss():
	if not visible:return
	hide()
	controls.clear()
	closed.emit()

func first_row()->int:
	return clampi(current-ROWS/2,0,maxi(0,listing.size()-ROWS))

func page_height()->int:
	return PANEL_HEIGHT if archive else 352

# Draw, pointer and keyboard navigation all use these exact rectangles.
# The advance key on a packet changes its label on the last note.
func _layout():
	var pad:=INDEX_WIDTH if archive else 0
	sheet_origin=Vector2(640-(PANEL_WIDTH+pad)/2,344-page_height()/2)
	var x:=sheet_origin.x+pad
	var y:=sheet_origin.y
	var actions:=y+page_height()-64
	controls.clear()
	if archive:
		for i in TAB.size():
			if sections[i]:
				controls["section"+str(i)]=Rect2(sheet_origin.x+24+(TAB_WIDTH+8)*i,y+80,TAB_WIDTH,ROW_HEIGHT)
		for i in range(first_row(),mini(first_row()+ROWS,listing.size())):
			controls["card"+str(i)]=Rect2(sheet_origin.x+24,y+SHELF_Y+(i-first_row())*PITCH,264,ROW_HEIGHT)
	else:
		controls["done"]=Rect2(x+504,actions,192,ROW_HEIGHT)
	if listing.size()>1:
		controls["prev"]=Rect2(x+24,actions,192,ROW_HEIGHT)
		if archive:controls["next"]=Rect2(x+504,actions,192,ROW_HEIGHT)
	controls["close"]=CLOSE_RECT

func select_card(i:int):
	current=wrapi(i,0,listing.size()) if listing else 0
	_prefix=""
	held_key=""
	hover_key=""
	_layout()
	queue_redraw()

func _act(key:String):
	match key:
		"close":dismiss()
		"next":select_card(current+1)
		"prev":select_card(current-1)
		"done":
			if archive or current+1>=listing.size():dismiss()
			else:select_card(current+1)
		"section0","section1","section2":
			var dest:=int(key.right(1))
			if archive and sections[dest]:
				section=dest
				listing=sections[section]
				select_card(0)
		_:
			if key.begins_with("card"):select_card(int(key.trim_prefix("card")))

func _find_name(letter:String):
	# The book contains only issued names, so a failed search cannot
	# expose a crew that has not been signed out yet.
	if not archive or listing.is_empty():return
	var now:=Time.get_ticks_msec()
	if now-_typed_at>900:_prefix=""
	_typed_at=now
	for start:String in [_prefix+letter,letter]:
		for i in listing.size():
			var slot:=(current+i+int(start.length()==1))%listing.size()
			var title:String=record(listing[slot])[0]
			if title.to_upper().begins_with(start):
				select_card(slot)
				_prefix=start
				return
	_prefix=""

func _input(event:InputEvent):
	if not is_visible_in_tree():return
	if navigate(event):return
	get_viewport().set_input_as_handled()
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_ESCAPE:dismiss()
			KEY_LEFT,KEY_UP:_act("prev")
			KEY_RIGHT,KEY_DOWN:_act("next")
			KEY_PAGEUP,KEY_PAGEDOWN:
				var step:=1 if event.keycode==KEY_PAGEDOWN else -1
				for i in range(1,TAB.size()):
					var tab:=wrapi(section+step*i,0,TAB.size())
					if sections[tab]:
						_act("section"+str(tab))
						break
			KEY_ENTER,KEY_KP_ENTER,KEY_SPACE:_act("done")
			KEY_HOME:select_card(0)
			KEY_END:select_card(listing.size()-1)
			_:
				if event.keycode>=KEY_A and event.keycode<=KEY_Z and not (event.ctrl_pressed or event.meta_pressed or event.alt_pressed):
					_find_name(String.chr(event.keycode))
	elif event is InputEventMouse:
		var k:=""
		for id in controls:
			if controls[id].has_point(event.position):
				k=id
				break
		if k!=hover_key:
			hover_key=k
			queue_redraw()
		if event is InputEventMouseButton:
			if event.button_index==MOUSE_BUTTON_LEFT:
				if event.pressed:held_key=k
				else:
					var take:=k!="" and k==held_key
					held_key=""
					if take:_act(k)
				queue_redraw()
			elif event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
				_act("prev" if event.button_index==MOUSE_BUTTON_WHEEL_UP else "next")

static func lines(text:String,size:int,width:int)->PackedStringArray:
	var result:=PackedStringArray()
	var piece:=""
	for word in text.split(" "):
		var full:=word if piece.is_empty() else piece+" "+word
		if not piece.is_empty() and book.get_string_size(full,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>width:
			result.append(piece)
			full=word
		piece=full
	result.append(piece)
	return result

func _portrait(id:String,point:Vector2,span:int,slot:int):
	if id in SPELLS:
		# A stamped keycap in the same blueprint slot as a crew photograph.
		var index:=Aid.Rules.IDS.find(id.substr(2))
		var w:=roundi(span*.72)
		var px:=roundi(w*.84)
		slab(Rect2(point-Vector2.ONE*w*.5,Vector2.ONE*w),INK,4)
		label(point.x-w*.5,point.y+px*.34,Aid.Rules.KEYS[index],px,GOLD,w,heavy)
		return
	if not _can_print:return
	var canvas:=get_viewport_transform()*global_transform
	var pixels:=roundi(canvas.get_scale().x*span)
	if not photos.has(slot):
		photos[slot]=Photo.new()
		add_child(photos[slot])
	var photo:Photo=photos[slot]
	photo.pose(id,Vector2i.ONE*pixels)
	var dest:=Rect2((canvas*point-Vector2.ONE*(pixels*.5)).round(),Vector2.ONE*pixels)
	draw_texture_rect(photo.get_texture(),canvas.affine_inverse()*dest,false)

func _button_face(key:String,s:String,colour:=IRON):
	var r:Rect2=controls[key]
	var steel:Color=colour
	if hover_key==key:steel=colour.darkened(.16) if held_key==key else colour.lightened(.13)
	_enamel(r,steel,4)
	if hover_key==key:box(r.position.x+5,r.end.y-4,r.size.x-10,1,EDGE if colour==GOLD else AQUA)
	label(r.position.x,r.get_center().y+6,s,16,INK if colour==GOLD else PAPER,r.size.x,heavy)

func _directory():
	var x:=sheet_origin.x
	var y:=sheet_origin.y
	for i in TAB.size():
		var text:String=TAB[i]
		if sections[i]:_button_face("section"+str(i),text,ENAMEL if section==i else IRON)
		else:label(x+24+i*(TAB_WIDTH+8),y+106,text,16,SUB,TAB_WIDTH,heavy)
	for i in range(first_row(),mini(first_row()+ROWS,listing.size())):
		var key:="card"+str(i)
		var r:Rect2=controls[key]
		var id:String=listing[i]
		slab(r,ENAMEL if i==current else RULE if key==hover_key else WELL,2)
		if i==current:box(r.position.x,r.position.y+2,3,ROW_HEIGHT-4,AQUA)
		slab(Rect2(r.position+Vector2(8,2),Vector2(40,36)),Color("b1a58c"),2)
		_portrait(id,Vector2(r.position.x+28,r.get_center().y),36,i-first_row())
		var name_:String=record(id)[0]
		label(r.position.x+56,r.get_center().y+7,name_,fit_size(name_,font,20,200),PAPER if i==current else SUB)
	if listing.size()>ROWS:
		var travel:=(ROWS-1)*PITCH
		var offset:=roundi(float(travel)*first_row()/(listing.size()-ROWS))
		box(x+296,y+SHELF_Y,2,travel+ROW_HEIGHT,RULE)
		box(x+295,y+SHELF_Y+offset,4,ROW_HEIGHT,BRASS)
	box(x+INDEX_WIDTH,y+80,1,PANEL_HEIGHT-104,RULE)
	box(x+24,y+PANEL_HEIGHT-80,264,1,RULE)
	for i in 2:
		label(x+24,y+PANEL_HEIGHT-48+i*24,["PG UP  /  PG DN","A–Z"][i],16,ICE,-1,heavy)
		label(x+152,y+PANEL_HEIGHT-48+i*24,["CHANGE INDEX","FIND BY NAME"][i],16,SUB,-1,heavy)

func _blueprint(x:float,y:float,id:String,_tint:Color):
	var ink:=Color("a39a82")
	slab(Rect2(x,y,144,144),Color("c2b599").lerp(_tint,.38) if id.begins_with("t:") else Color("c2b599"),5)
	for i in range(1,8):
		box(x+i*18,y+6,1,132,ink)
		box(x+6,y+i*18,132,1,ink)
	for dx in [-1,1]:
		for dy in [-1,1]:
			var p:=Vector2(x+72+dx*64,y+72+dy*64)
			draw_polyline([p-Vector2(dx*8,0),p,p-Vector2(0,dy*8)],INK,1.15,true)
	_portrait(id,Vector2(x+72,y+72),134,ROWS)

func _copy(x:float,y:float,msg:String,field:int,paint:Color):
	for ln in lines(msg,FACES[field],TEXT_WIDTH[field]):
		label(x,y,ln,FACES[field],paint,-1,book)
		y+=24

func _draw():
	if not visible:return
	_visible_plates.clear()
	_space()
	var pad:=INDEX_WIDTH if archive else 0
	var left:=sheet_origin.x
	var x:=left+pad
	var y:=sheet_origin.y
	var id:String=listing[current] if listing else ""
	var crew:=id.begins_with("t:")
	var spell:=id in SPELLS
	var job:=id.substr(2)
	var mark:=PaintCode.tint(job).lightened(.34) if crew else GOLD
	var r:=Rect2(sheet_origin,Vector2(PANEL_WIDTH+pad,page_height()))
	draw_rect(Frame.bounds(),Color("071314cf"))
	slab(r.grow(3.),BRASS,9)
	_enamel(r,INK,8)
	slab(Rect2(left+4,y+4,r.size.x-8,56),WELL,6)
	stationery(self,Vector2(left+40,y+32),17.)
	label(left+72,y+40,"FIELD GUIDE" if archive else "NEW SPELL" if spell else "NEW CREW" if crew else "NEW VEHICLE",24,PAPER,-1,heavy)
	label(x+456,y+39,"REGIONAL LINE    /    DISPATCH",17,ICE,240)
	box(left+8,y+62,r.size.x-16,2,BRASS)
	if archive:_directory()
	if id:
		var data:Array=record(id)
		var origin:=x+COPY_X
		var title:String=data[0].to_upper()
		var category:="HAUL BOARD    /    FINAL MACHINE" if job in ENDS else "HAUL BOARD"
		slab(Rect2(x+24,y+80,672,208 if archive else 176),PaintCode.wash(job,INK) if crew else WELL,6)
		if spell:
			var index:=Aid.Rules.IDS.find(job)
			category="OPTIONAL    /    %s    ·    BASE %d SCRAP    ·    %d s COOLDOWN"%[Aid.Rules.KEYS[index],Aid.Rules.COSTS[index],Aid.Rules.COOLDOWNS[index]]
		if crew:
			category=PaintCode.TITLES[PaintCode.DEPTS[job]].to_upper()
			slab(Rect2(origin,y+88,32,32),PaintCode.tint(job).darkened(.31),3)
			PaintCode.draw(self,job,Vector2(origin+16,y+104),28.)
		_blueprint(x+32,y+(112 if archive else 96),id,mark)
		label(origin+(40 if crew else 0),y+110,category,17,mark,-1,heavy)
		label(origin,y+152,title,fit_size(title,heavy,38,TEXT_WIDTH[0]),PAPER,-1,heavy)
		_copy(origin,y+184,data[1] if archive else Aid.FIRST[id] if spell else FIRST[id],0,SUB if archive else PAPER)
		if archive:
			if spell:
				var note:="Press the key and click the road. Each wave resets the cooldown."
				label(origin,y+272,note,fit_size(note,book,17,TEXT_WIDTH[0]),mark,-1,book)
			if crew:
				var line:String="SMART    /    "+OrderNotes.NOTES[job]
				label(origin,y+272,line,fit_size(line,book,17,TEXT_WIDTH[0]),mark,-1,book)
			for i in 2:
				var top:=y+304+72*i
				box(x+24,top,672,1,RULE)
				box(x+24,top+16,3,40,mark if i==0 else BRASS)
				label(x+40,top+32,"FIELD TIP" if i else "BEST AGAINST" if crew or spell else "COUNTER",17,mark if i==0 else BRASS,-1,heavy)
				_copy(origin,top+32,data[i+2],i+1,PAPER if not i else SUB)
	else:
		label(x,y+216,"NO CARDS YET",30,PAPER,PANEL_WIDTH,heavy)
		label(x,y+256,"Start a shift to meet your crews and the incoming convoy.",19,SUB,PANEL_WIDTH,book)
	var base:=y+page_height()
	box(x+24,base-80,672,1,RULE)
	if listing.size()>1:
		_button_face("prev","‹   PREVIOUS")
		if archive:_button_face("next","NEXT   ›")
		label(x+224,base-36,"%02d    /    %02d"%[current+1,listing.size()],21,PAPER,272,heavy)
	elif not archive:label(x+24,base-36,"Filed in the field guide",18,SUB,-1,book)
	if not archive:
		_button_face("done","ENTER    NEXT   ›" if current+1<listing.size() else "ENTER    DONE",GOLD)
	_button_face("close","ESC    BACK" if archive else "ESC    CLOSE")
