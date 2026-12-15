extends RefCounted
## Logical pixels map directly to the stage camera, independently of Retina
## scale and the simulation clock. Projection and hit tests use the same pose.
const Map = preload("res://src/map.gd")
const FRAME := Vector2(1280,720)
const CENTER := FRAME*.5
const PLAY_ZOOM := Map.PLAY_ZOOM
const MAX_ZOOM := 3.
const ARROWS := {KEY_LEFT:Vector2.LEFT,KEY_UP:Vector2.UP,KEY_RIGHT:Vector2.RIGHT,KEY_DOWN:Vector2.DOWN}
var zoom := 1.
var offset := Vector2.ZERO
var target_zoom := 1.
var target_offset := Vector2.ZERO
var panning := false
var _grab := Vector2.ZERO
var _held := {}

const TILT_TIME:=.32
var _from:=Map.PITCH
var _to:=Map.PITCH
var _time:=TILT_TIME

func tilt(choice:int,instant:=false):
	_from=Map.pitch
	_to=Map.TILTS[choice]
	_time=0.
	if instant or _from==_to:tilt_step(TILT_TIME)

func tilting()->bool:
	return _time<TILT_TIME

# Rebase both the current and pending view. Screen centre differs from the
# map origin by the HUD allowance. Preserve the same ground metre even
# during a reversal, a pause, or a change started at a pan limit.
func tilt_step(delta:float)->bool:
	if not tilting():return false
	_time=minf(_time+delta,TILT_TIME)
	var centre:=(CENTER-Map.ORIGIN-offset)/Map.pixels(zoom)
	var dest:=(CENTER-Map.ORIGIN-target_offset)/Map.pixels(target_zoom)
	Map.pitch=lerpf(_from,_to,smoothstep(0.,TILT_TIME,_time)) if tilting() else _to
	offset=CENTER-Map.ORIGIN-centre*Map.pixels(zoom)
	target_offset=CENTER-Map.ORIGIN-dest*Map.pixels(target_zoom)
	if zoom==1.:offset=Vector2.ZERO
	if target_zoom==1.:target_offset=Vector2.ZERO
	Map.translation=offset
	return true

func stop():
	panning=false
	_held.clear()
	target_zoom=zoom
	target_offset=offset

func reset():
	zoom=1.
	offset=Vector2.ZERO
	stop()
	Map.magnification=zoom
	Map.translation=offset

func play_view(stop_index:int, instant:=false):
	goto(Map.MAPS[stop_index].PLAY_FOCUS,PLAY_ZOOM)
	if instant:
		zoom=target_zoom
		offset=target_offset
		stop()
		Map.magnification=zoom
		Map.translation=offset

func _limit():
	# The frame at fit is the maximum visible ground, even at the corners.
	var margin:=Map.pixels(target_zoom)/Map.FIT_SCALE-Vector2.ONE
	target_offset=target_offset.clamp((Map.ORIGIN-FRAME)*margin, Map.ORIGIN*margin)

func goto(world:Vector2, magnification:float):
	target_zoom=clampf(magnification,1.,MAX_ZOOM)
	target_offset=CENTER-Map.ORIGIN-world*Map.pixels(target_zoom)
	_limit()

func magnify(factor:float, focus:=CENTER):
	var next:=clampf(target_zoom*factor,1.,MAX_ZOOM)
	# Stack wheel ticks on the requested zoom, but lock to what the player
	# can see now, even if they moved the pointer during the last easing.
	if next==target_zoom and next==zoom:return
	var from_origin:=focus-Map.ORIGIN
	target_offset=from_origin-(from_origin-offset)*(Map.pixels(next)/Map.pixels(zoom))
	target_zoom=next
	_limit()

func pan(shift:Vector2):
	target_offset+=shift
	_limit()

func handle(event:InputEvent, pointer:Vector2, over_map:bool) -> bool:
	if event is InputEventMouseMotion and panning:
		# A release outside the window may never reach _input.
		if (event.button_mask & MOUSE_BUTTON_MASK_MIDDLE)==0:
			panning=false
			return false
		pan(event.position-_grab)
		_grab=event.position
		return true
	if event is InputEventMouseButton:
		if event.button_index==MOUSE_BUTTON_MIDDLE:
			if event.pressed and over_map:stop()
			panning=event.pressed and over_map and not event.double_click
			_grab=event.position
			if event.pressed and over_map and event.double_click: magnify(0.)
			return true
		if panning:return true
		if event.pressed and over_map:
			var amount:float=event.factor if event.factor>0 else 1.
			match event.button_index:
				MOUSE_BUTTON_WHEEL_UP: magnify(pow(1.2,amount),pointer)
				MOUSE_BUTTON_WHEEL_DOWN: magnify(pow(1.2,-amount),pointer)
				MOUSE_BUTTON_WHEEL_LEFT: pan(Vector2(72*amount,0))
				MOUSE_BUTTON_WHEEL_RIGHT: pan(Vector2(-72*amount,0))
				_:return false
			return true
	if event is InputEventMagnifyGesture and over_map:
		magnify(event.factor,pointer)
		return true
	if event is InputEventPanGesture and over_map:
		pan(-24.*event.delta)
		return true
	if event is InputEventKey:
		if event.keycode in ARROWS and not event.pressed:
			_held.erase(event.keycode)
			return true
		if event.echo or event.meta_pressed or event.ctrl_pressed or not event.pressed:return false
		match event.keycode:
			KEY_PLUS, KEY_EQUAL, KEY_KP_ADD: magnify(1.25)
			KEY_MINUS, KEY_KP_SUBTRACT: magnify(.8)
			KEY_HOME, KEY_0: magnify(0.)
			_:
				if not event.keycode in ARROWS:return false
				_held[event.keycode]=ARROWS[event.keycode]
				pan(-44.*ARROWS[event.keycode])
		return true
	return false

func advance(delta:float) -> bool:
	var dt:=minf(.15,delta)
	if _held:
		var direction:=Vector2.ZERO
		for key in _held:direction+=_held[key]
		pan(-direction.normalized()*650.*dt)
	if zoom==target_zoom and offset==target_offset:return false
	var blend:=1.-exp((-38. if panning else -17.)*dt)
	var old:=Map.pixels(zoom)
	zoom=lerpf(zoom,target_zoom,blend)
	var delta_px:=Map.pixels(target_zoom)-old
	var ty:float=(Map.pixels(zoom).y-old.y)/delta_px.y if absf(delta_px.y)>.001 else blend
	offset=Vector2(lerpf(offset.x,target_offset.x,blend),lerpf(offset.y,target_offset.y,clampf(ty,0.,1.)))
	if absf(target_zoom-zoom)<.0002 and target_offset.distance_squared_to(offset)<.01:
		zoom=target_zoom
		offset=target_offset
	Map.magnification=zoom
	Map.translation=offset
	return true
