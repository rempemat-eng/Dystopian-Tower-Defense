extends "res://src/main.gd"
## A tour of the original four roads uses the regional book for crew orders
## and results. Never overwrite a classic checkpoint or trigger its ending.
signal return_to_line
signal advance_line
var following_stop:=""
signal settled(g)
signal continued
const Yard=preload("res://src/regional/yard.gd")
var commission:=Callable()

# Reuse the campaign panel artwork. The survey has one exit, stores
# finished duties only, and cannot expose a fleet test on a separate menu.
class Slip extends "res://src/regional/ledger.gd":
	func portrait(index:int,x,y,size,branch:=-1,level:=2):
		if index>=0:
			super(index,x,y,size,branch,level)
			return
		var post:Dictionary=game.tower_at(app.selected)
		if app.modal in ["won","lost"]:post=game.run_summary().best
		if post:glyph(post.type,Vector2(x+size*.5,y+size*.5),size*.8)

	func _line_exit_only()->bool:
		return true

func _create_rig()->RoadRenderer:
	return Yard.Stage.new()

func _init():
	profile_path=""
	overlay.free()
	overlay=Slip.new()

func new_run(resume:=false,setup:=[0,1,0],field_trial:=false):
	super.new_run(resume,setup,field_trial)
	if commission.is_valid():
		commission.call(game,false)
		rigs.sync(game,clock)
		overlay.queue_redraw()

func checkpoint():
	# A shift belongs to the regional record. Do not replace a legacy
	# checkpoint with a crew travelling from a different district.
	_discover()

func next_stop_name()->String:
	return following_stop if modal=="won" and game.phase=="won" and not game.overtime else ""

func _continue_line():
	advance_line.emit()

func _return_to_campaign(_target:String):
	return_to_line.emit()

func show_title():pass
func show_ending(_credits_only:=false):pass

func _close_shift():
	# This book owns both clear rewards and records. Saving to the
	# classic ten-wave profile would credit a second, incompatible receipt.
	modal=game.phase
	tutor.close()
	sound.play(modal)
	settled.emit(game)

func action(key:String):
	if game and game.line_contract==3 and key in ["retry_wave","restart","keep_going"]:return
	if key=="keep_going":
		if modal=="won" and not guide and game.keep_going():
			continued.emit()
			dispatch_save.forget()
			modal=""
			speed=1
			cancel()
			sound.play("clear")
			overlay.queue_redraw()
		return
	if key=="restart" and game.line_contract==2 and modal in ["pause","won","lost"] and not guide:
		new_run(false,[stop,mode,0])
		return
	if modal in ["won","lost"] and key in ["route","menu"] and not guide:
		return_to_line.emit()
		return
	super.action(key)
