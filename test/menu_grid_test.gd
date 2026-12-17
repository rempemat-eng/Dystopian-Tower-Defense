extends SceneTree
## Exercise the real canvas, labels, pointer rectangles and keyboard handler.
## Project the centered survey through the real full-height window. A pixel
## of tolerance refers to the physical output, not to one canvas unit.
const HUD=preload("res://src/hud.gd")
const Stage=preload("res://src/regional/line/linked.gd")
const Book=preload("res://src/regional/line/book.gd")
const Cards=preload("res://src/regional/line/field_cards.gd")
const Issue=preload("res://src/regional/line/commission.gd")
const Frame=preload("res://src/window_frame.gd")
const VIEW:=Rect2(0,0,1280,720)
const WINDOWS:=[Vector2i(1280,720),Vector2i(1920,1080),Vector2i(1920,1200),Vector2i(3456,2168)]
var errors:=0
var checks:=0
var runs:=0
var active:=""
var labels:=[]
var app
var ui
var classic:=preload("res://src/catalog.gd").new()
var cards:=Cards.new()
var route:=preload("res://src/regional/line/desk.gd").new()
var order:=preload("res://src/regional/line/roster_panel.gd").new()
var train:=preload("res://src/regional/line/training_desk.gd").new()
var book:=Book.new(false)
var ratio:=1.
var viewport:=Transform2D.IDENTITY

func _initialize():call_deferred("exercise")

func check(ok:bool,reason:String):
	checks+=1
	if not ok:
		if errors<40:push_error(active+" "+reason)
		errors+=1

func probe(face:Font,at:Vector2,s:String,align:int,width:float,px:int,zone:Transform2D):
	if s.strip_edges().is_empty():return
	var span:=face.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	var corner:=at-Vector2(0,face.get_ascent(px))
	if width>0:
		check((span-width)*ratio*zone.get_scale().x<=1., "clipped '%s' (%.1f / %.1f)"%[s,span,width])
		if align==HORIZONTAL_ALIGNMENT_CENTER:corner.x+=(width-span)*.5
		if align==HORIZONTAL_ALIGNMENT_RIGHT:corner.x+=width-span
	# Use actual cap height for stencil capitals. Font ascent includes
	# space for accents. X bounds use the complete run advance.
	var ink:=zone*Rect2(Vector2(corner.x,at.y-px*.72),Vector2(span,px*.72))
	check(Frame.bounds().grow(.3).encloses(ink),"text outside canvas '%s' %s"%[s,ink])
	labels.append([s,ink])

func keys(panel,main:bool,reverse:bool):
	var controls:Dictionary=panel.controls
	if panel.menu_cursor:panel.menu_cursor.clear()
	var k:=InputEventKey.new()
	k.keycode=KEY_TAB
	k.pressed=true
	k.shift_pressed=reverse
	var seen:={}
	var previous:=Vector2.INF if reverse else -Vector2.INF
	for i in controls.size():
		check(panel.navigate(k,main),"unhandled Tab")
		var id:String=panel.menu_cursor.current
		check(id in controls and not id in seen,"focus missed or repeated "+id)
		if not id in controls:return
		var at:Vector2=controls[id].position
		var follows:=at.x>previous.x if is_equal_approx(at.y,previous.y) else at.y>previous.y
		check(follows!=reverse,"focus went out of order at "+id)
		previous=at
		seen[id]=true
	if panel.menu_cursor:panel.menu_cursor.clear()

func column(c:Dictionary,ids:Array):
	var first:Rect2
	for key in ids:
		if key not in c:continue
		var r:Rect2=viewport*c[key]
		if not first.has_area():first=r
		check(absf(first.position.x-r.position.x)<=1. and absf(first.end.x-r.end.x)<=1.,"misaligned "+key)

func row(c:Dictionary,ids:Array):
	var first:Rect2
	for key in ids:
		if key not in c:continue
		var r:Rect2=viewport*c[key]
		if not first.has_area():first=r
		check(absf(r.position.y-first.position.y)<=1. and absf(r.size.x-first.size.x)<=1. and absf(r.size.y-first.size.y)<=1.,"unequal row "+key)

