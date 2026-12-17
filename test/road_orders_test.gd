extends SceneTree
## Between-wave clearance, danger on either arm and the three local orders.
const Game=preload("res://src/game.gd")
const Profile=preload("res://src/profile.gd")
const Hud=preload("res://src/hud.gd")
var checks:=0
var failures:=0
var ui:=Hud.new()

func check(ok:bool,what:String):
	checks+=1
	if not ok:
		push_error(what)
		failures+=1

func load_at(g:Game,at:float)->Dictionary:
	var h:=g._make_enemy(g.convoy.h,20)
	h.distance=at
	g._position(h)
	g._kill(h)
	return g.wrecks.back()

func loose_loads():
	for stop in 4:
		for mode in 3:
			var g:=Game.new(stop,mode)
			g.start_wave()
			var w:=load_at(g,12.)
			var hot:=load_at(g,15.)
			hot.scorched=true
			hot.value=g.scorched_price(hot.value)
			var value:int=w.value+hot.value
			check(not g.yard_ready() and g.clear_yard()==0,"No in-wave shortcuts")
			g._finish_wave()
			w.hooked=true
			check(not g.yard_ready() and g.clear_yard()==0,"No double payment on a stale tow")
			w.hooked=false
			w.owner=15
			check(not g.yard_ready() and g.clear_yard()==0,"Hands off a reserved load")
			w.owner=-1
			var resume=Profile._decode(Profile._encode(g))
			check(resume!=null and resume.yard_ready(),"Loose loads survive Continue")
			if resume==null:continue
			var old:int=g.scrap
			for load_on_road in g.wrecks.duplicate():
				g.collect(load_on_road.id)
			check(resume.clear_yard()==value and resume.scrap==old+value,"Collect actual amounts, no crane or reel")
			check(resume.ledger==g.ledger and resume.pickups==g.pickups and resume.sweep==g.sweep,"One press matches hand claims and keeps future crew orders")
			check(resume.clear_yard()==0 and not resume.yard_ready(),"Do not pay on repeat")
			check(not Profile._decode(Profile._encode(resume)).yard_ready(),"No checkpoint duplication")
	# Deadwater's optional challenge deliberately keeps the hand count.
	for mode in 3:
		var g:=Game.new(0,mode,0,{},true)
		g.start_wave()
		var w:=load_at(g,15.)
		g._finish_wave()
		check(g.restriction=="manual" and not g.yard_ready() and g.clear_yard()==0 and not g.sweep,"No manual quota bypass")
		check(g.collect(w.id) and g.pickups.saved==1,"Hand claim remains available")
	var g:=Game.new(0)
	g.start_wave()
	load_at(g,15.)
	g._finish_wave()
	g.start_wave()
	check(g.pickups.discarded==1 and not g.pickups.saved and not g.clear_yard(),"Start still discards an unclaimed load")

