extends SceneTree
const Order=preload("res://test/frontier/return/order.gd")

# The archived Scale house demonstration buys two Ratchets before it
# funds a first rifle. Heavy cabs now get through both of them. Keep
# the paid block and west-bank Line gang, but give the east bank a
# clear shot at the tractor as it arrives and a second at the bend.
const SCALE_HOUSE:=[
	["block",3],["gang",1],["sight",6],[1,0],[2,1],[2,1],
	[4,0],[1,0],[4,0],["sight",9],[5,0],[5,0],[3,1],[3,1]]


func _initialize():
	var options:=OS.get_cmdline_user_args()
	var detail:="--inspect" in options
	if detail:options.remove_at(options.find("--inspect"))
	var attempted:={}
	var cleared:={}
	for branch in [1,0]:
		for mode in [1,2,0]:
			for site in ["mill","canal"]:
				if options and not (str(branch)+str(mode)) in options:continue
				var order=Order.new(site,mode,branch)
				if site=="canal" and branch==1:order.left=SCALE_HOUSE.duplicate(true)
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
							if detail:print("BUSY ",site," w",wave+1," tick ",tick," count ",best)
						g.events.clear()
					if tick>=1200:quit(1);return
					rows.append("%d/%d"%[g.water,g.scrap])
				var n:int=g.rules.checked if site=="canal" else g.rules.stripped
				var key:String=site+str(mode)
				attempted[key]=attempted.get(key,0)+1
				if rows.size()!=4 or g.phase not in ["won","lost"] or n<g.map.goal:
					push_error("Unfinished order or missing local goal for "+key)
					quit(1)
					return
				if g.phase=="won":cleared[key]=true
				print("RESULT ",site," ",mode," ",branch," ",g.phase," ",rows," count ",n," posts ",g.towers.size()," next ",order.left.slice(0,1))
	for key in attempted:
		if attempted[key]==2 and not cleared.has(key):
			push_error("Neither order cleared "+key)
			quit(1)
			return
	quit(0 if attempted else 1)
