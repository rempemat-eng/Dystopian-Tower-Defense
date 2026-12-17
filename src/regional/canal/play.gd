extends "res://src/regional/yard.gd"
## Standalone Ropewalk book. No save calls and no registration on Main 06.
const Layout=preload("res://src/regional/canal/definition.gd")

func make_game()->Game:
	return Layout.make(difficulty)

func entries()->Dictionary:
	return {
		"Chain tractor":"Each water cart adds four plates. Hire the Line gang west of the lock.",
		"Line gang":"Cuts once per tractor. Slack rope slows and protects the drop. Twin sheave drops both for less each.",
		"Transfer table":"One truck at a time. The first loose load by the west bank is worth up to 12 extra scrap.",
		"Lock dredger":"Snags a west load to cross in 1 second. Collect it during the 2.5 second warning."}

func instructions(run:Game)->String:
	if run.phase=="build":
		if run.wave>run.waves.size() or (run.line_contract<0 and run.wave>10):return "The next convoy is approaching. Keep the east tank supplied or stand down."
		if run.inspection():return "Lock dredger steals a loose load to cross faster. Collect the load before the cable tightens."
		if run.line_contract==1:return "Gliders cross while the tractor waits. Cover the flight path as well as the west queue."
		var ticket:=run.dispatch()
		if ticket.get("brief",""):return ticket.brief
		match run.wave:
			1:return "Protect the east tank. Place the Line gang by the west queue to cut a tractor’s water cart."
			2:return "The table carries one truck. Collect a loose cart or leave it to hold a queue."
			3:return "Upgrade the Line gang. Twin sheave cuts both carts. Slack rope protects a more valuable load."
			4:return "A Bowser crushes loose carts. Click first or leave one to slow light traffic."
			5:return "Only one crossing at a time. Stovepipe hits the queue. Long sight covers the east bend."
			6:return "Gliders fly over the lock. A Ratchet near the east landing can reach both routes."
			7:return "Last trolley stops a tractor at the west bollards while your crews work on the queue."
			8:return "Empty return takes a nearby loose load as the deck comes back."
			9:return "Watch the new flight line. Side deck tracks Gliders faster."
			10:return "Road comb L1 stops a Pinch cab sprinting." if run.line_contract>=0 else "Pinch cabs sprint out of the queue. Put a Stop block on the east road."
			11:return "Leave a loose cart to hold light traffic or bank it before a Bowser arrives."
			_:return "Cover the west queue while the tractor crosses."
	for e in run.enemies:
		if e.has("claim"):return "Dredger on the line! Collect its load in %.1f s or the machine gets a 1 second crossing."%e.warning
		if e.get("clutched",false) and e.distance<run.map.traffic.far:return "Load stolen. The dredger has a fast crossing. Guard the east landing."
	if run.map.traffic.held>0.:return "Brake on. The queue is exposed to the west crews."
	if run.rules.prize(run):return "Click a loose load for scrap. Left in the lane it slows traffic until a Bowser hits."
	return "One vehicle per crossing. Cut the carts to reduce the water a tractor can take."

func local_status(run:Game)->String:
	return run.rules.tool_status(run)

func action(run:Game)->void:
	if run.line_contract>=0:return
	if not run.rules.wind(run):say("One capstan call during each wave")
