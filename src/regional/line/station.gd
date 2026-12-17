extends Node
## The same window hosts both the campaign controller and each yard's
## SceneTree script. Detach it completely before mounting the next driver.
const Book=preload("res://src/regional/line/book.gd")
const Desk=preload("res://src/regional/line/desk.gd")
const Stage=preload("res://src/regional/line/linked.gd")
const Map=preload("res://src/map.gd")
const YARDS:={
	"canal":preload("res://src/regional/canal/play.gd"),
	"mill":preload("res://src/regional/mill/play.gd"),
	"dock":preload("res://src/regional/dock/play.gd"),
	"thaw":preload("res://src/regional/thaw/play.gd"),
	"siphon":preload("res://src/regional/siphon/play.gd"),
	"draw":preload("res://src/regional/draw/play.gd"),
	"registry":preload("res://src/regional/registry/play.gd"),
	"ferry":preload("res://src/regional/ferry/play.gd"),
	"beds":preload("res://src/regional/beds/play.gd"),
	"gallery":preload("res://src/regional/gallery/play.gd"),
	"zero":preload("res://src/regional/zero/play.gd"),
	"taps":preload("res://src/regional/taps/play.gd")}
signal finished(classic:bool)
const Shifts=preload("res://src/regional/line/shifts.gd")
const Commission=preload("res://src/regional/line/commission.gd")
var host
var direct:=false
var panel
var pending:=[]
var review_token:=""
var payout:=""
var desk:=Desk.new()
var records:Book
var active:Stage
var starting:=false
var district:=false
var mounted:Array[Node]=[]
var fade_hud:=false
var current:=-1
var next:=-1
var receipt:=0
var ending:Control
var closing:=false

func _init(keep:=true):
	records=Book.new(keep)

func _ready():
	add_child_after_load.call_deferred()

func add_child_after_load():
	desk.stamps=records
	add_child(desk)
	desk.depart.connect(begin)
	desk.request.connect(_page)
	if host:
		records.import_profile(host.profile)
		fade_hud=host.prefs.fade_hud
		if host.profile.first_launch():
			host.profile.seen_intro=true
			host.profile.save()
	desk.stop=records.first_open()
	desk.show_map()
	get_window().title="Dustline    /    Regional Line"

	if direct and host and host.prefs.get("line_stop",0)>0:
		var previous:int=host.prefs.line_stop-1
		if records.available(previous):
			desk.selected_stop(previous)
			desk.issue()
	elif direct and not records.results:desk.issue()

func _page(page:String):
	if panel or current!=-1 or starting:return
	match page:
		"classic","title":
			desk.hide()
			if host:
				get_window().title="Dustline"
				finished.emit(page=="classic")
			else:get_tree().quit()
			return
		"roster":panel=load("res://src/regional/line/roster_panel.gd").new()
		"training":panel=load("res://src/regional/line/training_desk.gd").new()
		"archive":
			_notes(records.met.keys(),true)
			return
		_:return
	desk.hide()
	add_child(panel)
	panel.closed.connect(_dismiss)
	if page=="roster":panel.open(records,desk.stop,desk.ultra,desk.contract()==0)
	else:
		if host:panel.manual_bindings=host.prefs.get("bindings",{})
		panel.open(records)

func _notes(list:Array,browse:=false):
	desk.set_process_input(false)
	panel=Book.Fields.new()
	if host:panel.manual_bindings=host.prefs.get("bindings",{})
	if not browse:
		pending=list
		if district:get_tree().live=false
		else:active.process_mode=Node.PROCESS_MODE_DISABLED
	get_tree().root.add_child(panel)
	panel.closed.connect(_dismiss)
	panel.show_cards(list,browse)

func _dismiss():
	if not panel:return
	panel.queue_free()
	panel=null
	if pending:
		records.learn(pending)
		pending=[]
	if current<0:
		desk.set_process_input(true)
		desk.show_map(true)
	elif district:get_tree().live=true
	else:active.process_mode=Node.PROCESS_MODE_INHERIT

func _process(_dt:float):
	if ending:
		get_tree().audio.sync_music("credits" if ending.page==ending.CREDITS else "ending",false)
		return
	if starting or current<0 or panel or desk.ultra:return
	var line:=get_tree()
	if district:
		if line.back or line.relief or line.hold or line.guide:return
	elif not active or active.modal or active.tutor.practicing() or active.guide:return
	var g:Stage.Game=line.g if district else active.game
	if g.phase!="build":return
	var token:="%d/%d"%[g.get_instance_id(),g.wave]
	if token==review_token:return
	review_token=token
	var ids:=Commission.due(g,records)
	# Open on the road. The first two waves teach the kit and the first
	# convoy in place, without a stack of blocking introduction cards.
	if ids and current==0 and g.wave<=2 and active.tutor.step and not records.taught("deadwater"):
		if "s:spill" in ids:active.tutor.spill_intro=true
		records.learn(ids)
	elif ids:_notes(ids)

