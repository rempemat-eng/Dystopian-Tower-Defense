extends "res://src/regional/yard.gd"
const DistrictMap=preload("res://src/regional/mill/register.gd")

func make_game()->Game:return DistrictMap.make(difficulty)

func entries()->Dictionary:
	return {
		"Drying blinds":"F opens the court or both returns. Leave 4.2 seconds before switching back.",
		"Covered dray":"Takes 2. Open its row once, or it hides to the merge. A Spillway strips cover.",
		"Patch balloon":"Takes 2. Flies above queues. Stop its Bowser repair within 1.92 s.",
		"Felt press":"Takes 10. Keep the court open or break four layers of felt with quick hits.",
		"Shift bell":"Calls a cab for one nearby crew. Pair with a Ratchet or Long sight.",
		"Day porter":"Keeps one sighting through a blind. Hand stamp passes it to a follower.",
		"Night porter":"Calls a hovering balloon. Knock off stops a repair and resets in eight seconds."}

func action(game:Game)->void:
	if game.phase not in ["build","wave"]:return
	game.rules.transfer()
	if game.phase=="build":game.rules.lock=0.

func local_status(game:Game)->String:
	var open:String="Court open" if game.rules.open else "Returns open"
	return open+("   %.1fs"%(ceilf(game.rules.lock*10.)/10.) if game.rules.lock>0. else "   /   Switch blinds")

func instructions(game:Game)->String:
	if game.rules.press_approach:
		return "Keep the court open until the press has passed. Closed blinds give it four fresh layers."
	if game.rules.alarm>0.:
		return "Patch in progress. Stop the balloon or the Bowser." if challenge else "Patch in progress. Flood the Bowser or stop the balloon."
	if game.rules.warning>0.:return game.rules.latest
	if game.wave>10:return "Another shift. The court is shorter. Keep a second crew at the water gate."
	return [
		"Guard the water. Press F to see a covered dray. Miss its whole row and it hides to the junction.",
		"A Patch balloon flies over the blinds. Use Cloudburst or a Ratchet to stop it.",
		"A Patch balloon repairs one Bowser. Stop either within 1.92 s." if challenge else "During a repair, press W and click the Bowser before the 1.92 s patch finishes.",
		"Sorting traffic turns back beside the paper rolls. One post between the rows can cover both passes.",
		"Wrecks slow the next truck. Claim their scrap before a Picker hooks one or a Bowser crushes it.",
		"The court runs straight to the water gate. Cover its far bend with a crew outside the blinds.",
		"Night porter calls a hovering balloon. Knock off stops the patch and resets in eight seconds.",
		"Watch for paired Bowsers. A second heavy can clear the first wreck before you claim it.",
		"Protect both roads where they join. A Road comb can slow a last sprint to the gate.",
		"The Felt press takes ten water. Keep the upper court open to deny it four layers of felt."
	][game.wave-1]
