extends SceneTree
## Run the campaign and legacy dispatch books. Identity follows the simulation, including
## back-shift remaps of the same formation letter and the local machine.
const Cards=preload("res://src/regional/line/field_cards.gd")
const Book=preload("res://src/regional/line/book.gd")
const Game=preload("res://src/game.gd")
const Back=preload("res://src/regional/return/duty.gd")
const Second=preload("res://src/regional/relief/duty.gd")
const Districts=preload("res://test/frontier/relief/order.gd").DESKS
var seen:={}
var checks:=0
var failed:=0

func check(ok:bool,note:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(note)

func verify(id:String,title:String):
	seen[id]=true
	var entry:Array=Cards.CARDS.get(id,[])
	check(entry.size()==4 and entry[0]==title,"Labels agree for "+id+"    "+title)
	for line:String in entry:
		check(line==line.strip_edges() and line.length()>3 and not "\n" in line,"Compact dispatch line "+line)

func roster(g):
	for key in g.tower_types():
		verify("t:"+key,g.tower_spec(key).name)
	var vehicles:={}
	for dispatch in g.waves:
		for c in dispatch.formation:
			if c==" " or c in vehicles:continue
			vehicles[c]=true
			var cab:Dictionary=g.convoy[c]
			verify("v:"+("draw" if cab.get("trial","")=="train" else cab.get("machine",cab.type)),Cards.vehicle_name(cab))

func _initialize():
	var regional:=Game.new()
	check(preload("res://src/regional/line/portable.gd").apply(regional,["blade","nest","repeater","comb"]),"Visiting campaign order")
	roster(regional)
	roster(preload("res://src/trial_game.gd").new())
	for i in 4:roster(Game.new(i))
	for id in Districts:
		roster(Districts[id].make())
		var second=Districts[id].make()
		Second.commission(second)
		roster(second)
		if id in Back.LESSONS:
			var alternate=Districts[id].make()
			Back.commission(alternate)
			roster(alternate)
	var records:=Book.new(false)
	for i in Book.IDS:records.results[i]={Book.CAMPAIGN:Vector2i(2,14)}
	for index in range(8,Book.IDS.size()):
		var game=load("res://src/regional/"+Book.IDS[index]+"/register.gd").make(1)
		check(preload("res://src/regional/line/commission.gd").issue(game,records,index),"Issue "+Book.IDS[index])
		roster(game)
	for job in Book.ISSUE:verify("t:"+job,preload("res://src/regional/line/trade.gd").NAMES[job])
	check(seen.size()==58 and seen.size()==Cards.CARDS.size(),"All 58 entries remain available to archived dispatches")
	check(seen.keys().filter(func(key):return Book._known_card(key)).size()==56,"Twenty-one posts and thirty-five vehicles in the campaign")
	for id in Cards.CARDS:check(id in seen,"No leftover card "+id)
	print("Field copy     ",checks," checks, ",failed," failures")
	quit(1 if failed else 0)
