extends "res://src/regional/yard.gd"
const DistrictMap=preload("res://src/regional/mill/register.gd")

func make_game()->Game:return DistrictMap.make(difficulty)

func entries()->Dictionary:
	return {
		"Drying blinds":"Court and returns open in turn every 4.2 s. Closed blinds armour the Felt press.",
		"Covered dray":"Night watch or a post within 4 m can reveal the dray. Blinds do not reveal it.",
		"Patch balloon":"Takes 2. Flies above queues. Stop its Bowser repair within 1.92 s.",
		"Felt press":"Closed court blinds add four felt layers. Break them with quick hits.",
		"Shift bell":"Calls a stronger shot for a nearby crew. Pair with a Ratchet or Long sight.",
		"Day porter":"Gives a gunner longer to hit. Hand stamp calls the next cab too.",
		"Night porter":"Brakes a jam. Knock off can stop a repair or a heavy shove."}

func action(game:Game)->void:
	if game.line_contract>=0 or game.phase not in ["build","wave"]:return
	game.rules.transfer()
	if game.phase=="build":game.rules.lock=0.

func local_status(game:Game)->String:
	if game.line_contract>=0:return game.rules.tool_status(game)
	var open:String="Court open" if game.rules.open else "Returns open"
	return open+("   %.1fs"%(ceilf(game.rules.lock*10.)/10.) if game.rules.lock>0. else "   /   Switch blinds")

func instructions(game:Game)->String:
	if game.rules.press_approach:
		return "Closed blinds give the Felt press four layers. Keep a Ratchet near the junction."
	if game.rules.alarm>0.:
		return Board.Words.line("Patch in progress. Press {key} and click the Bowser or stop the balloon.",{"key":board.key_label("spill")}) if game.spell_ready("spill") else "Patch in progress. Stop the balloon or the Bowser."
	if game.rules.warning>0.:return game.rules.latest
	if game.wave>game.waves.size() or (game.line_contract<0 and game.wave>10):return "Another shift. The court is shorter. Keep a second crew at the water gate."
	if game.inspection():return "Cover the court before the Felt press reaches the blinds."
	if game.line_contract==1:return "Balloons escort Bowsers on both roads. Stop the balloons with an air crew."
	var ticket:=game.dispatch()
	if ticket.get("brief",""):return ticket.brief
	var notes:=[
		"Guard the water. The blinds switch every 4.2 seconds. Cover both rows.",
		"A Patch balloon flies over the blinds. Use Cloudburst or a Ratchet to stop it.",
		"Use the Spillway on the Bowser before the 1.92 s repair finishes." if game.spell_ready("spill") else "A Patch balloon repairs one Bowser. Stop either within 1.92 s.",
		"Sorting traffic turns back beside the paper rolls. One post between the rows can cover both passes.",
		"Wrecks slow the next truck. Claim their scrap before a Picker hooks one or a Bowser crushes it.",
		"The court runs straight to the water gate. Cover its far bend with a crew outside the blinds.",
		"Night porter calls a hovering balloon. Knock off stops the patch and resets in eight seconds.",
		"Watch for paired Bowsers. A second heavy can clear the first wreck before you claim it.",
		"Protect both roads where they join. A Road comb can slow a last sprint to the gate.",
		"A Felt carrier halves hits on the truck behind it. Strip the roll first.",
		"Two Bowsers follow the carrier. Watch for the repair on the long road."
	]
	return notes[game.wave-1] if game.wave<=notes.size() else "Cover both roads where they meet at the water gate."