func inspect(panel,name_:String,bounds:=VIEW,back:=""):
	runs+=1
	active=active.get_slice("/",0)+"/"+name_
	labels.clear()
	panel.text_probe=probe
	panel.queue_redraw()
	await process_frame
	await process_frame
	panel.text_probe=Callable()
	var c:Dictionary=panel.controls
	check(not c.is_empty() and not labels.is_empty(),"blank")
	var physical:Rect2=viewport*bounds
	var visited:=[]
	for id in c:
		var r:Rect2=viewport*c[id]
		check(physical.grow(.1).encloses(r) and r.has_area(),"outside panel "+id+" "+str(r))
		for prior in visited:
			check(not r.grow(-.01).intersects(viewport*c[prior]),"overlap "+prior+" + "+id)
		visited.append(id)
		for t in labels:
			var text:Rect2=viewport*t[1]
			if not text.grow(-1).intersects(r):continue
			if not r.has_point(text.get_center()):
				check(false,"text '%s' crosses %s"%[t[0],id])
			else:
				check(text.position.x>=r.position.x-1. and text.end.x<=r.end.x+1.,"text '%s' leaves %s"%[t[0],id])
	if back:
		check(back in c,"missing footer "+back)
		if back in c:
			for id in c:
				if id!=back:check(c[id].end.y<=c[back].position.y,"extra footer action "+id)
	match name_:
		"Title":
			column(c,["continue","resume_line","begin_line","regional","play","training","help","settings","quit"])
			row(c,["sound","credits"])
		"Settings","In game settings":
			column(c,["fullscreen","colorblind","text_size0","story_captions0","shake","sound","shadows","auto_graphics","fade_hud","graphics0","tilt0","tag_mode0"])
			column(c,["music_down","effects_down","scale_down"])
			column(c,["music_up","effects_up","scale_up"])
			column(c,["music","effects"])
			row(c,["benchmark","uncapped"])
			for s in ["tilt","graphics","tag_mode","text_size","story_captions"]:row(c,[s+"0",s+"1",s+"2"])
		"Leave":column(c,["resume","leave_now"])
		"won","lost":
			row(c,["next_stop" if name_=="won" else "retry_wave","route"])
			check(c.restart.position.y>=c.route.end.y+16*panel.menu_zoom(),"restart too close to primary")
		"Pause":
			column(c,["resume","retry_wave","help","settings","restart"])
			if c.has("menu"):
				row(c,["route","menu"])
				check(absf(c.route.position.x-c.resume.position.x)*ratio<=1. and absf(c.menu.end.x-c.resume.end.x)*ratio<=1.,"exit column edges")
			else:column(c,["resume","route"])
		"Ultra":
			check(route.ultra and c.has("send"),"Ultra panel is unavailable")
			row(c,["send","roster"])
			row(c,["set0","set1","set2","set3"])
			var ids:=c.keys().filter(func(k):return k.begins_with("stop"))
			check(ids.size()==4,"four contracts per Ultra leaf")
			column(c,ids)
		"Route","Challenge","Infinite":
			row(c,["roster","training","archive","classic"])
			for key in route.CONTRACTS:check(key in c,"missing contract "+key)
			row(c,route.CONTRACTS)
			for label in labels:
				check(label[0].capitalize() not in Book.MODES,"legacy difficulty in route")
		"Basics","Classic fleet","Classic crews","Equipment":
			row(c,["tab0","tab1","tab2","tab3"])
			var per_row:=3 if classic.page==2 else 2
			for i in per_row:
				var ids:=[]
				for j in range(i,classic.pages[classic.page].size(),per_row):ids.append(classic.pages[classic.page][j])
				column(c,ids)
		"Guide":
			row(c,["prev","next"])
			row(c,["section0","section1","section2"])
			column(c,c.keys().filter(func(k):return k.begins_with("card")))
		"Training":
			row(c,["crews","spells","practice"])
			column(c,c.keys().filter(func(k):return k.begins_with("crew/")))
			row(c,["node/0","node/1","node/2"])
			row(c,["node/3","node/4"])
			check(c.has("node/4") and not c.has("node/5"),"Three ranks plus two capstones")
			check(absf((viewport*c["node/0"]).position.x-(viewport*c["node/3"]).position.x)<=1.,"Rank and capstone left edges")
			check(absf((viewport*c["node/2"]).end.x-(viewport*c["node/4"]).end.x)<=1.,"Rank and capstone right edges")
		"Spells":
			row(c,["crews","spells","practice"])
			for i in 3:
				column(c,["spell/"+str(i),"spell/"+str(i+3),"spell/"+str(i+6)])
				row(c,["spell/"+str(3*i),"spell/"+str(3*i+1),"spell/"+str(3*i+2)])
		"Loadout":
			for i in 4:
				var ids:=[]
				for j in range(i,order.jobs.size(),4):ids.append(order.jobs[j])
				column(c,ids)
		"Refit":row(c,["upgrade","alternate"])
		"Clear":row(c,app.game.tower_types())
	keys(panel,panel==ui,false)
	keys(panel,panel==ui,true)

