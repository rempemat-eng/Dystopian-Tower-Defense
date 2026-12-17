extends "res://test/frontier/line/search.gd"
## Single-job stress test with every active crew available on replay.
## godot --headless -s test/frontier/line/spam.gd -- deadwater Q [job|shard/count] [wave limit]
## A limited run is a smoke check only. The full matrix uses no limit.
const Controls=preload("res://test/frontier/line/diversity.gd")
var tactic:=""
var job:=""
var refund:=0
var opening:=0
var unavailable:=false

func _order(index:int)->Dictionary:
	var prior=Modes.issue(index,0)
	var anchors:Array=Controls.SITES[index].duplicate()
	# Preserve the established artillery approaches, including the return
	# site on the salt road. Elsewhere begin at the issued post's footing.
	if index<4 and job=="mortar":
		anchors.clear()
		for word in Controls.west_plan(index,"mortar").split(" "):
			if word[0]=="m":anchors.append(int(word.substr(1)))
	else:
		anchors.push_front(0)
	if tactic!="mix":
		for k in prior.map.sites.size():
			if k not in anchors:anchors.append(k)
	var plan:={"posts":[],"moves":[],"side":[],"sites":[]}
	for i in anchors.size():
		var at:int=anchors[i]
		plan.posts.append(job)
		plan.sites.append(prior.map.sites[at] if at!=0 else prior.map.start_site)
		var branch:=int(tactic=="E")
		if tactic=="mix":branch=(i+1)%2 if index<4 else at%2
		plan.side.append(branch)
		# The parent either keeps the Ratchet or sells it and inserts
		# purchase zero. Each subsequent instruction is paid in full.
		if i>0:plan.moves.append([i,true])
		plan.moves.append([i,false])
		plan.moves.append([i,false])
	return plan

func _admit(index:int):
	var g=super(index)
	if g:
		opening=g.scrap
		refund=g.towers[0].refund
		if g.towers.size()!=1 or g.towers[0].type!="repeater" or job not in g.loadout:
			error="Illegal initial watch"
			return null
	return g

func _ground(g,p:Vector2)->Vector2:
	if g.legal_site(p,job):return p
	# Road-side crews must actually reach a lane. Check concentric
	# half-metre rings, then the rest of the map's real survey points.
	for k in range(1,17):
		for i in 24:
			var q:=p+Vector2.from_angle(i*TAU/24.)*.5*k
			if g.legal_site(q,job):return q
	for q:Vector2 in g.map.sites:
		if g.legal_site(q,job):return q
	# A crew restricted to a verge may have no place near the anchor.
	# Search both sides of each road vertex before stopping purchases.
	for axis:Vector2 in g.map.road:
		for r in [1.65,2.1,2.65,3.2]:
			for i in 8:
				var q:Vector2=axis+Vector2.from_angle(i*TAU/8.)*r
				if g.legal_site(q,job):return q
	return Vector2.INF

func _hire(g,refits):
	while not unavailable and cursor<row.moves.size() and not error:
		var op:Array=row.moves[cursor]
		var i:int=op[0]
		if op[1]:
			if g.scrap<g.tower_spec(job).cost:return
			var p:=_ground(g,row.sites[i])
			if not p.is_finite():
				unavailable=true
				if ids.is_empty():error="No legal opening site for "+job
				return
			if not g.build(p,job):
				error="Build rejected at "+str(p)
				return
			ids[i]=g.towers.back().id
			placed[i]=[g.wave,wave_tick]
		elif not refits.fit(g,ids[i],row.side[i]):return
		cursor+=1

func _record(g):
	super(g)
	if row.sales!=(0 if job=="repeater" else refund):
		error="Wrong starter sale"
		return
	if g.towers.size()!=ids.size() or row.jobs.keys()!=[job]:
		error="Missing hire or foreign post"
		return
	var total:=0
	for item in row.installed:
		if item.stage>=4 and item.branch!=row.side[item.slot]:
			error="Unexpected fork"
			return
		for step in range(1,item.stage+1):
			if step==1 and item.slot==0 and job=="repeater" and not row.get("paid_opener",false):continue
			total+=g.field_stats(job,step,maxi(item.branch,0)).stage_cost
		# Shot index resets at the start of a wave. Never present it as
		# a cumulative total. Damage and support are cumulative.
		item.erase("shots")
	if total!=g.ledger.spent:
		error="Purchase receipts do not match ledger: %d vs %d"%[total,g.ledger.spent]
		return
	row.jobs[job].erase("shots")
	row.opening=opening
	row.income=g.ledger.waves+g.ledger.salvage+g.ledger.bounty+g.ledger.tags
	row.policy=tactic
	row.job=job
	row.survey_full=unavailable
	for key in ["moves","sites","posts","side","probe"]:row.erase(key)

func _initialize():
	var args:=OS.get_cmdline_user_args()
	if args.size()<2 or args[0] not in Book.IDS or args[1] not in ["Q","E","mix"]:
		printerr("Expected site, Q/E/mix, optional job or shard and optional wave limit")
		quit(2)
		return
	var names:=Book.ISSUE.keys()
	if args[1]=="mix":names=["repeater"]
	var selector:=args[2] if args.size()>2 else "all"
	if args.size()>3:cut=int(args[3])
	var complete:=0
	for i in names.size():
		job=names[i]
		if "/" in selector:
			var part:=selector.split("/")
			if i%int(part[1])!=int(part[0]):continue
		elif selector not in ["all",job]:continue
		tactic=args[1]
		unavailable=false
		var code:="%s-%s-%s"%[args[0],job,tactic]
		_run({"id":code,"site":args[0],"replay":true})
		if error or (not cut and row.phase not in ["won","lost"]):
			push_error(code+" "+error)
			quit(1)
			return
		complete+=1
		print("SPAM ",JSON.stringify(row))
	quit(0 if complete>0 else 2)
