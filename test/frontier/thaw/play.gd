extends "res://src/regional/thaw/play.gd"
const Order=preload("res://test/frontier/thaw/order.gd")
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
	# First dispatch from the same starting stock as the player.
	Order.issue(g,0)
	tick(0.)
	if "--valves-only" in OS.get_cmdline_user_args():
		await highlights()
		return
	await shot("BoilerWatch.png")
	g.start_wave()
	for i in 106:
		Order.attend(g)
		g.step(.1)
		elapsed+=.1
		g.events.clear()
	tick(0.)
	await shot("North.png")
	goto(Vector2(12.,-5.),1.65)
	await shot("Cinder.png")
	if "--returns" in OS.get_cmdline_user_args():await highlights()

# For review only. Continue the same legal order, catching a service job
# and the boiler at their actual stops. The player can make either view.
func highlights():
	var van:=false
	while g.phase in ["wave","build"]:
		if g.phase=="build":
			g.clear_yard()
			Order.issue(g,0)
			if not g.start_wave():break
		Order.attend(g)
		g.step(.1)
		elapsed+=.1
		var shot_id:=""
		for cab in g.enemies:
			if not cab.get("working",false):continue
			if not van and cab.type=="flush" and cab.valve<=1.6:
				van=true
				shot_id="Valve"
				goto(Vector2(11.9,-6.8),3.)
			if cab.type=="boiler":
				shot_id="Boiler"
				goto(Vector2(-4.,.25),2.6)
		if shot_id:
			show_step(.1)
			rigs.render_target_update_mode=SubViewport.UPDATE_ONCE
			await shot(shot_id+".png")
			if shot_id=="Boiler" and van:return
		g.events.clear()
	push_error("Missing one of the two valve witnesses")
	quit(1)
