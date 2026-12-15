extends "res://test/frontier/yard.gd"
## Standalone Ropewalk pilot. No save calls and no registration on Main 06.
const Layout=preload("res://test/frontier/canal/definition.gd")

func make_game()->Game:
	return Layout.make()

func instructions(run:Game)->String:
	if run.phase=="build":
		match run.wave:
			1:return "Protect the east tank. Put 6 by the west queue to cut off a tractor’s water cart."
			2:return "F holds the loaded trolley. With a wreck by the queue it hauls it up for +12 instead."
			3:return "Each cart costs 2 water. Twin sheave cuts both. Slack rope holds the tractor back."
			4:return "A Bowser crushes loose carts. Click first or use a load to hold up lighter traffic."
			_:return "One last dispatch. The tank must have at least one water left."
	if run.map.traffic.held>0.:return "The crossing is held. Crews on either bank can hit the tractor."
	if run.rules.prize(run):return "Click a loose cart for scrap. Left in the lane it slows traffic until a Bowser hits."
	return "One vehicle per crossing. Each attached cart takes two extra water at the east tank."

func local_status(run:Game)->String:
	if run.map.traffic.held>0.:return "Trolley held    %.1f s"%run.map.traffic.held
	if run.map.traffic.order:return "Hold next trolley"
	if run.rules.call_wave==run.wave:return "Capstan spent"
	if run.rules.prize(run):return "Haul wreck    +12 scrap"
	return "Hold trolley    3.5 s"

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
