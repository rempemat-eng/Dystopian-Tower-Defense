extends "res://test/frontier/line/field_test.gd"
## Buy through every branch with each legal training profile. The previews,
## receipts, installed post and best-crew result must describe the same part.
const Offer=preload("res://src/field_offer.gd")
const Perks=preload("res://src/field_perks.gd")
const Hud=preload("res://src/hud.gd")
const TAGS:=[["I","II","III","L1","L2","L3"],["I","II","III","R1","R2","R3"]]
var seen:={}
var widths:={}

func _fit(text:String,face:Font,width:int):
	var size:=Hud.fit_size(text,face,16,width)
	var used:=face.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	if used>width:widths[text]=[used,width]

func _measure(g,t:Dictionary,quote:Dictionary,fork:bool,side:int,tip:int):
	var code:String=TAGS[side][t.stage-1]
	context="%s %s rank %d"%[t.type,code,tip]
	seen[context]=true
	var part:String=g.FieldRefits.part(g,t.type,t.stage,t.branch)
	var heading:=Offer.heading(g,t)
	var title:=Offer.title(g,t.type,t,fork)
	expect(code+"  "+part in heading and code+"  "+part in title,"Wrong equipment tag")
	if fork:expect(title.begins_with("LEFT · Q" if side==0 else "RIGHT · E"),"Wrong side or key")
	expect(code+"  "+part in Offer.receipt(g,t,t.stage_cost),"Stale receipt")
	for k in ["stage","level","branch","damage","rate","range","radius","stage_cost","refund","training","hands","teeth","wind","crossings","cabs","cross","force","arrival_double","practice","summary"]:
		if k=="teeth" and t.type=="comb":continue # Remaining strip uses, not blade capacity.
		if k=="wind" and t.type=="ball":
			expect(t.wind==0.,"No swing in progress while fitting the post")
			continue # The ball counts down a swing. Blade crew uses wind as a stat.
		expect(t.get(k)==quote.get(k),"Installed "+k+" differs from preview")
	var power:=("%d×"%t.hands if t.has("hands") else "")+str(t.damage)+" hit"
	if t.damage:expect(t.summary.begins_with(power),"Hit differs from installed base power")
	else:expect(" hit" not in t.summary,"Support job promises made-up damage")
	expect(String.num(t.rate,3)+"/s" in t.summary and String.num(t.range,4)+" m" in t.summary,"Rate or range differs from installed stats")
	var note:=Perks.effect(t.type,t)
	expect(not note.is_empty(),"Missing effect information")
	var hold:float=t.get("practice",{}).get("hold",0.)
	var left:bool=t.branch==0
	var duration:float=0.
	match t.type:
		"scale":duration=2.2 if left else 1.16
		"winch":duration=1.4 if left else (.43 if t.branch==1 else .7)
		"condenser":duration=3.25 if left else 1.95
		"decant":duration=2. if left else .93
		"capstan":duration=2.6 if left else 1.3
		"grit":duration=3. if left else 1.73
		"mortar":expect(String.num(t.radius,2)+" m" in note,"Wrong blast radius")
		"pitch":expect(String.num(t.get("practice",{}).get("burn",1.75),2)+" s" in note,"Wrong burn time")
		"blade":expect(String.num(t.wind,2)+" s" in note and str(t.teeth)+" plates" in note,"Wrong saw timing or teeth")
		"comb":expect(note.begins_with(str(t.crossings)),"Stale strip uses")
	if duration:expect(String.num(duration+hold,2)+" s" in note,"Wrong duration")
	_fit(heading.to_upper(),Hud.heavy,172)
	_fit(t.summary,Hud.book,140)
	_fit(title.to_upper(),Hud.heavy,188 if fork else 386)
	_fit(t.summary+"   /   "+note,Hud.book,236 if fork else 410)
	_fit(Perks.benefit(t.type,t),Hud.book,236 if fork else 410)
	# Rating must survive cloning and the sale ledger as well.
	t.dealt+=10000
	var best:Dictionary=g.run_summary().best
	expect(best.get("stage",-1)==t.stage and Offer.heading(g,best)==heading,"Victory stage lost")

func _exercise(g,job:String,side:int,tip:int,site:Vector2):
	if not g.build(site,job):
		expect(false,"Cannot place "+job)
		return
	var t:Dictionary=g.towers.back()
	_measure(g,t,g.field_stats(job,1),false,side,tip)
	for step in 5:
		var fork:=Offer.fork(t)
		var quote:=Offer.preview(g,t,side==1)
		_fit(Offer.delta(t,quote),Hud.book,236 if fork else 410)
		if not g.upgrade(t.id,side if fork else -1):
			expect(false,"Upgrade refused")
			return
		_measure(g,t,quote,fork,side,tip)
	var title:=Offer.heading(g,t)
	expect(g.sell(t.id) and Offer.heading(g,g.run_summary().best)==title,"Sold leader identity changed")
	g.sold_best={}

func _initialize():
	for index in Book.IDS.size():
		var jobs:=Book.ISSUE.keys().filter(func(job):return Book.ISSUE[job]==index)
		for tip in range(-1,5):
			var g=_issue(index,jobs)
			if tip>=0:
				var active:={}
				for job in jobs:active[job]=tip
				expect(Commission.Training.apply(g,active),"Training refused")
			g.scrap=BUDGET
			for job in jobs:
				var site:=_site(g,job)
				for side in 2:_exercise(g,job,side,tip,site)
	expect(seen.size()==Book.ISSUE.size()*9*6,"Missing job, stage or training combination")
	for text in widths:expect(false,"Card too wide "+str(widths[text])+" "+text)
	print("Field cards | %d unique poses and training profiles | %d checks | %d failed"%[seen.size(),checks,failed])
	quit(int(failed>0))
