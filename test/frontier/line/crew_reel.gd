extends SceneTree
## Live exercise with the campaign shift, active field kit, moving freight,
## real five purchases and the ordinary renderer, effects queue and mixer.
## Only the budget, roster, dispatch and close inspection camera are staged.
const Game=preload("res://src/game.gd")
const Shift=preload("res://src/regional/line/linked.gd")
const Book=preload("res://src/regional/line/book.gd")
const Portable=preload("res://src/regional/line/portable.gd")
const Plan=preload("res://src/map.gd")
const Names=preload("res://src/regional/line/trade.gd").NAMES
const HEAD=preload("res://art/fonts/barlow-900.ttf")
const BODY=preload("res://art/fonts/barlow-500.ttf")
const TARGETS:={
	"flak":"kkkkkkkkk","grit":"bbbbrrbbh","capstan":"hhrrbbrrr",
	"standpipe":"bbrbbrrbb","pitch":"rbbrbbrbb","sorter":"rrbrbrbbrr",
	"nest":"rrbrrbrrbb","winch":"hrrhhhhrh","comb":"hbrhbrhbr"}
var purchases:=5 # Nine-stage stills reuse the firing exercise at earlier fittings.
var fps:=20
var count:=0
var profile:={}
var rows:=[]
var app
var job:String

func _initialize():
	call_deferred("_run")

func prepare(crew:String,side:int):
	var g:=Game.new()
	var loadout:=["repeater","winch","comb","mortar"]
	if crew not in loadout:loadout.append(crew)
	if not Portable.apply(g,loadout):return null
	g.line_contract=0
	g.issue_field_tiers()
	g.scrap=1500
	g.waves=g.waves.duplicate(true)
	var ticket:Dictionary=g.waves[0]
	ticket.formation=TARGETS.get(crew,"hhrrhhrhr")
	ticket.scale=2.65
	ticket.spacing=.69
	g.map.waves=g.waves
	if not g.sell(g.towers.front().id):return null
	var spot:=Vector2(-5.7,-10.66)
	for loc in [Vector2(-5.7,-10.66), Vector2(-7.87,-10.93), Vector2(-11.6,-11.92), Vector2(-4.1,-10.87), Vector2(-21.5,.18),Vector2(-2.45,-2.43)]:
		if g.legal_site(loc,crew):
			spot=loc
			break
	if crew=="flak":spot=Vector2(-21.48,-2.2+2.38)
	if not g.build(spot,crew):
		push_error(crew+" at "+str(spot)+": "+g.site_reason(spot,crew))
		return null
	var post:Dictionary=g.towers.back()
	for i in purchases:
		if not g.upgrade(post.id,side if i>=2 else 0):return null
	if post.stage!=purchases+1 or (purchases>=3 and post.branch!=side):return null
	if not g.start_wave():return null
	return g

func _report(g):
	var t:Dictionary=g.towers[0]
	var pack:=[]
	for ev in g.events:
		if ev.kind not in ["shot","act","wash"] or ev.get("type","")!=t.type:continue
		if ev.get("target_id",-1)<0:continue
		pack.append([ev.kind,ev.target_id,ev.tx,ev.tz])
	return pack

func scout(key:String,side:int)->Dictionary:
	var g=prepare(key,side)
	if not g:return {}
	var post:Dictionary=g.towers[0]
	var shots:=[]
	var p:=Vector2(post.x,post.z)
	for tick in 1180:
		g.step(1./60.)
		for hit in _report(g):shots.append([tick,hit])
		g.events.clear()
		if shots and tick>shots.front()[0]+208:break
	if not shots:
		push_error("No release by "+key+" side "+str(side)+" actions "+str(post.shots))
		return {}
	print("CHECK ",p," ",key," ",side," ",shots.size()," ",post.shots," at ",shots.front()," last ",shots.back())
	return {"start":maxi(0,shots.front()[0]-42),"where":p,"mark":Vector2(shots[0][1][2],shots[0][1][3]),"releases":shots.size()}

func _audit():
	var failures:=0
	for key in Book.ISSUE:
		for side in 2:
			if not scout(key,side):failures+=1
	print("Crew field releases  ",Book.ISSUE.size()*2,"  faults ",failures)
	quit(int(failures>0))

