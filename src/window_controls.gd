extends RefCounted

static func hint(mac:=OS.get_name()=="macOS")->String:
	return "Ctrl + Cmd + F" if mac else "F11"

static func matches(event:InputEvent,mac:=OS.get_name()=="macOS")->bool:
	if not event is InputEventKey or not event.pressed or event.echo or event.alt_pressed or event.shift_pressed:return false
	if mac:return event.keycode==KEY_F and event.meta_pressed and event.ctrl_pressed
	return event.keycode==KEY_F11 and not event.meta_pressed and not event.ctrl_pressed

static func set_mode(window:Window,full:bool):
	if DisplayServer.get_name()=="headless":return
	if full:
		if window.mode!=Window.MODE_FULLSCREEN:window.mode=Window.MODE_FULLSCREEN
	elif window.mode in [Window.MODE_FULLSCREEN,Window.MODE_EXCLUSIVE_FULLSCREEN]:
		window.mode=Window.MODE_MAXIMIZED
