extends RefCounted
## A keyboard sight on the projected road. The real mouse stays where it was.
## This changes only the controller's logical cursor. Each controller still
## decides whether a field click is allowed and how to unproject it.
const STEP:=8.
const KEYS:={KEY_LEFT:Vector2.LEFT,KEY_RIGHT:Vector2.RIGHT,KEY_UP:Vector2.UP,KEY_DOWN:Vector2.DOWN}
var point:=Vector2.ZERO
var visible:=false
var submit:=false

func handle(e:InputEvent,previous:Vector2,limits:Rect2)->bool:
	submit=false
	if e is InputEventMouse or e is InputEventGesture:
		visible=false
		return false
	if not e is InputEventKey or not e.pressed:return false
	if e.keycode in [KEY_ESCAPE,KEY_H,KEY_P,KEY_L,KEY_TAB]:
		visible=false
	if not e.shift_pressed or e.meta_pressed or e.ctrl_pressed or e.alt_pressed:return false
	var step:=Vector2.ZERO
	if e.keycode in KEYS:
		step=KEYS[e.keycode]*STEP
	elif e.keycode in [KEY_ENTER,KEY_KP_ENTER]:
		# No blind click or accidental wave start on first use. Require
		# a visible mark and a fresh keypress after every pointer switch.
		submit=visible and not e.echo and limits.has_point(previous)
	else:return false
	if not limits.has_point(previous):previous=limits.get_center()
	point=(previous+step).clamp(limits.position,limits.end-Vector2.ONE)
	visible=true
	return true

func paint(page,where:Vector2,available:bool):
	if not available:visible=false
	if not visible:return
	# A broken chalk cross with an ink keyline reads on both snow and road.
	# Leave the exact placement point and the refusal line unobscured.
	var center:=where.round()
	for dir:Vector2 in KEYS.values():
		page.draw_line(center+dir*3,center+dir*13,page.INK,4.)
		page.draw_line(center+dir*4,center+dir*12,page.PAPER,2.)
	page.draw_rect(Rect2(center-Vector2.ONE,Vector2(2,2)),page.GOLD)
