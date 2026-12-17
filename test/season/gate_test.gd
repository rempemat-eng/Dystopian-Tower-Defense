extends SceneTree
## Verify that staged stops exercise the actual rules without touching a
## profile, paid skills, crew rosters or unlocks on the eight signed roads.
const Gate=preload("res://test/season/gate.gd")
const Book=preload("res://src/regional/line/book.gd")
const Snapshot=preload("res://src/wave_start.gd")
var failures:=0
var count:=0

func expect(ok:bool,what:String):
	count+=1
	if ok:return
	failures+=1
	push_error(what)

func orders(site:String,style:String):
	var note:="%s %s"%[site,style]
	var g=Gate.issue(site,style)
	expect(g!=null,note+" commissioning")
	if g==null:return
	var pilot:=Gate.new()
	pilot.plan=Gate.order(g,style)
	expect(not pilot.plan.is_empty(),note+" missing instructions")
	expect(g.tower_types().size()==6 and g.towers.size()==1,note+" six slots plus one starter")
	if style=="mortar":expect(g.sell(g.towers[0].id),note+" cannot sell starter")
	# This geometry fixture is deliberately fully funded. The reference
	# runner never uses this test balance and checks its entire ledger.
	expect(style=="mortar" or g.towers[0].stage==1,note+" issued field stage")
	for job in g.tower_types():
		expect(job not in ["bell","block"],note+" uses a retired post")
	g.scrap=100000
	for tick in 200:
		pilot.refits.visit(tick*20)
		pilot.buy(g,style!="weak")
		if pilot.failure or pilot.cursor==pilot.plan.size():break
	for t in g.towers:
		expect(t.stage in [1,4,6] and t.level==g.FieldRefits.RIG[t.stage],note+" incomplete order "+t.type)
		var bill:int=g.tower_spec(t.type).cost
		for k in range(2,t.stage+1):
			bill+=g.field_stats(t.type,k-1,maxi(0,t.branch)).upgrade_cost
		expect(t.paid==bill,note+" stage price discrepancy "+t.type)
	var complete:=pilot.cursor==pilot.plan.size()
	if not complete:
		var step:Array=pilot.plan[pilot.cursor]
		var reason:=pilot.failure
		if step[0] in range(g.map.sites.size()) and step[1] is String:
			reason=g.site_reason(g.map.sites[step[0]],step[1])
		expect(false,"%s order %d %s blocked: %s"%[note,pilot.cursor,step,reason])
	if style=="weak":expect(g.towers.size()==4,note+" four posts")
	if style in ["spam","mortar"]:
		var key:="mortar" if style=="mortar" else "repeater"
		expect(g.towers.all(func(t):return t.type==key),note+" contains another crew")

func post(site:String):
	expect(site not in Book.IDS,site+" already on the signed route")
	var g=Gate.issue(site)
	if not g:
		expect(false,site+" cannot open")
		return
	expect(g.line_contract==0 and g.limited() and g.spell_count==3 and not g.spell_levels,site+" commissioning mismatch")
	expect(g.water==20 and g.wave_limit()==6,site+" wrong reserve")
	expect(g.map.equipment.get("free_ground",false),site+" locked to numbered ground")
	expect(g.waves.size()>=25,site+" fewer than 25 waves")
	var names:={}
	var final:=0
	var centre:=0
	for i in g.waves.size():
		var w:Dictionary=g.waves[i]
		var mark:="%s W%02d"%[site,i+1]
		expect(w.name!="" and not names.has(w.name),mark+" duplicate or missing name")
		names[w.name]=true
		expect(w.get("brief","").strip_edges()!="",mark+" missing hint")
		expect(w.scale>0 and w.spacing>0 and w.gap>0 and not w.formation.is_empty(),mark+" malformed formation")
		var valid:=true
		for code in w.formation:
			if code==" ":continue
			if not g.convoy.has(code):
				valid=false
				continue
			if g.convoy[code].type=="boss":
				expect(i==g.waves.size()-1,mark+" final machine issued too early")
				final+=1
		expect(valid,mark+" unknown vehicle")
		if w.has("foreman") and not w.foreman.is_empty():
			expect(absf(i+1.-g.waves.size()*.5)<=2. and w.formation.contains(w.foreman),mark+" foreman timing")
			centre+=1
	expect(final==1 and centre==1,site+" expected one foreman and one final machine")
	var save:=Snapshot.new()
	var pilot:=Gate.new()
	pilot.plan=Gate.order(g,"good")
	pilot.prepare(g,false)
	var before:=[g.water,g.scrap,g.towers.duplicate(true),g.ledger.duplicate(true)]
	save.take(g,0.)
	expect(g.start_wave(),site+" cannot dispatch")
	for i in 240:g.step(1./60.)
	expect(g.phase=="wave" and not g.enemies.is_empty(),site+" no road traffic")
	expect(save.restore(g),site+" cannot restore dispatch")
	expect(g.phase=="build" and g.wave==1 and g.enemies.is_empty(),site+" stale queue after retry")
	expect([g.water,g.scrap,g.towers,g.ledger]==before,site+" retry changes initial purchases")
	for style in Gate.STYLES:orders(site,style)

func _initialize():
	var args:=OS.get_cmdline_user_args()
	for site in (args[0].split(",") if not args.is_empty() else Gate.SITES):post(site)
	print("Season gate: %d checks, %d failed"%[count,failures])
	quit(int(failures>0))
