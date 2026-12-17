extends SceneTree
## Use the issued map and its normal tutorial state. All book changes are in memory.
const Game=preload("res://src/game.gd")
const Hud=preload("res://src/hud.gd")
const Commission=preload("res://src/regional/line/commission.gd")
const Book=Commission.Book
const Shifts=preload("res://src/regional/line/shifts.gd")
const Books=preload("res://src/regional/books.gd")
const Face=preload("res://art/fonts/barlow-condensed.ttf")
var checks:=0
var failed:=0
var seen:={}

func expect(ok:bool,what:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(what)

func lines(s:String)->int:
	var count:=1
	var ln:=""
	for word in s.split(" "):
		var proposal:=word if ln.is_empty() else ln+" "+word
		if Hud.book.get_string_size(proposal,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x>316.:
			ln=word
			count+=1
		else:ln=proposal
	return count

func verify(index:int):
	var site:String=Book.IDS[index]
	var records:=Book.new(false)
	for i in index:records.results[Book.IDS[i]]={Book.CAMPAIGN:Vector2i(2,15)}
	var mode:=Shifts.mode(index,0)
	var g:Game
	if index<4:g=Game.new(index,mode)
	else:
		var script:="definition" if site in ["canal","dock"] else "register"
		g=load("res://src/regional/%s/%s.gd"%[site,script]).make(mode)
		Books.start(g,0)
	expect(g.map.id==site and Commission.issue(g,records,index),site+" first issue")
	Shifts.apply(g,index,0)
	if index>=8:Commission.open_ground(g)
	var hud:=Hud.new()
	hud.game=g
	expect(hud.first_move(g)=="",site+" no profile")
	hud.bind_line(records,index)
	var tip:=hud.first_move(g)
	expect(tip==Book.MOVE[index],site+" same tactic on route and first placement")
	expect(not tip in seen and tip.ends_with(".") and tip.count(".")==1,site+" one distinctive move")
	seen[tip]=true
	expect(lines(tip)<=2,site+" two-line route ticket")
	expect(Face.get_string_size(tip,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x<=543,site+" first placement line")
	if index<4:
		var message:=Hud.entry_goal(g)+"    /    "+tip
		expect(Face.get_string_size(message,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x<=1088,site+" goal and first move")
	g.phase="wave"
	expect(hud.first_move(g)=="",site+" no live hint")
	g.phase="build"
	g.wave=2
	expect(hud.first_move(g)=="",site+" one opening")
	if site=="limekiln":
		for row in [[3,"Tow hook"],[4,"Picker"],[5,"merge"]]:
			g.wave=row[0]
			var line:=hud.lesson_tip()
			expect(row[1] in line and "Press V" not in line and "Buy back" not in line,site+" campaign advice")
	g.wave=1
	for contract in [1,2,3]:
		g.line_contract=contract
		expect(hud.first_move(g)=="",site+" mode keeps own rule "+str(contract))
	g.wave=4
	expect(hud.lesson_tip()=="",site+" Ultra keeps its own teaching")
	g.wave=1
	g.line_contract=0
	records.lessons[site]=true
	expect(hud.first_move(g)=="",site+" guided watch already seen")
	records.lessons.clear()
	records.results[site]={Book.CAMPAIGN:Vector2i(1,8)}
	expect(hud.first_move(g)=="",site+" route replay")
	hud.free()

func _initialize():
	expect(Book.MOVE.size()==Book.IDS.size(),"one tactic per stop")
	for i in Book.IDS.size():verify(i)
	expect(seen.size()==Book.IDS.size(),"all issued stops tested")
	print("Route teaching: %d stops, %d checks, %d failed"%[seen.size(),checks,failed])
	quit(1 if failed else 0)
