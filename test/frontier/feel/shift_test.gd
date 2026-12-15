extends "res://test/frontier/desk_test.gd"
## Run the same controls, simulation, 3D depot and audio bank used by players.
## No scene nodes or timers are substituted in the production yard drivers.
const Dock = preload("res://test/frontier/dock/play.gd")
const Thaw = preload("res://test/frontier/thaw/play.gd")
const Signals = preload("res://test/frontier/feel/signals.gd")

func _initialize():
	var desk := Watch.new()
	root.add_child(desk)
	desk.call_deferred("run")

class Watch extends Desk:
	var takes := {}
	func test_clips():
		var audio = port.audio
		var name_: String = port.g.reserve_id
		var group := []
		for clip:AudioStreamWAV in [audio._clips.start,audio._clips.clear,audio._gate.stream]:
			group.append(hash(clip.data))
			check(clip.get_length() >= .5 and clip.get_length()<1.5,"Short dispatch and depot cues")
			var peak := 0
			var buffer := clip.data
			for frame in range(0,buffer.size(),2):
				peak = maxi(peak,absi(buffer.decode_s16(frame)))
			check(peak < 32766 and peak > 4500,"Audible without clipping, peak %d"%peak)
		check(group[0] != group[1],"Departure and answer are distinct")
		if takes.has(name_):
			check(takes[name_] == group,"Both water posts use the same local signal")
		else:
			for other in takes:
				for i in 3:check(group[i] != takes[other][i],"Local hardware sounds different")
			takes[name_] = group
		audio.event({"kind":"leak","value":2,"lost":0})
		check(not audio._gate.playing,"No gate for an uncharged second truck")
		audio.mute(true)
		audio.event({"kind":"leak","value":1,"lost":1})
		check(not audio._gate.playing,"Mute covers regional debit")
		audio.mute(false)

	func test_clock():
		for p:Vector2 in [Vector2.ZERO,Vector2(500,170),Vector2(635,165),Vector2(1211,114),Vector2(-10,1630),Vector2(1799,483)]:
			check(Rect2(8,92,1264,522).encloses(Signals.ticket(p)),"Loss card remains visible at "+str(p))
		check(not Signals.STAMP.intersects(port.LOCAL_TOOL),"Wave slip leaves crew equipment available")
		check(Signals.alarm(0.) and not Signals.alarm(.21) and Signals.alarm(.29) and not Signals.alarm(.5),
				"Two clipped flashes only")
		check(Signals.travel(.025)==0. and Signals.travel(.308)>.99 and Signals.travel(.36)<.97 and
			Signals.travel(.45)==1.,"Dwell, drop, single rebound and rest")
		var slip := Signals.new()
		slip.debit(0)
		check(not slip.amount,"A truck leaving empty earns no receipt")
		slip.debit(1)
		slip.advance(.23)
		slip.debit(2)
		check(slip.amount==3,"Close arrivals share a single receipt")
		slip.advance(.52)
		slip.debit(4)
		check(slip.amount==4,"Late arrivals get their own receipt")
		slip.advance(1.17)
		check(not slip.amount,"Release the playfield")

	func sight_lines():
		var s:Signals=port.signals
		var g:Game=port.g
		for tilt in 3:
			port.lens.tilt(tilt,true)
			for step in 23:
				var zoom := 1.65 if step==21 else (2.45 if step==22 else 1.+.1*step)
				port.goto(g.map.DEPOT,zoom)
				var south:=g.map.DEPOT.y < s._meter.position.z
				var tip:=Map.screen(Map.projected_foot(s._meter.position+(Vector3.ZERO if south else Vector3.UP*s._height)))
				var card:=Signals.ticket(tip,south)
				check(not card.intersects(Signals.STAMP),"Loss card clear of dispatch")
				var clearance:=INF
				for route in [g.map.road,g.map.lower]:
					for p:Vector2 in route:
						var pixel:=Map.screen(p)
						clearance=minf(clearance,pixel.distance_to(pixel.clamp(card.position,card.end)))
				check(clearance>Map.pixels().y*.91,"Loss clear of road at tilt %d zoom %.2f, %.1f px"%[tilt,zoom,clearance])
				check(not card.grow(9.).has_point(tip),"Receipt leaves the glass in view")
		port.lens.tilt(0,true)
		port.goto(Vector2.ZERO,1.)

	func test_store():
		var g:Game = port.g
		var signals:Signals = port.signals
		var full := signals._pointer.position.y
		check(not signals._lamp.visible and (signals._height>1.4 or is_equal_approx(signals._height,.85)) and signals.amount==0,"Full glass, lamp off")
		key(KEY_SPACE)
		check(port.audio._dispatch and port.audio._dispatch.stream==port.audio._clips.start,"Downward pair on Space")
		key(KEY_X)
		port.tick(.2)
		check(is_equal_approx(port.announcement,1.45),"Dispatch uses wall time at double speed")
		var hired := g.water
		var drain:Vector2 = g.map.road[g.map.SPILL_SITES[0]]
		check(g.use_spill(drain),"Spill available")
		port.tick(.04)
		check(not signals.amount and not signals._lamp.visible and g.water<hired and
				signals._pointer.position.y<full,"Pumping moves the float without a raid")
		var before := signals._pointer.position.y
		var stock := g.water
		# Clear traffic from the test lane, then let actual cabs cross
		# together to exercise the sequence of combined raid receipts.
		for cab in g.enemies.duplicate():g._kill(cab)
		for code in ["b","b"]:
			var raider:=g._make_enemy(g.convoy[code],1)
			raider.distance=g.map.distances.back()
		g._departures()
		port.tick(.04)
		check(signals.amount==stock-g.water and signals.amount>=2,"Receipt tracks the actual debit")
		check(signals._lamp.visible and port.audio._gate.playing,"Alarm pulse and pressure voice")
		check(is_equal_approx(signals._pointer.position.y,before),"Witness remembers the old level")
		port.tick(.398)
		check(is_equal_approx(signals.age,.199) and not signals._lamp.visible,"Dark beat at double speed")
		check(signals._pointer.position.y<before,"Witness drops as the tank drains")
		key(KEY_P)
		port._process(.149)
		check(is_equal_approx(signals.age,.199),"A pause freezes a raid")
		key(KEY_P)
		port.tick(.222)
		check(signals._lamp.visible,"Second beat at double speed")
		finish()
		check(port.announcement==1.95 and port.audio._dispatch.stream==port.audio._clips.clear,
			"Rising answer on the paid receipt")
		port.tick(1.68)
		check(not signals.amount and not signals._lamp.visible and is_equal_approx(
			signals._pointer.position.y,signals._meter.position.y+signals._height*float(g.water)/g.starting_water()),
			"Close ledger at correct final level")
		check(port.announcement>.9,"Road clear remains readable after a last-truck debit")
		restart()
		check(signals.amount==0 and is_equal_approx(signals._pointer.position.y,full),"Restart restores the float")
		var count:int=port.rigs.scenery.get_child_count()
		for j in 3:restart()
		check(port.rigs.scenery.get_child_count()==count,"No mounting duplicates")
		port.g.water=1
		key(KEY_SPACE)
		var final_cab:Dictionary = port.g._make_enemy(port.g.convoy.h,1)
		final_cab.distance=port.g.map.distances.back()
		port.g._departures()
		port.tick(Game.TICK)
		check(signals.amount==1 and port.g.phase=="lost" and signals._lamp.visible and
				is_equal_approx(signals._pointer.position.y,signals._meter.position.y),
				"Final raid shows actual last unit and empty glass")

	func run():
		port=get_tree()
		var shared:Array=port.root.get_children()
		for script in [Canal,Mill,Dock,Thaw]:
			port.set_script(script)
			port._boot()
			site=port.g.map.id
			await redraw()
			test_clips()
			test_clock()
			sight_lines()
			test_store()
			print(site," passed through receipt, ",checks," checks")
			await release(shared)
		print("Regional signals: %d checks, %d failed"%[checks,failed])
		port.quit(1 if failed else 0)
