extends "res://test/frontier/yard.gd"
const Order=preload("res://test/frontier/mill/order.gd")
func make_game()->Game:return Order.Book.make()
func action(game:Game)->void:
	game.rules.transfer()
	if game.phase=="build":game.rules.lock=0.
func local_status(game:Game)->String:
	var open:String="Court open" if game.rules.open else "Returns open"
	return open+("   %.1fs"%(ceilf(game.rules.lock*10.)/10.) if game.rules.lock>0. else "   /   Switch blinds")
func instructions(game:Game)->String:
	if game.rules.alarm>0.:return "Repair van stopped. Flood its lane or stop the van before it patches the Bowser."
	if game.rules.warning>0.:return game.rules.latest
	return [
		"Keep water for the morning draw. F opens one row. Covered drays hide behind closed blinds.",
		"Watch both roads. A Shift bell shares one sighting with a nearby crew.",
		"Stop the van before a patch lands. The Spillway breaks up the repair.",
		"Click wrecks for scrap. Keep the fast court open when drays take the short route.",
		"The felt press gains four screens if it enters a closed row. Open its shutters early."
	][mini(4,game.wave-1)]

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
