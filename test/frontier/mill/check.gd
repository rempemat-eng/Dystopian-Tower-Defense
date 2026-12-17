extends SceneTree
## Dispatch rules use the production simulation and pilot definition.
## No access to campaign state, even when these scripts are run from source.
const Book=preload("res://src/regional/mill/register.gd")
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
	for k in 4:
		g._hit(g.towers[0],boss,9)
		r.step(g)
		expect(boss.hp==100 and boss.armor==3-k and r.turns==1,"Each fresh layer takes exactly one hit")
	g._hit(g.towers[0],boss,9)
	expect(boss.hp==91 and g.towers[0].dealt==9,"A stripped press takes ordinary damage")

func flight():
	var g=Book.make()
	var balloon=cab(g,"v",24.)
	var truck=cab(g,"h",24.5)
	var r=g.rules
	r.transfer()
	r.after_move(g)
	expect(balloon.height>3. and not balloon.covered and not r.closed(balloon),"Drifts above the blind")
	expect(g._targetable("flak",balloon) and g._targetable("repeater",balloon),"Both air watches see the balloon")
	for job in ["pitch","comb","winch","mortar","sight","blade","standpipe"]:
		expect(not g._targetable(job,balloon),job+" misses balloon")
	var stand={"x":balloon.x,"z":balloon.z,"type":"nest","level":3,"branch":0,"range":4.}
	expect(g._valid_side(stand,balloon),"Gallery can track a balloon")
	stand.branch=1
	expect(not g._valid_side(stand,balloon),"Heavy chairs are ground only")
	g._slow(balloon,.1,3.)
	expect(balloon.drag==1. and g._drive(balloon)==balloon.speed,"No ground slow")
	var court=cab(g,"v",23.4,1)
	var tanker=cab(g,"h",23.8,1)
	expect(court.z> -4.49 and tanker.x-court.x>2.,"Northern balloon clears the tanker and the HUD")
	g.enemies.erase(court)
	g.enemies.erase(tanker)
	var start:float=balloon.distance
	truck.velocity=0.
	balloon.velocity=balloon.speed
	for i in 30:g.map.traffic.advance(g)
	expect(not balloon.jammed and balloon.distance>truck.distance and is_equal_approx(balloon.distance-start,.5*balloon.speed),"Wind passes queue without Glider shortcut")
	var model=preload("res://src/regional/mill/patch.gd")
	var post=model.make()
	balloon.service_left=1.
	balloon.fix=truck.id
	post.position=Vector3(balloon.x,balloon.height,balloon.z)
	model.drift(post,g,balloon,1.)
	expect(post.get_node("Fall").visible and post.get_node("Fitter").position.y<0.,"Lower a fitter")
	balloon.service_left=0.
	model.drift(post,g,balloon,2.)
	expect(not post.get_node("Fall").visible and post.get_node("Fitter").position.y>0.,"Retrieve fitter")
	post.free()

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
	var van=cab(g,"b",25.)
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
		for road in [g.map.road,g.map.lower]:
			var point:Vector2=road[road.size()/2]+Vector2(.13,.05)
			expect(g.map.spill_site(point),"Either approach accepts a Spillway order")

func survey():
	var g=Book.make()
	var m=g.map
	var both:Array=m.road+m.lower
	expect(absf(m.distances.back()-114.255)<.01,"Drying return length on the crew card")
	expect(absf(m.distances.back()-m.lower_distances.front()-59.975)<.01,"Freight shortcut on the crew card")
	# These dimensions include an offset for the turned corners of
	# the last paper stack. The cistern roof straddles the exit lane,
	# so check both independent piers instead of its roof envelope.
	for row in m.SCENERY:
		if row[0]=="intake":continue
		var gap:=INF
		for q:Vector2 in both:
			var delta:Vector2=(q-row[1]).abs()-row[2]
			gap=minf(gap,delta.max(Vector2.ZERO).length())
		expect(gap>1.29,"Pallets and plant off the road at "+str(row[1]))
	for side:float in [-1.,1.]:
		var pier:=Vector2(24.69,.92+1.542*side)
		expect(m.distance_to_road(pier)>1.538,"Gate piers clear both kerbs")
		expect(not g.legal_site(pier,"repeater"),"No crew through a gate pier")
	for i in g.rules.WINDOWS.size():
		var w:Vector3=g.rules.WINDOWS[i]
		var z:float=w.z+(1.55 if i==2 else -1.55)
		var clear:=true
		for j in 41:
			var foot:=Vector2(lerpf(w.x,w.y,j/40.),z)
			clear=clear and m.distance_to_road(foot)>1.475 and not m.buildable(foot)
		expect(clear,"Window "+str(i)+" keeps each 0.23 m footing off the running surface")
	expect(not m.buildable(Vector2(20.,-11.3)),"Boundary fence has a working margin")
	expect(not m.buildable(Vector2(16.8,9.08)),"Keep planted crews off the settling rail")
	var arriving:=[]
	for grade in [0,1]:
		var line:float=m.merge-3.9
		var point=cab(g,"h",line-m.lengths(grade).front(),grade)
		arriving.append(point)
		expect(point.distance<m.merge and absf(point.z-1.34)>1.3,"Independent stopping points at the merge")
	expect(not g._shares_road(arriving[0],arriving[1]),"A turn on the returns never stops a court cab")
	var lead=cab(g,"h",m.merge+.1,0)
	g._kill(lead)
	expect(g.wrecks.size()==1 and g._shares_road(arriving[1],g.wrecks[0]),"Wrecks on the common lane affect both roads")
	g._cross(arriving[1],m.merge+.2)
	expect(g.wrecks.is_empty() and g.pickups.crushed==1,"A court Bowser crushes a returns wreck after the join")
	g._cross(arriving[0],m.merge+.3)
	expect(g.pickups.crushed==1,"Both roads account for the wreck only once")

