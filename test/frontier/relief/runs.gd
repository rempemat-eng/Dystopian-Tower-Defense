extends SceneTree
const Order=preload("res://test/frontier/relief/order.gd")
func _initialize():
	var args:=OS.get_cmdline_user_args()
	var swap:="--swap" in args
	if swap:args.remove_at(args.find("--swap"))
	var both:="--both" in args
	if both:args.remove_at(args.find("--both"))
	# Preserve the previous west-bank Ratchet opening for comparisons
	# against b5d128a. The current default uses Long sight in the middle.
	var west:="--west" in args
	if west:args.remove_at(args.find("--west"))
	var skipped:=false
	var count:=0
	for site in Order.PLAN:
		if west and site!="thaw":continue
		for mode in 3:
			var won:=false
			for branch in 2:
				if swap and not both and (mode==0 or branch==0):continue
				if args and site not in args and str(mode) not in args and site+str(mode)+str(branch) not in args:continue
				var order=Order.new(site,mode,branch)
				if west:
					order.left=order.left.slice(0,6)+[["repeater",8],[4,1],[4,1],["repeater",9],[5,0],[5,0],["sight",3]]
				if swap:order.left[0][0]="repeater"
				var g=order.g
				var trail:=[]
				var hits:=[]
				var hires:=[]
				count+=1
				for wave in 4:
					order.buy()
					if not g.start_wave():break
					var ticks:=0
					var leaks:=0
					while g.phase=="wave" and ticks<1400:
						order.attend()
						g.step(.1)
						ticks+=1
						for event in g.events:
							if event.kind=="leak":leaks+=event.value
						g.events.clear()
					if ticks>=1400:
						push_error(site+" never finished")
						quit(1)
						return
					hits.append(leaks)
					trail.append("%d/%d"%[g.water,g.scrap])
					if g.phase!="build":break
				for t in g.towers:hires.append(t.type+str(t.level))
				print("RESULT ",site," ",mode," ",branch," ",g.phase," ",trail," served ",g.rules.served," ",hires," leaks ",hits)
				if g.phase=="won" and g.rules.served>=g.map.goal and g.tower_at(2).level==3:won=true
				if g.phase not in ["lost","won"]:skipped=true
			if not won and not args and not swap:skipped=true
	quit(1 if skipped or not count else 0)
