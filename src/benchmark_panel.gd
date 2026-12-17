extends "res://src/hud.gd"
## One shared instrument strip keeps the workload comparable across sites.

func _draw():
	if app.stage in [app.Stage.WARM,app.Stage.WATCH]:
		game=app.game
		_space()
		controls.clear()
		var row:int=app.quality.tier
		var name_:=str(app.quality.NAMES[row]).to_upper()
		_enamel(Rect2(16,94,340,43),BASE,4)
		box(20,98,3,35,ENAMEL)
		label(33,119,"%d/3    %s"%[row+1,name_],18,AQUA,-1,heavy)
		label(124,119,"WARMING" if not app.meter else "%d / %d s"%[app.seconds,app.DURATION],18,PAPER,112,heavy)
		_key("exit",Rect2(244,98,102,28),IRON)
		label(244,118,"ESC   CANCEL",16,SUB,102)
		_enamel(Rect2(360,94,285,43),BASE,4)
		label(370,121,"%02d / 16    %s    W%d"%[app.site+1,app.roster.to_upper(),game.wave],18,CHALK,265,heavy)
		if app.uncapped:
			_enamel(Rect2(650,94,124,43),BASE,4)
			label(650,121,"UNCAPPED",18,AQUA,124,heavy)
		box(33,127,199,3,RULE)
		if app.seconds:box(33,127,app.seconds*199./app.DURATION,3,GOLD)
		return
	_visible_plates.clear()
	controls.clear()
	drawn_modal=app.modal
	drawn_selection=app.selected
	drawn_scale=app.prefs.scale
	_space()
	game=app.game
	draw_rect(Frame.bounds(),Color("09181eb9"))
	if app.stage!=app.Stage.DONE:
		frame(326,252,628,200,"BENCHMARK")
		var stopped:bool=app.stage==app.Stage.ERROR
		label(352,357,app.status if stopped else "Preparing %s    /    %s"%[app.roster,app.quality.NAMES[mini(2,app.readings.size())]],21,SUB,576,book)
		button("exit",509,380,262,"ESC    /    MAIN MENU" if stopped else "ESC    /    CANCEL",true)
		return
	frame(260,133,760,454,"FRAME TIMES")
	label(765,174,"16 STOPS    /    UNCAPPED" if app.uncapped else "16 STOPS    /    60 FPS",18,AQUA,231,heavy)
	label(293,230,"%s     /     %d × %d     /     2 min per preset"%[app.driver,app.rendered.x,app.rendered.y],20,SUB,-1,book)
	var heads:=["PRESET","AVERAGE","WORST","1% LOW FPS"]
	for i in 4:label(295+i*176,274,heads[i],17,ICE,156,heavy)
	for i in 3:
		var y:=285+45*i
		var reading:Dictionary=app.readings[i]
		box(286,y,708,44,WELL if i!=1 else BASE)
		label(295,y+29,str(app.quality.NAMES[i]).to_upper(),21,CHALK,156,heavy)
		for col in 3:
			var value:String=["%.2f ms"%reading.average,"%.2f ms"%reading.worst,"%.1f"%reading.low][col]
			label(471+176*col,y+29,value,22,GOLD if col==1 else PAPER,156)
	var guide:="Copy report for all 48 results. At 60 FPS each frame has 16.67 ms."
	if app.uncapped:
		guide="Average FPS     /     " + "     ·     ".join(app.readings.map(func(r):return "%.1f"%r.fps))
		if app._observed_sync!=DisplayServer.VSYNC_DISABLED:guide="This driver still reports VSync on. Check the report."
	label(292,448,guide,19,SUB,-1,book)
	box(286,466,708,1,RULE)
	label(292,501,app.status,20,ICE)
	button("copy",286,522,292,"ENTER    /    COPY REPORT",true)
	if app.saved:button("file",591,522,158,"SHOW FILE")
	button("exit",762,522,232,"ESC    /    MAIN MENU")
