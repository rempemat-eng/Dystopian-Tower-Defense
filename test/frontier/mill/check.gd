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

func loading_and_sight():
	var g=Book.make()
	var r=g.rules
	var press:=cab(g,"f",8.,1) as Dictionary
	expect(press.damage==10,"Press empties ten cistern units at the gate")
	r.step(g)
	expect(r.press_approach and not press.armor,"Signal the incoming press before the loading bay")
	r.transfer()
	press.distance=g.map.lengths(1).front()+24.
	g._position(press)
	r.step(g)
	expect(r.press_approach and not press.armor,"Holding the upper court denies felt")
	press.distance=g.map.lengths(1).front()+38.
	g._position(press)
	r.step(g)
	expect(r.denied==1 and not r.press_approach,"No late recharge after the press passes the blind")
	r.lock=0.
	r.transfer()
	r.step(g)
	expect(not press.armor and r.turns==0,"No recharge on the exposed approach")
	g=Book.make()
	r=g.rules
	var van=cab(g,"v",25.)
	var bell=issue(g,-1)
	r.fire(g,bell,van)
	r.after_move(g)
	expect(van.called>0.,"Base call held in an open bay")
	r.transfer()
	r.after_move(g)
	expect(van.called==0.,"Closing the blind over a moving cab cancels a base call")
	var return_cab={"x":-6.,"z":2.46,"type":"buggy","grade":0}
	var inside={"id":1,"z":-.11,"type":"repeater"}
	var outside={"id":2,"z":5.94,"type":"repeater"}
	expect(not r.can_target(g,inside,return_cab) and r.can_target(g,outside,return_cab),"A closed second return blocks a shot across its own lintel")
	return_cab.type="dray"
	expect(not r.can_target(g,outside,return_cab),"Canvas conceals the dray on the outside too")
	var free=Book.make()
	var bell2=issue(free,1)
	bell2.reset=.01
	var h=cab(free,"h",26.)
	h.hp=63
	var v=cab(free,"v",23.5)
	free.rules.step(free)
	expect(free.rules.saved==1 and bell2.reset==free.rules.RESET,"Night porter resets before the next stop")
	var h2=cab(free,"h",23.)
	h2.hp=70
	var v2=cab(free,"v",20.6)
	free.rules.step(free)
	expect(v2.get("called",0.)>0. and v2.get("partner",-1)==1,"A Night porter can still call a nearby stopped van during reset")
	free.rules.finish_wave(free)
	expect(bell2.reset==0. and free.rules.warning==0. and not free.rules.alarm,"Next shift receives a clear bell")
	expect(v.used and v2.working,"Interrupt consumes only one van kit")

func contracts():
	for mode in 3:
		var g=Book.make(mode)
		expect(g.waves.size()==10 and g.wave==1 and g.mode==mode,"Ten local dispatches at difficulty "+str(mode))
		expect(g.water==(15 if mode==2 else 20),"Starting reserve")
		var labels:={}
		var presses:=0
		var previous:=0.
		for j in g.waves.size():
			var row:Dictionary=g.waves[j]
			var valid:bool=row.formation.length()==row.grades.length()
			for i in row.formation.length():
				var code:String=row.formation[i]
				if code==" ":continue
				valid=valid and g.convoy.has(code) and row.grades[i] in ["0","1"]
				if code=="f":
					presses+=1
					valid=valid and row.grades[i]=="1" and j==9
			expect(valid and row.grades.contains("0") and row.grades.contains("1"),"Two assigned approaches in "+row.name)
			expect(not labels.has(row.name) and row.scale>previous,"Distinct title and rising durability in "+row.name)
			labels[row.name]=true
			previous=row.scale
		expect(presses==1,"Exactly one roller frame in each contract")
		for i in g.map.SPILL_SITES:
			expect(g.map.valve(g.map.road[i])==i and g.map.spill_site(g.map.road[i]),"Every marked drain takes the long Spillway order")

func _initialize():
	contracts()
	loading_and_sight()
	rows_exist()
	calls()
	vans()
	print("Rag mill   /   ",checks," checks   /   ",errors," failures")
	quit(int(errors>0))
