extends SceneTree
## Dispatch rules use the production simulation and pilot definition.
## No access to campaign state, even when these scripts are run from source.
const Book=preload("res://test/frontier/mill/register.gd")
var errors:=0
var checks:=0

func expect(ok:bool,note:String):
	checks+=1
	if not ok:
		push_error(note)
		errors+=1

func cab(g,key:String,metres:float,grade:=0):
	var e=g._make_enemy(g.convoy[key],100,grade)
	e.distance=g.map.lengths(grade).front()+metres
	g._position(e)
	return e

func issue(g,branch:int):
	expect(g.build(Book.SITES[2],"bell"),"Bell on the worker island")
	var bell=g.towers.back()
	if branch>=0:
		expect(g.upgrade(bell.id,branch),"Second shift")
		expect(g.upgrade(bell.id,branch),"Third shift")
	return bell

func rows_exist():
	var g=Book.make()
	expect(g.map.id=="mill" and g.tower_types()[-1]=="bell","Only the pilot adds Shift bell")
	expect(Book.Game.new().tower_spec("bell").is_empty(),"No campaign override")
	expect(g.map.lower_distances[0]>50.,"Court is a shortcut")
	for row in g.waves:
		expect(row.formation.length()==row.grades.length(),"One road for each arrival")
		expect(row.grades.contains("1") and row.grades.contains("0"),"Both roads in each dispatch")
	for slot in range(1,g.map.sites.size()):
		expect(g.legal_site(g.map.sites[slot],"bell"),"Crew access "+str(slot))
	for p in [Vector2(22.,9.2),Vector2(13.9,10.2),Vector2(2.,-4.64),Vector2(-23.39,9.12),Vector2(-21.4,-6.1)]:
		expect(not g.legal_site(p,"bell"),"Mill fixture "+str(p))
	var r=g.rules
	expect(r.transfer() and not r.transfer() and r.open==1,"One transfer at a time")
	for i in 251:r.step(g)
	expect(not r.transfer(),"Blind interlock")
	r.step(g)
	expect(r.transfer(),"Open after 4.2 seconds")

func calls():
	for branch in [-1,0,1]:
		var g=Book.make()
		var r=g.rules
		var post=g.towers[0]
		var bell=issue(g,branch)
		var e=cab(g,"d",22.)
		var next=cab(g,"b",19.5)
		var last=cab(g,"b",17.)
		var fast=cab(g,"d",22.,1)
		expect(g._valid(post,e) and not g._valid(post,fast),"Closed dray visible only on open row")
		r.fire(g,bell,e)
		expect(e.get("partner",-1)==post.id,"Call chooses a second crew")
		r.transfer()
		r.after_move(g)
		expect(g._valid(post,e)==(branch==0),"Only the Day porter keeps a call through one shutter")
		expect(not g._valid(bell,e),"No refreshing a hidden cab")
		if branch==0:
			expect(not e.keep_through,"Pass consumed")
			r.remove(g,e)
			expect(next.get("partner",-1)==post.id and not next.stamp,"Hand stamp moves to the following cab")
			r.remove(g,next)
			expect(not last.has("called") and r.handoffs==1,"Cannot chain a second time")
		if branch<0:
			var orphan=Book.make()
			var silent=issue(orphan,-1)
			orphan.sell(1)
			var single=cab(orphan,"b",24.)
			orphan.rules.fire(orphan,silent,single)
			expect(not single.has("called"),"A lone bell cannot stop traffic")
	var g=Book.make()
	var r=g.rules
	var boss=cab(g,"f",24.)
	r.step(g)
	expect(not boss.armor,"Open window denies a screen")
	r.transfer()
	r.step(g)
	expect(boss.armor==4,"One fresh set of felt screens")
	boss.armor=1
	r.step(g)
	expect(boss.armor==1 and r.turns==1,"Screen cannot regenerate")

func vans():
	for interrupt in ["none","stop","lost","spill","night","across"]:
		var g=Book.make()
		var r=g.rules
		if interrupt=="night":issue(g,1)
		var lead=cab(g,"h",26.)
		var van=cab(g,"v",23.5,int(interrupt=="across"))
		r.step(g)
		expect(not van.has("service_left"),"Wait until damaged")
		lead.hp=60
		r.step(g)
		if interrupt=="across":
			expect(not van.has("service_left"),"No crossing between ranks")
			continue
		if interrupt=="night":
			expect(van.used and not lead.working and r.saved==1,"Knock off interrupt")
			var more=cab(g,"v",23.)
			r.step(g)
			expect(more.working and r.alarm>0.,"During reset Night porter only warns")
			continue
		expect(van.working and lead.working and g._drive(van)==0. and g._drive(lead)==0.,"Both must stop")
		match interrupt:
			"none":
				for j in 114:r.step(g)
				expect(lead.hp==60 and van.working,"Repair is visibly interruptible")
				r.step(g)
				expect(lead.hp==94 and r.patches==1 and van.used,"A single 34 percent patch")
				lead.hp=60
				r.step(g)
				expect(not van.working and not lead.working,"No repeat repairs")
			"stop":g._kill(van)
			"lost":g._kill(lead)
			"spill":
				g.phase="wave"
				expect(g.use_spill(g._point(lead)),"A real Spillway order")
				r.step(g)
		if interrupt!="none":
			expect(not van.working and not lead.working and r.patches==0 and r.saved==1,"Release both jobs after "+interrupt)

func _initialize():
	rows_exist()
	calls()
	vans()
	print("Rag mill   /   ",checks," checks   /   ",errors," failures")
	quit(int(errors>0))
