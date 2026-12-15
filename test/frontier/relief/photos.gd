extends RefCounted
const Order=preload("res://test/frontier/relief/order.gd")
## The short shift has no persistent inventory. Capture native frames on
## two fresh runs, each paid for with the public shop order in order.gd.
static func run(yard)->bool:
	var site:String=yard.g.map.id
	var job:String=Order.Duty.LEGEND[site][0]
	var cab:String=Order.Duty.EXTRA[job]
	for path in 2:
		yard.back=false
		yard.relief=true
		yard.contract=0
		yard.difficulty=1
		yard._reset()
		var order=Order.new(site,1,path)
		order.g=yard.g
		var g=yard.g
		var caught:=false
		for wave in 4:
			if g.phase!="build":break
			order.buy()
			if not g.start_wave():break
			var post:Dictionary=g.tower_at(2)
			if not post or post.type!=job:return false
			var ticks:=0
			while g.phase=="wave" and ticks<1400:
				order.attend()
				g.step(.1)
				ticks+=1
				yard.elapsed+=.1
				var ready:=false
				if post.level==3:
					for e in g.enemies:
						if e.type==cab and g._in_range(post,e,4.2):
							ready=true
							break
					# Carry actual joint history into the still. Starting an
					# already-treated vehicle on this frame would show its
					# previous pose for the duration of the retraction.
					yard.relief_fittings.sync(yard.rigs.world,g,yard.elapsed,yard.preset)
				if site=="mill" and path==1 and (g.rules.open!=0 or g.rules.lock>3.8):ready=false
				if ready and g.enemies.size()>=3:
					if path==1:yard.selected=post.id
					var centre:Vector2=g._point(post)+Vector2(-1.15,-.76)
					yard.goto(centre,3. if path else 1.65)
					yard.show_step(.1)
					yard.rigs.render_target_update_mode=SubViewport.UPDATE_ONCE
					await yard.shot(site+["-Play.png","-Close.png"][path])
					caught=true
					break
				g.events.clear()
			if caught:break
		if not caught:return false
	return true
