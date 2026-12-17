extends SceneTree
const Commission=preload("res://src/regional/line/commission.gd")
const Book=Commission.Book
const Game=preload("res://src/game.gd")
const Desks=preload("res://test/frontier/relief/order.gd").DESKS
const JOBS:=[
	["bike","buggy","hauler","scrapper","boss"],
	["tipper","kite","crawler","breaker","rake"],
	["flatbed","chief","jack"],
	["tender","raft","tug"],
	["chain","pinch","bladder","dredger"],
	["dray","service","carrier","press"],
	["sling","draw","shop"],
	["flush","sled","boiler"],
	[],["shutter","ward"],[],["lineboat","ballast","ferry_cart"],
	[],["clearing","cornice"],[],["manifold","mainhead"]]
var checks:=0
var failed:=0
func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(label)

# A removed portal must not behave as an invisible stop.
func _push(g:Game,edge:int)->float:
	var car:=g._make_enemy(g.convoy.r,84)
	var initial:float=g.map.distances[edge]+.22
	car.distance=initial
	g._position(car)
	preload("res://src/road_crews.gd").displace(g,car,.82)
	g.enemies.clear()
	return initial-car.distance

func _pass():
	var classic:=Game.new()
	var records:=Book.new(false)
	var line:=Game.new()
	check(Commission.issue(line,records,0),"Open the Regional Line")
	var trial:=Game.new(0,1,0,{},true)
	check(Commission.issue(trial,records,0),"First stop challenge")
	var overtime:=Game.new(0,1,0,{},false,true)
	overtime.wave=11
	check("c" in overtime.dispatch().formation,"Return shifts keep the Auger")
	for g:Game in [classic,line,trial,overtime]:
		for p in [Vector2(-18.5,-1.25),Vector2(21.,4.25),Vector2(9.75,-7.75)]:
			check(g.map.buildable(p),"Former sign frees a crew footing "+str(p))
		for edge in [47,65,352,383,479,502]:
			check(is_equal_approx(_push(g,edge),.82),"Clear reverse travel across former threshold "+str(edge))

func _initialize():
	_pass()
	for difficulty in 3:
		var records:=Book.new(false)
		for i in Book.IDS.size():
			var id:String=Book.IDS[i]
			var g:Game
			if i<4:g=Game.new(i,difficulty)
			elif Desks.has(id):g=Desks[id].make(difficulty)
			else:g=load("res://src/regional/%s/register.gd"%id).make(difficulty)
			check(Commission.issue(g,records,i),"Issue "+id)
			check(g.spell_count==mini(3,1+i/2),"Current spell issue "+id)
			check(g.loadout==records.loadout(i),"Roster "+id)
			check(not Commission.issue(g,records,i),"Cannot issue twice")
			var arrivals:=[]
			for wave in range(1,g.waves.size()+1):
				g.wave=wave
				var ids:=Commission.due(g,records)
				for entry:String in ids:
					if entry.begins_with("v:"):arrivals.append(entry.substr(2))
				if ids:check(records.learn(ids),"Readable at "+id)
				check(Commission.due(g,records).is_empty(),"Read once")
				for letter in g.dispatch().formation.replace(" ",""):
					var spec:Dictionary=g.convoy[letter]
					var job:String=spec.get("machine",spec.type)
					check(records.met.has("v:"+job),"Missing card "+job)
			check(arrivals.size()==JOBS[i].size() and arrivals.all(func(key):return JOBS[i].has(key)),"Issue order "+id+" "+str(arrivals))
			records.results[id]={"Standard":Vector2i(2,12)}
			if i==0:check(records.buy("repeater",0),"Fit on next departure")
		check(not records.met.has("t:bell") and not records.met.has("t:block"),"No old call-up slips")
		check(records.met.size()==Book.Fields.CARDS.size()-Book.ARCHIVE_ISSUE.size()+Book.Fields.SPELLS.size(),"All active cards")
	print("Regional issue: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)
