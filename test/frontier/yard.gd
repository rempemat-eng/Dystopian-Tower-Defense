extends SceneTree
## Standalone proving ground. Never loads Main, Profile, route or a checkpoint.
const Duty=preload("res://test/frontier/return/duty.gd")
const Books=preload("res://test/frontier/books.gd")
const Audio=preload("res://src/audio.gd")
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

class Stage extends "res://src/line_rigs.gd":
	func _tower(game:Game,t:Dictionary,time:float,dt:float,joining:=false)->void:
		if t.type in Game.TYPES:super._tower(game,t,time,dt,joining)
	func _vehicle(e:Dictionary,time:float,dt:float)->void:
		if e.get("machine","")!="dredger" and e.type in ["bike","buggy","kite","hauler","crawler","scrapper","boss"]:super._vehicle(e,time,dt)
	func _wreck(w:Dictionary,key:int,time:float,joining:bool):
		if not w.get("cart",false):super._wreck(w,key,time,joining)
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

var air=preload("res://test/frontier/works_fx.gd").new()
var game:Game:
	get:return g
var effects:Array:
	get:return slips
var audio:Audio
var muted:=false
var guide:=false
var hud_visible:=true
var grid:=PackedStringArray()
var back:=false
var fittings=preload("res://test/frontier/return/works.gd").new()
var contract:=0
var preset:=2
var tilt:=0
var last_cue:=0.
var rigs:=Stage.new()
var board:=Board.new()
var lens:=preload("res://src/surveyor.gd").new()
var difficulty:=1
var challenge:=false
var extra_time:=false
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
func entries()->Dictionary:return {}
func instructions(_game:Game)->String:return ""
func local_status(_game:Game)->String:return ""
func action(_game:Game)->void:pass
func samples():await shot("Fit.png")

func _initialize():
	var args:=OS.get_cmdline_user_args()
	if not args.is_empty():
		folder=args[0]
		if args.size()==5 and args[1]=="--grid":grid=args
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
	root.add_child(air)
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
		if grid:
			var proof=preload("res://test/frontier/exposure.gd").new(g.map.id,int(grid[2]))
			if not await proof.capture(self,int(grid[4]),int(grid[3])):
				push_error("Incomplete exposure")
				quit(1)
				return
		elif "--back-proof" in OS.get_cmdline_user_args():
			if not await preload("res://test/frontier/return/photos.gd").run(self):
				push_error("Missing contract crew")
				quit(1)
				return
		else:await samples()
		quit()
	else:
		audio=Audio.new()
		root.add_child(audio)
		live=true

func _size():
	if not root.size.x or not root.size.y:return
	rigs.size=preload("res://src/quality.gd").native_size(root.size)
	curtain.scale=Vector2(1280,720)/Vector2(rigs.size)

func _reset():
	fittings.reset()
	g=make_game()
	if back:Duty.commission(g)
	Books.start(g,contract)
	if audio:audio.reset_traffic()
	guide=false
	last_cue=-1.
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
	hud_visible=not hide_ui
	air.queue_redraw()
	board.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	if image.get_size()!=HD or rigs.size!=HD or image.save_png(folder.path_join(filename))!=OK:
		push_error("Missing native field capture")
		quit(1)
	print("CAPTURE ",filename," ",g.wave," ",g.phase," ",g.enemies.size()," cabs")
	hud_visible=true

func _process(delta:float)->bool:
	if live:
		var dt:=minf(delta,.15)
		var moving:=lens.tilt_step(dt)
		if lens.advance(dt) or moving:rigs.set_view(lens.zoom,lens.offset)
		if not hold and not guide and g.phase in ["wave","build"]:tick(dt*pace)
		elif moving or not lens.offset.is_equal_approx(lens.target_offset):tick(0.)
		board.queue_redraw()
		audio.sync_traffic(g.enemies,pace,hold or guide)
		audio.sync_music(g.phase,hold or guide,g.map.id)
	return false