func modal(code:String,caption:String,panel:Rect2,back:=""):
	app.modal=code
	var z:float=ui.menu_zoom()
	await inspect(ui,caption,Transform2D(0.,Vector2.ONE*z,0.,VIEW.get_center()*(1.-z))*panel,back)

func test_size(window:Vector2i,scale:int):
	active="%s @ %d%%"%[window,scale]
	ratio=minf(window.x/1280.,window.y/720.)
	viewport=root.get_final_transform()
	var used:=viewport*Frame.bounds()
	check(used.position.length()<.1 and used.end.distance_to(Vector2(window))<.1,"screen edges")
	check(app.rigs.size==window and app.title_scene.view.size==window,"native targets")
	var stage:Rect2=viewport*app.layer.transform*app.layer.get_rect()
	check(stage.position.length()<.1 and stage.end.distance_to(Vector2(window))<.1,"world covers the window")
	app.prefs.scale=scale
	app.modal="menu"
	app.return_to="menu"
	app.selected=-1
	app.game.phase="build"
	app.game.water=20
	await inspect(ui,"Title",Rect2(0,0,374,720))
	classic.show()
	for i in 4:
		classic.turn(i)
		await inspect(classic,["Basics","Classic fleet","Classic crews","Equipment"][i],Rect2(80,24,1120,672),"back")
	classic.hide()
	await modal("settings","Settings",Rect2(208,8,864,704),"resume")
	app.return_to="pause"
	await modal("settings","In game settings",Rect2(208,8,864,704),"resume")
	await modal("pause","Pause",Rect2(280,112,720,496))
	await modal("leave","Leave",Rect2(272,176,736,368))
	app.modal=""
	app.wave_clear=1.12
	await inspect(ui,"Clear",Frame.bounds())
	app.wave_clear=0.
	check(absf((viewport*ui.controls.pause).position.y-6*ratio*ui.ui_zoom())<1.,"top strip flush")
	app.selected=app.game.towers.front().id
	await inspect(ui,"Refit",Frame.bounds())
	for control in ["priority","sell","upgrade","alternate"]:
		check(absf(window.y-(viewport*ui.controls[control]).end.y-8*ratio*ui.ui_zoom())<=1.,"bottom margin "+control)
	app.selected=-1
	for state in ["lost","won"]:
		app.game.phase=state
		app.game.water=0 if state=="lost" else 15
		await modal(state,state,Rect2(200,56,880,608))
	route.show_map()
	await inspect(route,"Route",VIEW,"title")
	for i in range(8,book.IDS.size()):
		route.selected_stop(i)
		await inspect(route,"Route",VIEW,"title")
	route.selected_stop(6)
	for id in ["challenge","infinite"]:
		route._open(id)
		await inspect(route,id.capitalize(),VIEW,"title")
	route.show_map()
	route._open("ultra")
	for i in book.IDS.size():
		route.selected_stop(i)
		await inspect(route,"Ultra",VIEW,"title")
	route.hide()
	cards.show_cards(Cards.CARDS.keys()+Cards.SPELLS.keys(),true)
	await inspect(cards,"Guide",VIEW,"close")
	cards._act("section2")
	await inspect(cards,"Guide",VIEW,"close")
	cards.show_cards(["t:repeater","t:mortar"],false)
	await inspect(cards,"Crew",VIEW,"close")
	cards.hide()
	train.open(book)
	await inspect(train,"Training",VIEW,"back")
	train._choose("spells")
	await inspect(train,"Spells",VIEW,"back")
	train.hide()
	order.open(book,6)
	await inspect(order,"Loadout",VIEW,"cancel")
	order.hide()

