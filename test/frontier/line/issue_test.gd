extends SceneTree
const Commission=preload("res://test/frontier/line/commission.gd")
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
	["flush","sled","boiler"]]
var checks:=0
var failed:=0
func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(label)

func _initialize():
	for difficulty in 3:
		var records:=Book.new(false)
		for i in 8:
			var id:String=Book.IDS[i]
			var g=Game.new(i,difficulty) if i<4 else Desks[id].make(difficulty)
			check(Commission.issue(g,records,i),"Issue "+id)
			check(g.loadout==records.loadout(i),"Roster "+id)
			check(not Commission.issue(g,records,i),"Cannot issue twice")
			var arrivals:=[]
			for wave in range(1,11):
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
		check(records.met.size()==Book.Fields.CARDS.size(),"All cards")
	print("Regional issue: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)
