extends SceneTree
## Run the whole matrix or pass a list such as 1A0 1P0 after -- for
## Standard Hand stamp with and without orders inside the dispatch.
const Order=preload("res://test/frontier/mill/order.gd")
const NAMES:=["Relief","Standard","Drought"]

func run(mode:int,branch:int,active:bool)->bool:
	var g=Order.Book.make(mode)
	var data:=[]
	var detail:=OS.get_cmdline_user_args().has("details")
	var start:int=g.scrap
	for j in g.waves.size():
		Order.issue(g,branch)
		if not g.start_wave():return false
		var n:=0
		while g.phase=="wave" and n<2000:
			if active:Order.attend(g)
			g.step(.1)
			g.events.clear()
			n+=1
		if g.phase=="wave":return false
		for w in g.wrecks.duplicate():
			if active:g.collect(w.id)
		if g.scrap<0 or g.water<0 or g.scrap!=start+g.ledger.bounty+g.ledger.salvage+g.ledger.waves+g.ledger.tags-g.ledger.spent:
			push_error("Mill receipts drifted")
			return false
		data.append("%d/%d"%[g.water,g.scrap])
		if detail:
			print(mode,branch," ",j+1," ",n," ",data.back()," posts ",g.towers.size()," ",g.rules.signals," calls ",g.rules.handoffs," stamps ",g.rules.patches," patches ",g.rules.saved," stops ",g.rules.turns," turns ",g.rules.wrapped," wraps ",g.phase)
		if g.phase!="build":break
	while data.size()<10:data.append("—")
	print("| ",NAMES[mode]," | ",Order.NAMES[branch],"" if active else " passive"," | "," | ".join(data)," | ",g.phase," |")
	if active and branch==0 and g.rules.handoffs==0:return false
	if active and branch==1 and g.rules.saved==0:return false
	if not active and mode==0:return g.phase in ["won","lost"]
	return g.phase==("won" if active else "lost")

func _initialize():
	var failed:=false
	var args:=OS.get_cmdline_user_args()
	var labels:=[]
	for key in args:
		if key!="details":labels.append(key)
	if not labels:
		for mode in [1,2,0]:
			for active in ["A","P"]:
				for branch in 3:labels.append("%d%s%d"%[mode,active,branch])
	for key in labels:
		if key.length()!=3 or key[0] not in "012" or key[1] not in "AP" or key[2] not in "012":
			push_error("Unknown order "+key)
			failed=true
			continue
		if not run(int(key[0]),int(key[2]),key[1]=="A"):
			push_error("Review order "+key)
			failed=true
	quit(int(failed))
