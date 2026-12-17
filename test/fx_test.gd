extends SceneTree
## Test projection and animation contracts without opening a display.
const Rope=preload("res://src/haul_lines.gd")
const Fx = preload("res://src/fx.gd")
const Game = preload("res://src/game.gd")
var Map := preload("res://src/map.gd").new()

class Receipt extends Fx:
	var printed:=""
	var width:=0
	func _text(_pos:Vector2,label:String,_tint:Color,_alpha:float,space:int)->void:
		printed+=label
		width=space

class Meter extends Node2D:
	const SCRAP_POSITION := Vector2(164,23)

class Board extends Node2D:
	var modal := ""
	var selected := 1
	var chosen := ""
	var prefs := {"colorblind":true}
	var overlay := Meter.new()
	var game := Game.new()
	var clock := 0.0
	var cursor := Vector2.ZERO
	var effects: Array[Dictionary] = []

var checks := 0
var failed := 0

func _initialize():
	call_deferred("_test")

func _check(condition: bool, reason: String):
	checks += 1
	if not condition:
		failed += 1
		push_error(reason)

func _readability() -> void:
	var game := Game.new()
	var strip:=game.tower_stats("comb",3,1)
	strip.merge({"type":"comb","level":3,"branch":1,"teeth":5,"strip":{"grade":0}})
	_check(Fx._aim_reason(game,strip,{})=="HEAVY" and strip.summary.begins_with("1 heavy"),"Axle stop shows one heavy, never five crossings")
	strip.deploy=.5
	_check(Fx._aim_reason(game,strip,{})=="LAYING","A half-laid section cannot yet catch a heavy")
	strip.teeth=0
	_check(Fx._aim_reason(game,strip,{})=="RESET","Spent heavy strip still shows its gap")
	var car := game._make_enemy(Game.CONVOY.r,30)
	var bike := game._make_enemy(Game.CONVOY.b,20)
	var wing := game._make_enemy(Game.CONVOY.k,35)
	var heavy := game._make_enemy(Game.CONVOY.h,80)
	var thief := game._make_enemy(Game.CONVOY.s,65)
	car.delay = 1e-11
	_check(is_zero_approx(Fx._heat(car)) and Fx._heat(car)==0., "Do not show phantom delays from travel rounding")
	_check(not Fx._slow_visible(car) and Fx._slow_visible(car,true), "Spillway wetness also paints a slow")
	car.slow = 1.0
	_check(Fx._slow_visible(car) and not Fx._heat(car), "Initial slow has no delay debt yet")
	car.delay = Game.DELAY_LIMIT*.5
	_check(Fx._heat(car)==.5 and Fx._delay_caption(car).begins_with("DELAY"), "Resistance gauge shows measured travel lost")
	car.delay = Game.DELAY_LIMIT-.001
	_check(Fx._slow_visible(car) and Fx._heat(car)<1., "Do not round an almost-full gauge up")
	car.delay = Game.DELAY_LIMIT
	_check(not Fx._slow_visible(car,true) and Fx._delay_caption(car)=="SLOW IMMUNE", "An immune engine cannot be painted slowed")
	wing.delay = Game.DELAY_LIMIT
	_check(Fx._heat(wing)==0 and not Fx._slow_visible(wing), "Air units never display ground resistance")
	var arrows := []
	for priority in Game.PRIORITIES:
		var axis := Fx._priority_axis(priority)
		_check(axis.is_normalized() and axis not in arrows, "Distinct icon for "+priority)
		arrows.append(axis)
	# The shot picker is the source of truth, including persistent locks
	# and specialist preferences that beat the manual targeting rule.
	for unit in game.enemies:
		unit.x = Map.start_site.x+1.
		unit.z = Map.start_site.y
	var tower := game.towers[0]
	game.set_priority(tower.id,"weakest")
	_check(game._target(tower)==bike and Fx._aim_reason(game,tower,bike)=="WEAKEST", "Priority tracks the current target")
	tower.level=3
	tower.branch=1
	tower.type="flak"
	_check(game._target(tower)==wing and Fx._aim_reason(game,tower,wing)=="GLIDER", "Cloudburst reports its air objective")
	tower.type="watch"
	tower.lock=car.id
	_check(game._target(tower)==car and Fx._aim_reason(game,tower,car)=="SPOTTED","Sighted cab is visible")
	tower.type="sight"
	tower.branch=0
	_check(game._target(tower)==car and Fx._aim_reason(game,tower,car)=="LOCK","Active sight lock is visible")
	tower.type="rack"
	_check(game._target(tower)==heavy and Fx._aim_reason(game,tower,heavy)=="HEAVY","Bottle rack targets a heavy")
	tower.type="winch"
	tower.branch=1
	_check(game._target(tower)==heavy and Fx._aim_reason(game,tower,heavy)=="MARK HEAVY", "Mark priority explains the override")
	thief.hook=5
	var load:={"id":5,"owner":thief.id,"hooked":false,"x":thief.x,"z":thief.z}
	game.wrecks.append(load)
	_check(game._target(tower)==thief and Fx._aim_reason(game,tower,thief)=="PICKER","A Picker is still targeted with the reel off")
	tower.reel=true
	_check(Fx._aim_reason(game,tower,thief)=="CUT CABLE","A live cable can recover the nearby wreck")
	load.x=tower.x+tower.range+.01
	_check(Fx._aim_reason(game,tower,thief)=="PICKER","A visible Picker cannot guarantee a distant rescue")
	load.x=thief.x
	game.restriction="manual"
	_check(Fx._aim_reason(game,tower,thief)=="PICKER","Hand collection never promises a rescue")
	_check(Fx._aim_reason(game,tower,{})=="WEAKEST", "No phantom override without a target")
	_check(Fx._health_fill(true,false).get_luminance()>.95 and Fx._health_fill(true,true)!=Fx._health_fill(true,false), "High contrast uses bright distinct fills")
	var upgraded := {"radius":5.25,"duration":8.,"time":4.}
	_check(is_equal_approx(Fx._wash_radius(upgraded),5.25*Map.pixels().x), "Fitted radius follows the paid wash")
	_check(Fx._wash_remaining(upgraded)==.5, "Fitted timer uses actual spill duration")
	_check(Fx._wash_remaining({"time":Game.SPILL_SECONDS*.5})==.5, "Default timer still uses the base duration")

