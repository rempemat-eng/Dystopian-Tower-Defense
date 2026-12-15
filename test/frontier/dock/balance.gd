extends SceneTree
const Layout=preload("res://test/frontier/dock/definition.gd")
const Books=preload("res://test/frontier/books.gd")
const Order=preload("res://test/frontier/dock/order.gd")
var failures:=0
var completed:=0
var dry:=false
var extra:=false
var substitute:=false

func _initialize():
	var args:=Array(OS.get_cmdline_user_args())
	dry="dry" in args
	args.erase("dry")
	extra="overtime" in args
	args.erase("overtime")
	substitute="ratchet" in args
	args.erase("ratchet")
	if dry and extra:
		push_error("Select Dry shift or Overtime")
		quit(1)
		return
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
	Books.start(g,1 if dry else 2 if extra else 0)
	var start:int=g.scrap
	var series:=[]
	var ticks:=0
	while g.phase=="build":
		Books.advance(g)
		if extra and g.wave==16:
			if not g.stand_down():
				push_error("Cannot stand down after inspection "+key)
				failures+=1
			break
		if dry and g.charged:
			push_error("Pump charged in dry contract "+key)
			failures+=1
		if active:g.clear_yard()
		Order.issue(g,n,substitute)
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
	# The socket-for-socket comparison uses order 0. Other substitutions
	# remain available for experiments without imposing a result on them.
	var paired:=not substitute or (n==0 and not dry)
	var required_win:=active and not extra and paired and (not dry or n==2)
	var required_loss:=not active and mode>0 and paired
	if g.phase not in ["lost","won"] or (required_win and g.phase!="won") or (required_loss and g.phase!="lost"):
		push_error("Review ending for "+key)
		failures+=1
	while series.size()<(15 if extra else 10):series.append("—")
	print("| ","Swap " if substitute else "","Dry " if dry else "OT " if extra else "",key," | ",Order.NAMES[n]," | "," | ".join(series)," | ",g.phase," | ",g.rules.inspected," | ",roundi(ticks/60.)," |")
