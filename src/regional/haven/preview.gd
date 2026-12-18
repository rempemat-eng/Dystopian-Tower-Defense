extends Node
## Opens Haven, the finale design, outside the campaign and returns to the
## title when the player leaves. Mirrors how the line station mounts a stop,
## without the route book: nothing here is saved to campaign progress.
signal finished(classic:bool)
const Play=preload("res://src/regional/haven/play.gd")
const MapScript=preload("res://src/map.gd")
var host
var mounted:=[]
var leaving:=false

func _ready():
	_open.call_deferred()

func _open():
	var line:=get_tree()
	var before:=line.root.get_children()
	line.set_script(Play)
	line.difficulty=1
	line.fade_hud=host.prefs.fade_hud if host else false
	if host:
		line.tilt=host.prefs.tilt
		line.preset=host.prefs.graphics
		line.prefs.merge(host.prefs,true)
		line.prefs.safe=host.prefs.colorblind
	line.line_home=_home
	line._boot()
	if host:
		line.muted=host.prefs.muted
		line.audio.set_levels(host.prefs.music,host.prefs.effects)
		line.audio.mute(line.muted)
		line.rigs.sun.shadow_enabled=line.preset==2 and host.prefs.shadows
	for n:Node in line.root.get_children():
		if n not in before and n!=self:mounted.append(n)
	get_window().title="Dustline    /    Haven (finale preview)"

func _home():
	if leaving:return
	leaving=true
	_release.call_deferred()

func _release():
	var line:=get_tree()
	line.live=false
	line.audio.mute(true)
	line.audio._music.stop()
	if line.root.size_changed.is_connected(line._size):line.root.size_changed.disconnect(line._size)
	line.line_home=Callable()
	if host:
		host.prefs.zoom=roundi(line.lens.zoom*100.)
		host.prefs.fullscreen=line.prefs.get("fullscreen",host.prefs.fullscreen)
		host.prefs.tilt=line.tilt
		for pref in ["graphics","scale","auto_graphics","music","effects","colorblind","tag_mode","text_size","story_captions","shake","bindings"]:
			if line.prefs.has(pref):host.prefs[pref]=line.prefs[pref]
		host.prefs.shadows=line.prefs.get("shadows",true)
		host.prefs.muted=line.muted
		host.profile.save()
	for n in mounted:n.queue_free()
	mounted.clear()
	await line.process_frame
	line.set_script(null)
	MapScript.pitch=MapScript.PITCH
	get_window().title="Dustline"
	finished.emit(false)