class Ticket extends Node2D:
	var crew:String
	var path:String
	var label:String
	var branch:int
	func _draw():
		var fill:=Color("102023",.94)
		var line:=Color("d69d57")
		var face:=Color("eee4ce")
		draw_rect(Rect2(28,638,473,58),fill)
		draw_rect(Rect2(28,638,4,58),line)
		draw_string(HEAD,Vector2(46,662),crew.to_upper(),HORIZONTAL_ALIGNMENT_LEFT,-1,21,face)
		draw_string(HEAD,Vector2(453,662),"Q3" if branch==0 else "E3",HORIZONTAL_ALIGNMENT_LEFT,-1,21,line)
		draw_string(BODY,Vector2(46,685),path+"    /    "+label,HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("c0cebf"))

func _abort(code:int):
	push_error("Field reel failed at check "+str(code))
	quit(code)

func _run():
	var args:=OS.get_cmdline_user_args()
	if not args or args[0]=="audit":return _audit()
	job=args[0]
	if job not in Book.ISSUE or args.size()!=2:return _abort(2)
	fps=int(args[1])
	if fps not in [12,15,20,30]:return _abort(2)
	var tests:=[scout(job,0),scout(job,1)]
	if not tests[0] or not tests[1]:return _abort(3)
	var native:=DisplayServer.get_name()!="headless"
	root.content_scale_size=Vector2i(1280,720)
	app=Shift.new()
	app.overlay.bind_line(Book.new(false),0)
	root.add_child(app)
	app.set_process(false)
	app.set_process_input(false)
	app.profile.set_lesson_complete(0)
	app.overlay.hide()
	app.overlay.set_process(false)
	app.navigation.hide()
	app.cursor=Vector2(-900,-900)
	app.quality.configure(2,false)
	app.prefs.shadows=true
	app._apply_graphics()
	app.sound.mute(false)
	app.sound.set_levels(0,100)
	app.modal=""
	app.speed=1
	var slip:=Ticket.new()
	root.add_child(slip)
	slip.crew=Names[job]
	var post_at:Vector2=tests[0].where
	var left:float=minf(tests[0].mark.x,tests[1].mark.x)
	var extent:float=post_at.x-left
	var span:=maxf(8.65,extent+5.45)
	var at:=post_at+Vector2(-.44*extent+.45,.08)
	if job=="flak":at.y-=1.9
	var mag:float=1280./Plan.SCALE.x/span
	for side in 2:
		var take:Dictionary=tests[side]
		var g=prepare(job,side)
		if not g:return _abort(4)
		slip.path=g.tower_paths(job)[side].name
		slip.label=g.tower_paths(job)[side].cap_name
		slip.branch=side
		slip.queue_redraw()
		for tick in take.start:
			g.step(1./60.)
			g.events.clear()
		app.game=g
		app.effects.clear()
		app.sound.reset_traffic()
		app.clock=take.start/60.+side*30.+2.
		app.kick_age=1.
		app.effects_layer.set_stock(g.map.id,app.ink)
		app.surveyor.tilt(0,true)
		Plan.magnification=mag
		Plan.translation=Vector2(640.,360.)-Plan.ORIGIN-at*Plan.pixels(mag)
		app.surveyor.zoom=mag
		app.surveyor.offset=Plan.translation
		app.surveyor.stop()
		app.rigs.set_view(mag,Plan.translation)
		app.rigs.sync(g,app.clock-1.)
		app.rigs.sync(g,app.clock)
		app.rigs.render_target_update_mode=SubViewport.UPDATE_ALWAYS
		var released:=0
		var seen:=0
		var first:=-1
		var aims:={}
		for index in 4*fps:
			app._process(1./fps)
			app.navigation.hide()
			if g.phase!="wave" or app.modal!="" or app.tutor.practicing():return _abort(5)
			for e in app.effects:
				if e.kind not in ["act","shot"] or e.get("type","")!=job or e.age>0.:continue
				if e.get("target_id",-1)<0:continue
				aims[e.target_id]=1
				released+=1
				var hit:=Plan.screen(Vector2(e.tx,e.tz))
				if Rect2(15,15,1250,610).has_point(hit):
					seen+=1
					if first<0:first=index
			count+=1
			if native:
				await process_frame
				await RenderingServer.frame_post_draw
		if not released or not seen:
			push_error("Missing visible field action at "+job+" branch "+str(side))
			return _abort(6)
		print("PROOF ",job," ",g.stage_label(6,side)," ",released," events  ",seen," in view  ",aims.size()," recipients   first frame ",first)
	if native and (root.size!=Vector2i(1920,1080) or app.rigs.size!=root.size or not app.rigs.sun.shadow_enabled):return _abort(7)
	print("Captured ",job," ",count," frames at ",fps)
	quit()
