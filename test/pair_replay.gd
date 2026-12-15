extends SceneTree
## Test a Drought opening with all sites and upgrade choices held constant.
## Example -- Prism x. Replace the named duty at every one of its sites.
const Driver=preload("res://test/defense.gd")

func _initialize():
	quit(1)
	var args:=OS.get_cmdline_user_args()
	if args.size()!=2 or args[0] not in ["Prism","Beacon"] or args[1] not in ["f","x","none","f6","f13","x1","x4"]:return
	var stop:=1 if args[0]=="Prism" else 3
	var script:String=Driver.QUARRY.Prism if stop==1 else Driver.COAST.Beacon
	# Initialise before substituting to retain the original field-buy wave.
	var d:=Driver.new(script,true)
	d.g=Driver.Game.new(stop,2)
	var replacements:=0
	for i in d.orders.size():
		if d.orders[i][0]==args[1] or d.orders[i]==args[1]:
			d.orders[i]="r"+d.orders[i].substr(1)
			replacements+=1
	d.run()
	var g:=d.g
	var l:=g.ledger
	if not d.signed_out or g.phase not in ["won","lost"] or (not replacements and args[1]!="none"):return
	if g.START_SCRAP+l.bounty+l.tags+l.waves+l.salvage+l.sales-l.spent-l.repairs!=g.scrap:return
	print("SHIFT ",JSON.stringify({"plan":args[0],"replace":args[1],"changes":replacements,"state":g.phase,
		"waves":d.logs,"posts":g.towers.map(func(t):return t.type),"spills":d.spills,"unspent_orders":d.orders}))
	quit(0)
