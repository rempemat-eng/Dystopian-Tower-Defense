extends SceneTree
## Read the real dispatch books. No scene, GPU, profile or battle needed.
const Game=preload("res://src/game.gd")
const HUD=preload("res://src/hud.gd")
var checks:=0
var failures:=0

func check(ok:bool,why:String):
	checks+=1
	if not ok:
		failures+=1
		push_error(why)

func inspect(ui,g):
	var row:Dictionary=g.dispatch()
	var tag:="%s / %d / %d"%[g.map.id,g.mode,g.wave]
	var issued:String=row.formation.replace(" ","")
	var note:Dictionary=ui.pressure(g)
	var counted:=0
	for code in issued:
		if g.convoy[code].type==note["class"]:counted+=1
	check(issued.length()==note.total and counted==note.count and counted>0,"Count mismatch "+tag)
	if g.inspection():
		check(note["class"]=="boss" and (g.mode!=2 or "first warning" in note.advice),"Inspection priority "+tag)
	if g.restriction=="dry":check("Pump" not in note.advice,"No pump order on dry challenge")
	ui.alarm.read(g)
	var strip:String=ui.dispatch_preview(g)
	var detail:String=ui.forecast(g)
	var hover:String=ui.launch_hint(g)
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
	for stop in Game.Map.MAPS.size():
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
	ui.free()
	print("Wave planning: %d checks, %d failed"%[checks,failures])
	quit(int(failures!=0))
