extends Node2D
## Keyboard outline for the Ledger's immediate-mode controls. Read hit rectangles
## after the transform so focus follows the visible order on every page.
var current:=""
var scope:=""
var activating:=false

static func order(buttons:Dictionary)->Array:
	var keys:=buttons.keys()
	keys.sort_custom(func(a,b):
		var p:Vector2=buttons[a].position
		var q:Vector2=buttons[b].position
		return p.x<q.x if is_equal_approx(p.y,q.y) else p.y<q.y)
	return keys

func clear():
	if not current:return
	current=""
	queue_redraw()

func _draw():
	var page=get_parent()
	if current and current in page.controls:
		# Two values keep focus legible on light chapter tabs, the gold
		# primary action and the nearly black index alike.
		var frame:Rect2=page.controls[current].grow(-2)
		draw_rect(frame,Color("142227"),false,4.)
		draw_rect(frame,Color("ffe1a1"),false,2.)

func _refresh():
	if not current:return
	var page=get_parent()
	if page.drawn_modal!=scope or current not in page.controls:
		clear()
	else:queue_redraw()

func handle(page,event:InputEvent,main:bool)->bool:
	if activating:return false
	if event is InputEventMouse:
		clear()
		return false
	if not event is InputEventKey or not event.pressed or event.meta_pressed or event.ctrl_pressed or event.alt_pressed:return false
	if scope!=page.drawn_modal or current not in page.controls:clear()
	var key:int=event.keycode
	if key==KEY_TAB or (key in [KEY_UP,KEY_DOWN] and (current or (main and page.drawn_modal!=""))):
		var ids:=order(page.controls)
		if ids.is_empty():return false
		var back:bool=key==KEY_UP or (key==KEY_TAB and event.shift_pressed)
		var i:int=ids.find(current)
		scope=page.drawn_modal
		var step:=-1 if back else 1
		if i<0 and back:i=0
		current=ids[posmod(i+step,ids.size())]
		queue_redraw()
	elif current and main and current in ["music","effects"] and key in [KEY_LEFT,KEY_RIGHT]:
		page.app.action(current+("_up" if key==KEY_RIGHT else "_down"))
	elif current and key in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:
		if event.echo:return true
		var id:=current
		if main:
			if id not in ["music","effects"] and page.current_offer(id):page.app.action(id)
		else:
			# Use each page's existing press and release handling, including
			# deliberate confirmation of destructive actions.
			var at:Vector2=page.controls[id].get_center()
			activating=true
			for down in [true,false]:
				var click:=InputEventMouseButton.new()
				click.position=at
				click.button_index=MOUSE_BUTTON_LEFT
				click.pressed=down
				page.call("_input",click)
			activating=false
	else:
		if not event.echo:clear()
		return false
	if page.is_inside_tree():page.get_viewport().set_input_as_handled()
	return true
