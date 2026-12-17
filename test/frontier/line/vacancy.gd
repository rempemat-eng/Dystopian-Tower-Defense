extends "res://test/frontier/line/diversity.gd"
## Pay for each job in a real order, but leave one crew at home during combat.
## Buying, refitting and salvage still use the original policy. No refund.
const CONTROL:={
	"deadwater":["good:winch,repeater,mortar"],
	"limekiln":["a:flak,pitch"],
	"salt":["good:sight"],
	"coast":["b:standpipe,rack"],
	"canal":["good:block,decant,gang","b:blade,nest"],
	"mill":["good:sorter,watch,bell","b:comb,watch"],
	"dock":["good:scale,capstan"],
	"thaw":["good:grit,condenser"]
}
var job:String
var originals:Array
var active_waves:int

func field(g):
	originals=g.towers.duplicate()
	g.towers.assign(originals.filter(func(t):return t.type!=job))
	if g.towers.size()!=originals.size():active_waves+=1

func stand_down(g):
	g.towers.assign(originals)

func report(r:Dictionary):
	check(active_waves>0,"Order did not use "+job)
	print("VACANT ",JSON.stringify([r.site,r.order,job,r.water,r.wave,r.phase,active_waves,r.stars]))

func _initialize():
	var args:=OS.get_cmdline_user_args()
	for site in CONTROL:
		if args.size() and site not in args[0].split(","):continue
		for row in CONTROL[site]:
			var pair=row.split(":")
			for key in pair[1].split(","):
				if args.size()>1 and key not in args[1].split(","):continue
				job=key
				active_waves=0
				compare(Book.IDS.find(site),pair[0],false)
				runs+=1
	check(runs>0,"No omissions selected")
	quit(int(errors!=0))
