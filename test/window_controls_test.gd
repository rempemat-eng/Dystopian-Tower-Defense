extends SceneTree
const Controls=preload("res://src/window_controls.gd")
func _initialize():
	var failures:=0
	var count:=0
	var e:=InputEventKey.new()
	for key in [KEY_F11,KEY_F]:
		e.keycode=key
		for bits in 64:
			e.meta_pressed=bool(bits&1)
			e.ctrl_pressed=bool(bits&2)
			e.shift_pressed=bool(bits&4)
			e.alt_pressed=bool(bits&8)
			e.echo=bool(bits&16)
			e.pressed=bool(bits&32)
			for mac in [true,false]:
				if Controls.matches(e,mac)!=((bits==35 and key==KEY_F) if mac else (bits==32 and key==KEY_F11)):failures+=1
				count+=1
	if Controls.hint(true)!="Ctrl + Cmd + F" or Controls.hint(false)!="F11":failures+=1
	if ProjectSettings.get_setting("display/window/size/mode")!=Window.MODE_MAXIMIZED:failures+=1
	print("Window controls: ",count+2," checks, ",failures," failed")
	quit(int(failures>0))
