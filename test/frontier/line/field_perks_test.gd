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
	expect(Portable.apply(g,["repeater","sight","bell","grit","scale"]),"Portable issue failed")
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

func _initialize():
	expect(Game.Aim.NOTES.size()==21,"Roster changed")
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
	print("Field perks    %d checks    %d failures"%[checks,errors])
	quit(1 if errors else 0)