func crossing():
	var g:=Game.new(0)
	ui.game=g
	g.start_wave()
	var arms:PackedFloat64Array=g.map.traffic.cuts
	var w:=load_at(g,arms[0])
	var far:=g._make_enemy(g.convoy.h,10)
	far.distance=arms[0]-3.
	var picker:=g._make_enemy(g.convoy.s,10)
	picker.distance=arms[1]-2.
	# An unclaimed wreck shows the payoff and approaching driver. Exact
	# distances and the time remaining are shown during a reel.
	var choice:=ui.wreck_hint(w)
	check(g.contested(w) and is_equal_approx(g.load_approach(picker,w),2.) and "Picker approaching" in choice,
		"Warn for the nearer vehicle on the other arm")
	check("Take %d now or risk up to %d"%[w.value,Game.WRECK_CAP] in choice,"Show the current value and the risk ceiling")
	w.reeling=1
	w.wound=.25
	var race:=ui.wreck_hint(w)
	check("2.0 s left" in race and "Picker 2.0 m" in race and "18 scrap" in race,"Incoming claim stays visible while reeling")
	check((ui.font.get_string_size(race,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+40.)*1.15<1240.,"Race fits at maximum UI scale")
	w.reeling=-1
	picker.distance+=3.
	check(g.load_approach(picker,w)==INF and is_equal_approx(g.load_approach(far,w),3.) and "Bowser approaching" in ui.wreck_hint(w),"Never warn for a vehicle ahead")
	g.toggle_sweep()
	far.distance-=2.
	check(g.contested(w) and is_equal_approx(g.load_approach(far,w),5.) and "Bowser approaching" in ui.wreck_hint(w),"Same inclusive 5 m behind for the crew")
	far.distance-=.01
	check(not g.contested(w) and "arriving" in ui.wreck_hint(w),"Safe clock when both arms are clear")

func fan():
	var g:=Game.new(1)
	ui.game=g
	var patterns:={}
	for degree in range(-177,180,3):
		var bearing:=deg_to_rad(float(degree))
		g.aim_fan(bearing)
		var msg:=ui.fan_hint(bearing)
		patterns[msg]=true
		g.events.clear()
		g.dust.clear()
		g.rules.resolve(g,{"machine":"rake"})
		var sites:Array=g.rules.rake_sites(g.map)
		var counts:=[0,0,0]
		for event in g.events:
			if event.kind!="scour":continue
			var i:=sites.find(Vector2(event.x,event.z))
			counts[2 if i==4 else i%2]+=1
		check(("HIGH %d of 2"%counts[0]) in msg and ("RAIL %d of 2"%counts[1]) in msg and ("Merge clear" in msg)==bool(counts[2]),"Report exact rake vents at %d degrees"%degree)
	check(patterns.size()>=4,"Different bearings give distinct choices")

func crane():
	for scorched in [false,true]:
		for amount in [Game.WRECK_BASE,Game.WRECK_CAP]:
			var g:=Game.new(2)
			ui.game=g
			g.start_wave()
			var w:=load_at(g,12.)
			w.scorched=scorched
			w.value=g.scorched_price(amount) if scorched else amount
			var base:int=w.value
			var hint:=ui.crane_hint(w)
			check(g.rules.bank(g,w.id),"Free crane sample")
			var paid:int=g.ledger.salvage
			check("%d scrap"%paid in hint and ("+%d over a click"%(paid-base) in hint if paid>base else "Esc then click" in hint),"Advertise net gain or tell player how to save the lift")

func pump():
	var g:=Game.new(3)
	ui.game=g
	g.start_wave()
	var tide=g.rules
	for tick in [0,360,730,960,1319,1320,2050,2460,2520]:
		for surge in [0,100,420]:
			for i in 3:
				tide.ticks=tick
				tide.surge=surge
				var hint:=ui.pump_hint(i)
				if "Dry for" in hint:check("Dry for %d s."%ceili(tide.wait(i)/60.) in hint,"Dry hint and bank countdown round the same way")
				var wet:=0
				for step in tide.PUMP_DURATION:
					wet+=int(tide.flooded(i))
					tide.ticks+=1
					tide.surge=maxi(0,tide.surge-1)
				check(("%.1f s of tide"%(wet/60.) in hint) if wet else "Wait" in hint,"Pumping window matches every forecast tick")
	check("Choose bank" in ui.pump_hint(-1),"Outside sign or bank")

func flights():
	const Survey=preload("res://src/site_survey.gd")
	for stop in 4:
		for route in 2:
			var g:=Game.new(stop)
			ui.game=g
			g.wave=1 if route==0 else g.map.high_from
			g.wave=Survey.flight_wave(g)
			g.start_wave()
			var wing:=g._make_enemy(g.convoy.k,100)
			var posts:=[]
			for kind in ["repeater","flak","watch"]:
				for site:Vector2 in g.map.sites:
					posts.append({"type":kind,"x":site.x,"z":site.y,"range":g.tower_spec(kind).range,"seconds":0.})
			# Actual movement and combat eligibility, with no competing shots.
			for tick in 2400:
				g._move()
				if not g.enemies:break
				for post in posts:
					if g._valid(post,wing):post.seconds+=g.TICK
			check(g.enemies.is_empty(),"One Glider crossed the whole flight path")
			var best:=0.
			var missed:=0
			for post in posts:
				var p:=Vector2(post.x,post.z)
				var shown:=Survey.flight_seconds(g,p,post.range)
				check(absf(post.seconds-shown)<.05,"Flight estimate agrees with actual 60 Hz exposure on "+g.map.id)
				var note:=ui.air_hint(p,post.range)
				check(("out of range" in note)==(shown==0.) and "Gliders" in note,"Distinguish a complete miss from a short window")
				if stop==2:
					check(Survey.flight_seconds(g,p+Vector2(.15,.13),post.range)==shown,"Measure from the issued Salt pad, not the cursor")
				if post.type=="repeater":
					best=maxf(best,shown)
					if shown==0.:missed+=1
			check(best>0. and missed>0,"A mixed-use Ratchet can miss or cover a wing on "+g.map.id)
			print("Flight survey ",g.map.id," ",route," ",missed," of ",g.map.sites.size()," sites miss, longest %.2f s"%best)

func _initialize():
	loose_loads()
	crossing()
	fan()
	crane()
	pump()
	flights()
	ui.free()
	print("Road orders: %d checks, %d failed"%[checks,failures])
	quit(1 if failures else 0)
