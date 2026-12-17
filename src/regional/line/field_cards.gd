extends "res://src/regional/ledger.gd"
## Main 06 field book. The station supplies already-issued identifiers only.
## Keep the stable crew or vehicle key separate from call signs and wave codes.
signal closed

# Title, field observation, response, practical limit or timing cue.
# One action on first sight. The observations and exceptions stay in the guide.
const Aid=preload("res://src/spell_notes.gd")
const SPELLS=Aid.CARDS
const FIRST:={
	"t:bore":"Aim down a straight road to hit several trucks with one shot.",
	"v:clearing":"Strip its two plough plates before the chute blocks the outside shoulder.",
	"v:cornice":"Use direct fire while the snow fences catch shells.",
	"v:manifold":"Use Tow hook to break the hose link before the next leak costs extra water.",
	"v:mainhead":"Break the tank loose, then the pump, then stop the intake.",
	"t:ball":"Push a queue back and hit the next cab for half damage.",
	"t:ferry_hand":"Set the gun between bends so it can reload on the way across.",
	"v:shutter":"Use Stovepipe to fire over the parked lorry’s screen.",
	"v:ward":"Break both nets with a fast gun before a heavy shot lands.",
	"v:lineboat":"Use Line gang to cut off the cart and halve the diesel at risk.",
	"v:ballast":"Guard both roads before the tug releases a cart at each landing.",
	"v:ferry_cart":"Keep a gun on each ramp to catch the carts.",
	"v:breaker":"Clear the lead before the Breaker shoves a jam forward.",
	"v:chief":"Stop the black car before it waves an escort past the queue.",
	"v:draw":"Break off the trailers before they take diesel.",
	"v:bike":"Put a Ratchet near the exit to catch bikes that slip past queues.",
	"v:buggy":"Aim Stovepipe at a bend where Buggies bunch up.",
	"v:hauler":"Collect wrecks before the tanker crushes them.",
	"v:scrapper":"Stop the Picker before it tows your scrap away.",
	"v:kite":"Cover the flight path with Cloudburst.",
	"v:crawler":"Use the Listening set to bypass the drill shield at "+Game.AUGER_THRESHOLD+".",
	"v:boss":"Keep the last bend under fire while the ram charges.",
	"v:tipper":"Fire from close range to avoid the chalk slowdown.",
	"v:rake":"Use Stovepipe to fire over the chalk on both roads.",
	"v:chain":"Use Line gang to cut off the water carts.",
	"v:dredger":"Take the loose load on the west bank before the dredger grabs it.",
	"v:dray":"Light the dray with Night watch or put a crew close to the road.",
	"v:service":"Use Cloudburst to stop the flying mechanic from repairing a truck.",
	"v:press":"Use rapid hits to peel the felt off the press.",
	"v:flatbed":"Take wrecks before this truck turns one into a Buggy.",
	"v:jack":"Clear the road so the jack cannot use wrecks for armour.",
	"v:tender":"Pump a bank dry to stop this truck going round a jam.",
	"v:tug":"Keep the pump ready for a flood across all three banks.",
	"v:sling":"Open the sling before the ferry delivers an armoured load.",
	"v:shop":"Use the lift brake while the workshop pauses to stop the repair.",
	"v:flush":"Stop the van before it opens the steam valve.",
	"v:boiler":"Keep the boiler from thawing a shortcut for the bikes.",
	"v:pinch":"Fit Road comb L1 to stop a Pinch cab sprinting.",
	"v:carrier":"Use a Rag picker to strip the felt before it shields another cab.",
	"v:bladder":"Drain the spare water bags with Stand scale.",
	"v:raft":"Pull down its floats with Mooring post.",
	"v:sled":"Strip the skis with Gritter before the rider reaches steam.",
	"t:repeater":"Catch fast bikes one at a time with Ratchet.",
	"t:comb":"Lay a strip where slowing the first truck will hold up the rest.",
	"t:mortar":"Cover a bend so one blast hits several trucks.",
	"t:winch":"Hold the truck with the biggest load.",
	"t:sight":"Give Long sight a clear view of a heavy truck.",
	"t:pitch":"Burn a queue at a bend but collect the wrecks first.",
	"t:flak":"Cover the flight path to bring down Gliders.",
	"t:rack":"Break heavy armour so faster crews can finish the job.",
	"t:watch":"Light a Covered dray so every crew can fire on it.",
	"t:standpipe":"Aim the jet into a queue to push one cab and slow two more.",
	"t:gang":"Snag a load or cut off a Chain tractor cart.",
	"t:bell":"Put a gun beside the bell for one stronger hit.",
	"t:scale":"Brake a load or open a sling before it lands.",
	"t:condenser":"Put a fan near busy guns to cut reload time.",
	"t:block":"Brake each cab once and stop a Pinch cab sprint.",
	"t:sorter":"Strip felt or expose a bare cab to stronger hits.",
	"t:decant":"Seal one unit or drain a Skin cart to one.",
	"t:capstan":"Catch passing riders or fold down a van’s floats.",
	"t:grit":"Brake fast vehicles or strip an Ice runner’s skis.",
	"t:blade":"Cut armour where heavy trucks slow down.",
	"t:nest":"Cover a group of light vehicles with several gunners."
}
const CARDS:={
	"t:bore":["Bore gun","A patrol crew fires a steel shaft through a line of ground vehicles.","Tight queues on long straights.","Aim along a turnout. The shaft stops at a wall or a change of grade. It cannot hit aircraft."],
	"v:clearing":["Clearing train","Two plough plates guard the cab as the chute throws snow onto the shoulder.","Strip the plates or aim a Bore gun along the queue.","Watch the far exit. Riders already on the shoulder can finish their pass."],
	"v:cornice":["Cornice","Each avalanche fence catches one mortar shell and falls flat over the oil tank.","Direct fire reaches the cab while the fences are up.","Switch to shells when the last panel drops."],
	"v:manifold":["Manifold truck","Once both hoses latch, the next leak costs one extra water. Then the link opens.","Hold the truck with Tow hook to break the connection.","Defend both avenues. A leak on either side can drain the shared tank."],
	"v:mainhead":["Head of line","A travelling pump station draws from the main. Only the exposed joint takes damage.","Shoot away the tank, then the pump. The intake comes last.","Keep guns within reach of the next joint when a section breaks free."],
	"t:ball":["Wrecking ball","A swinging weight shoves a queue. The next cab takes half damage on contact.","Bunched trucks or a Shutter lorry screening the clinic.","Build close to a slow turn. Fast riders can escape the swing. Aircraft fly clear."],
	"t:ferry_hand":["Quay runner","A gunner reloads on a cable between two firing positions.","Alternating roads or two bends in a switchback.","Leave room for both ends of the cable. The gun is silent while crossing."],
	"v:shutter":["Shutter lorry","A parked lorry screens the cabs behind it for up to 4.5 seconds. It takes 3 medicine.","Lob a shell over the screen or shove the lorry with Wrecking ball.","The other door stays exposed. Keep both approaches covered."],
	"v:ward":["Ward breaker","Two catch nets hang over the cab. Each stops one hit. The truck takes 6 medicine.","Put a fast gun ahead of your heavy guns to tear both nets.","Watch the net count before relying on a slow shot."],
	"v:lineboat":["Line boat","The tug hauls an armoured cart. Together they take 4 diesel.","Line gang cuts the tow. The tug loses its armour and can take only 2 diesel.","Keep the bends covered after the cut. The tug can still reach the depot."],
	"v:ballast":["Ballast king","A salvage tug brings a cart to each landing. The tug and each cart take 2 diesel apiece.","Cover both roads. The carts roll on their own after release.","Keep a gun near the berth for anything that gets through."],
	"v:ferry_cart":["Ballast cart","Once off the tug each cart follows its own road and takes 2 diesel.","Cover both slips with fast guns before the tug arrives.","A free cart is a separate target. Stopping the tug will not stop it."],
	"v:breaker":["Breaker","The convoy crew salvaged a rail buffer. After 1 s in a jam it shoves the cab ahead.","Aim a Stovepipe at the queue before the shove.","Leave a post beyond the bend to catch a cab that gets pushed through."],
	"v:chief":["Road boss","The road boss waves one escort past a jam. Look for a flag on the black car.","Cover the far end of the queue to catch passing escorts.","Each car can give the signal once."],
	"v:draw":["Last Draw","The Board sent a train for diesel. Every attached tank lets the cab haul more.","Bring down the cab or strip off a trailer.","Only the last tank is exposed. Detached tanks leave scrap."],
	"v:bike":["Runner","A courier on a light bike carries the first draw order. Riders pass queues on the shoulder.","Fast guns catch outriders that dodge heavy shots at low health.","Cover the outside of the turn. A queue alone will not stop a rider."],
	"v:buggy":["Buggy","The tanker escort brakes hard in a jam. From wave 3 its striped tailboard lifts at the first stop.","A Stovepipe can hit the whole queue.","The brake opens once. Watch for the next cab to catch up."],
	"v:hauler":["Bowser","An empty tanker shoves cabs ahead and crushes loose wrecks. Stop it to get a wreck of your own.","From wave 12, use a mortar, a brake or two crew types to pierce the jacket.","Machine guns only chip the last quarter of a jacketed tank."],
	"v:scrapper":["Picker","A recovery truck stops to hook a loose wreck. When it pulls away, the scrap goes with it.","Click the wreck before the hook closes. Once in tow, stop the Picker.","Destroy the Picker to drop the wreck, or spend scrap on a Spillway to cut its tow."],
	"v:kite":["Glider","A pilot carries orders over dry ground and open water. No queue can hold a wing.","A Ratchet or Cloudburst can hit Gliders.","Follow the flight line across the bend. Two wings together suit Cloudburst."],
	"v:crawler":["Auger",Game.AUGER_ROLE,Game.AUGER_COUNTER,"Follow the cut in the road. The shield drops when the drill lifts."],
	"v:boss":["Toll collector","The Board collects its toll with a heavy ram. The first wreck it crushes gives it four plates.","Take loose wrecks before the cab arrives.","Keep crews on the final approach. A Spillway can also interrupt the ram."],
	"v:tipper":["Lime tipper","Chalk hangs for 3 s and slows long direct fire by a quarter.","Use a Stovepipe or the High stool refit.","Crews within 3 m fire at full speed."],
	"v:rake":["Kiln rake","The quarry machine blows chalk across both approaches at once.","Keep a gun near the junction.","The fan clears one approach at a time."],
	"v:chain":["Chain tractor","Two water carts shield a tractor. Each adds four plates and room for more water.","Hire a Line gang west of the lock.","Bank the cart for scrap or leave it on the road to hold traffic."],
	"v:dredger":["Lock dredger","A loose load on the west bank gives the dredger a tow across the cut in just 1 s.","Take the marked load within 2.5 s.","A cart left to slow riders can also give the dredger a tow."],
	"v:dray":["Covered dray","Dark canvas hides this cab until a crew comes within 4 m.","Night watch picks it out at a distance.","Keep the road in sight. A crossed eye means no crew can see the dray."],
	"v:service":["Patch balloon","A mill fitter drifts over queues and strips under sewn felt. One repair restores 34% of a Bowser’s health.","Cloudburst and Full gallery hit the balloon.","Knock off interrupts the repair. A Spillway can also break the line."],
	"v:press":["Felt press","The press can wrap itself in four layers of felt behind the court blinds.","The blinds switch every 4.2 seconds.","If the wrap holds, use rapid hits to tear through it."],
	"v:flatbed":["Recovery flatbed","The truck claims one wreck. After 2.5 s the load drives on as a Buggy with the same damage.","Stop the flatbed or collect the wreck before it arrives.","There is only one rebuild attempt per truck."],
	"v:jack":["Rail jack","A loose wreck ahead of the jack can fill its rack with eight plates.","Lift the marked wreck with the yard crane.","You have 2.5 s from the lift warning. Keep a crane call in hand."],
	"v:tender":["Amphibious tender","The tender takes to flooded ground to pass a queue. It needs space to merge back in.","Pump the bank before it arrives.","If the tender is already afloat, cover the road where it rejoins."],
	"v:tug":["Gate tug","The harbour crew can force every bank under water for 10 s.","Cover the ends of the flooded banks to catch passing Tenders.","If the gates open, pump one bank dry to close that passing route."],
	"v:sling":["Sling carrier","Hit the truck on the way down. A sealed load lands with six plates and takes 4 diesel.","Inspect it with a Checkweigher before landing.","The lift brake also opens a sling. An open sling takes just 2 diesel."],
	"v:shop":["Floating workshop","The harbour crew bolts on twelve plates while the cradle stops. Its tanks can drain a full wave’s diesel.","Keep the ferry brake for the 2 s stop.","A Checkweigher can stop the same repair from beside the lift."],
	"v:flush":["Service van","The fitter stops on the north road. If the valve opens, both ponds steam for 6.4 s.","Stop the van during its 2.2 s pause.","Cabs sprint in steam. A Spillway can stop the van at the valve."],
	"v:boiler":["Travelling boiler","The boiler stops on the middle road. A thaw gives Runners a fast lane along the south bank.","Stop the boiler during its 3.2 s pause.","Keep a heavy hitter on the middle road and cover the south lane with a Ratchet."],
	"v:pinch":["Pinch cab","Lock pilots built short cabs to fit the crossing. If held in a queue, a cab sprints off the far end.","Road comb L1 stops a sprint, even one in progress.","Cover the far road too. The sprint lasts 2.4 s."],
	"v:carrier":["Felt carrier","The mill crew unrolls felt over a following cab. The wrap halves damage for 3 s.","A Rag picker strips the roll from the carrier.","Fire through the wrap or wash it off with a Spillway."],
	"v:bladder":["Skin cart","A jam gives the crew time to unfold spare skins. The cart takes 4 water instead of 2.","A Stand scale drains the cart down to 1 water.","Drain the cart before it reaches a queue to stop it filling up."],
	"v:raft":["Pontoon van","Raised floats halve damage on flooded banks and from the lift to the last dock bend.","A Mooring post folds the floats down.","At the Works, pump a flooded bank dry before the van arrives."],
	"v:sled":["Ice runner","Steam gives this courier a sprint on skis.","A Gritter strips the skis for good.","Cover the approach to a steaming bend before the sprint."],
	"t:repeater":["Ratchet","A salvaged gate sensor follows one cab at a time.","Runners on the shoulder and Gliders over the road.","Give the crew a long view. Switching targets slows its fire."],
	"t:comb":["Road comb","A passing axle trips the strip. The reel pulls it back to reset.","The front cab in a fast convoy. Slow it to hold up the rest.","The strip resets after 3 hits. L1 tops it up in a gap and stops Pinch cabs sprinting."],
	"t:mortar":["Stovepipe","Quarry crews plot one blast across a patch of road. It takes time to land.","Packed vehicles in a slow queue.","Cover halves the blast radius. The Listening set bypasses the shield while the drill is underground."],
	"t:winch":["Tow hook","Recovery fitters slow the biggest load. For equal loads they pick the cab nearest the depot.","A Bowser crossing a bend under a Ratchet.","Right of way breaks a Picker’s tow on a hit. Click the freed wreck to collect it."],
	"t:sight":["Long sight","Surveyors track a heavy cab along a clear stretch of road.","Bowsers that stay in view for at least three hits.","A switch costs focus. Gliders pass above its reach."],
	"t:pitch":["Pitch pot","Kiln hands set passing cabs alight with a short flame. Water puts it out.","Riders packed into a turn.","Collect loose scrap first. A scorched wreck loses a quarter of its value."],
	"t:flak":["Cloudburst","Paired listening cups follow aircraft over the road and beyond it.","Gliders and Patch balloons.","Place under the flight line. The crew ignores road traffic until Low pass."],
	"t:rack":["Bottle rack","Rail fitters fire in pairs to break heavy plating. Each hit strips up to four plates.","Armoured tankers and final machines.","Set Strongest. An escort can waste both hits and the reload is long."],
	"t:watch":["Night watch","The lamp reveals Covered drays. Marks add 30% damage, or 40% against drays and felt.","Covered drays and heavy traffic under several guns.","Share the beam with two guns. The mark fades when the lamp turns away."],
	"t:standpipe":["Standpipe","The jet pushes a cab back. The splash slows up to 2 light followers by 45% for 1 second.","Light vehicles slipping away from a jam.","Aim down a queue to keep riders in lane. Plates resist the jet. A surge costs 1 reserve."],
	"t:gang":["Line gang","Snag a loaded truck or cut away a Picker’s tow.","A Chain tractor before the transfer table.","Each cart you cut loose saves 2 water."],
	"t:bell":["Shift bell","One nearby gun hits a called cab 25% harder on its next hit.","An exposed dray or a cab under felt takes 40% extra.","Put a gun in reach of both the bell and the road."],
	"t:scale":["Checkweigher","Brake a heavy load before it shoves. Open a sling before it lands.","Sling carriers and the Floating workshop.","Cover the middle of the lift to stop the workshop fitting plates."],
	"t:condenser":["Condenser","Each rinse cuts nearby gun reloads by up to 8%.","A hot cab doubles the boost to 16%.","Keep guns near the fan. Two fans cannot cut the same reload."],
	"t:block":["Stop block","An axle trip brakes each passing ground vehicle once.","A Pinch cab loses its sprint.","Cover the dry approach or exit. The shoe cannot rise on the transfer table."],
	"t:sorter":["Rag picker","Strip felt off a cab or leave a bare cab open to stronger hits for 2 seconds.","A loaded Felt carrier or the Felt press.","A single pull strips a roll or one layer from the press."],
	"t:decant":["Stand scale","Seal one unit of cargo per loaded vehicle. The last unit stays.","A Skin cart loses all but one water.","Weigh carts before they reach a queue. Sealed skins cannot unfold."],
	"t:capstan":["Mooring post","Keep riders from passing a queue. Fold down a van’s floats.","Pontoon vans on the ferry or a flooded bank.","Keep the ferry in reach to brake passing vans."],
	"t:grit":["Gritter","Brake fast cabs and riders using the shoulder.","An Ice runner loses its skis for good.","Cover a bend to catch riders as they pass the queue."],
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

const ENDS:=["boss","rake","jack","tug","dredger","press","shop","boiler","ward","ballast","cornice","mainhead"]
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
	# Use the same roster as new receipts and restored saves. Load only
	# after mount because the book itself preloads this view.
	var book_type=load("res://src/regional/line/book.gd")
	for id in ids:
		if not id is String or not book_type._known_card(id) or id in issued:continue
		issued.append(id)
		sections[2 if id in SPELLS else int(id.begins_with("v:"))].append(id)
	for i in 2:
		sections[i].sort_custom(func(a,b):return Words.text(CARDS[a][0])<Words.text(CARDS[b][0]))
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
	if menu_cursor:menu_cursor.clear()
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
			var title:=Words.text(record(listing[slot])[0])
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
		hover_key=""
		held_key=""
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
				if event.ctrl_pressed or event.meta_pressed or event.alt_pressed:return
				# Search the displayed name, respecting the active keyboard layout.
				if event.unicode>=0x20:_find_name(String.chr(event.unicode).to_upper())
				elif event.keycode>=KEY_A and event.keycode<=KEY_Z:_find_name(String.chr(event.keycode))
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
	text=Words.text(text)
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
		label(point.x-w*.5,point.y+px*.34,key_label(Aid.Rules.IDS[index]),px,GOLD,w,heavy)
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
		label(x+24,y+PANEL_HEIGHT-48+i*24,["PG UP  /  PG DN","TYPE"][i],16,ICE,-1,heavy)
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

# Two compact lines in the permanent guide only. The first-meeting
# panel stays a single hint. Share all four descriptions with the dock.
func _refit_rows(job:String,x:float,top:float,tint:Color):
	for branch in 2:
		var y:=top+branch*34
		box(x+24,y,672,1,RULE)
		for i in 2:
			var pos:=x+(24 if i==0 else 290)
			var tag:=key_label("right" if branch else "left")+("1" if i==0 else "3")
			var text:=FieldPerks.describe(job,branch,i==1)
			var size:=fit_size(text,book,17,220 if i==0 else 367)
			label(pos+8,y+23,tag,17,tint if i==0 else BRASS,-1,heavy)
			label(pos+36,y+23,text,size,PAPER,-1,book)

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
	var mark:=PaintCode.sign_ink(job).lightened(.34) if crew else GOLD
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
		var title:String=Words.caps(data[0])
		var category:="HAUL BOARD    /    FINAL MACHINE" if job in ENDS else "HAUL BOARD"
		slab(Rect2(x+24,y+80,672,208 if archive and not crew else 176),PaintCode.wash(job,INK) if crew else WELL,6)
		if spell:
			var index:=Aid.Rules.IDS.find(job)
			category=Words.line("OPTIONAL    /    {key}    ·    BASE {cost} SCRAP    ·    {seconds} s COOLDOWN",{"key":key_label(Aid.Rules.IDS[index]),"cost":Aid.Rules.COSTS[index],"seconds":int(Aid.Rules.COOLDOWNS[index])})
		if crew:
			category=Words.caps(PaintCode.TITLES[PaintCode.DEPTS[job]])
			slab(Rect2(origin,y+88,32,32),PaintCode.sign_ink(job).darkened(.31),3)
			PaintCode.draw(self,job,Vector2(origin+16,y+104),28.)
		_blueprint(x+32,y+(112 if archive and not crew else 96),id,mark)
		label(origin+(40 if crew else 0),y+110,category,17,mark,-1,heavy)
		label(origin,y+152,title,fit_size(title,heavy,38,TEXT_WIDTH[0]),PAPER,-1,heavy)
		_copy(origin,y+184,data[1] if archive else Aid.FIRST[id] if spell else FIRST[id],0,SUB if archive else PAPER)
		if archive:
			if spell:
				var note:="Press the key and click the road. Each wave resets the cooldown."
				label(origin,y+272,note,fit_size(note,book,17,TEXT_WIDTH[0]),mark,-1,book)
			if crew:
				var line:String="SMART    /    "+OrderNotes.NOTES[job]
				label(origin,y+242,line,fit_size(line,book,17,TEXT_WIDTH[0]),mark,-1,book)
			for i in 2:
				var top:=y+(264+56*i if crew else 304+72*i)
				box(x+24,top,672,1,RULE)
				box(x+24,top+(8 if crew else 16),3,40,mark if i==0 else BRASS)
				label(x+40,top+(22 if crew else 32),"FIELD TIP" if i else "BEST AGAINST" if crew or spell else "COUNTER",17,mark if i==0 else BRASS,-1,heavy)
				_copy(origin,top+(22 if crew else 32),data[i+2],i+1,PAPER if not i else SUB)
			if crew:_refit_rows(job,x,y+376,mark)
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
