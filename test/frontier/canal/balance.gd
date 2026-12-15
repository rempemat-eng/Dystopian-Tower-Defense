extends SceneTree
## Each control issues the same staffed order, then leaves the crews to work.
## Pass 2A0 or 1P2 after -- to run only Drought Bollards or Standard East watch.
const Layout=preload("res://test/frontier/canal/definition.gd")
const Orders=preload("res://test/frontier/canal/orders.gd")
var failures:=0

func _initialize():
	var args:=OS.get_cmdline_user_args()
	for n in Orders.TITLE.size():
		for mode in [2,1,0]:
			for active in [true,false]:
				var key:="%d%s%d"%[mode,"A" if active else "P",n]
				if args and key not in args:continue
				run(key,mode,n,active)
	quit(int(failures>0))

func run(key:String,mode:int,n:int,active:bool):
	var g:=Layout.make(mode)
	var order:=Orders.new(n,active)
	var series:=[]
	var ticks:=0
	while g.phase=="build":
		order.buy(g)
		g.start_wave()
		for step in 900:
			g.step(.2)
			ticks+=12
			order.act(g)
			g.events.clear()
			if g.phase!="wave":break
		if g.phase=="wave":
			failures+=1
			push_error("Transfer stalled in "+key)
			break
		if g.scrap<0 or g.water<0 or g.scrap!=g.START_SCRAP+g.ledger.waves+g.ledger.salvage+g.ledger.bounty+g.ledger.tags-g.ledger.spent:
			failures+=1
			push_error("Receipts disagree in "+key)
			break
		series.append("%d/%d"%[g.water,g.scrap])
	if not active and mode>0 and g.phase=="won":
		failures+=1
		push_error("Passive order won "+key)
	while series.size()<10:series.append("—")
	print("| ",key," | ",Orders.TITLE[n]," | "," | ".join(series)," | ",g.phase," | ",g.rules.lifted," | ",roundi(ticks/60.)," |")
