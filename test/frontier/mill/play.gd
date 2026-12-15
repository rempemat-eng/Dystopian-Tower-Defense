extends "res://test/frontier/yard.gd"
const Order=preload("res://test/frontier/mill/order.gd")

func make_game()->Game:return Order.Book.make(difficulty)

func entries()->Dictionary:
	return {
		"Drying blinds":"F opens the court or both returns. Leave 4.2 seconds before switching back.",
		"Covered dray":"Takes 2 water. Hides in closed canvas. Open its row or catch it past the blinds.",
		"Breakdown van":"Takes 2. Stops once to mend a Bowser. Stop either cab in 1.92 seconds.",
		"Felt press":"Takes 10. Keep the court open or break four layers of felt with quick hits.",
		"Shift bell":"Calls a cab for one nearby crew. Pair with a Ratchet or Long sight.",
		"Day porter":"Keeps one sighting through a blind. Hand stamp passes it to a follower.",
		"Night porter":"Calls a stopped van. Knock off stops a repair and resets in eight seconds."}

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
		return "Repair van stopped. Stop either cab before the patch lands." if challenge else "Repair van stopped. Flood either cab or stop the van before it patches the Bowser."
	if game.rules.warning>0.:return game.rules.latest
	if game.wave>10:return "Another shift. The court is shorter. Keep a second crew at the water gate."
	return [
		"Guard the morning water. Press F to open the upper court when a covered dray hides behind canvas.",
		"Place a Shift bell near the Ratchet. Upgrade with Q to keep a sighting when the blinds close.",
		"A van stops to patch a Bowser. Stop either cab within two seconds to break the repair." if challenge else "A van stops to patch a Bowser. W and a click on either cab interrupt the repair.",
		"Sorting traffic turns back beside the paper rolls. One post between the rows can cover both passes.",
		"Wrecks slow the next van. Claim their scrap before a Picker hooks one or a Bowser crushes it.",
		"The court runs straight to the water gate. Cover its far bend with a crew outside the blinds.",
		"Night porter calls a stopped van. Knock off stops the patch and resets in eight seconds.",
		"Watch for paired Bowsers. A second heavy can clear the first wreck before you claim it.",
		"Protect both roads where they join. A Road comb can slow a last sprint to the gate.",
		"The Felt press takes ten water. Keep the upper court open to deny it four layers of felt."
	][game.wave-1]

func samples():
	# Ordinary Day porter receipts. Skip drawing empty time, never a
	# simulation step, on the way to a shutter or repair decision.
	var service:=false
	var stamp:=false
	var screen:=false
	for wave in g.waves.size():
		Order.issue(g,0)
		tick(0.)
		if not g.start_wave():break
		var n:=0
		while g.phase=="wave" and n<2000:
			Order.attend(g)
			g.step(.1)
			n+=1
			elapsed+=.1
			if wave==0 and n==50:
				tick(0.)
				await shot("Mill.png")
				goto(Vector2(-9.6,-5.2),2.55)
				selected=2
				tick(0.)
				await shot("UnderCanvas.png")
				selected=-1
			for e in g.enemies:
				if not service and e.get("service_left",0.)>1. and e.get("service_left",0.)<1.32 and absf(e.x)<21.:
					tick(0.)
					goto(Vector2(e.x+.9,e.z),2.41)
					await shot("Service.png")
					service=true
				if not stamp and wave>1 and g.rules.handoffs>0 and e.get("called",0.)>1.9 and absf(e.x+6.)<4.:
					tick(0.)
					goto(Vector2(-6.,-5.9),2.93)
					selected=2
					tick(0.)
					await shot("HandStamp.png")
					selected=-1
					stamp=true
				if not screen and e.type=="press" and e.x> -10. and e.x<5.:
					tick(0.)
					goto(Vector2(e.x+1.1,e.z),2.3)
					await shot("Press.png")
					screen=true
			g.events.clear()
			slips.clear()
			if service and stamp and screen:return
		if g.phase!="build":break
		for w in g.wrecks.duplicate():g.collect(w.id)
