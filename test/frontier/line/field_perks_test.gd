extends SceneTree
## Regional Line behaviour unlocked by the fork and the final fitting.
const Game=preload("res://src/game.gd")
const Portable=preload("res://src/regional/line/portable.gd")
const Cards=preload("res://src/regional/line/field_cards.gd")
const Perks=preload("res://src/field_perks.gd")
const Dock=preload("res://src/regional/dock/rules.gd")
var checks:=0
var errors:=0

func expect(result:bool,reason:String):
	checks+=1
	if not result:
		errors+=1
		push_error(reason)

func issue(job:String,stage:int):
	var g:=Game.new()
	g.line_contract=0
	expect(Portable.apply(g,["repeater","sight","grit","scale"]),"Portable issue failed")
	g._place(Vector2.ZERO,job)
	var t:Dictionary=g.towers.back()
	t.merge(g.field_stats(job,stage,1),true)
	g.start_wave()
	return g

func add_cab(g,x:float,z:float,letter:="b")->Dictionary:
	var e:Dictionary=g._make_enemy(Game.CONVOY[letter],2000)
	e.x=x
	e.z=z
	e.distance=15.+x
	e.armor=0
	return e

func smart_choices():
	var g=issue("sight",4)
	var t:Dictionary=g.towers.back()
	var front:=add_cab(g,2.,0.)
	var back:=add_cab(g,3.,0.)
	var solo:=add_cab(g,0.,1.8)
	front.hp=200
	expect(g.Aim.score(g,t,front)>g.Aim.score(g,t,solo),"Low rest misses an aligned pair")
	t.lock=solo.id
	expect(g.Aim.score(g,t,front)<g.Aim.score(g,t,solo),"A new pair should not displace a lock")
	t.lock=-1
	back.z=1.
	expect(g.Aim.score(g,t,front)<g.Aim.score(g,t,solo),"Without a second cab, prefer health")
	t.type="bell"
	back.jammed=true
	expect(g.Aim.score(g,t,back)>g.Aim.score(g,t,solo),"Bell E1 misses a jam")
	solo.type="dray"
	expect(g.Aim.score(g,t,back)<g.Aim.score(g,t,solo),"Still call the dray first")

func sand():
	for stage in [5,6]:
		var g=issue("grit",stage)
		var t:Dictionary=g.towers.back()
		var lead:=add_cab(g,2.4,0.)
		var rear:=add_cab(g,3.4,0.)
		var gun:Dictionary=g.towers.front()
		gun.x=0.
		gun.z=0.
		g.dust.append({"x":2.,"z":0.,"time":3.})
		expect(g.Fan.obscured(g,gun,rear),"Long sightline through dust")
		g.postings.fire(g,t,lead)
		expect(g.Fan.obscured(g,gun,rear)==(stage==5),"Only E3 rinses a neighbour")
		expect((rear.get("lane_lock",0.)>rear.distance)==(stage==6),"Only E3 holds another rider in lane")
		rear.age+=2.01
		expect(g.Fan.obscured(g,gun,rear),"Original cloud survives a local rinse")

func tickets():
	for stage in [5,6]:
		var g=issue("scale",stage)
		var t:Dictionary=g.towers.back()
		var amount:=3 if stage==5 else 10
		var dock:=Dock.new()
		var sling:=add_cab(g,2.4,0.)
		sling.type="sling"
		sling.secured=true
		var cash:int=g.scrap
		dock.fire(g,t,sling)
		dock.kill(g,sling,{})
		expect(g.scrap-cash==amount,"The sling must pay its ticket when there is no wreck")
		var cab:=add_cab(g,3.,0.,"h")
		var other:=add_cab(g,2.,0.,"h")
		g.postings.fire(g,t,cab)
		g._kill(cab)
		var load:Dictionary=g.wrecks.back()
		expect(load.stamp_value==amount and g.scrap-cash==amount+cab.reward,"Defer Bowser ticket until collection")
		g._cross(other,cab.distance+.1)
		expect(g.wrecks.size()==int(stage==6),"Only final fitting protects one crush")
		g._cross(other,cab.distance+.1)
		expect(not g.wrecks,"Crush protection does not stack")

func pinch_strip():
	var Canal=preload("res://src/regional/canal/definition.gd")
	var Back=preload("res://src/regional/return/duty.gd")
	for stage in [1,4,5,6]:
		for running in [false,true]:
			var g=Canal.make()
			g.line_contract=0
			g._place(Canal.PLOTS[6 if running else 0],"comb")
			var post:Dictionary=g.towers.back()
			post.merge(g.field_stats("comb",stage,0),true)
			g.Crews.prepare(g,post)
			var cab:Dictionary=g._make_enemy(Back.PINCH,600)
			cab.distance=post.strip.distance+.01
			cab.prior=cab.distance-.05
			cab.waited=true
			g._position(cab)
			if running:
				Back.Buffers.bolt_from_lock(g)
				expect(cab.speed>6.,"Fixture cab has started sprinting")
			g.Crews.strip(g,post)
			expect(post.shots==1,"Crossed strip")
			cab.distance=g.map.traffic.far+4.
			Back.Buffers.bolt_from_lock(g)
			expect((cab.speed>6.)==(stage==1),"Q1 prevents a sprint before and after launch")
			expect(cab.hp==600-post.damage,"The brake is not a second hit")