func _scrap_receipts() -> void:
	var readout:=Receipt.new()
	for entry in [["kill",1,0],["kill",2,0],["kill",5,2],["kill",1,1],["salvage",18,0],["sell",107,0],["upgrade",-130,0]]:
		var payment:={"kind":entry[0],"value":entry[1],"tag_bonus":entry[2],"x":0.,"z":0.,"age":.1,"duration":.75}
		readout.printed=""
		for line in readout._payments([payment]):readout._reward(line)
		var expected:="−130 SCRAP" if payment.value<0 else "%d SCRAP"%payment.value
		_check(readout.printed==expected,"One total including marks and units for %s, got %s"%[payment.kind,readout.printed])
		_check(Fx.FONT.get_string_size(expected,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x<=readout.width,"Room to display "+expected)
	readout.flights.free()
	readout.free()

func _road_kit() -> void:
	var readout:=Receipt.new()
	for i in Game.Spells.IDS.size():
		var id:String=Game.Spells.IDS[i]
		var price:int=Game.Spells.COSTS[i]
		var debit:={"kind":id,"value":price,"x":0.,"z":0.,"age":.1,"duration":.75}
		readout.printed=""
		for line in readout._payments([debit]):readout._reward(line)
		_check(readout.printed=="−%d SCRAP"%price,id+" receipt uses scrap, never the local reserve")
	readout.flights.free()
	readout.free()
	var kit:=Fx.RoadKit.new()
	var scene:={"world":Node3D.new(),"finish":preload("res://src/traffic_paint.gd").new()}
	root.add_child(scene.world)
	var game:=Game.new()
	game.charge={"x":7.,"z":2.,"height":1.3,"duration":1.2,"time":1.2}
	game.blockade={"x":2.,"z":.4,"height":1.3,"duration":5.,"time":5.,"angle":.4,"maximum":16.,"strength":16.}
	kit.sync(scene,game)
	var start:=kit.bundle.position
	var left:=kit.chassis.position
	var length:=kit.cord.transform.basis.x.length()
	var seated:=true
	for i in range(1,71):
		game.charge.time=game.charge.duration-i/60.
		game.blockade.time=game.blockade.duration-i/60.
		kit.sync(scene,game)
		var ember:=kit.bundle.transform*(kit.CORD+kit.fuse(game.charge))
		seated=seated and (kit.cord.transform*Vector3.RIGHT).is_equal_approx(ember)
		seated=seated and (kit.cable.transform*Vector3.RIGHT).is_equal_approx(kit.runner.position+Vector3.UP*.182)
	_check(seated,"Lit fuse and tow wire stay on their anchors during the throw and pull")
	_check(kit.bundle.position.y<start.y and kit.bundle.position.y>1.3 and kit.cord.transform.basis.x.length()<.16*length,
		"Fuse burns down after landing on the raised deck")
	var pose:=kit.chassis.transform
	var along:=Vector3(cos(game.blockade.angle),0.,sin(game.blockade.angle))
	_check(left.distance_to(pose.origin)>.6 and is_zero_approx(pose.basis.x.dot(along)),"Blockade travels across the road and settles across traffic")
	kit.sync(scene,game)
	_check(kit.chassis.transform==pose,"Paused hardware holds its pose")
	game.charge.clear()
	game.blockade.clear()
	kit.sync(scene,game)
	for part in scene.world.get_children():
		_check(not part.visible,"No debris or shadow remains after removal of "+str(part.name))
	# Aim, impact and stain all use metres, including the Training upgrade.
	_check(kit.front(0.)==0. and kit.front(.1)<1. and kit.front(.24)==1. and kit.front(.4)==1.,"Shock front holds on the boundary before fading")
	var rim:=0
	for i in 20:
		var reach:=kit.landing(i)
		_check(reach>0. and reach<=1.,"Fragment lands inside the charge")
		if reach==1.:rim+=1
	_check(rim>=4,"Fragments reach the rim even on Low")
	for bit in [0,2]:
		game.spell_levels.charge=bit
		var radius:=game.spell_radius("charge")
		game.charge={"x":7.,"z":2.,"height":1.3,"duration":1.2,"time":.1,"radius":radius}
		kit.sync(scene,game)
		game.charge={}
		game.spell_timers.charge=Game.Spells.COOLDOWNS[1]-1.5
		kit.sync(scene,game)
		var burn:=kit.burn
		var box:=burn.get_aabb().size*burn.scale
		_check(burn.visible and is_equal_approx(box.x,2.*radius) and is_equal_approx(box.z,2.*radius),"Scorch spans the damage area in both axes")
		_check(burn.position.y>1.3 and burn.position.y<1.37,"Stain sits on the deck")
		game.spell_timers.charge-=kit.SCORCH_LIFE
		kit.sync(scene,game)
		_check(not burn.visible,"Scorch clears")
	scene.world.free()

func _test():
	_readability()
	_scrap_receipts()
	_road_kit()
	await _return_line()
	_check(Fx._price_at(Vector2(617,632)).y<603.,"Raise a winding price above the dock")
	_check(Fx._price_at(Vector2(22,530))==Vector2(22,540),"Keep normal receipts beneath the load")
	_check(Fx._price_at(Vector2(-44,530)).x<0,"No ghost price beyond the camera")
	var board := Board.new()
	root.add_child(board)
	board.add_child(board.overlay)
	var fx := Fx.new()
	board.add_child(fx)
	var game := board.game
	# Three overlapping notices at the edge of the play area stay on
	# screen and leave the HUD interactive.
	for i in 3: fx._label_slot(Vector2(1277,80),80)
	_check(fx.occupied.size()==3, "All right-edge captions have a slot")
	var inside := true
	var overlap := false
	for i in fx.occupied.size():
		inside = inside and Rect2(0,48,1280,584).encloses(fx.occupied[i])
		for j in i: overlap = overlap or fx.occupied[i].intersects(fx.occupied[j])
	_check(inside and not overlap,"No offscreen or overlapping edge captions")
	_check(fx.flights.z_index>board.overlay.z_index, "Scrap clears the top rail")
	var dest := board.overlay.SCRAP_POSITION
	var start := Vector2(1040,368)
	_check(Fx._flight_point(start,dest,.08)==start,"Payment animation starts at its source")
	_check(Fx._flight_point(start,dest,.82).is_equal_approx(dest),"Every payment reaches the actual counter")
	_check(Fx._flight_point(start,dest,.45).y < start.lerp(dest,.5).y,"Scrap arcs above the direct path")
	for kind in ["kill","salvage","sell"]:
		_check(Fx._paid({"kind":kind,"value":3}) and not Fx._paid({"kind":kind,"value":0}), "Only positive payments fly from "+kind)
	for kind in ["strip","drop","theft","crush","tow","plate","leak"]:
		_check(not Fx._paid({"kind":kind,"value":8}), "No phantom payment from "+kind)
	_check(is_zero_approx(Fx._metal_height(.74,47.,38.)) and is_zero_approx(Fx._metal_height(1.,47.,38.)), "Fragments land on the road twice")
	_check(Fx._metal_height(.87,47.,38.)>0 and Fx._metal_height(.87,47.,38.)<5,"Small rebound after the first impact")
	for type in Game.TYPES:
		for branch in [0,1]:
			for level in [1,2,3]:
				var joint:=Fx._muzzle(type,level,branch,PI/3.)
				_check(joint.is_finite() and joint.y>=0. and joint.length_squared()>0.,type+" attachment exists at each refit")
	# Put a pickup truck at the first bend, with a tow operator behind it.
	var picker := game._make_enemy(Game.CONVOY.s,75)
	picker.distance = 17.0
	game._position(picker)
	var wreck := {"id": 42,"x": picker.x+1.3,"z":picker.z,
		"owner":-1,"hooked":false,"value":Game.WRECK_BASE}
	game.wrecks.append(wreck)
	_check(Fx._hook_progress(wreck,{})==0.0,"Normal salvage has no timer")
	game._start_hook(picker,wreck)
	_check(Fx._hook_progress(wreck,picker)==0.0,"Cable starts retracted")
	picker.hook_time = Game.HOOK_SECONDS*.5
	_check(Fx._hook_progress(wreck,picker)==.5,"Half-time cable meter")
	var a := Map.screen(Vector2(picker.x,picker.z))
	var b := Map.screen(Vector2(wreck.x,wreck.z))
	var paid:=Rope.new()
	var eyelet:=Vector3(a.x,.6,a.y)
	var endpoint:=Vector3(b.x,.34,b.y)
	paid.begin(1)
	paid.pay(eyelet,endpoint,.3,.1)
	paid.end()
	_check(paid.count>Rope.STEPS,"The Picker casts a wire with a physical shackle")
	var slack:=Rope.bow(eyelet,endpoint,.3,.5,0.,0.)
	var taut:=Rope.bow(eyelet,endpoint,1.,.5,0.,0.)
	_check(slack.y<taut.y and slack.y>=.077,"Tension raises the cable, keeping it above the deck")
	_check(Rope.bow(eyelet,endpoint,.3,1.,0.,0.).is_equal_approx(endpoint),"The pin stays on the load")
	paid.free()
	_check(Fx._lights(picker).is_empty(), "No brake lamps in free traffic")
	picker.jammed = true
	picker.delay = Game.DELAY_LIMIT
	var lamps := Fx._lights(picker)
	_check(lamps.size()==2, "Jammed trucks show both lights")
	for lamp in lamps:
		var along := Vector2.from_angle(picker.angle)
		var delta:Vector2=(lamp+Map.lift(.34*Map.vehicle_height())-a)/Map.pixels()
		_check(delta.dot(along)<0, "Brake lights trail the cab")
	picker.burrowed = true
	_check(Fx._lights(picker).is_empty(),"Submerged vehicles hide their lights")
	picker.burrowed = false

	var boss := game._make_enemy(Game.CONVOY.X,2000)
	boss.distance = 37.0
	boss.armor = 3
	boss.warning = Game.WARNING_SECONDS
	boss.delay = Game.DELAY_LIMIT*.5
	boss.slow = 1.0
	game._position(boss)
	var marks := Fx._route_marks(boss.segment,.5)
	_check(marks.size()==6,"Three boss chevrons ahead")
	for i in range(0,marks.size(),2):
		var d := Map.distance_to_road(Map.ground(marks[i]))
		_check(d < .03 and marks[i+1].is_normalized(), "Ram marks follow the actual bend")
	_check(Fx._route_marks(Map.road.size()-2,.5).is_empty(), "No warning beyond the depot")
	_check(Fx._wash_radius()==Game.SPILL_RADIUS*Map.pixels().x, "Spill projection matches simulation")
	game.spill={"x":6.2,"z":4.9,"time":Game.SPILL_SECONDS}
	for kind in ["crush","plate","spill","wash","jam","shunt","rush","drop","theft","salvage"]:
		board.effects.append({"kind":kind,"value":1,"x":2.0,"z":-2.0,"age":0.0,"duration":.75})
	for type in Game.TYPES:
		board.effects.append({"kind":"shot","type":type,"x":-2.0,"z":2.0,"tx":3.0,"tz":1.,"level":3,
			"flying":false,"jump":false,"age":0.,"duration":.25})
	board.effects.append({"kind":"kill","value":4,"x":1.,"z":1.,"age":0.,"duration":.75,"flying":true})
	board.effects.append({"kind":"impact","type":"mortar","x":2.,"z":-2.,"radius":2.4,"age":0.,"duration":.38})
	var extras := {"second":"flak","repeat":"rack","heat":"pitch","spot":"watch","through":"sight","surge":"standpipe","return":"standpipe","comb":"comb"}
	for extra in extras:
		board.effects.append({"kind":"shot","type":extras[extra],"extra":extra,"level":3,"x":1.0,"z":1.0,"tx":2.0,
			"tz":1.0,"flying":false,"jump":extra in ["through","second"],"radius":3.45,"age":0.0,"duration":.14})
	# Request real CanvasItem redraws in both Picker phases. The test runner
	# fails on a Godot error even if the engine returns status 0.
	await process_frame
	await process_frame
	_check(fx.occupied.size()>=4, "Wreck, hook meter and boss labels reserved")
	wreck.hooked = true
	picker.tow = picker.hook
	picker.hook = -1
	picker.hook_time = 0.
	_check(Fx._hook_progress(wreck,picker)==1., "Completed tow ignores the old hook clock")
	boss.warning = 0.
	boss.rush = 2.0
	for fraction in [.4,.75,.99]:
		board.clock = fraction
		for event in board.effects: event.age = event.duration*fraction
		fx.queue_redraw()
		await process_frame
	_check(fx.occupied.size()>=4, "Moving tow and charge show their captions")
	_check(picker.tow==42 and wreck.value==Game.WRECK_BASE and boss.armor==3, "Animation cannot change combat or payout")
	board.queue_free()
	await process_frame
	print("Road effects: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)

# Winding is a live decision. The presentation only takes possession of
# the wire when the game has paid this exact winch.
func _return_line():
	var board:=Board.new()
	root.add_child(board)
	board.add_child(board.overlay)
	var fx:=Fx.new()
	board.add_child(fx)
	var game:=board.game
	_check(game.build(game.map.sites[2],"winch") and game.toggle_reel(2),"Active winch at the crossing")
	var post:=game.tower_at(2)
	var bowser:=game._make_enemy(game.convoy.h,1)
	bowser.x=0.
	bowser.z=-.35
	game._kill(bowser)
	var wreck:=game.wrecks[0]
	post.branch=1
	post.level=2
	post.latch=14
	post.line_time=.16
	game._reel()
	_check(wreck.get("reeling",-1)<0,"A single drum may not start collecting in the tail of a hold")
	post.level=3
	_check(Rope.exit_at(post,false).distance_to(Rope.exit_at(post,true))>.2,"Right of way has separate sheaves")
	for i in 64:game._reel()
	_check(wreck.get("reeling",-1)==2 and not post.salvage,"The operator is still winding")
	for tilt in Map.TILTS:
		Map.pitch=tilt
		for quality in 3:
			fx.tier=quality
			Map.magnification=[1.,1.65,3.][quality]
			var drum:=Rope.exit_at(post,true,Map.tower_scale())
			var hitch:=Rope.hitch(wreck,drum,true)
			var wire:=Rope.new()
			wire.begin(1,quality==0)
			wire.pay(drum,hitch,1.,.35)
			wire.end()
			_check(wire.spans==1 and wire.count>Rope.STEPS,"One world cable across all tilts")
			_check(wire.origin.distance_to(drum)<.006,"The fall leaves the model")
			_check(Rope.bow(drum,hitch,.26,.5,0.,0.).y<Rope.bow(drum,hitch,.98,.5,0.,0.).y,"The midpoint pulls taut")
			_check(Rope.bow(drum,hitch,1.,1.,0.,0.).is_equal_approx(hitch),"Both ends stay anchored")
			wire.free()
	Map.pitch=Map.PITCH
	Map.magnification=1.
	var before:=Map.anchor(wreck)
	for i in 25:game._reel()
	_check(before.distance_to(Map.anchor(wreck))>.005 and Map.anchor(wreck).distance_to(Vector2(post.x,post.z))<before.distance_to(Vector2(post.x,post.z)),"The tank skids toward the winding drum")
	for i in 50:game._reel()
	var paid:Dictionary=game.events.back()
	_check(paid.get("reel",-1)==2 and game.ledger.salvage==wreck.value,"Only the completed reel pays")
	board.effects.append(paid.duplicate())
	var receipt:=board.effects[0]
	receipt.age=.12
	receipt.duration=.75
	fx.queue_redraw()
	await process_frame
	await process_frame
	_check(fx._paid_reels.has(2) and fx._rewards.size()==1,"Single transfer, single receipt")
	game.sell(2)
	receipt.age=.31
	fx.queue_redraw()
	await process_frame
	await process_frame
	_check(fx._paid_reels.has(2) and Fx._attachment(fx._paid_reels[2])==Fx._attachment(post),"Selling after collection preserves the receipt origin")
	receipt.erase("reel")
	for i in 3:
		fx.queue_redraw()
		await process_frame
	_check(not fx._paid_reels and not fx._last_reels and paid.has("reel"),"A manual receipt cannot borrow an old line or alter the payment")
	board.queue_free()
	await process_frame
