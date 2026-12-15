extends SceneTree
## After -- pass e.g. 1A0 1P0 for Standard Backwash with/without
## orders during the wave, or no arguments for the complete matrix.
const Order=preload("res://test/frontier/thaw/order.gd")
const Books=preload("res://test/frontier/books.gd")
var contract:=0
var hold_oil:=false
const NAMES:=["Relief","Standard","Drought"]

func run(mode:int,branch:int,active:bool)->bool:
	var g=Order.Book.make(mode)
	Books.start(g,contract)
	var limit:=15 if g.overtime else 10
	var data:=[]
	var steady:=branch==3
	var shelf:=3 if branch==6 else branch%3
	var detail:=OS.get_cmdline_user_args().has("details")
	var start:int=g.scrap
	for j in limit:
		Books.advance(g)
		if g.challenge and g.charged:return false
		Order.issue(g,shelf)
		if not g.start_wave():return false
		var n:=0
		while g.phase=="wave" and n<2000:
			if active:
				if branch>=3 and n%60==0:Order.issue(g,shelf)
				Order.attend(g,steady,hold_oil)
			g.step(.1)
			g.events.clear()
			n+=1
		if g.phase=="wave":return false
		if active:g.clear_yard()
		if g.scrap<0 or g.water<0 or g.scrap!=start+g.ledger.bounty+g.ledger.salvage+g.ledger.waves+g.ledger.tags-g.ledger.spent:
			push_error("Heating receipts drifted")
			return false
		data.append("%d/%d"%[g.water,g.scrap])
		if detail:
			print(mode,branch," ",j+1," ",n," ",data.back()," posts ",g.towers.size()," ",g.rules.clears," rinses ",g.rules.stopped," stops ",g.rules.purges," floods ",g.rules.melted," thaws ",g.rules.checks," backwashes ",g.rules.tickets," trays ",g.phase)
		if g.phase!="build":break
	if g.overtime and g.phase=="build" and (g.wave!=16 or not g.stand_down()):return false
	while data.size()<limit:data.append("—")
	var title:String="Steady return" if steady else ("Reinvest " if branch in [4,5] else "")+Order.NAMES[shelf]
	if contract:title=Books.TERMS[contract]+" · "+title
	if hold_oil:title="Hold oil · "+title
	print("| ",NAMES[mode]," | ",title,"" if active else " passive"," | "," | ".join(data)," | ",g.phase," |")
	if g.phase not in ["won","lost"]:return false
	if contract:return g.run_summary().stars==0
	# Both Condenser branches and Two pits must clear every mode.
	# Following the same shopping lists passively must cost the reserve
	# outside Relief. Other runs measure where an opening breaks down.
	if not active:return mode==0 or g.phase=="lost"
	if branch in [3,4,6]:return g.phase=="won"
	if mode!=2 and branch in [0,1]:return g.phase=="won"
	return true

func _initialize():
	var failed:=false
	var labels:=[]
	for key in OS.get_cmdline_user_args():
		if key=="details":continue
		if key=="hold":
			hold_oil=true
			continue
		if key in ["dry","overtime"]:
			if contract:
				push_error("Choose a single contract")
				quit(1)
				return
			contract=1 if key=="dry" else 2
		else:labels.append(key)
	if hold_oil and contract:
		push_error("Use hold on a regular shift")
		quit(1)
		return
	if not labels and (contract or hold_oil):labels=["1A3"]
	if not labels:
		for mode in [1,2,0]:
			for branch in 7:
				labels.append("%dA%d"%[mode,branch])
				# Reinvestment follows the same list. Each list needs
				# only one passive control.
				if branch<3 or branch==6:labels.append("%dP%d"%[mode,branch])
	for key in labels:
		if key.length()!=3 or key[0] not in "012" or key[1] not in "AP" or key[2] not in "0123456" or (key[1]=="P" and key[2] in "345"):
			push_error("Unknown order "+key)
			failed=true
			continue
		if not run(int(key[0]),int(key[2]),key[1]=="A"):
			push_error("Review order "+key)
			failed=true
	quit(int(failed))
