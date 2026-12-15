extends SceneTree
## One order per stop. Use the same spend, priority and input policy on
## every difficulty, with the crews issued at first arrival. No training
## purchases, officer bonuses, future unlocks or checkpoint shortcuts.
##
## Arguments: 0..3 or map ID, 0..2 or all, optional passive and detail.
## Examples: -- deadwater all detail    or    -- 2 1 passive
const Driver=preload("res://test/defense.gd")
const Game=Driver.Game
const Book=preload("res://test/frontier/line/book.gd")
const Dry=preload("res://src/dry_freight.gd")
const Local=preload("res://test/frontier/line/local_freight.gd")
const Portable=preload("res://test/frontier/line/portable.gd")
const Duty=preload("res://test/frontier/line/west_duty.gd")
const LABELS:=["Second crossing","Gravel chute","Assay turn","Lower deck"]
const ORDERS:=[
	"m2 v1 u2 u2 u1 w4 v3 u3 r3 v4 u4 m5 u5 u5 w6 v6 u6 a1 u7",
	"m1 u2 v1 u2 m2 u1 u3 u3 m3 v4 u4 p11 u5 u5 r4 v6 u6",
	"m3 u1 u2 u2 u1 x1 u3 u3 w4 u4 u4 f5 v5 u5 f2 v6 u6",
	"m1 u1 u2 u2 u1 x2 v3 u3 r6 u4 u4 b7 u5 u5 h8 u6"]
var failed:=0
var runs:=0

func check(ok:bool,line:String):
	if ok:return
	failed+=1
	push_error(line)

func run(stop:int,mode:int,active:bool,detail:bool):
	var g:=Game.new(stop,mode)
	var book:=Book.new(false)
	# Only the previous stops have been cleared. The test uses the same
	# issue book and adapters as the line without loading personal saves.
	for prior in stop:book.results[Book.IDS[prior]]={"Standard":Vector2i(1,1)}
	var keys:=book.loadout(stop)
	Dry.apply(g)
	Local.apply(g)
	if not Portable.apply(g,keys):
		check(false,"Crew issue failed at "+g.map.title)
		return
	Duty.apply(g)
	var watch:=Driver.new(ORDERS[stop],active)
	watch.g=g
	watch.signed_out=true
	for order in watch.orders:
		if order[0] in Driver.TYPES:check(Driver.TYPES[order[0]] in keys,"Unavailable job "+order)
	watch.run()
	runs+=1
	var title:String=LABELS[stop]+("" if active else " passive")
	var row:=PackedStringArray()
	for item in watch.logs:
		row.append("%d/%d"%[item[1],item[2]])
		check(item[7]<150.,title+" stuck at "+str(item[0]))
		check(item[2]>=0,title+" overdraft")
	while row.size()<10:row.append("—")
	print("| ",g.map.id," | ",Book.MODES[mode]," | ",title," | "," | ".join(row)," | ",g.phase," | ",roundi(watch.elapsed)," |")
	var ledger:=g.ledger
	if detail:
		print("RUN ",JSON.stringify([stop,mode,title,active,g.phase,watch.logs,ledger,watch.spills,g.pickups,keys,g.run_summary().stars,watch.orders]))
	check(g.phase in ["won","lost"],title+" unfinished")
	check(g.scrap==Game.START_SCRAP+ledger.bounty+ledger.tags+ledger.salvage+ledger.waves+ledger.sales-ledger.spent-ledger.repairs,title+" ledger")
	check(g.tower_types()==keys and g.towers.all(func(t):return t.type in keys),title+" loadout")
	if active:
		check(g.phase=="won" and watch.logs.size()==10 and g.water>0,title+" failed on "+Book.MODES[mode])
		if mode>0:check(ledger.salvage>0 and watch.spills>0,title+" has no active inputs")
	else:
		check(watch.spills==0 and not watch.reels,title+" issued orders on the road")
		if mode>0:check(g.phase=="lost",title+" cleared unattended")

func _initialize():
	quit(1)
	var args:=OS.get_cmdline_user_args()
	for stop in 4:
		if args and args[0] not in ["all",str(stop),Book.IDS[stop]]:continue
		for mode in [2,1,0]:
			if args.size()>1 and args[1] not in ["all",str(mode)]:continue
			run(stop,mode,"passive" not in args,"detail" in args)
	check(runs>0,"Expected a valid stop and difficulty")
	print("Western matrix  /  %d runs  /  %d failed"%[runs,failed])
	quit(int(failed>0))
