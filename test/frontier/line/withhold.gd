extends "res://test/frontier/line/diversity.gd"
## Test one job at a time in the winning B orders. Keep the same issue
## roster and let every other purchase go ahead as soon as it is affordable.
## Run with -- watch,comb,blade,nest or one key. No argument runs all four.
const TESTS:={"watch":"mill","comb":"mill","blade":"canal","nest":"canal"}
var withheld:String
var vacant:Array

func purchase_order(full:Array)->Array:
	vacant=[]
	for step in full:
		if step[1] is String and step[1]==withheld:vacant.append(step[0])
	check(not vacant.is_empty(),"Absent from original order: "+withheld)
	# There are no sales or replacement builds on these sites. A refit
	# cites the same site as its crew, regardless of its place in the queue.
	var kept:=[]
	for step in full:
		if step[0] not in vacant:kept.append(step)
		elif step[1] is String:check(step[1]==withheld,"Unexpected replacement hire")
	return kept

func report(row:Dictionary)->void:
	check(withheld in row.loadout and row.order=="b","Original loadout changed")
	for t in row.posts:
		check(t[0]!=withheld and t[3] not in vacant,"A withheld post was hired")
	print("WITHHOLD ",JSON.stringify({"site":row.site,"order":row.order,"omit":withheld,
		"phase":row.phase,"wave":row.wave,"water":row.water,"stars":row.stars,
		"work":row.work,"spent":row.spent,"scrap":row.scrap,"posts":row.posts,"left":row.unfilled.size()}))

func _initialize():
	var args:=OS.get_cmdline_user_args()
	# The CI matrix prepends its site. An explicit site must match
	# the specified experiment. Local runs need just the job key.
	var stop:=""
	if args.size()>0 and args[0] in Book.IDS:
		stop=args[0]
		args=args.slice(1)
	var keys:=args[0] if args.size() else "all"
	for job in PackedStringArray(TESTS.keys()) if keys=="all" else keys.split(","):
		if job not in TESTS:
			check(false,"Expected watch, comb, blade or nest")
			continue
		if stop!="" and stop!=TESTS[job]:
			check(keys=="all",job+" is played on "+TESTS[job])
			continue
		withheld=job
		compare(Book.IDS.find(TESTS[job]),"b","dry" in args)
	quit(int(errors!=0))
