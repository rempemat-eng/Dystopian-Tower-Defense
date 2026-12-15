extends "res://src/main.gd"
## Exercise the production game loop with transient workshop and profile
## objects. The four-stop ending and title stay in the shipping campaign.
signal return_to_line
signal settled(g)

# Reuse the campaign panel artwork. The survey has one exit, stores
# finished duties only, and cannot expose a fleet test on a separate menu.
class Slip extends "res://src/hud.gd":
	func button(key,x,y,w,msg,primary:=false):
		if app.modal in ["pause","won","lost"]:
			if key=="menu":return
			if key=="route":
				if app.modal=="pause":
					super(key,632,y,325,"B    /    LEAVE FOR THE LINE")
				else:
					super(key,474,y,560,"B    /    BACK TO THE LINE",true)
				return
			if key=="restart" and app.modal in ["won","lost"]:
				super(key,241,y,215,msg,primary)
				return
		super(key,x,y,w,msg,primary)

	func _switch(key:String,y:int,enabled:bool,x:=783,w:=189):
		if key!="dry_road":super(key,y,enabled,x,w)

	func label(x,y,s,size,color=PAPER,width=-1,f=font):
		if app.modal=="pause" and str(s).begins_with("Continue restores"):
			s="Leaving ends this attempt. Only a completed duty earns a route stamp."
		elif app.modal=="settings":
			if s=="DRY ROAD TRIAL":s="REGIONAL LINE"
			elif s=="Add fleet test to the main menu":s="Settings apply to this shift."
		super(x,y,s,size,color,width,f)

func _init():
	profile_path=""
	overlay.free()
	overlay=Slip.new()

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