# Both paths run all five purchases in a real Regional Line duty. Classic
# level 1–3 controls above retain their own independent regressions.
func field_dock(window:Vector2i):
	var original=app.game
	var g=HUD.Game.new(0,0)
	check(Issue.issue(g,Book.new(false),0),"campaign loadout")
	HUD.Shifts.apply(g,0,0)
	g.scrap=3000
	app.game=g
	app.modal=""
	for branch in 2:
		if branch:g._place(g.map.sites[1],"repeater")
		var t:Dictionary=g.towers.back()
		app.selected=t.id
		for stage in range(1,7):
			await inspect(ui,"Refit",Frame.bounds())
			var fork:=stage==3
			check(t.get("stage",0)==stage and t.branch==(branch if stage>=4 else -1),"wrong upgrade stage")
			check(ui.controls.has("alternate")==fork and ui.controls.has("upgrade")== (stage!=6),"wrong upgrade controls")
			if stage==6:break
			var key:="alternate" if fork and branch else "upgrade"
			var point:Vector2=ui.controls[key].get_center()
			check(absf(window.y-(viewport*ui.controls[key]).end.y-8*ratio*ui.ui_zoom())<=1.,"field refit margin")
			var due:int=g.scrap-t.upgrade_cost
			var e:=InputEventKey.new()
			e.pressed=true
			e.keycode=KEY_U if fork else KEY_Q
			app._input(e)
			check(t.get("stage",0)==stage,"inactive shortcut spent scrap")
			e.keycode=(KEY_E if branch else KEY_Q) if fork else KEY_U
			app._input(e)
			app.click(point)
			check(g.scrap==due and t.get("stage",0)==stage+1,"keyboard or stale pointer charged wrong amount")
	app.game=original
	app.duration=0.
	app.selected=-1

func exercise():
	app=preload("res://main.tscn").instantiate()
	app.profile_path=""
	root.add_child(app)
	app.set_process(false)
	app.sound.mute(true)
	ui=app.overlay
	app.add_child(classic)
	for group in classic.pages:
		for key in group:app.profile.discover(key)
	# Populate a separate guide once the discovery register is complete.
	classic.free()
	classic=preload("res://src/catalog.gd").new()
	app.add_child(classic)
	classic.hide()
	ui.set_process(false)
	app.prefs.line_stop=1
	app.quality.configure(2,false)
	app.profile.set_lesson_complete(0)
	app.lesson=""
	var g=app.game
	g.scrap=600
	check(g.build(g.map.sites[1],"repeater"),"crew placement")
	for i in book.IDS.size():book.results[book.IDS[i]]={"Standard":Vector2i(2,14)}
	route.stamps=book
	route.stop=6
	for panel in [cards,route,train,order]:
		root.add_child(panel)
		panel.hide()
	for window in WINDOWS:
		root.size=window
		await process_frame
		for scale in [80,100,150]:
			for text_step in 3:
				app.prefs.text_size=text_step
				app.prefs.colorblind=text_step>0
				HUD.Legible.configure(app.prefs)
				await test_size(window,scale)
				await field_dock(window)
				print(active," / type size ",text_step," checked")
	print("%d layouts"%runs)
	print("Ledger grid: %d checks, %d failed"%[checks,errors])
	quit(int(errors>0))
