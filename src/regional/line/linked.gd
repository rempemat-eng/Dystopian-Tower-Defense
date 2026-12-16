extends "res://src/main.gd"
## A tour of the original four roads uses the regional book for crew orders
## and results. Never overwrite a classic checkpoint or trigger its ending.
signal return_to_line
signal settled(g)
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

	func button(key,x,y,w,msg,primary:=false):
		if app.modal in ["pause","won","lost"]:
			if key=="menu":return
			if key=="route":
				if app.modal=="pause":
					super(key,632,y,325,"B    /    LEAVE FOR THE LINE")
				elif app.can_retry_wave():super(key,x,y,w,"B    /    BACK TO THE LINE")
				else:super(key,474,y,560,"B    /    BACK TO THE LINE",true)
				return
			if key=="restart" and app.modal in ["won","lost"] and not app.can_retry_wave():
				super(key,241,y,215,msg,primary)
				return
		super(key,x,y,w,msg,primary)

	func _switch(key:String,y:int,enabled:bool,x:=783,w:=189):
		if key!="dry_road":super(key,y,enabled,x,w)

	func label(x,y,s,size,color=PAPER,width=-1,f=font):
		if app.modal=="pause" and str(s).begins_with("Continue restores"):
			s="Leave ends this attempt and clears its wave backup."
		elif app.modal=="settings":
			if s=="DRY ROAD TRIAL":s="REGIONAL LINE"
			elif s=="Add fleet test to the main menu":s="Settings apply to this shift."
		super(x,y,s,size,color,width,f)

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

func _input(event):
	if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_B and not guide and modal in ["pause","won","lost"] and not (event.meta_pressed or event.ctrl_pressed):
		if not overlay.showing_breach():action("route")
		return
	super(event)

func show_title():pass
func show_ending(_credits_only:=false):pass

func _close_shift():
	super._close_shift()
	settled.emit(game)

func action(key:String):
	if modal in ["pause","won","lost"] and key in ["route","menu"] and not guide:
		return_to_line.emit()
		return
	super.action(key)
