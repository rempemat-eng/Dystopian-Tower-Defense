extends SceneTree
## Standalone proving ground. Never loads Main, Profile, route or a checkpoint.
const Game=preload("res://src/game.gd")
const Map=preload("res://src/map.gd")
const Face=preload("res://art/fonts/barlow-condensed.ttf")
const Grade=preload("res://src/ink.gdshader")
const Ink:=Color("141e20")
const Paper:=Color("d7d0b7")
const Ochre:=Color("e4ac58")
const Jade:=Color("85c4b5")
const Rust:=Color("f18c69")
const HD:=Vector2i(1920,1080)

class Stage extends "res://src/rigs.gd":
	func _tower(game:Game,t:Dictionary,time:float,dt:float,joining:=false)->void:
		if t.type in Game.TYPES:super._tower(game,t,time,dt,joining)
	func _vehicle(e:Dictionary,time:float,dt:float)->void:
		if e.type in ["bike","buggy","kite","hauler","crawler","scrapper","boss"]:super._vehicle(e,time,dt)
	func stage_local(game:Game):
		# The production instrument knows only surveyed campaign depots.
		# Keep a detached meter for its animation API. Each trial draws
		# the actual local store in its own scenery.
		receiving=Receiving.new(Map.new(),game.reserve_id)
		receiving.site=game.map.id
		receiving.visible=false
		world.add_child(receiving)

class Board extends Node2D:
	var driver
	func _draw():driver.draw_hud()
	func _unhandled_input(event):driver.command(event)

var rigs:=Stage.new()
var board:=Board.new()
var lens:=preload("res://src/surveyor.gd").new()
var g:Game
var elapsed:=0.
var live:=false
var hold:=false
var pace:=1
var folder:=""
var cursor:=Vector2(-40,-40)
var chosen:=""
var selected:=-1
var curtain:=Sprite2D.new()
var slips:Array=[]
var note:=""
var life:=0.
var buttons:Array=[]

func make_game()->Game:return Game.new()
func instructions(_game:Game)->String:return ""
func local_status(_game:Game)->String:return ""
func action(_game:Game)->void:pass
func samples():await shot("Fit.png")

func _initialize():
	var args:=OS.get_cmdline_user_args()
	if not args.is_empty():
		folder=args[0]
		root.unfocusable=true
	call_deferred("_boot")

func _boot():
	root.title="Dustline   /   Inland trials"
	if folder:root.size=HD
	root.add_child(rigs)
	curtain.texture=rigs.get_texture()
	curtain.centered=false
	curtain.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	var varnish:=ShaderMaterial.new()
	varnish.shader=Grade
	varnish.set_shader_parameter("detail",2)
	curtain.material=varnish
	root.add_child(curtain)
	board.driver=self
	root.add_child(board)
	root.size_changed.connect(_size)
	_size()
	rigs.set_quality(2)
	rigs.sun.shadow_enabled=true
	_reset()
	if folder:
		if DirAccess.make_dir_recursive_absolute(folder)!=OK:quit(1);return
		await process_frame
		await samples()
		quit()
	else:live=true

func _size():
	if not root.size.x or not root.size.y:return
	rigs.size=preload("res://src/quality.gd").native_size(root.size)
	curtain.scale=Vector2(1280,720)/Vector2(rigs.size)

func _reset():
	g=make_game()
	if not rigs.receiving:rigs.stage_local(g)
	elapsed=0.
	pace=1
	hold=false
	selected=-1
	chosen=""
	note=""
	slips.clear()
	lens.reset()
	goto(Vector2.ZERO,1.)
	tick(0.)

func goto(site:Vector2,zoom:float):
	lens.goto(site,zoom)
	for i in 14:lens.advance(.15)
	rigs.set_view(lens.zoom,lens.offset)

func shot(filename:String,hide_ui:=false):
	board.visible=not hide_ui
	board.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	if image.get_size()!=HD or rigs.size!=HD or image.save_png(folder.path_join(filename))!=OK:
		push_error("Missing native field capture")
		quit(1)
	print("CAPTURE ",filename," ",g.wave," ",g.phase," ",g.enemies.size()," cabs")
	board.show()

func _process(delta:float)->bool:
	if live:
		var dt:=minf(delta,.15)
		if lens.advance(dt):rigs.set_view(lens.zoom,lens.offset)
		tick(0. if hold else dt*pace)
	return false

func tick(dt:float):
	elapsed+=dt
	life-=dt
	for i in range(slips.size()-1,-1,-1):
		slips[i].age+=dt
		if slips[i].age>=slips[i].keep:slips.remove_at(i)
	if dt>0.:g.step(dt)
	for ev in g.events:
		if ev.kind=="shot":rigs.animate(ev,elapsed)
		if ev.kind in ["shot","impact","leak","salvage","kill"]:
			ev.age=0.
			ev.keep=(.42 if ev.get("extra")=="lob" else .14) if ev.kind=="shot" else .48
			slips.append(ev)
		if ev.kind=="leak":say("Raided    −%d water"%ev.value)
	g.events.clear()
	rigs.sync(g,elapsed)
	rigs.scenery.sync_local(g,elapsed)
	rigs.survey(g.tower_at(selected),false)
	board.queue_redraw()