func lamp():
	for live in [false,true]:
		var g=issue("watch",4)
		var lamp_post:Dictionary=g.towers.back()
		var gun:Dictionary=g.towers.front()
		if not live:g.line_contract=-1
		for job in ["buggy","dray","felt"]:
			var target:=add_cab(g,2.4,0.)
			target.type="buggy" if job=="felt" else job
			if job=="felt":target.cover=2.
			g._spot(lamp_post,target)
			g._hit(gun,target,200,false)
			var raw:=100 if live and job=="felt" else 200
			var extra:=.4 if live and job!="buggy" else .3
			expect(target.hp==2000-raw-roundi(raw*extra),"Lamp hit on "+job+" "+str(live))
			if not live:continue
			target.age+=1.8
			target.spot=1.
			target.observer={"type":"sorter","dealt":0}
			var before:int=target.hp
			g._hit(gun,target,200,false)
			expect(before-target.hp==raw+roundi(.3*raw),"A longer Rag picker mark cannot extend the lamp")
		var trained:=add_cab(g,2.6,.1)
		trained.type="dray"
		trained.jammed=true
		lamp_post.practice={"mark":"jam","yes":.45,"no":.3}
		g._spot(lamp_post,trained)
		g._hit(gun,trained,200,false)
		expect(trained.hp==1710,"A stronger trained lamp wins without stacking")

func water_fan():
	for live in [false,true]:
		var g=issue("standpipe",1)
		if not live:g.line_contract=-1
		var post:Dictionary=g.towers.back()
		var lead:=add_cab(g,3.6,0.,"h")
		lead.angle=0.
		lead.armor=2
		var high:=add_cab(g,3.4,.1)
		high.height=1.7
		var hidden:=add_cab(g,3.,0.)
		hidden.armor=1
		var turning:=add_cab(g,3.7,.3)
		turning.distance=lead.distance-.45
		var first:=add_cab(g,2.25,0.)
		var second:=add_cab(g,1.2,0.)
		var third:=add_cab(g,.4,0.)
		g.Crews.pulse(g,post,lead)
		expect(lead.armor==1,"Only the primary cab takes a hit")
		for cab in [high,hidden,turning,third]:
			expect(cab.slow==0. and cab.hp==2000,"No splash through a deck, plate, outside the spray or past cab two")
		for cab in [first,second]:
			expect(cab.hp==2000,"Spray adds control only")
			expect(cab.drag==(.55 if live else 1.) and cab.slow==(1. if live else 0.),"Water brakes light followers")
			expect((cab.get("lane_lock",0.)>cab.distance)==live,"Rider stays in line")
		var spray:=0
		for f in g.events:
			if f.get("extra","")=="spray":
				spray+=1
				expect(f.jump and f.x==lead.x and f.z==lead.z,"Spray starts where the jet landed")
		expect(spray==(2 if live else 0),"One spray cue per follower")

func final_tools():
	var g=issue("rack",4)
	var post:Dictionary=g.towers.back()
	var officer:=add_cab(g,3.,0.)
	officer.warning=1.
	g._rack(post,officer)
	expect(not officer.has("call_spent"),"Do not answer a non-boss timer")
	officer.type="boss"
	g._rack(post,officer)
	expect(officer.warning>0. and officer.call_spent,"E1 fires but does not interrupt a boss")
	post.merge(g.field_stats("rack",6,1),true)
	g._rack(post,officer)
	expect(officer.warning==0. and g._interrupt_spent,"E1 cannot waste the E3 cancel")
	var other:=add_cab(g,4.,0.)
	other.type="boss"
	other.warning=2.
	g._rack(post,other)
	expect(other.warning==2.,"At most one boss warning can be cancelled in a wave")
	var auger:=add_cab(g,3.2,.1)
	auger.type="crawler"
	auger.burrowed=true
	auger.velocity=0.
	var gun:Dictionary=g.towers.front()
	for stage in [5,6]:
		g._place(Vector2.ZERO,"mortar")
		var tube:Dictionary=g.towers.back()
		tube.merge(g.field_stats("mortar",stage,1),true)
		g._blast(tube,auger)
		expect(g.guarded_hit(gun,auger,90)==45,"Before landing, drill shield remains")
		g._impact(g.pending.pop_back())
		expect(g.guarded_hit(gun,auger,90)==(90 if stage==6 else 45),"Only the final shell opens the drill")
	expect(auger.get("drill_echo",0.)==1.25,"1.25 seconds of allied full hits")

func _initialize():
	var assigned:=preload("res://src/regional/line/trade.gd").KEYS
	expect(Game.Aim.NOTES.size()==assigned.size() and assigned.all(func(k):return Game.Aim.NOTES.has(k)),"Targeting rules for every crew")
	for job in Game.Aim.NOTES:
		var card:Array=Cards.CARDS["t:"+job]
		for field in 3:
			expect(Cards.lines(card[field+1],Cards.FACES[field],Cards.TEXT_WIDTH[field]).size()<=2,"Card text overflow "+job+" "+str(field))
		for cap in [false,true]:
			var q:=Perks.describe(job,0,cap)
			var e:=Perks.describe(job,1,cap)
			expect(q!=e,job+" needs a distinct choice")
			for text in [q,e]:
				var width:=367 if cap else 220
				var size:=Cards.fit_size(text,Cards.book,17,width)
				expect(Cards.book.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x<=width and size>=14,job+" guide width "+text)
				expect(text.ends_with(".") and text.length()<=(52 if cap else 32),job+" copy "+text)
	smart_choices()
	sand()
	tickets()
	pinch_strip()
	lamp()
	water_fan()
	final_tools()
	print("Field perks    %d checks    %d failures"%[checks,errors])
	quit(1 if errors else 0)
