extends SceneTree
const Order=preload("res://test/frontier/return/order.gd")
func _initialize():
	var options:=OS.get_cmdline_user_args()
	for branch in [1,0]:
		for mode in [1,2,0]:
			for site in ["mill","canal"]:
				if options and not (str(branch)+str(mode)) in options:continue
				var order=Order.new(site,mode,branch)
				var g=order.g
				var rows:=[]
				for wave in 4:
					order.buy()
					if not g.start_wave():break
					var best:=0
					var tick:=0
					while g.phase=="wave" and tick<1200:
						order.attend()
						g.step(.1)
						tick+=1
						if g.enemies.size()>best and g.enemies.any(func(e):return e.type in ["pinch","carrier"] and e.x> -21.):
							best=g.enemies.size()
							if options:print("BUSY ",site," w",wave+1," tick ",tick," count ",best)
						g.events.clear()
					if tick>=1200:quit(1);return
					rows.append("%d/%d"%[g.water,g.scrap])
				var n:int=g.rules.checked if site=="canal" else g.rules.stripped
				print("RESULT ",site," ",mode," ",branch," ",g.phase," ",rows," count ",n," posts ",g.towers.size()," next ",order.left.slice(0,1))
	quit()