func say(msg:String):
	note=msg
	life=1.6

func command(event:InputEvent):
	if not live:return
	if event is InputEventMouse:cursor=event.position
	if lens.handle(event,cursor,cursor.y>52. and cursor.y<620.):return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_RIGHT:_cancel()
		if event.button_index==MOUSE_BUTTON_LEFT:
			for b in buttons:
				if b[0].has_point(cursor):
					key(b[1])
					return
			if not hold and cursor.y>52. and cursor.y<621.:click(Map.ground(cursor))
	if event is InputEventKey and event.pressed and not event.echo:key(event.keycode)

func _cancel():
	chosen=""
	selected=-1

func key(code:int):
	if code==KEY_ESCAPE:_cancel()
	if code==KEY_P:hold=not hold
	if code==KEY_X:pace=3-pace
	if code==KEY_ENTER and g.phase in ["won","lost"]:_reset()
	if hold or g.phase in ["won","lost"]:return
	var keys:=g.tower_types()
	if code>=KEY_1 and code<KEY_1+keys.size():
		_cancel()
		chosen=keys[code-KEY_1]
	match code:
		KEY_SPACE:
			if g.start_wave():_cancel()
		KEY_F:action(g)
		KEY_W:
			_cancel()
			if g.charged:chosen="spill"
			else:say("Spillway resets next wave")
		KEY_R:
			if selected>=0 and g.sell(selected):_cancel()
		KEY_Q,KEY_E:
			var t:=g.tower_at(selected)
			if t and not g.upgrade(selected,int(code==KEY_E) if t.level==1 else t.branch):say("Check scrap and crew level")
		KEY_TAB:
			var t:=g.tower_at(selected)
			if t:g.set_priority(t.id,Game.PRIORITIES[(Game.PRIORITIES.find(t.priority)+1)%4])

func click(at:Vector2):
	note=""
	if chosen=="spill":
		if g.use_spill(at):_cancel()
		else:say("Choose a road during a wave while charged")
		return
	if chosen:
		if g.build(at,chosen):
			selected=g.towers.back().id
			chosen=""
		else:
			var message:=g.site_reason(at,chosen)
			say(message if message else "More scrap needed")
		return
	for w in g.wrecks:
		if at.distance_to(Vector2(w.x,w.z))<.91:
			if not g.collect(w.id):say("Load already claimed")
			return
	selected=-1
	for t in g.towers:
		if at.distance_to(Vector2(t.x,t.z))<1.21:
			selected=t.id
			break

func label(x:float,y:float,s:String,n:int,c:Color,width:float=-1):
	if width>0:
		while n>13 and Face.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x>width:n-=1
	board.draw_string(Face,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,width,n,c)

func button(at:Rect2,keycode:int,s:String,c:Color=Paper,active:=false):
	buttons.append([at,keycode])
	board.draw_rect(at,Color("3d4745") if at.has_point(cursor) or active else Color("243033"))
	board.draw_line(at.position,at.position+Vector2(0,at.size.y),c,2.)
	label(at.position.x+9,at.position.y+at.size.y*.69,s,21,c,at.size.x-14.)

func circle(pos:Vector2,r:float,ink:Color):
	var step:=TAU/80
	for i in range(0,80,2):
		board.draw_line(Map.screen(pos+Vector2.from_angle(i*step)*r),Map.screen(pos+Vector2.from_angle((i+1)*step)*r),ink,1.4,true)

