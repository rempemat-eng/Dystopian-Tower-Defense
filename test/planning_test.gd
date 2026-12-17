extends SceneTree
## Read the real dispatch books. No scene, GPU, profile or battle needed.
const Game=preload("res://src/game.gd")
const HUD=preload("res://src/hud.gd")
const Lesson=preload("res://src/lesson.gd")
var checks:=0
var failures:=0

func check(ok:bool,why:String):
	checks+=1
	if not ok:
		failures+=1
		push_error(why)

func verify_gate(ui,g):
	var line:String=ui.entry_goal(g)
	check("depot" in line and "water" in line and "zero" in line and "lose" in line and str(g.waves.size()) in line,"First shift explains the reservoir loss on "+g.map.id)
	check(ui.font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x<=393,"First-shift objective fits "+g.map.id)
	for spec:Dictionary in g.convoy.values():
		g.water=g.starting_water()
		var cab:Dictionary=g._make_enemy(spec,1)
		cab.distance=g.map.distances.back()
		g._departures()
		var taken:int=g.starting_water()-g.water
		check(g.enemies.is_empty() and ui.gate_debit(spec)=="−%d"%taken,"Preview matches one actual arrival for "+spec.type)
		check(ui.heavy.get_string_size(ui.gate_debit(spec),HORIZONTAL_ALIGNMENT_LEFT,-1,14).x<=20,"Debit fits water column for "+spec.type)
		check(ui.gate_terms(spec,taken)=="Takes all remaining water" and ui.gate_terms(spec,taken+1)=="Each takes %d water"%taken,"Explain fatal arrival for "+spec.type)

func inspect(ui,g):
	ui.game=g
	ui.app.game=g
	var row:Dictionary=g.dispatch()
	var tag:="%s / %d / %d"%[g.map.id,g.mode,g.wave]
	var issued:String=row.formation.replace(" ","")
	var note:Dictionary=ui.pressure(g)
	var counted:=0
	for code in issued:
		if g.convoy[code].type==note["class"]:counted+=1
	check(issued.length()==note.total and counted==note.count and counted>0,"Count mismatch "+tag)
	if g.inspection():
		check(note["class"]=="boss" and (g.mode!=2 or note.advice=="Strip boss armour"),"Inspection priority "+tag)
	if g.restriction=="dry":check("Pump" not in note.advice,"No pump order on dry challenge")
	ui.alarm.read(g)
	var strip:String=ui.dispatch_preview(g)
	var detail:String=ui.forecast(g)
	var hover:String=ui.launch_hint(g)
	var first:String=row.formation.strip_edges().get_slice(" ",0)
	check("water each" in detail and "water each" in hover,"Explain per-cab loss in both forecasts "+tag)
	for i in g.convoy.size():
		var code:String=g.convoy.keys()[i]
		var spec:Dictionary=g.convoy[code]
		var n:=issued.count(code)
		if n==0:continue
		var hint:String=ui.vehicle_hint(i)
		check("%d inbound"%n in hint and ui.gate_terms(spec,g.water) in hint,"Quantity and single-cab loss in hover "+tag)
		check(ui.heavy.get_string_size("×%d"%n,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x<=28,"Quantity fits beside vehicle "+tag)
		check((ui.font.get_string_size(hint,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+40.)*1.15<=1240.,"Arrival tooltip clear at maximum scale "+tag)
		n=first.count(code)
		if n:
			var quote:String=("%d×"%n if n>1 else "")+ui.call_sign(spec)+" −%d"%spec.damage
			check(quote in detail and quote in hover,"Group quantity never multiplies the indicated loss "+tag+" "+quote)
	check("inbound" not in hover and "First group" in hover and ui.call_sign(g.convoy[issued[0]]) in hover,"Launch gives the lead instead of a second dispatch "+tag)
	check(note.advice in hover or note.advice.to_upper() in strip,"Threat guidance survives the forecast, including the tide "+tag)
	if "upper" in detail:check("upper" in hover and "lower" in hover,"Launch preserves both grades "+tag)
	check((ui.font.get_string_size(hover,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+40.)*1.15<=1240.,"Launch line clear at maximum scale "+tag)
	check(str(note.total)+" INBOUND" in strip and note.label.to_upper() in strip,"Unambiguous total and class "+tag)
	check(note.label in detail and note.advice in detail and ui.call_sign(g.convoy[issued[0]]) in detail,"Planning advice and first arrival "+tag)
	if ui.alarm.cue=="tide":check("BANK %d FLOODS AT %d S"%[ui.alarm.bank+1,ui.alarm.left] in strip,"Keep bank time "+tag)
	var width:float=ui.heavy.get_string_size(strip,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+38.
	check(width*15./17.<=380.,"15 px minimum in the dispatch slot "+strip)
	check(ui.font.get_string_size(detail,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x<=1090. and ui.fit_size(detail,ui.font,17,901)>=15,"First group fits the shift sheet "+detail)

func _initialize():
	var ui:=HUD.new()
	ui.app={"tutor":Lesson.new()}
	check("WATER DEPOT" in Lesson.OBJECTIVE and Lesson.HEAD.get_string_size(Lesson.OBJECTIVE,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x<=393,"First shift names the water depot within the card")
	check(Lesson.BODY.get_string_size(Lesson.LAUNCH,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x<=398,"First launch key and button fit")
	for stop in Game.Map.MAPS.size():
		verify_gate(ui,Game.new(stop,1))
		for mode in 3:
			var g:=Game.new(stop,mode,0,{},false,true)
			for wave in range(1,17):
				g.wave=wave
				inspect(ui,g)
		var trial:=Game.new(stop,1,0,{},true)
		for wave in range(1,11):
			trial.wave=wave
			inspect(ui,trial)
	var jobs:=Game.Stock.JOBS
	for i in Game.TYPES.size():
		var crew:Dictionary=Game.TYPES.values()[i]
		var line:="%s    /    %d scrap"%[jobs[i],crew.cost]
		check(ui.book.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x<=175,"Crew job and cost "+line)
		check(ui.fit_size(crew.description,ui.book,17,569)>=16,"Readable crew guidance "+crew.name)
		for path in Game.BRANCHES[Game.TYPES.keys()[i]]:
			check(ui.book.get_string_size(path.description,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x<=209,"Branch note "+path.description)
			check(ui.book.get_string_size(path.cap_description,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x<=493,"Capstone note "+path.cap_description)
	ui.app.tutor.free()
	ui.free()
	print("Wave planning: %d checks, %d failed"%[checks,failures])
	quit(int(failures!=0))
