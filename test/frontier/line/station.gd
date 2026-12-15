extends Node
## The same window hosts both the campaign controller and each yard's
## SceneTree script. Detach it completely before mounting the next driver.
const Book=preload("res://test/frontier/line/book.gd")
const Desk=preload("res://test/frontier/line/desk.gd")
const Stage=preload("res://test/frontier/line/linked.gd")
const Map=preload("res://src/map.gd")
const YARDS:={
	"canal":preload("res://test/frontier/canal/play.gd"),
	"mill":preload("res://test/frontier/mill/play.gd"),
	"dock":preload("res://test/frontier/dock/play.gd"),
	"thaw":preload("res://test/frontier/thaw/play.gd")}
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

func _init(keep:=true):
	records=Book.new(keep)

func _ready():
	add_child_after_load.call_deferred()

func add_child_after_load():
	desk.stamps=records
	add_child(desk)
	desk.depart.connect(begin)
	desk.stop=mini(records.results.size(),7)
	desk.show_map()
	get_window().title="Dustline    /    Main 06"

func begin():
	if starting or current!=-1:return
	if not records.available(desk.stop):
		desk.show_map()
		return
	starting=true
	current=desk.stop
	next=current
	call_deferred("_dispatch")

func _dispatch():
	var line:=get_tree()
	var difficulty:=desk.mode
	var base:int=Book.BASE[current]
	if base>=0:
		active=Stage.new()
		active.return_to_line.connect(home)
		active.settled.connect(report)
		add_child(active)
		active.stop=base
		active.mode=difficulty
		active.prefs.fade_hud=fade_hud
		if records.cleared(current):active.profile.set_lesson_complete(base)
		active.new_run(false,[base,difficulty,0])
	else:
		var before:=line.root.get_children()
		line.set_script(YARDS[Book.IDS[current]])
		line.difficulty=difficulty
		line.fade_hud=fade_hud
		line.line_home=home
		line.line_result=report
		line._boot()
		district=true
		for n:Node in line.root.get_children():
			if n not in before:mounted.append(n)
	get_window().title="Dustline    /    "+Book.NAMES[current]
	starting=false

func report(g):
	if current<0 or g.get_instance_id()==receipt:return
	receipt=g.get_instance_id()
	desk.mode=g.mode
	var first:=not records.cleared(current)
	if records.stamp(current,g) and first:next=mini(current+1,7)

func home():
	if starting or current<0:return
	starting=true
	call_deferred("_release")

func _release():
	var line:=get_tree()
	if district:
		fade_hud=line.fade_hud
		line.live=false
		line.audio.mute(true)
		line.audio._music.stop()
		line.root.size_changed.disconnect(line._size)
		line.line_home=Callable()
		line.line_result=Callable()
		for n in mounted:n.queue_free()
		mounted.clear()
	else:
		fade_hud=active.prefs.fade_hud
		active.set_process_input(false)
		active.queue_free()
		active=null
	await line.process_frame
	if district:line.set_script(null)
	district=false
	Map.pitch=Map.PITCH
	current=-1
	desk.stop=next
	get_window().title="Dustline    /    Main 06"
	desk.show_map()
	starting=false