func crew_receipts():
	var Orders=preload("res://test/frontier/mill/order.gd")
	var Books=preload("res://src/regional/books.gd")
	for branch in 3:
		var g=Book.make()
		Orders.issue(g,branch)
		var expected:=39 if branch==2 else 23
		expect(g.scrap==expected,"Pay for all opening posts")
		Orders.issue(g,branch)
		expect(g.scrap==expected,"Running the same build instruction twice never duplicates a post")
		for i in 9:
			g.wave=i+2
			g.scrap+=145
			Orders.issue(g,branch)
		if branch==0:
			Orders.issue(g,3)
			var gate:=false
			var reel:=false
			for post in g.towers:
				if post.type=="comb" and g._point(post).is_equal_approx(Book.SITES[8]):gate=true
				if post.type=="winch" and g._point(post).is_equal_approx(Book.SITES[9]):reel=true
			expect(gate and reel and g.ledger.sales>0,"Grid handover pays for its gate strip and lower recovery crew")
	var duty=Book.make(2)
	Books.start(duty,2)
	duty.wave=11
	Books.advance(duty)
	expect(duty.overtime and duty.waves.size()==15 and "f" in duty.waves[14].formation,"Overtime receives a second press")
	for row in duty.waves.slice(10):
		expect(row.grades.length()==row.formation.length(),"Every reinforced overtime cab has a lane")
	expect("f" not in duty.dispatch().formation and duty.dispatch().scale>duty.waves[9].scale,"New book begins above the final dispatch")
	var dry=Book.make(0)
	Books.start(dry,1)
	dry.start_wave()
	expect(dry.challenge and not dry.use_spill(dry.map.road[144]),"Dry shift blocks the Spillway even on Relief")
	dry._finish_wave()
	Books.advance(dry)
	expect(not dry.charged,"A clear cannot reopen a dry valve")

func drays():
	var released:=Book.make()
	var bare:=cab(released,"d",20.,1) as Dictionary
	bare.stripped=true
	released.rules.after_move(released)
	expect(not released.rules.closed(bare),"No second canvas on a stripped cab")
	bare.distance=released.map.lengths(1).front()+38.
	released._position(bare)
	released.rules.after_move(released)
	expect(not bare.wrapped and not released.rules.wrapped,"Keep the opened load clear after leaving the bay")
	# Hit the dray itself on either approach, without snapping to a road fixture.
	for grade in 2:
		var wash:=Book.make()
		if not grade:wash.rules.transfer()
		wash.start_wave()
		var dray:Dictionary=cab(wash,"d",20.,grade)
		wash.rules.after_move(wash)
		expect(wash.rules.closed(dray),"Blind covers this dray before the wash")
		var point:Vector2=wash._point(dray)+Vector2(.15,.12)
		expect(wash.use_spill(point) and wash._point(wash.spill)==point,"Spill lands at the aimed position on either road")
		wash.rules.after_move(wash)
		expect(not wash.rules.closed(dray),"Washing the cab reveals it in the closed blind")
		wash.spill.clear()
		wash.rules.after_move(wash)
		expect(not wash.rules.closed(dray),"Keep the cab in sight through this blind")
		if grade==0:
			dray.distance=wash.map.distances[9*18]
			wash._position(dray)
			wash.rules.after_move(wash)
			expect(wash.rules.closed(dray),"Washing one blind does not replace the Rag picker")
	# Identification is recoverable until the last metre of the bay.
	for action in ["miss","open","wet","stamp","retry"]:
		var g=Book.make()
		var r=g.rules
		var grade:=0 if action=="retry" else 1
		if not grade:r.transfer()
		var e=cab(g,"d",20.,grade)
		r.after_move(g)
		expect(r.closed(e),"The covered cart entered a closed drying row")
		if action=="open":
			r.transfer()
			r.after_move(g)
			r.lock=0.
			r.transfer()
			r.after_move(g)
		if action=="stamp":
			var bell=issue(g,0)
			r._admit(g,bell,e,1,true)
			r.after_move(g)
		e.distance=g.map.lengths(grade).front()+38.
		g._position(e)
		r.after_move(g)
		var missed:bool=action not in ["open","stamp"]
		expect(r.closed(e)==missed and r.wrapped==int(missed),"The full crossing determines cover after "+action)
		if not missed:continue
		for plot in ["repeater","sight","bell"]:
			expect(not r.can_target(g,{"type":plot,"id":990},e),"No firing solution through an unregistered canvas")
		match action:
			"miss":
				e.distance=g.map.merge
				g._position(e)
			"wet":
				g.phase="wave"
				expect(g.use_spill(g._point(e)),"A visible cab can be flushed out past the shutters")
			"retry":
				r.lock=0.
				r.transfer()
				e.distance=g.map.distances[9*18]
				g._position(e)
		r.after_move(g)
		expect(not r.closed(e),"Reacquire at the merge, wash or second opening after "+action)

