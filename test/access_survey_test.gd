extends "res://src/regional/yard.gd"
## Actual map input on all stops. Drive both production controllers
## headlessly. Survey marks must be advisory and never bypass site checks.
const Runs=preload("res://test/frontier/line/modes_runs.gd")
const Issue=preload("res://src/regional/line/commission.gd")
var live_app
var west:=false
var passes:=0
var faults:=0

func _initialize():
	call_deferred("_run")

func _process(_dt:float)->bool:return false

func check(ok:bool,description:String):
	passes+=1
	if ok:return
	if faults<8:push_error(g.map.title+" / "+description)
	faults+=1

func send(event:InputEvent):
	if west:live_app._input(event)
	else:command(event)

func tap(code:int,shift:=true,held:=false):
	var event:=InputEventKey.new()
	event.keycode=code
	event.shift_pressed=shift
	event.pressed=true
	event.echo=held
	send(event)

func _stop(index:int,tilt_index:int,zoom:float):
	west=index<4
	g=Runs.issue(index,0)
	Issue.open_ground(g)
	g.scrap=999
	var camera=live_app.surveyor if west else lens
	camera.reset()
	camera.tilt(tilt_index,true)
	camera.magnify(zoom)
	for frame in 14:camera.advance(.15)
	var panel=live_app.overlay if west else board
	var owner=live_app if west else self
	if west:live_app.game=g
	selected=-1
	owner.cursor=Vector2(-10,-10)
	owner.chosen=g.tower_types()[0]
	panel.game=g
	panel.controls.clear()
	panel.drawn_modal=""
	panel.key_survey.visible=false
	var count0:=g.towers.size()
	tap(KEY_ENTER)
	check(g.phase=="build" and g.towers.size()==count0,"No blind Shift+Enter order")
	tap(KEY_RIGHT)
	check(panel.key_survey.visible,"Nudging enables the sight")
	var pixel:Vector2=owner.cursor
	var at:=Vector2.INF
	var delta:=Vector2.ZERO
	for site in g.map.sites:
		var steps:=((Map.screen(site)-pixel)/8.).round()
		var pointer:=pixel+8.*steps
		if not Rect2(12,113,1256,481).has_point(pointer):continue
		var footprint:=Notes.foot(g,pointer)
		if not g.legal_site(footprint,owner.chosen):continue
		if steps.length()<delta.length() or not at.is_finite():
			at=pointer
			delta=steps
	check(at.is_finite(),"Keyboard landing exists")
	if not at.is_finite():return
	for j in absi(roundi(delta.x)):tap(KEY_LEFT if delta.x<0 else KEY_RIGHT,true,j>0)
	for j in absi(roundi(delta.y)):tap(KEY_UP if delta.y<0 else KEY_DOWN,true,j>0)
	check(owner.cursor.is_equal_approx(at),"Reach the point without moving the map")
	panel.drawn_modal="pause"
	tap(KEY_ENTER)
	check(g.phase=="build" and g.towers.size()==count0,"Do not start a wave through a stale pause frame")
	panel.drawn_modal=""
	var cost:int=g.tower_spec(owner.chosen).cost
	tap(KEY_ENTER)
	check(g.towers.size()==count0+1 and g.scrap==999-cost,"Confirmed one valid build at full price")
	check(g.phase=="build","Shift click must not start wave")
	tap(KEY_ENTER,true,true)
	check(g.towers.size()==count0+1 and g.phase=="build","No key-repeat action")
	owner.chosen=g.tower_types()[0]
	tap(KEY_ENTER)
	check(g.towers.size()==count0+1 and g.scrap==999-cost,"Never override occupied ground")
	var pointer:=InputEventMouseMotion.new()
	pointer.position=Vector2(500,350)
	send(pointer)
	check(not panel.key_survey.visible and owner.cursor==pointer.position,"Pointer takes over")
	owner.chosen=""
	owner.selected=-1

func _run():
	root.add_child(rigs)
	root.add_child(air)
	live_app=preload("res://main.tscn").instantiate()
	live_app.profile_path=""
	root.add_child(live_app)
	live_app.set_process(false)
	live_app.sound.mute(true)
	live_app.overlay.set_process(false)
	live_app.modal=""
	live_app.tutor.close()
	live_app.prefs.line_stop=1
	board.driver=self
	board.app=self
	live=true
	for site in Runs.Book.IDS.size():
		for angle in 3:
			for zoom in [1.,1.65]:_stop(site,angle,zoom)
	live=false
	live_app.free()
	for item in [rigs,board,curtain,air,tutor]:item.free()
	print("Keyboard survey    ",Runs.Book.IDS.size()," maps × 3 tilts × Fit and Play, ",passes," checks, ",faults," failures")
	quit(int(faults>0))
