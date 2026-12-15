extends "res://test/frontier/dock/play.gd"
## Reproduce the Standard long-quay order on the linked dispatch book.
## No scripted actors, free credit, timeline jumps or changes to stock.
const Regional=preload("res://test/frontier/line/east_duty.gd")
const LocalJobs=preload("res://test/frontier/line/local_freight.gd")
const Gangs=preload("res://test/frontier/line/portable.gd")
const Rail=preload("res://src/dry_freight.gd")

func make_game()->Game:
	var shift:=Layout.make(1)
	Rail.apply(shift)
	LocalJobs.apply(shift)
	if not Gangs.apply(shift,["repeater","scale","mortar","sight","pitch","rack"]):
		push_error("Invalid crew manifest")
	Regional.apply(shift)
	return shift

func samples():
	var seen:={}
	while g.phase=="build":
		g.clear_yard()
		Order.issue(g,2)
		if not g.start_wave():break
		for i in 1600:
			Order.attend(g)
			g.step(.1)
			elapsed+=.1
			var hero:={}
			var frame:=""
			for e in g.enemies:
				if e.type=="chief" and e.x> -12.:frame="Convoy"
				elif e.type=="breaker" and e.passing and e.weave>.89 and e.x> -15.:frame="Escort"
				elif e.get("machine","")=="draw" and e.x> -4.8 and e.tanks==2:frame="LastDraw"
				elif e.type=="shop" and e.warning>0.:frame="Workshop"
				if frame and not seen.has(frame):
					hero=e
					break
				frame=""
			if frame:
				seen[frame]=true
				goto(g._point(hero)-Vector2(1.,0.),2.42)
				show_step(.1)
				await shot(frame+".png")
			g.events.clear()
			if g.phase!="wave":break
		print("Shift ",g.wave,"  ",g.phase,"  ",g.water,"  ",g.scrap)
		if g.phase=="wave":break
	if not seen.has("LastDraw"):push_error("Last Draw missed the camera")
