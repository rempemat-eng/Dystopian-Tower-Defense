extends SceneTree
const Game=preload("res://src/game.gd")
const Issue=preload("res://src/regional/line/commission.gd")
const P=Issue.Crews
const Roster=preload("res://src/regional/line/portrait_stock.gd")
var checks:=0
var bad:=0

func verify(good:bool,line:String):
	checks+=1
	if not good:
		push_error(line)
		bad+=1

func setup(key:String,side:=-1):
	var g:=Game.new()
	verify(P.apply(g,[key,"comb","repeater","winch"]),"Valid portable order")
	g.scrap=1500
	g._place(Vector2.ZERO,key)
	if side>=0:
		verify(g.upgrade(2,side) and g.upgrade(2,side),"Refit")
	g.start_wave()
	return g

func cab(g,d:float,code:="b")->Dictionary:
	var e:Dictionary=g._make_enemy(Game.CONVOY[code],2000)
	e.x=d
	e.z=.1
	e.armor=0
	e.distance=15.+d
	return e

func blade():
	for side in [-1,0,1]:
		var g=setup("blade",side)
		var t:Dictionary=g.tower_at(2)
		var truck:=cab(g,2.4,"h")
		var other:=cab(g,2.1)
		var flight:=cab(g,1.8,"k")
		truck.armor=4
		g._shoot(t)
		verify(t.lock==truck.id and t.drop>0. and truck.armor==4,"Commit before cutting")
		for i in 40:g._shoot(t)
		verify(t.shots==1 and truck.armor==(0 if side==0 else 1),"One cut despite two targets")
		verify(truck.hp==(2000-t.damage if side==0 else 2000),"Through cut needs last plate")
		verify(other.hp==(2000-t.damage/2 if side==1 else 2000),"Only Back stroke reaches second cab")
		verify(flight.hp==2000 and not g._valid(t,flight),"No aerial contact")
		for job in ["escaped","gone","hidden","high"]:
			t.cooldown=0.
			t.lock=-1
			g.enemies.clear()
			var rider:=cab(g,1.5)
			g._shoot(t)
			match job:
				"escaped":rider.x=t.range+.05
				"gone":g.enemies.clear()
				"hidden":rider.burrowed=true
				"high":rider.height=.8
			var sub:=cab(g,1.6)
			for i in 40:g._shoot(t)
			verify(t.cooldown>0 and rider.hp==2000 and sub.hp==2000,"Do not redirect a missed drop "+job)

func nest():
	for side in [-1,0,1]:
		var g=setup("nest",side)
		var t:Dictionary=g.tower_at(2)
		var a:=cab(g,2.8)
		for i in 14:g._shoot(t)
		verify(a.hp==2000-3*t.damage and t.shots==3,"Staggered hands can share a lone cab")
		var flight:=cab(g,2.33,"k")
		verify(g._valid(t,flight)==(side==0),"Only Full gallery takes aircraft")
		for k in 7:cab(g,2.+k*.22)
		for i in 14:g._shoot(t)
		var targets:={}
		for seat in t.chairs:
			verify(seat.lock>0 and not targets.has(seat.lock),"Independent locks")
			targets[seat.lock]=seat.fired
		verify(targets.size()==(5 if side==0 else 3),"All chairs filled")
		g.enemies.clear()
		var armoured:=cab(g,1.9,"h")
		armoured.armor=4
		t.erase("chairs")
		for i in 60:g._shoot(t)
		verify(armoured.hp==2000 and armoured.armor==(3 if side==1 else 4),"Plate stops light fire")
		armoured.x=15.
		for i in 8:g._shoot(t)
		verify(t.lock==-1 and t.cooldown==0,"Release after exit")

func issue():
	var book:=Issue.Book.new(false)
	for i in 8:
		verify(book.unlocked("blade")== (i>=4) and book.unlocked("nest")== (i>=1),"Arrival "+str(i))
		book.results[Issue.Book.IDS[i]]={"Standard":Vector2i(2,9)}
	var g:=Game.new()
	verify(book.assign(0,["nest","blade","mortar","winch","comb"]) and Issue.issue(g,book,0),"Return to the Pass")
	var notes:=Issue.due(g,book)
	verify("t:nest" in notes and "t:blade" in notes,"Note cards on duty")
	var host:=Node3D.new()
	var stock:=Roster.new()
	for job in book.ISSUE.keys()+book.ARCHIVE_ISSUE.keys():
		for revision in [[1,-1],[2,0],[3,0],[2,1],[3,1]]:
			var crew:=stock.crew(host,job,revision[0],revision[1])
			var count:=0
			for mesh in crew.find_children("*","MeshInstance3D",true,false):
				if str(mesh.name).begins_with("Jacket"):count+=1
			var auto:bool=job in ["repeater","flak","scale","condenser","block","comb"]
			var expected:=0 if auto else 1
			if auto:
				var device=crew.get_node("Watch")
				var start:Vector3=device.trigger.rotation
				device.work({"cooldown":.5,"rate":1.},.77)
				verify(device.trigger.rotation!=start,job+" active mechanism")
				var stop:Vector3=device.trigger.rotation
				device.work({"cooldown":.5,"rate":1.},.77)
				verify(device.trigger.rotation==stop,job+" paused mechanism")
			if job=="nest":expected=2+revision[0] if revision[1]==0 else 4 if revision[0]>1 else 3
			if job=="ferry_hand" and revision[1]==1:expected=2
			verify(count==expected,job+" staffed on "+str(revision))
			crew.free()
	host.free()

func dispatch():
	var g=setup("nest")
	var t:Dictionary=g.tower_at(2)
	var big:=cab(g,3.53,"h")
	var light:=cab(g,2.67)
	var weak:=cab(g,2.02)
	light.hp=42
	weak.hp=6
	g._shoot(t)
	verify(weak.hp<=0 and light.hp==42,"Lowest HP gets the first hand")
	verify(t.chairs[1].lock==light.id and t.chairs[2].lock==big.id,"Split across surviving cabs")
	var lob:={"tower":t,"kind":"lob","target":light.id,"damage":70,"time":.19,"height":0.,"x":light.x,"z":light.z,"radius":.48,"sound":false}
	g.pending.append(lob)
	verify(g._target(t)==big,"Skip a fatal pending hit")
	light.armor=2
	verify(g._target(t)==light,"A plate can absorb the forecast")
	light.armor=0
	g.pending.clear()
	for id in g.Aim.NOTES:
		verify(id in Issue.Book.ISSUE or id in Issue.Book.ARCHIVE_ISSUE,"Registered targeting rule "+id)
		if id=="comb":continue
		t.type=id
		t.lock=-1
		# A carriage has two landings and a measured bearing. Let
		# normal placement initialise them before testing its aim.
		var test_post:Dictionary=setup(id).tower_at(2) if id in g.Siege.BASE else t
		var score:float=g.Aim.score(g,test_post,big)
		verify(is_finite(score),"Finite priority "+id)
	t.type="sight"
	verify(g._target(t)==big,"Hold the high HP carrier")
	t.type="mortar"
	verify(g._target(t)==big,"A heavy beats a lone light")
	t.type="rack"
	light.armor=3
	verify(g._target(t)==light,"Take plates first")
	t.type="repeater"
	t.lock=big.id
	verify(g._target(t)==big,"Avoid a free switch")

func _initialize():
	dispatch()
	blade()
	nest()
	issue()
	print("Specialist watches: ",checks," checks, ",bad," failed")
	quit(int(bad>0))