func _commission(g,short:bool):
	review_token=""
	if not Commission.issue(g,records,current,short,desk.ultra):
		push_error("Regional crew dispatch rejected")
		return
	if short:return
	Shifts.apply(g,current,desk.contract())
	if desk.ultra:
		preload("res://src/regional/line/ultra.gd").apply(g,current,records.ultra_leg(current))
		g.map.equipment.ultra_carried=records.ultra_reserve(current)
	Commission.open_ground(g)
	g.overtime=g.line_contract==2
	g.infinite_clear.connect(_bank)
	receipt=0

func _bank(held:int):
	# One receipt per completed wave. A failed attempt, quit or retry can
	# neither lose a previously earned stamp nor collect the same one twice.
	if held<=records.best_infinite(current):return
	var before:=records.infinite_points(current)
	if not records.bank_infinite(current,held):
		push_warning("Could not save the Infinite record")
		return
	if records.infinite_points(current)>before:
		var note:="Wave %d held    /    +1 training stamp    /    %d of 3 banked"%[held,before+1]
		if district:get_tree().say(note)
		else:active.note(note)

func _continued():
	desk.challenge=false
	desk.infinite=true
	desk.mode=Shifts.mode(current,2)
	payout=""
	next=current
	if district:
		get_tree().difficulty=desk.mode
	else:active.mode=desk.mode

func _taught():
	if current>=0:records.teach(Book.IDS[current])

func begin():
	if starting or current!=-1:return
	if not records.available(desk.stop) or (desk.ultra and (not records.ultra_open() or not records.cleared(desk.stop))):
		desk.show_map()
		return
	starting=true
	current=desk.stop
	next=current
	call_deferred("_dispatch")

# Both live controllers use temporary settings. Write this preference to
# the persistent profile even when a player quits directly from a shift.
func _remember_plate(mode:int):
	if not host or mode<0 or mode>2 or host.prefs.tag_mode==mode:return
	host.prefs.tag_mode=mode
	if not host.profile.save():push_warning("Could not save the post stage display")

func _remember_access(key:String,value:Variant):
	if not host or key not in preload("res://src/access/legibility.gd").PREFS:return
	host.prefs[key]=value.duplicate(true) if value is Dictionary else value
	if not host.profile.save():push_warning("Could not save the accessibility settings")

func _dispatch():
	var line:=get_tree()
	if not records.cleared(current):
		desk.challenge=false
		desk.infinite=false
	desk.mode=Shifts.mode(current,desk.contract())
	var difficulty:=desk.mode
	if host:
		host.prefs.line_stop=current+1
		host.prefs.line_mode=difficulty
		host.profile.save()
	var following:String=Book.NAMES[current+1] if current+1<Book.IDS.size() else ""
	if desk.ultra:
		following="Encounter %d"%(records.ultra_leg(current)+2) if records.ultra_leg(current)<2 else ""
	var base:int=Book.BASE[current]
	if base>=0:
		active=Stage.new()
		active.commission=_commission
		active.remember_plate=_remember_plate
		active.remember_access=_remember_access
		active.continued.connect(_continued)
		active.overlay.bind_line(records,current)
		active.training_finished.connect(_taught)
		active.return_to_line.connect(home)
		active.following_stop=following
		active.advance_line.connect(home.bind(true))
		active.settled.connect(report)
		add_child(active)
		if host:
			active.prefs.merge(host.prefs,true)
			active.surveyor.tilt(active.prefs.tilt,true)
			active.quality.configure(active.prefs.graphics,active.prefs.auto_graphics)
			active._apply_settings(true)
		active.stop=base
		active.mode=difficulty
		active.prefs.fade_hud=fade_hud
		if records.cleared(current) or records.taught(Book.IDS[current]):active.profile.set_lesson_complete(base)
		active.new_run(false,[base,difficulty,0,desk.challenge])
	else:
		var before:=line.root.get_children()
		var key:String=Book.IDS[current]
		line.set_script(YARDS[key])
		line.difficulty=difficulty
		line.fade_hud=fade_hud
		line.line_issue=_commission
		line.contracts_open=records.cleared(current)
		line.contract=desk.contract()
		line.extra_time=desk.infinite
		line.line_continue=_continued
		line.board.bind_line(records,current)
		line.challenge=desk.challenge
		if host:
			line.tilt=host.prefs.tilt
			line.preset=host.prefs.graphics
			line.prefs.merge(host.prefs,true)
			line.prefs.safe=host.prefs.colorblind
		line.line_home=home
		line.remember_plate=_remember_plate
		line.remember_access=_remember_access
		line.line_next=home.bind(true)
		line.following_stop=following
		line.line_result=report
		line._boot()
		if host:
			line.muted=host.prefs.muted
			line.audio.set_levels(host.prefs.music,host.prefs.effects)
			line.audio.mute(line.muted)
			line.rigs.sun.shadow_enabled=line.preset==2 and host.prefs.shadows
		district=true
		for n:Node in line.root.get_children():
			if n not in before:mounted.append(n)
	get_window().title="Dustline    /    "+Book.NAMES[current]
	starting=false

