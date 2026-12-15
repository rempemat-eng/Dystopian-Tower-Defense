extends "res://test/frontier/yard.gd"
const Layout=preload("res://test/frontier/dock/definition.gd")
const Order=preload("res://test/frontier/dock/order.gd")

func make_game()->Game:return Layout.make(difficulty)

func spill_refusal(point:Vector2)->String:
	if g.on_trestle(point):return "The high deck stays dry. Wash the quay or a drain."
	return super.spill_refusal(point)

func entries()->Dictionary:
	return {
		"Ferry lift":"Only one truck fits. F holds it for 3.2 seconds and opens a sling. One call each wave.",
		"Sling carrier":"Takes 4 diesel. Secure slings screen the descent and carry six plates onto the quay.",
		"Checkweigher":"Inspect a sling before landing. Stops the plates and lowers the draw to 2 diesel.",
		"Tare":"Brake only freight. Overweight locks the lift for 2 s after a checked load.",
		"Duplicate":"Collect on a stopped sling or recovered tank. Goods received pays 10 per tank.",
		"Workshop":"Takes 15 diesel. Press F or set a scale to Strongest during its 2 s stop to prevent 12 plates.",
		"Pump road":"Three drains past the lift. The Spillway spends diesel to pump seawater."}

func action(game:Game)->void:
	if game.rules.call_lift(game):sound("build")
	elif game.phase=="build":say("Call the brake when the ferry opens")
	elif game.rules.last_call!=game.wave:say("No more ferry loads")

func local_status(game:Game)->String:return game.rules.tool_status(game)

func instructions(game:Game)->String:
	var cab:Dictionary=game.rules.passenger(game)
	if cab and cab.warning>0.:
		return "Workshop stop. Press F now to prevent twelve plates." if game.rules.last_call!=game.wave else "Brake spent. Set a Checkweigher to Strongest to interrupt the workshop."
	if game.rules.queued:return "Brake set. The next truck will wait in the lift. The shore road stays open."
	if cab and game.rules.held>0.:
		return "Truck held. An open sling takes 2 diesel instead of 4. Watch the shore road." if cab.type=="sling" else "Truck held. The shore road stays open."
	if game.wave==1 and game.rules.last_call==1:
		return "The brake resets next wave. Cover the bend where the two roads meet."
	if game.wave==5 and game.convoy.has("o"):
		for driver in game.enemies:
			if driver.type=="chief" and not driver.flag_used:
				if game.charged:
					return "Wash the Road boss during its signal to stop the Breaker passing."
				return "Spillway spent. Stop the Road boss before it waves the Breaker through."
	if game.wave==9 and game.convoy.has("D"):
		if game.tractor:
			if not game.tractor.tanks:return "Both tanks are off. Stop the cab before it takes 4 diesel."
			return "Last Draw takes %d diesel. Hit the rear tank to save 8 or stop the cab."%game.tractor.damage
		if game._cursor<=game.dispatch().formation.find("D"):
			return "Last Draw takes 4 diesel plus 8 per trailer. Cut the rear tank or stop the cab."
	if game.wave==10 and (game.rules.canceled or game.rules.fitted):
		for cab_ in game.enemies:
			if cab_.type=="shop":
				return "No new plates. Stop the workshop before it takes 15 diesel." if game.rules.canceled else "The workshop fitted 12 plates. Cover the last bend before it takes 15 diesel."
		return "Keep the remaining loads away from the diesel tanks."
	if game.wave>10:return "Overtime. Watch the queue on the upper deck and cover the east bend."
	return [
		"Stop them reaching the diesel tanks. Press F as the first truck enters the lift.",
		"Hire a Checkweigher beside the lift. A checked load takes 2 diesel instead of 4.",
		"The quay stays open while the lift is held. Guard the bend behind the pumps.",
		"Choose Q on the scale to hold freight longer or E to earn salvage tickets.",
		"A Picker wants the tank. Take it before the tow starts or stop the tow truck.",
		"Two slings arrive together. Hold the first until the Bowser passes.",
		"The Bowser train crushes loose tanks. Take a load early or keep the jam.",
		"Save the brake for the last sling. Runners take the shoulder past a queue.",
		"Place another crew after the merge. The second wave of freight can slip past the lift.",
		"Save F for the halfway stop or set a Checkweigher to Strongest. Stop twelve plates."][game.wave-1]

func samples():
	var picked:=false
	var brake:=false
	for index in g.waves.size():
		if g.phase!="build":break
		g.clear_yard()
		Order.issue(g,0)
		tick(0.)
		if not g.start_wave():break
		for step in 1600:
			Order.attend(g)
			g.step(.1)
			elapsed+=.1
			var cab:Dictionary=g.rules.passenger(g)
			if not picked and cab and g.rules.fraction>.49 and g.rules.fraction<.75:
				goto(Vector2.ZERO,1.)
				show_step(.1)
				await shot("Dock.png")
				goto(Vector2(-5.,.8),2.72)
				show_step(.1)
				await shot("Lift.png")
				picked=true
				if "--quick" in OS.get_cmdline_user_args():return
			elif not brake and cab and cab.type=="shop" and cab.warning>0.:
				goto(Vector2(-5.,.77),2.5)
				show_step(.1)
				await shot("Workshop.png")
				brake=true
			g.events.clear()
			if g.phase!="wave":break
