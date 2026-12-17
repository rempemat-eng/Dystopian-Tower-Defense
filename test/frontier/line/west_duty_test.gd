extends SceneTree
## Audit all 120 dispatches, including the grade of each replacement
## vehicle. The original four-stop books stay available for old saves.
const Game=preload("res://src/game.gd")
const Dry=preload("res://src/dry_freight.gd")
const Local=preload("res://src/regional/line/local_freight.gd")
const Duty=preload("res://src/regional/line/west_duty.gd")
const Book=preload("res://src/regional/line/book.gd")
const ISSUED:=["brhsX","brhsktczX","brhskcdzoX","brhskctzonX"]
const MACHINE:=["boss","rake","jack","tug"]
var checks:=0
var failed:=0

func check(ok:bool,message:String):
	checks+=1
	if ok:return
	failed+=1
	push_error(message)

func study(stop:int,mode:int):
	var g:=Game.new(stop,mode)
	var standard:=Game.new(stop)
	var old:=g.waves.duplicate(true)
	var before:=g.convoy.duplicate(true)
	var coast_return:String=standard.waves[8].formation if stop==3 else ""
	Dry.apply(g)
	Local.apply(g)
	Duty.apply(g)
	Dry.apply(standard)
	Local.apply(standard)
	Duty.apply(standard)
	var ticket:=g.waves.duplicate(true)
	Duty.apply(g)
	var where:String=Book.IDS[stop]+"  "+Book.MODES[mode]
	check(g.waves==ticket and g.waves.size()==10,where+"  repeated issue")
	check(Game.new(stop,mode).waves==old and Game.new(stop,mode).convoy==before,where+"  legacy isolation")
	check(g.convoy.X.get("machine","boss")==MACHINE[stop],where+"  local machine")
	var met:={}
	var wrecks:=0
	var names:={}
	for i in 10:
		var row:Dictionary=g.waves[i]
		var reference:Dictionary=standard.waves[i].duplicate(true)
		var key:=where+"  "+str(i+1)
		# Standard trims the first floats, last Tender pair and tug tail.
		# Check the other books against the full train before adding escorts.
		if stop==3 and mode!=1:
			if i in [4,9]:reference.formation=Duty.COAST[i+1][1]
			if i==8:reference.formation=coast_return
		if mode==2 and "h" in reference.formation:
			g.map.traffic.reinforce(reference,reference.formation.find("h"))
		# The Pass gets a recovery train on Drought and breaks both
		# sides of the ram away from the escort so posts can retarget.
		if mode==2 and stop==0 and i==7:reference.formation+=" brs"
		if mode==2 and stop==0 and i==9:
			reference.formation=reference.formation.replace("rbsrXrrh","rbs X rrh")
			check(" X " in row.formation,key+"  isolate the ram")
		if mode!=0 or (stop==0 and i!=7) or stop==1 or (stop==3 and i<5):
			check(reference.formation==row.formation,key+"  escort once")
			check(reference.get("grades","")==row.get("grades",""),key+"  escorts stay on grade")
		else:
			check(row.formation.length()<=reference.formation.length(),key+"  no added Relief crowd")
		check(row.name==reference.name,key+"  shared dispatch")
		check(row.name!="" and not names.has(row.name),key+"  name")
		names[row.name]=true
		check(row.scale>0. and row.spacing>0. and row.gap>row.spacing,key+"  cadence")
		check(row.formation.strip_edges()==row.formation and "  " not in row.formation,key+"  train break")
		check(row.formation.count("X")==int(i==9),key+"  finale")
		var members:={}
		for j in row.formation.length():
			var c:String=row.formation[j]
			if stop==1:
				check(row.grades.length()==row.formation.length() and row.grades[j] in (" " if c==" " else "01"),key+"  lane")
			if c==" ":continue
			check(c in g.convoy and c in ISSUED[stop],key+"  unknown cab "+c)
			if c=="o":check(row.formation.substr(j,2)=="oz",key+"  flag has an escort")
			met[c]=true
			members[c]=true
			if c=="h":wrecks+=1
		check(members.size()<=7,key+"  keep the portrait rail readable")
		if stop==1:check("1" in row.grades and "0" in row.grades,key+"  two grades")
	check(met.size()==ISSUED[stop].length(),where+"  cover each job")
	if stop==0:
		check(old.slice(0,2)==g.waves.slice(0,2),where+"  both tutorial dispatches")
		check(wrecks>=maxi(g.map.goal,g.map.equipment.quota),where+"  enough salvage for challenge and stars")

func _initialize():
	for stop in 4:
		for mode in 3:study(stop,mode)
	print("Western duties  /  %d checks  /  %d failed"%[checks,failed])
	quit(int(failed>0))
