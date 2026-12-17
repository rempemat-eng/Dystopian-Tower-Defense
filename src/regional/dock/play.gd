extends "res://src/regional/yard.gd"
const Layout=preload("res://src/regional/dock/definition.gd")

func make_game()->Game:return Layout.make(difficulty)

func entries()->Dictionary:
	return {
		"Ferry lift":"The brake holds one truck for 3.2 seconds and opens a sling. One call each wave.",
		"Sling carrier":"Takes 4 diesel. Secure slings land with six extra plates.",
		"Checkweigher":"Inspect a sling before landing. Stops the plates and lowers the draw to 2 diesel.",
		"Tare":"Brake only freight. Overweight locks the lift for 2 s after a checked load.",
		"Duplicate":"Collect on a stopped sling or recovered tank. Goods received pays 10 per tank.",
		"Workshop":"Brake while it pauses or have a Checkweigher cover the lift to stop twelve plates.",
		"Spillway":"Unavailable on a dry shift." if g and g.restriction=="dry_shift" else "Flood either road with seawater, even on the ferry deck."}

func action(game:Game)->void:
	if game.rules.call_lift(game):sound("build")
	elif game.phase=="build":say("Call the brake when the ferry opens")
	elif game.rules.last_call!=game.wave:say("No more ferry loads")

func local_status(game:Game)->String:return game.rules.tool_status(game)

func instructions(game:Game)->String:
	var cab:Dictionary=game.rules.passenger(game)
	if cab and cab.warning>0.:
		return Board.Words.line("Workshop stop. Press {key} now to prevent twelve plates.",{"key":board.key_label("tool")}) if game.rules.last_call!=game.wave else "Brake spent. A Checkweigher beside the lift can stop the repair."
	if game.rules.queued:return "Brake set. The next truck will wait in the lift. The shore road stays open."
	if cab and game.rules.held>0.:
		return "Truck held. The sling is open. Watch the shore road." if cab.type=="sling" else "Truck held. The shore road stays open."
	if game.wave==1 and game.rules.last_call==1:
		return "The brake resets next wave. Cover the bend where the two roads meet."
	if game.convoy.has("o"):
		for driver in game.enemies:
			if driver.type=="chief" and not driver.flag_used:
				if game.spell_ready("spill"):
					return "Stop the Road boss before it signals or use the Spillway to interrupt the signal."
				return "Stop the Road boss before it waves the Breaker through."
	if game.convoy.has("D") and "D" in game.dispatch().formation:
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
	if "w" in game.dispatch().formation and (game.rules.canceled or game.rules.fitted):
		for cab_ in game.enemies:
			if cab_.type=="shop":
				var amount:=game.take_at_gate(cab_.damage)
				if not amount:return "Depot sealed until the next wave."
				return ("No new plates. " if game.rules.canceled else "The workshop fitted 12 plates. ")+"Stop it before it takes %d diesel."%amount
		return "Keep the remaining loads away from the diesel tanks."
	if game.wave>game.waves.size() or (game.line_contract<0 and game.wave>10):return "Watch the upper deck queue and cover the east bend."
	if game.inspection():return "Save the brake for the halfway stop or cover the lift with a Checkweigher."
	if game.line_contract==1:return "Two slings, one brake. Brake one and let the Checkweigher handle the other."
	var ticket:=game.dispatch()
	if ticket.get("brief",""):return ticket.brief
	var notes:=[
		"Stop them reaching the diesel tanks. Brake as the first truck enters the lift.",
		"Hire a Checkweigher beside the lift. A checked load takes 2 diesel instead of 4.",
		"The quay stays open while the lift is held. Guard the bend behind the pumps.",
		"Choose the left scale refit to hold freight longer or the right for salvage tickets.",
		"A Picker wants the tank. Take it before the tow starts or stop the tow truck.",
		"Two slings arrive together. Hold the first until the Bowser passes.",
		"The Bowser train crushes loose tanks. Take a load early or keep the jam.",
		"Save the brake for the last sling. Runners take the shoulder past a queue.",
		"Place another crew after the merge. The second wave of freight can slip past the lift.",
		"Moored Pontoon vans lose their cover. Put a Mooring post within reach of the ferry.",
		"Watch both roads. The Road boss can signal a Breaker past a jam on the quay."]
	return notes[game.wave-1] if game.wave<=notes.size() else "Watch the upper deck queue and cover the east bend."