func tick(dt:float):
	var old:=g.phase
	if dt>0.:g.step(dt)
	elapsed+=dt
	if old!=g.phase:
		Books.advance(g)
	show_step(dt)
	if old!=g.phase:
		if g.phase=="build":
			if last_cue<0. or elapsed-last_cue>1.6:say("Wave %02d clear    /    +%d scrap    ·    V takes any loose wrecks"%[g.wave-1,Game.CLEAR_BONUS])
			sound("clear")
		else:
			_cancel()
			sound(g.phase)

func sound(cue:String):
	if audio:audio.play(cue)

func show_step(dt:float):
	air.queue_redraw()
	life-=dt
	for i in range(slips.size()-1,-1,-1):
		slips[i].age+=dt
		if slips[i].age>=slips[i].keep:slips.remove_at(i)
	for ev in g.events:
		if audio:audio.event(ev)
		if ev.kind=="shot":rigs.animate(ev,elapsed)
		if ev.kind in ["shot","impact","leak","salvage","kill","build","upgrade","sell","spill","drop"]:
			ev.age=0.
			ev.keep={"repeater":.14,"comb":.22,"mortar":.42,"winch":.32,"sight":.16,"rack":.32}.get(ev.type,.23) if ev.kind=="shot" else (.38 if ev.kind=="impact" else .75)
			ev.duration=ev.keep
			slips.append(ev)
		if ev.kind=="leak" and ev.get("lost",ev.value):
			last_cue=elapsed
			say("%s took %d water    /    %d left"%[ev.get("unit","Raider"),ev.get("lost",ev.value),g.water])
		if ev.kind=="salvage":say("Salvaged    +%d scrap"%ev.value)
	g.events.clear()
	rigs.sync(g,elapsed)
	rigs.scenery.sync_local(g,elapsed)
	if back:fittings.sync(rigs.world,g,elapsed,preset)
	rigs.survey(g.tower_at(selected),false)
	if chosen in Game.TYPES and cursor.y>52 and cursor.y<620:
		var at:Vector2=g.rules.snap(g.map,Map.ground(cursor))
		rigs.preview(chosen,at,g.legal_site(at,chosen),g.comb_site(at) if chosen=="comb" else {})
	else:rigs.preview("",Vector2.ZERO,false)
	board.queue_redraw()

func say(msg:String):
	note=msg
	life=1.6

func command(event:InputEvent):
	if not live:return
	if event is InputEventMouse:cursor=event.position
	if event is InputEventKey and event.pressed and event.keycode==KEY_TAB:
		if not event.echo:key(KEY_TAB)
		return
	if not guide and lens.handle(event,cursor,cursor.y>52. and cursor.y<620.):return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_RIGHT:key(KEY_ESCAPE)
		if event.button_index==MOUSE_BUTTON_LEFT:
			for b in buttons:
				if b[0].has_point(cursor):
					key(b[1])
					return
			if not hold and not guide and g.phase in ["wave","build"] and cursor.y>52. and cursor.y<620.:click(Map.ground(cursor))
	if event is InputEventKey and event.pressed and not event.echo:key(event.keycode)

func _cancel():
	chosen=""
	selected=-1

