extends "res://test/frontier/desk_test.gd"
## Switch contracts from the real dock before trading, preview both
## refits, then check selling, dispatch and restart at all four stops.
const Order=preload("res://test/frontier/relief/order.gd")
const Dock=preload("res://test/frontier/dock/play.gd")
const Thaw=preload("res://test/frontier/thaw/play.gd")

func _initialize():
	var probe:=Probe.new()
	root.add_child(probe)
	probe.call_deferred("run")

class Probe extends Desk:
	func run() -> void:
		port=get_tree()
		var original:=campaign()
		var shared:Array=port.root.get_children()
		for script in [Canal,Mill,Dock,Thaw]:
			port.set_script(script)
			port._boot()
			site=port.g.map.id
			await redraw()
			button(KEY_K)
			await redraw()
			check(port.relief and not port.back and port.contract_title()=="Second call","Four-wave button")
			key(KEY_C)
			check(port.contract==0 and not port.g.challenge and not port.g.overtime,"No double contracts")
			if script in [Canal, Mill]:
				key(KEY_N)
				check(port.back and not port.relief,"Back shift replaces Second call")
				key(KEY_K)
				check(port.relief and not port.back,"Second call replaces Back shift")
			button(KEY_K)
			check(not port.relief and port.g.waves.size()==10,"Full shift restored")
			key(KEY_C)
			key(KEY_K)
			check(port.relief and not port.challenge and port.contract==0,"No challenge carried across")
			for branch in 2:
				await fit(branch)
				restart()
				check(port.relief and port.g.waves.size()==4,"Restart retains contract")
			check(original==campaign(),"No campaign mutations")
			await release(shared)
		print("Second call desk: %d checks, %d failed"%[checks,failed])
		port.quit(1 if failed else 0)

	func fit(branch:int)->void:
		var g:Game=port.g
		var card:Array=Order.PLAN[site][0]
		var job:String=card[0]
		var pad:Vector2=g.map.sites[card[1]]
		var slot:int=g.tower_types().find(job)
		check(slot>=0 and g.waves.size()==4 and port.dispatch_note()==Order.Duty.LESSONS[site][0],"Local crew and dispatch")
		if slot<0:return
		await redraw()
		button(KEY_1+slot)
		check(port.chosen==job,"Purchase button selects local crew")
		port.cursor=Map.screen(pad)
		port.tick(0.)
		check(port.rigs.trade==job and port.rigs.stake and port.rigs.approved,"Survey borrowed the local model")
		press(port.cursor)
		port.tick(0.)
		check(g.towers.size()==2 and g.towers.back().type==job and not port.rigs.stake,"Purchase from a real pad")
		if g.towers.size()!=2:return
		var t:Dictionary=g.towers.back()
		g.scrap+=500
		for level in [2,3]:
			await redraw()
			var owed:int=g.scrap-t.upgrade_cost
			button(KEY_U if level==3 else (KEY_Q if branch==0 else KEY_E))
			port.tick(0.)
			check(t.level==level and t.branch==branch and g.scrap==owed,"Exact refit and charge")
		await redraw()
		button(KEY_DELETE)
		port.tick(0.)
		key(KEY_K)
		check(g.towers.size()==1 and port.g==g and port.relief,"Sale cannot reopen the contract")
		key(KEY_SPACE)
		port.tick(Game.TICK)
		check(g.phase=="wave" and port.announcement>0.,"Dispatch")
		key(KEY_P)
		key(KEY_K)
		check(port.hold and port.g==g,"Pause freezes contract")
