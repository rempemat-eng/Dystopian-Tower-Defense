extends "res://src/regional/canal/play.gd"
const YardCamera=preload("res://test/frontier/yard_camera.gd")
var grid:=PackedStringArray()
var folder:=""

func _initialize():
	YardCamera.prepare(self)

func _boot():
	if not folder:
		super()
		return
	root.size=HD
	_mount_yard()
	await YardCamera.capture(self)

func shot(filename:String,hide_ui:=false):
	await YardCamera.shot(self,filename,hide_ui)

func samples():
	g.build(Layout.PLOTS[1],"gang")
	g.build(Layout.PLOTS[6],"repeater")
	g.start_wave()
	for i in 410:
		tick(.1)
		if g.map.traffic.fraction>.39 and g.map.traffic.taking>0:break
	await shot("Ropewalk.png")
	goto(Vector2(-2.1,-2.81),1.65)
	await shot("Transfer.png")
