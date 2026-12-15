extends "res://test/frontier/yard.gd"
## Standalone Ropewalk book. No save calls and no registration on Main 06.
const Layout=preload("res://test/frontier/canal/definition.gd")

func make_game()->Game:
	return Layout.make(difficulty)

func entries()->Dictionary:
	return {
		"Chain tractor":"5 water. Two carts add four plates and two water each. Hire the Line gang west of the lock.",
		"Line gang":"Cuts once per tractor. Slack rope slows and protects the drop. Twin sheave drops both for less each.",
		"Capstan":"Press F once a wave. Bank a west load for up to 12 extra scrap, or stop a loaded crossing for 3.5 s.",
		"Lock dredger":"20 water. Snags a west load to cross in 1 second. Collect it during the 2.5 second warning."}

func instructions(run:Game)->String:
	if run.phase=="build":
		match run.wave:
			1:return "Protect the east tank. Place 6 by the west queue to cut a tractor’s water cart."
			2:return "F holds the trolley. With a load by the west queue it earns up to 12 extra scrap instead."
			3:return "Upgrade the Line gang. Twin sheave cuts both carts. Slack rope protects a more valuable load."
			4:return "A Bowser crushes loose carts. Click first or leave one to slow light traffic."
			5:return "Only one crossing at a time. Stovepipe hits the queue. Long sight covers the east bend."
			6:return "Gliders fly over the lock. A Ratchet near the east landing can reach both routes."
			7:return "Last trolley stops a tractor at the west bollards while your crews work on the queue."
			8:return "Empty return takes a nearby loose load as the deck comes back. Save F for an extra hold."
			9:return "Watch the new flight line. Side deck tracks Gliders faster."
			10:return "Lock dredger steals a loose load to cross faster. Collect the load before the cable tightens."
			_:return "Tougher traffic returns each shift. Hold the tank or stand down between dispatches."
	for e in run.enemies:
		if e.has("claim"):return "Dredger on the line! Collect its load in %.1f s or the machine gets a 1 second crossing."%e.warning
		if e.get("clutched",false) and e.distance<run.map.traffic.far:return "Load stolen. The dredger has a fast crossing. An unused brake can still hold the deck."
	if run.map.traffic.held>0.:return "Brake on. The queue is exposed to the west crews."
	if run.rules.prize(run):return "Click a loose load for scrap. Left in the lane it slows traffic until a Bowser hits."
	return "One vehicle per crossing. Each attached cart takes two extra water at the east tank."

func local_status(run:Game)->String:
	return run.rules.tool_status(run)

func action(run:Game)->void:
	if not run.rules.wind(run):say("One capstan call during each wave")

func samples():
	g.build(Layout.PLOTS[1],"gang")
	g.build(Layout.PLOTS[6],"repeater")
	g.start_wave()
	for i in 410:
		tick(.1)
		if g.map.traffic.fraction>.39 and g.map.traffic.taking>0:break
	await shot("Ropewalk.png")
	goto(Vector2(-2.1,-2.81),1.65)
	await shot("Transfer.png")