func key(code:int):
	if code==KEY_M:
		muted=not muted
		if audio:audio.mute(muted)
		return
	if code==KEY_H or (guide and code==KEY_ESCAPE):
		guide=not guide
		lens.stop()
		return
	if guide:return
	if code==KEY_T:
		tilt=(tilt+1)%3
		lens.tilt(tilt)
		return
	if code==KEY_G:
		preset=(preset+1)%3
		rigs.set_quality(preset)
		curtain.material.set_shader_parameter("detail",preset)
		return
	if code==KEY_X:pace=3-pace
	if code==KEY_ENTER and (g.phase in ["lost","won"] or hold):
		_reset()
		return
	if g.phase in ["won","lost"]:return
	if code==KEY_ESCAPE and (chosen or selected>=0):
		_cancel()
		return
	if code in [KEY_P,KEY_ESCAPE]:
		hold=not hold
		lens.stop()
		return
	if hold:
		if code==KEY_O and g.overtime and g.stand_down():
			hold=false
			sound("won")
		return
	if code in [KEY_D,KEY_C,KEY_N] and g.phase=="build" and g.wave==1:
		if g.ledger.spent or g.ledger.sales:
			say("Pause and restart to change the contract")
			return
		if code==KEY_D:difficulty=(difficulty+1)%3
		elif code==KEY_N:
			back=not back
			contract=0
		elif back:
			say("Press N for a full shift before choosing a contract")
			return
		else:contract=(contract+1)%3
		challenge=contract==1
		extra_time=contract==2
		_reset()
		return
	var keys:=g.tower_types()
	if code>=KEY_1 and code<KEY_1+keys.size():
		_cancel()
		chosen=keys[code-KEY_1]
		sound("select")
	match code:
		KEY_SPACE:
			if g.start_wave():
				_cancel()
				note=""
				sound("start")
		KEY_V:
			var total:=g.clear_yard()
			if not total:say("Take loose wrecks between waves")
		KEY_J:
			if g.repair():
				say("Depot refilled    /    +1 water")
				sound("build")
			else:say("No repair window on a four-wave shift" if back else "Repairs available from wave 7 while short of water")
		KEY_F:action(g)
		KEY_W:
			_cancel()
			if challenge:say("Dry shift    /    No Spillway")
			elif g.phase!="wave":say("Open the Spillway during a wave")
			elif g.charged:chosen="spill"
			else:say("Spillway resets next wave")
		KEY_R:
			var post:=g.tower_at(selected)
			if post and g.sell(selected):
				paint("sell",post)
				_cancel()

		KEY_Q,KEY_E:
			var t:=g.tower_at(selected)
			if t:
				if g.upgrade(selected,int(code==KEY_E) if t.level==1 else t.branch):
					paint("upgrade",t)
				else:say("Check scrap and crew level")
		KEY_TAB:
			var t:=g.tower_at(selected)
			if t:g.set_priority(t.id,Game.PRIORITIES[(Game.PRIORITIES.find(t.priority)+1)%4])

func paint(kind:String,t:Dictionary):
	g.events.append({"kind":kind,"x":t.x,"z":t.z,"value":0})