func hardware():
	var Stock=preload("res://src/regional/mill/stock.gd")
	for style in ["press","service","dray"]:
		var rig=Stock.convoy(style,1)
		if style=="press":
			for i in 4:expect(rig.has_node("Felt%d"%i),"One press apron per hit")
		elif style=="service":
			expect(rig.has_node("Fitter") and rig.has_node("Stove") and rig.has_node("Fall") and rig.has_node("Work"),"Basket, stove and visible rescue line")
		else:
			expect(rig.has_node("Canvas") and not rig.get_node("Wrap").visible,"The covering starts rolled up")
		for part in rig.get_children():
			if part.has_meta("wheel"):
				expect(absf(part.position.y-part.get_meta("wheel")-.02)<.004,"Tyre meets top course of road")
		rig.free()
	for layout in [[1,-1],[2,0],[2,1],[3,0],[3,1]]:
		var post=Stock.station(layout[0],layout[1])
		expect(post.has_node("Bell"),"Suspended bell available on all builds")
		post.free()

func yard():
	var g:=Book.make()
	var plant:=preload("res://src/regional/mill/scenery.gd").new(g.map)
	var skin:Array=plant.fixed_surface.get_node("BleachCourt").mesh.surface_get_arrays(0)
	var points:PackedVector3Array=skin[Mesh.ARRAY_VERTEX]
	var shades:PackedColorArray=skin[Mesh.ARRAY_COLOR]
	var bank:=0
	var apron:=true
	var limit:=-INF
	var tallest:=-INF
	for i in points.size():
		var p:=points[i]
		if shades[i].a<.01 and p.y>-.035:
			bank+=1
			limit=maxf(limit,p.z)
		if p.z>7.47 and p.z<11.56 and absf(p.x+22.3)<1.132 and p.y>.09:
			apron=false
		if p.x< -18.81 and p.x> -25.97 and p.z>-1.25 and p.z<7.1:
			tallest=maxf(tallest,p.y)
	expect(bank>10000 and limit< -11.94,"Weathered beds and scree keep a clear freight shoulder")
	expect(apron and tallest>4.9,"Cart-width access to the pulper and its chimney stack")
	for p in [Vector2(-22.3,9.38),Vector2(-22.3,11.3),Vector2(23.37,-3.66),Vector2(-24.99,9.38)]:
		expect(not g.legal_site(p,"bell"),"Keep the wash tank and loadouts clear "+str(p))
	# Both positions of each working blind have to agree with the
	# simulated sight line and leave their road and signal leg clear.
	expect(plant.panels.size()==3 and plant.drums.size()==3 and plant.levels.size()==3,"Three independent drying drives")
	expect(plant.masks_site(Book.SITES[2]) and plant.masks_site(Book.SITES[1]),"Sort and Turn previews clear the near rollers")
	expect(not plant.masks_site(Book.SITES[7]),"The depot keeps normal survey depth")
	for open in 2:
		if open:g.rules.transfer()
		plant.sync_local(g,.45*open)
		for index in 3:
			var lifted:=int(index==2)==open
			var fabric:MeshInstance3D=plant.panels[index]
			var hem:MeshInstance3D=plant.bars[index]
			var gauge:MeshInstance3D=plant.levels[index]
			var drum:MeshInstance3D=plant.drums[index]
			expect((fabric.scale.y<.13)==lifted and (gauge.position.y>.8)==lifted,"Travel follows visibility")
			expect(absf(fabric.position.y+plant.DROP*fabric.scale.y-hem.position.y)<.001,"Hem follows the paid length")
			var w:Vector3=g.rules.WINDOWS[index]
			var delta:Vector2=Vector2(gauge.position.x,gauge.position.z)
			expect(g.map.distance_to_road(delta)>1.32 and absf(gauge.position.z-w.z)>1.35,
				"Signal housing stays beside the lane")
			expect(not g.map.buildable(delta+Vector2(-1.,0.)),"Crew foundations cannot cover the actuator")
			expect(absf(drum.rotation.x+plant.DROP*fabric.scale.y/.098)<.01,"Roller earns its travel")
	plant.free()

func _initialize():
	yard()
	hardware()
	drays()
	survey()
	crew_receipts()
	contracts()
	loading_and_sight()
	rows_exist()
	calls()
	flight()
	vans()
	print("Rag mill   /   ",checks," checks   /   ",errors," failures")
	quit(int(errors>0))
