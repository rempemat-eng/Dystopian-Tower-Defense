extends RefCounted
const Order=preload("res://test/frontier/return/order.gd")
## Same ticket as a player. The first crew hired on each plan is the
## contract crew. Advance only the simulation between photographed calls.
static func run(yard)->bool:
	var site:String=yard.g.map.id
	var cab:="pinch" if site=="canal" else "carrier"
	for path in [1] if "--loaded" in OS.get_cmdline_user_args() else [1,0]:
		yard.back=true
		yard._reset()
		var order=Order.new(site,1,path,true)
		order.g=yard.g
		var g=order.g
		var caught:=false
		for wave in 4:
			if g.phase!="build":break
			order.buy()
			if not g.start_wave():break
			var post:Dictionary=g.tower_at(2)
			if not post:return false
			var snap:bool=post.level==3
			var tick:=0
			while g.phase=="wave" and tick<1200:
				order.attend()
				g.step(.1)
				tick+=1
				yard.elapsed+=.1
				var crop:=false
				if snap:
					for e in g.enemies:
						if e.type!=cab:continue
						if site=="mill" and path==1:
							if e.grade==0 and e.x>=-16.4 and e.rolls:
								crop=true
								break
						elif abs(e.x-post.x)<2.5:
							crop=true
							break
				if crop:
					var centre:Vector2=g._point(post)+Vector2(-3. if site=="mill" and path==1 else -.6,-1.05)
					yard.show_step(.1)
					yard.goto(centre,3.)
					yard.rigs.render_target_update_mode=SubViewport.UPDATE_ONCE
					await yard.shot(site+["-Check.png","-Scale.png"][path])
					snap=false
					if post.level==3:caught=true
				g.events.clear()
				if caught:break
			if caught:break
		if not caught:return false
	return true
