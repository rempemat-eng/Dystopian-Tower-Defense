extends SceneTree
## Verify that staged stops exercise the actual rules without touching a
## profile, paid skills, crew rosters or unlocks on the eight signed roads.
const Gate=preload("res://test/season/gate.gd")
const Book=preload("res://src/regional/line/book.gd")
const Plate=preload("res://src/stage_plate.gd")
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
	expect(g.towers[0].type==Gate.starter(site,style),note+" starter does not match desk")
	var standard=Gate.issue(site,"good")
	expect(g.scrap+g.towers[0].paid==standard.scrap+standard.towers[0].paid,note+" opening budget")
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

# Both signed-off hardware studies and the survey use the same refit ledger.
# Read each receipt off a real purchase so a stale stage, rig or special
# (shove distance or crossing time) is visible here, not just in a table.
func test_fittings(site:String):
	var id:="ball" if site=="draw" else "ferry"
	var job:="ball" if site=="draw" else "ferry_hand"
	var study=preload("res://test/concepts/tier_sheet.gd").new()
	var observed:={}
	expect(Plate.Mark.DEPTS.get(job)==(2 if job=="ball" else 1) and not Plate.Mark.bars(job).is_empty(),job+" department stencil")
	for fork in [0,1]:
		var g=Gate.issue(site)
		var site_id:=-1
		for line in Gate.order(g,"good"):
			if line[1] is String and line[1]==job:
				site_id=line[0]
				break
		g.scrap=100000
		if site_id<0 or not g.build(g.map.sites[site_id],job):
			expect(false,site+" no study post in the working order")
			return
		var t:Dictionary=g.towers.back()
		var host:=Node3D.new()
		var works=preload("res://src/regional/line/posts.gd").new()
		for step in range(1,7):
			var branch:int=fork if step>3 else -1
			var index:=step-1+(3 if branch==1 else 0)
			var marks:String=job+" "+g.stage_label(step,branch)
			if step>1 and not g.upgrade(t.id,branch):
				expect(false,marks+" could not refit")
				break
			var bill:Dictionary=study.Refits.panel(study,id,step,branch)
			for term in ["paid","stage_cost","upgrade_cost","refund","damage","range","rate","level","stage","branch"]:
				expect(t[term]==bill[term],marks+" different "+term)
			var actual:float=t.force if job=="ball" else t.cross
			expect(is_equal_approx(actual,float(study.DETAIL[id][index].get_slice(" ",0))),marks+" different stroke")
			expect(study.Refits.part(g,job,step,branch)==study.TERMS[id][index].get_slice("/",0).strip_edges(),marks+" different fitting name")
			works.sync(host,g,0.,2)
			var frame:Node3D=works.live[t.id]
			var face:=frame.get_meta(&"shield_face") as Node3D
			expect(face!=null and face.is_in_group(Plate.SILL) and face.get_meta(Plate.SILL)==t.id,marks+" missing tab socket")
			expect(face!=null and (frame.basis*face.basis).is_equal_approx(Basis.IDENTITY),marks+" rotating shield")
			var code:String=["I","II","III","L1","L2","L3","R1","R2","R3"][index]
			expect(Plate.displayed(g,t) and Plate.Refits.tag(t.stage,t.branch)==code,marks+" wrong tag")
			var mesh_list:=[]
			for part in works.live[t.id].find_children("*","MeshInstance3D",true,false):
				if part.mesh:mesh_list.append(hash(part.mesh.get_faces()))
			var fingerprint:=hash(mesh_list)
			expect(not mesh_list.is_empty() and observed.get(fingerprint,marks)==marks,marks+" old fittings")
			observed[fingerprint]=marks
		works.reset(g)
		host.free()
	expect(observed.size()==9,job+" nine visible configurations")

# Use the plough mesh and the inlet's westernmost lug, rather than nominal
# vehicle length. The last 30 cm are where a previous tap entered the blade.
func berth():
	var g=Gate.issue("ferry")
	var quay=preload("res://src/regional/ferry/scenery.gd").new(g.map)
	var plough=preload("res://test/concepts/ballast.gd").new()
	var e=g._make_enemy(g.convoy.w,100,0)
	var faces:=PackedVector3Array()
	e.age=6.
	quay._ballast(plough,e)
	for part:MeshInstance3D in plough.body.find_children("*","MeshInstance3D",true,false):
		if not part.mesh:continue
		var at:=part.transform
		var anchor:=part.get_parent()
		while anchor!=plough:
			at=anchor.transform*at
			anchor=anchor.get_parent()
		for pt in at*part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			if pt.x>1.:faces.append(pt)
	expect(faces.size()>10,"Missing plough mesh")
	var clearance:=INF
	for index in 31:
		e.distance=g.map.distances.back()-.3+index*.01
		g._position(e)
		var basis:=Basis(Vector3.UP,-e.angle)
		for point in faces:
			clearance=minf(clearance,quay.GAUGE.x-.34-e.x-(basis*point).x)
	expect(clearance>.1,"Fuel inlet clips Ballast king")
	print("Final berth clearance to the inlet lug %.3f"%clearance)
	plough.free()
	quay.free()
	g=Gate.issue("ferry") # Fresh shift without the geometry probe cab.
	# Send both carts across the end of their own slip. A fourth arrival
	# should show a cutoff there without exceeding the six-diesel loss cap.
	g.wave=g.waves.size()
	g.towers.clear()
	g.dispatch().formation="w d d d"
	g.dispatch().grades="0 0 1 1"
	expect(g.start_wave(),"Launch empty berth test")
	var totals:=[]
	for tick in 720:
		g.step(.1)
		for signal_record in g.events:
			if signal_record.kind not in ["leak","cutoff"]:continue
			var end:Vector2=g.map.route(int(totals.size()>=2)).back()
			expect(end.is_equal_approx(Vector2(signal_record.x,signal_record.z)),"Wrong berth on loss or cutoff")
			totals.append(signal_record.get("lost",0))
		g.events.clear()
		if g.phase!="wave":break
	expect(totals==[2,2,2,0] and g.water==14,"Ballast king or its carts charged twice")

func _initialize():
	var args:=OS.get_cmdline_user_args()
	for site in (args[0].split(",") if not args.is_empty() else Gate.SITES):
		post(site)
		if site=="ferry":berth()
		if site in ["draw","ferry"]:test_fittings(site)
	print("Season gate: %d checks, %d failed"%[count,failures])
	quit(int(failures>0))