func click(at:Vector2):
	note=""
	if chosen=="spill":
		if g.use_spill(at):_cancel()
		else:say("Choose a road during a wave while charged")
		return
	if chosen:
		if g.build(at,chosen):
			paint("build",g.towers.back())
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
		if at.distance_to(Vector2(t.x,t.z))<1.21 or at.distance_to(Vector2(t.x,t.z)-Vector2(0.,1.15))<.88:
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
	if g.spill:circle(Vector2(g.spill.x,g.spill.z),g.spill.radius,Jade)
	if not hud_visible:return
	for e in g.enemies:
		var p:=Map.actor(e)-Map.lift(1.28)
		if e.hp<e.max_hp or e.type in ["boss","press"]:
			board.draw_line(p-Vector2(10,0),p+Vector2(10,0),Ink,4)
			board.draw_line(p-Vector2(10,0),p+Vector2(20.*e.hp/e.max_hp-10,0),Paper,1.6)
		if e.get("cover",0.)>0. or e.get("bolt",0.)>0.:
			board.draw_rect(Rect2(p.x-27,p.y-23,55.,18.),Ink)
			label(p.x-23,p.y-9,"FELT" if e.type!="pinch" else "SPRINT",16,Ochre,46)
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
	var selected_post:=g.tower_at(selected)
	var message:String=Duty.LESSONS[g.map.id][g.wave-1] if back else instructions(g)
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
	if g.phase=="build" and not selected_post and not chosen and (not note or life<=0.):
		message=Books.preview(g)
	var grade:String=Books.MODES[difficulty]+"   ·   "+("Back shift" if back else Books.TERMS[contract])
	var cue:=elapsed-last_cue if last_cue>=0. else 2.
	var danger:=Rust if cue<1. or g.water<=5 else Jade
	bar(Rect2(0,0,1280,52))
	bar(Rect2(0,620,1280,100))
	label(18,25,"06    /    "+g.map.title.to_upper(),24,Paper,207)
	label(18,44,grade,16,Ochre,202)
	label(224,25,"W%02d   /   %s"%[g.wave,g.dispatch().name.to_upper()],21,Paper,266)
	label(224,44,"Protect the east tank. At zero water you lose.",16,Jade,271)
	label(511,27,"WATER   %02d"%g.water,23,danger)
	for i in g.starting_water():
		board.draw_rect(Rect2(511+i*5,35,4,6),danger if i<g.water else Color("484646"))
	label(635,33,"SCRAP    %d"%g.scrap,22,Paper)
	button(Rect2(759,9,251,34),KEY_F,"F    "+local_status(g),Jade)
	button(Rect2(1021,9,74,34),KEY_X,"X  ×%d"%pace)
	button(Rect2(1104,9,74,34),KEY_H,"H  Help")
	button(Rect2(1187,9,80,34),KEY_P,"P  Hold")
	if g.phase=="build" and not chosen and not selected_post:
		var initial:bool=g.wave==1 and not g.ledger.spent and not g.ledger.sales
		var road_text:String=Duty.LESSONS[g.map.id][g.wave-1] if back else instructions(g)
		if initial:
			button(Rect2(10,61,127,32),KEY_D,"D   "+Books.MODES[difficulty],Paper)
			if not back:button(Rect2(144,61,135,32),KEY_C,"C   "+Books.TERMS[contract],Ochre)
			button(Rect2(1040,61,226,32),KEY_N,"N    Full shift" if back else "N    Back shift   /   4 waves",Jade)
			if challenge:road_text="Dry shift. No Spillway for all ten waves. Keep the last water in the east tank."
			elif extra_time:road_text="Overtime. Hold out as long as you can. Pause between waves to stand down."
		elif g.yard_ready():button(Rect2(10,61,240,32),KEY_V,"V   Take loose scrap",Ochre)
		if g.wave>=Game.REPAIR_WAVE and g.repairs<g.repair_limit():
			button(Rect2(1050,61,218,32),KEY_J,"J   +1 water    −%d"%g.repair_cost(),Jade)
		var span:=minf(735.,Face.get_string_size(road_text,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+24.)
		bar(Rect2(289,61,span,32))
		label(301,84,road_text,18,Paper,span-20)
	if cue<.82:
		var p:=Map.screen(g.map.DEPOT).clamp(Vector2(62,128),Vector2(1218,589))
		label(p.x-54,p.y-22,"WATER TAKEN",19,Rust)
	if g.phase in ["lost","won"]:message=note if not g.water else "Public draw secured."
	label(16,645,message,19,Paper,912)
	label(935,645,"Right click   Clear      Arrows   Pan      Wheel   Zoom",16,Jade,326)
	if selected_post:
		var paths:=g.tower_paths(selected_post.type)
		if selected_post.level<3:
			for i in 2:
				if selected_post.level>1 and selected_post.branch!=i:continue
				var row:Dictionary=paths[i]
				var cap:bool=selected_post.level==2
				var name_:String=row.cap_name if cap else row.name
				var desc:String=row.cap_description if cap else row.description
				var x:=16+385*i if not cap else 16
				var w:=378 if not cap else 763
				button(Rect2(x,651,w,57),KEY_Q if i==0 else KEY_E,"",Ochre)
				label(x+11,675,"%s    %s    −%d"%["Q" if i==0 else "E",name_,selected_post.upgrade_cost],20,Ochre,w-22)
				label(x+11,698,desc,17,Paper,w-20)
		else:label(20,683,paths[selected_post.branch].cap_name.to_upper()+"    /    "+paths[selected_post.branch].cap_description,21,Ochre,745)
		button(Rect2(788,651,140,57),KEY_R,"R   Sell +%d"%selected_post.refund,Rust)
	else:
		var keys:=g.tower_types()
		var width:=918./keys.size()
		for i in keys.size():
			var spec:=g.tower_spec(keys[i])
			var x:=16+i*width
			var ink:=Ochre if keys[i]==chosen else Paper
			button(Rect2(x,651,width-7,57),KEY_1+i,"",ink,keys[i]==chosen)
			label(x+10,674,"%02d    /    %d scrap"%[i+1,spec.cost],16,Ochre if spec.cost<=g.scrap else Rust,width-27.)
			label(x+10,698,spec.name.to_upper(),22,ink,width-27.)
	button(Rect2(937,651,148,57),KEY_W,"W   Spill  −%d"%g.spill_cost() if g.charged else ("Dry shift" if challenge else "Spill used"),Jade if g.charged else Paper)
	button(Rect2(1094,651,171,57),KEY_SPACE,"Space   Send" if g.phase=="build" else "%d to stop"%g.remaining,Ochre)
	if guide or hold or g.phase in ["won","lost"]:panel()

func bar(at:Rect2):
	board.draw_rect(at,Ink)
	board.draw_rect(at,Color("58615b"),1.)
	for x in [at.position.x+5,at.end.x-5]:
		board.draw_rect(Rect2(x,at.position.y+4,2,2),Color("87867a"))

func panel():
	buttons.clear()
	board.draw_rect(Rect2(0,0,1280,720),Color("0d121597"))
	if guide:
		bar(Rect2(143,73,992,570))
		label(177,124,g.map.title.to_upper()+"     /     LOCAL ORDERS",35,Paper)
		button(Rect2(985,94,118,40),KEY_H,"H   Close",Ochre)
		label(178,158,("Hold four waves." if back else "Hold ten waves.")+" Each arrival costs water. Click loose wrecks for scrap. Select a post to refit it.",21,Jade,913)
		var y:=206
		var pages:=entries()
		if back:
			pages.erase("Day porter")
			pages.erase("Night porter")
			pages.merge(Duty.CARDS[g.map.id])
		for name_ in pages:
			label(178,y,name_,20,Ochre,160)
			label(355,y,pages[name_],19,Paper,743)
			y+=36
		label(178,520,"Stars     /     Hold the tank     ·     Keep %d water     ·     %s"%[g.map.star_water,g.map.objective.to_lower()],20,Jade)
		var spill_hint:="Dry shift    No Spillway" if challenge else "W    Spill on a road once per wave"
		var repairs:="" if back else "       J    Buy water from wave 7"
		label(178,559,spill_hint+"       V    Collect between waves"+repairs+"       Tab    Change target",19,Paper,919)
		label(178,601,"G    Graphics      T    Tilt      M    Audio      P    Pause      X    Speed      F    Local equipment      Esc    Cancel",19,Paper,919)
		return
	bar(Rect2(313,191,654,337))
	var title:="PAUSED" if hold else ("PUBLIC DRAW HELD" if g.water else "DEPOT DRY")
	if g.overtime and g.phase=="won":title="STOOD DOWN"
	label(351,252,title,39,Paper)
	label(353,287,"%s    /    %s    /    Wave %02d    /    %d water"%[g.map.title,Books.MODES[difficulty],g.wave,g.water],22,Jade)
	if hold:
		button(Rect2(353,318,170,44),KEY_G,"G  "+["Low","Medium","High"][preset],Ochre)
		button(Rect2(533,318,191,44),KEY_T,"T  "+["Standard","Overhead","Low"][tilt])
		button(Rect2(734,318,188,44),KEY_M,"M  Audio off" if muted else "M  Audio on")
		if g.overtime and g.wave>1 and g.phase=="build":
			button(Rect2(353,375,260,43),KEY_O,"O   Stand down",Rust)
		button(Rect2(353,445,280,46),KEY_P,"P   Resume",Jade)
	else:
		var result:=g.run_summary()
		var outcome:="%d of 3 stars   /   %s"%[result.stars,g.map.objective.to_lower()]
		if g.challenge:outcome="Dry shift   /   No Spillway"
		if g.overtime:outcome="Overtime   /   %d waves held"%(g.wave-1)
		if not g.water:outcome="%s took the last water"%g.last_leak
		label(353,334,outcome,23,Ochre,570)
		label(353,373,"Salvaged    +%d scrap    /    %d saved    /    %d lost"%[g.ledger.salvage,result.saved,result.lost],21,Paper)
		label(353,405,"Hits and marks    +%d      ·      Clear bonuses    +%d"%[g.ledger.bounty+g.ledger.tags,g.ledger.waves],20,Paper)
		button(Rect2(353,445,280,46),KEY_H,"H   Local orders",Jade)
	button(Rect2(646,445,276,46),KEY_ENTER,"Enter   Restart shift",Ochre)
