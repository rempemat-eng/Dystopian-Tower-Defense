extends "res://src/main.gd"
## Isolated menu rehearsal. The shift uses the normal simulation, input,
## lens and prompts. The controller that opened it retains all its data.
signal completed

class RehearsalPanel extends "res://src/hud.gd":
	func pause_panel():
		_fascia(Rect2(329,188,622,334),"TRAINING","DEADWATER PASS")
		label(331,315,"Try the first shift without changing your campaign.",21,CHALK,618)
		button("resume",411,344,458,"P   /   RESUME",true)
		button("restart",411,396,226,"RESTART")
		button("skip_training",643,396,226,"EXIT TRAINING")
		label(331,483,"Your records, supplies and settings are safe.",18,SUB,618)

	func outcome():
		_fascia(Rect2(329,188,622,334),"WATER DEPOT EMPTY","TRAINING")
		label(331,318,"Every arrival took water. Hold the crossing next time.",21,CHALK,618)
		button("restart",411,368,226,"TRY AGAIN",true)
		button("skip_training",643,368,226,"EXIT TRAINING")
		label(331,468,"Training only. Your campaign is unchanged.",18,SUB,618)

var host:Node
var previous:Dictionary
var closing:=false

func open(owner_node:Node):
	name="Rehearsal"
	host=owner_node
	previous={"mode":host.process_mode,"pitch":Map.pitch,"zoom":Map.magnification,"offset":Map.translation}
	host.process_mode=Node.PROCESS_MODE_DISABLED
	if host is CanvasItem:
		previous.shown=host.visible
		host.hide()
	var cover=host.get("title_scene")
	if cover:
		host.sound.mute(true)
		previous.updates=cover.view.render_target_update_mode
		cover.view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	host.get_parent().add_child(self)

func _ready():
	profile_path=""
	profile=Profile.new("")
	prefs=profile.prefs
	var source=host.get("prefs")
	if source is Dictionary:prefs.merge(source,true)
	overlay.free()
	overlay=RehearsalPanel.new()
	surveyor.tilt(prefs.tilt,true)
	quality.configure(prefs.graphics,prefs.auto_graphics)
	_mount_shift()
	_apply_settings(false)
	training_finished.connect(end_rehearsal)
	_start()

func _start():
	new_run()
	# The title rehearsal ends on the second train, before any Augers.
	game.map.omit_galleries()
	rigs.sync(game,clock)
	game.loadout=["repeater","comb","mortar","winch"]
	overlay.queue_redraw()

func checkpoint():pass
func _discover():game.sightings.clear()
func toggle_fullscreen():pass

func _update_pref(key:String):
	if key!="fullscreen":super._update_pref(key)

func _close_shift():
	tutor.close()
	modal="lost"

func action(key:String):
	if closing:return
	if key=="skip_training" and modal=="lost":
		end_rehearsal()
		return
	if key=="restart" and modal in ["lost","pause"]:
		_start()
		return
	if key in ["menu","route","settings","trial","benchmark","training"]:return
	super.action(key)

func end_rehearsal():
	if closing:return
	closing=true
	sound.mute(true)
	set_process_input(false)
	queue_free()

func _exit_tree():
	if previous.is_empty():return
	Map.pitch=previous.pitch
	Map.magnification=previous.zoom
	Map.translation=previous.offset
	if is_instance_valid(host) and host.is_inside_tree():
		if previous.has("updates") and host.get("title_scene"):
			host.title_scene.view.render_target_update_mode=previous.updates
			host.sound.mute(host.muted)
		host.process_mode=previous.mode
		if host is CanvasItem:
			host.visible=previous.shown
			host.queue_redraw()
		if closing:completed.emit()