func draw_hud():
	if not g:return
	buttons.clear()
	for s in slips:
		var p:=Map.screen(Vector2(s.x,s.z))
		var t:float=s.age/s.keep
		if s.kind=="shot":
			var q:=Map.screen(Vector2(s.tx,s.tz))-Map.lift(.55)
			p-=Map.lift(1.12)
			if s.get("extra")=="lob":
				board.draw_circle(p.lerp(q,t)-Vector2(0,126.*t*(1.-t)),2.4,Paper)
			else:board.draw_line(p.lerp(q,t),q,Color(Ochre,1.-t),1.2,true)
		elif s.kind=="impact" or s.kind=="kill":
			for k in 8:
				var d:=Vector2.from_angle(k*2.41)
				board.draw_line(p+d*t*19,p+d*t*24,Color(Ochre,1.-t),2,true)
	for e in g.enemies:
		var p:=Map.actor(e)-Map.lift(1.28)
		if e.hp<e.max_hp:
			board.draw_line(p-Vector2(10,0),p+Vector2(10,0),Ink,4)
			board.draw_line(p-Vector2(10,0),p+Vector2(20.*e.hp/e.max_hp-10,0),Paper,1.6)
		if e.get("service_left",0.)>0.:
			board.draw_rect(Rect2(p.x-34,p.y-23,72.,18.),Ink)
			label(p.x-30,p.y-9,"PATCH  %.1f"%e.service_left,16,Ochre)
		if e.get("called",0.)>0.:
			# A short stroke beside the cab marks a shared sighting.
			var tag:=p+Vector2(14,0)
			board.draw_line(tag,tag+Vector2(4,-7),Ink,4.)
			board.draw_line(tag,tag+Vector2(4,-7),Jade,2.)
	for w in g.wrecks:
		var p:=Map.actor(w)+Vector2(-10,18)
		board.draw_rect(Rect2(p-Vector2(4,16),Vector2(37,20)),Ink)
		label(p.x,p.y,"+%d"%w.value,17,Ochre)
	if g.spill:circle(Vector2(g.spill.x,g.spill.z),g.spill.radius,Jade)
	var selected_post:=g.tower_at(selected)
	var message:=instructions(g)
	if chosen and chosen!="spill":
		var pos:=Map.ground(cursor)
		var err:=g.site_reason(pos,chosen)
		var spec:=g.tower_spec(chosen)
		if cursor.y>52 and cursor.y<620:
			var at:Vector2=g.rules.snap(g.map,pos)
			circle(at,spec.range,Rust if err else Paper)
			circle(at,.92,Rust if err else Jade)
		message=err if err and cursor.y<620 else spec.description
	if chosen=="spill":message="Choose a road to stop traffic. Spending the last water is blocked."
	if selected_post:
		circle(Vector2(selected_post.x,selected_post.z),selected_post.range,Paper)
		message="%s  /  %s  /  Tab changes target     ·     %s"%[g.tower_spec(selected_post.type).name,selected_post.priority,g.tower_spec(selected_post.type).description]
	if note and life>0.:message=note
	board.draw_rect(Rect2(0,0,1280,52),Ink)
	board.draw_rect(Rect2(0,620,1280,100),Ink)
	label(18,33,"06   /   "+g.map.title.to_upper(),25,Paper,215)
	label(247,32,"%d  /  %d     %s"%[mini(g.wave,g.waves.size()),g.waves.size(),g.dispatch().name if g.wave<=g.waves.size() else "Closed"],22,Ochre,285)
	label(546,32,"WATER  %d"%g.water,22,Jade)
	label(662,32,"SCRAP  %d"%g.scrap,22,Paper)
	button(Rect2(786,9,283,34),KEY_F,"F    "+local_status(g),Jade)
	button(Rect2(1080,9,83,34),KEY_X,"X   ×%d"%pace)
	button(Rect2(1173,9,95,34),KEY_P,"P   Play" if hold else "P   Pause")
	label(16,645,message,19,Paper,935)
	label(959,645,"Right click  ·  clear     Arrows  ·  pan    Wheel  ·  zoom",16,Jade,308)
	if selected_post:
		var paths:=g.tower_paths(selected_post.type)
		if selected_post.level<3:
			for i in 2:
				if selected_post.level>1 and selected_post.branch!=i:continue
				var row:Dictionary=paths[i]
				var cap:bool=selected_post.level==2
				var name_:String=row.cap_name if cap else row.name
				var desc:String=row.cap_description if cap else row.description
				button(Rect2(16+393*i,655,382,45),KEY_Q if i==0 else KEY_E,"%s   %s  %d    /   %s"%["Q" if i==0 else "E",name_,selected_post.upgrade_cost,desc],Ochre)
		else:label(20,683,paths[selected_post.branch].cap_name.to_upper()+"    /    "+paths[selected_post.branch].cap_description,21,Ochre,765)
		button(Rect2(802,655,147,45),KEY_R,"R   Sell +%d"%selected_post.refund,Rust)
	else:
		var keys:=g.tower_types()
		var width:=927./keys.size()
		for i in keys.size():
			var spec:=g.tower_spec(keys[i])
			button(Rect2(16+i*width,655,width-7,45),KEY_1+i,"%d   %s  %d"%[i+1,spec.name,spec.cost],Ochre if keys[i]==chosen else Paper,keys[i]==chosen)
	button(Rect2(950,655,140,45),KEY_W,"W   Spill  −%d"%g.spill_cost() if g.charged else "Spill used",Jade if g.charged else Paper)
	button(Rect2(1099,655,166,45),KEY_SPACE,"Space   Send" if g.phase=="build" else "%d to stop"%g.remaining,Ochre)
	if hold or g.phase in ["won","lost"]:
		board.draw_rect(Rect2(386,284,508,99),Ink)
		label(416,323,"PAUSED" if hold else ("PUBLIC DRAW HELD" if g.water else "CISTERN DRY"),32,Paper)
		label(416,357,"P    Resume" if hold else "Enter    Another shift",21,Ochre)
