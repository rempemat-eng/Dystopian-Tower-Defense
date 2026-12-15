extends SceneTree
const Layout=preload("res://test/frontier/dock/definition.gd")
const Books=preload("res://test/frontier/books.gd")
const Order=preload("res://test/frontier/dock/order.gd")
var failures:=0
var completed:=0
var dry:=false

func _initialize():
	var args:=Array(OS.get_cmdline_user_args())
	dry="dry" in args
	args.erase("dry")
	for n in Order.NAMES.size():
		for mode in [1,2,0]:
			for active in [true,false]:
				var key:="%d%s%d"%[mode,"A" if active else "P",n]
				if args and key not in args:continue
				run(key,mode,n,active)
				completed+=1
	quit(int(failures>0 or not completed))

func run(key:String,mode:int,n:int,active:bool):
	var g:=Layout.make(mode)
	if dry:Books.start(g,1)
	var start:int=g.scrap
	var series:=[]
	var ticks:=0
	while g.phase=="build":
		Books.advance(g)
		if dry and g.charged:
			push_error("Pump charged in dry contract "+key)
			failures+=1
		if active:g.clear_yard()
		Order.issue(g,n)
		g.start_wave()
		for step in 1600:
			if active:Order.attend(g)
			g.step(.1)
			ticks+=6
			g.events.clear()
			if g.phase!="wave":break
		if g.phase=="wave":
			failures+=1
			push_error("Transfer stalled in "+key)
			break
		if g.scrap<0 or g.water<0 or g.scrap!=start+g.ledger.waves+g.ledger.salvage+g.ledger.bounty+g.ledger.tags-g.ledger.spent:
			failures+=1
			push_error("Receipts disagree in "+key)
			break
		series.append("%d/%d"%[g.water,g.scrap])
	var required_win:=active and not dry
	var required_loss:=not active and mode>0
	if g.phase not in ["lost","won"] or (required_win and g.phase!="won") or (required_loss and g.phase!="lost"):
		push_error("Review ending for "+key)
		failures+=1
	while series.size()<10:series.append("—")
	print("| ","Dry " if dry else "",key," | ",Order.NAMES[n]," | "," | ".join(series)," | ",g.phase," | ",g.rules.inspected," | ",roundi(ticks/60.)," |")