func _ultra_report(g):
	# Route results are only accepted from the currently mounted stop.
	if starting or not desk.ultra or not is_inside_tree():return
	if district:
		if get_tree().g!=g:return
	elif not active or active.game!=g:return
	if g.phase not in ["won","lost"] or g.map.id!=Book.IDS[current] or g.reserve_id!=Book.STOCK[current]:return
	var leg:int=g.map.equipment.get("ultra_leg",-1)
	if leg!=records.ultra_leg(current) or g.loadout!=records.ultra_loadout(current):return
	if g.phase=="lost":
		receipt=g.get_instance_id()
		records.ultra_forfeit(current)
		payout="Restart the contract. Your best seal stays on file."
	elif g.wave==Shifts.count(current,3) and g.waves.size()==g.wave and records.ultra_bank(current,leg,g.loadout,g.water):
		receipt=g.get_instance_id()
		payout="Contract sealed. Best reserve %d of 60."%records.ultra_best(current) if leg==2 else "Encounter %d held. Continue with the same six crews."%(leg+1)
	if records.warning:payout=records.warning

func report(g):
	if current<0 or g.get_instance_id()==receipt:return
	if g.line_contract==3:
		_ultra_report(g)
		return
	# A failed attempt can be retried on the same live game.
	if g.phase!="won" or g.overtime:return
	receipt=g.get_instance_id()
	desk.mode=g.mode
	var first:=not records.cleared(current)
	var before:=records.earned()
	if records.stamp(current,g):
		if district:get_tree().contracts_open=true
		if first:next=records.first_open()
		var diff:=records.earned()-before
		payout="%s held.    +%d training stamp%s    /    %d available"%[Book.NAMES[current],diff,"" if diff==1 else "s",records.balance()]

		if first and district and current==Book.IDS.find("taps") and g.line_contract==0:
			# Commit the award first. The film sits over a frozen Victory
			# receipt, so Continue Infinite still inherits all paid posts.
			var line:=get_tree()
			line.live=false
			ending=preload("res://src/regional/line/taps_ending.gd").new()
			ending.configure(line.prefs)
			ending.finished.connect(_close_ending)
			line.root.add_child(ending)
			line.audio.sync_traffic([],1,true)
			line.audio.sync_music("ending",false)

func _input(event:InputEvent):
	if not ending or closing:return
	get_viewport().set_input_as_handled()
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:ending.advance()
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE,KEY_RIGHT]:ending.advance()
		elif event.keycode==KEY_ESCAPE:
			if ending.page==ending.CREDITS:ending.advance()
			else:ending.show_credits()

func _close_ending():
	# Keep the closing input away from the receipt below the plates.
	if not ending or closing:return
	closing=true
	call_deferred("_resume_victory")

func _resume_victory():
	if ending:
		ending.queue_free()
		ending=null
	closing=false
	if district:
		var line:=get_tree()
		line.live=true
		line.board.queue_redraw()
		line.audio.sync_music("won",false)

func home(advance:=false):
	if ending:return
	if starting or current<0:return
	if advance:
		var g:Stage.Game=get_tree().g if district else active.game
		if district and (get_tree().back or get_tree().relief):return
		if desk.ultra:
			if g.phase!="won" or g.get_instance_id()!=receipt or records.ultra_leg(current)==0:return
			next=current
		else:
			if g.phase!="won" or g.overtime or not records.available(current+1):return
			next=current+1
	starting=true
	call_deferred("_release",advance)

func _release(advance:bool):
	var line:=get_tree()
	if district:
		fade_hud=line.fade_hud
		line.live=false
		line.audio.mute(true)
		line.audio._music.stop()
		line.root.size_changed.disconnect(line._size)
		line.line_issue=Callable()
		if host:
			host.prefs.zoom=roundi(line.lens.zoom*100.)
			host.prefs.fullscreen=line.prefs.get("fullscreen",host.prefs.fullscreen)
			host.prefs.tilt=line.tilt
			for pref in ["graphics","scale","auto_graphics","music","effects","colorblind","tag_mode","text_size","story_captions","shake","bindings"]:
				if line.prefs.has(pref):host.prefs[pref]=line.prefs[pref]
			host.prefs.shadows=line.prefs.get("shadows",true)
			host.prefs.muted=line.muted
		line.line_home=Callable()
		line.remember_plate=Callable()
		line.remember_access=Callable()
		line.line_next=Callable()
		line.line_result=Callable()
		line.line_continue=Callable()
		for n in mounted:n.queue_free()
		mounted.clear()
	else:
		fade_hud=active.prefs.fade_hud
		if not active.tutor.practicing():active.prefs.zoom=roundi(active.surveyor.zoom*100.)
		if host:host.prefs.merge(active.prefs,true)
		active.set_process_input(false)
		active.queue_free()
		active=null
	await line.process_frame
	if district:line.set_script(null)
	district=false
	Map.pitch=Map.PITCH
	current=-1
	if host:
		host.prefs.fade_hud=fade_hud
		host.profile.save()
	desk.stop=next
	get_window().title="Dustline    /    Regional Line"
	desk.show_map(desk.ultra)
	desk.notice=payout
	payout=""
	starting=false
	# Wait until the previous controller and its input hooks are gone.
	# show_map selects the new stop, clearing any previous challenge.
	if advance:desk.issue()
