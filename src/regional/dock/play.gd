extends "res://src/regional/yard.gd"
const Layout=preload("res://src/regional/dock/definition.gd")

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
		"Workshop":"Press F or set a scale to Strongest during its 2 s stop to prevent 12 plates.",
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
		return "Truck held. The sling is open. Watch the shore road." if cab.type=="sling" else "Truck held. The shore road stays open."
	if game.wave==1 and game.rules.last_call==1:
		return "The brake resets next wave. Cover the bend where the two roads meet."
	if game.wave==5 and game.convoy.has("o"):
		for driver in game.enemies:
			if driver.type=="chief" and not driver.flag_used:
				if game.charged and game.exposure()>=game.spill_cost() and game.water>game.spill_cost():
					return "Wash the Road boss during its signal to stop the Breaker passing."
				return "Stop the Road boss before it waves the Breaker through."
	if game.wave==9 and game.convoy.has("D"):
		if game.limited() and (game.tractor or game._cursor<=game.dispatch().formation.find("D")):
			var amount:=game.take_at_gate(game.tractor.damage if game.tractor else game.convoy.D.damage)
			if not amount:return "Depot sealed. Collect loose tanks before a Picker gets them."
			var bare:bool=game.tractor and game.tractor.tanks==0
			return "Last Draw can take %d diesel. "%amount+("Both tanks are off. Stop the cab." if bare else "Hit the rear tank or stop the cab.")
		if game.tractor:
			if not game.tractor.tanks:return "Both tanks are off. Stop the cab before it takes 4 diesel."
			return "Last Draw takes %d diesel. Hit the rear tank to save 8 or stop the cab."%game.tractor.damage
		if game._cursor<=game.dispatch().formation.find("D"):
			return "Last Draw takes 4 diesel plus 8 per trailer. Cut the rear tank or stop the cab."
	if game.wave==10 and (game.rules.canceled or game.rules.fitted):
		for cab_ in game.enemies:
			if cab_.type=="shop":
				var amount:=game.take_at_gate(cab_.damage)
				if not amount:return "Depot sealed until the next wave."
				return ("No new plates. " if game.rules.canceled else "The workshop fitted 12 plates. ")+"Stop it before it takes %d diesel."%amount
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
