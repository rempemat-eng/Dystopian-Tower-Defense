extends "res://src/regional/yard.gd"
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

func samples():await shot("Fit.png")
