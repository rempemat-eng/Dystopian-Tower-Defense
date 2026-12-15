extends SceneTree
## Tight standard dispatches. All cash and upgrades come through Game.
const Order=preload("res://test/frontier/mill/order.gd")
func _initialize():
	var failed:=false
	for branch in [0,1,-1]:
		var g=Order.Book.make()
		print("Rag mill / ",["Day porter","Night porter","Unattended"][branch])
		for j in g.waves.size():
			if branch>=0:Order.issue(g,branch)
			if not g.start_wave():failed=true;break
			var n:=0
			while g.phase=="wave" and n<2000:
				if branch>=0:Order.attend(g)
				g.step(.1)
				g.events.clear()
				n+=1
			for w in g.wrecks.duplicate():
				if branch>=0:g.collect(w.id)
			print(j+1," ",g.water,"/",g.scrap," posts ",g.towers.size()," ",g.rules.signals," calls ",g.rules.handoffs," stamps ",g.rules.patches," patches ",g.rules.saved," stops ",g.rules.turns," turns ",g.phase)
			if g.phase!="build":break
		if g.phase!=("lost" if branch<0 else "won"):failed=true
		if branch==0 and g.rules.handoffs==0:failed=true
		if branch==1 and g.rules.saved==0:failed=true
	quit(int(failed))
