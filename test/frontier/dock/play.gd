extends "res://src/regional/dock/play.gd"
const Order=preload("res://test/frontier/dock/order.gd")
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
	var picked:=false
	var brake:=false
	for index in g.waves.size():
		if g.phase!="build":break
		g.clear_yard()
		Order.issue(g,0)
		tick(0.)
		if not g.start_wave():break
		for step in 1600:
			Order.attend(g)
			g.step(.1)
			elapsed+=.1
			var cab:Dictionary=g.rules.passenger(g)
			if not picked and cab and g.rules.fraction>.49 and g.rules.fraction<.75:
				goto(Vector2.ZERO,1.)
				show_step(.1)
				await shot("Dock.png")
				goto(Vector2(-5.,.8),2.72)
				show_step(.1)
				await shot("Lift.png")
				picked=true
				if "--quick" in OS.get_cmdline_user_args():return
			elif not brake and cab and cab.type=="shop" and cab.warning>0.:
				goto(Vector2(-5.,.77),2.5)
				show_step(.1)
				await shot("Workshop.png")
				brake=true
			g.events.clear()
			if g.phase!="wave":break
