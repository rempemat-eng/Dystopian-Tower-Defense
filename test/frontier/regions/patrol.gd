extends "res://test/frontier/yard.gd"
## Unedited 300% views from a Standard order. No injected crews, vehicles,
## cash, lifted visibility or manually posed axles.
const Dock=preload("res://test/frontier/dock/definition.gd")
const Snow=preload("res://test/frontier/thaw/register.gd")
var wharf:bool
var courier:=false
var order:GDScript

func _initialize():
	var args:=OS.get_cmdline_user_args()
	if args.size()<2 or args[1] not in ["dock","thaw"]:
		push_error("Expected output folder and dock or thaw")
		quit(1)
		return
	wharf=args[1]=="dock"
	courier="--runner" in args
	super()

func make_game()->Game:
	order=preload("res://test/frontier/dock/order.gd") if wharf else preload("res://test/frontier/thaw/order.gd")
	return Dock.make(difficulty) if wharf else Snow.make(difficulty)

func view(at:Vector2,what:String):
	goto(at,3.)
	show_step(.1)
	rigs.render_target_update_mode=SubViewport.UPDATE_ONCE
	await shot(g.map.id+"-"+what+".png",true)

func samples():
	var picked:=false
	var watch:=false
	for wave in 3:
		if g.phase!="build":break
		g.clear_yard()
		order.issue(g,0)
		tick(0.)
		if not g.start_wave():break
		for step in 1600:
			order.attend(g)
			g.step(.1)
			elapsed+=.1
			if wave==0 and courier:
				for cab in g.enemies:
					if cab.type=="bike" and cab.x>=(-7.1 if wharf else 7.8):
						await view(g._point(cab)+Vector2(.8,.95),"Runner")
						return
			if wave==2 and not courier:
				for cab in g.enemies:
					if not picked and cab.type=="scrapper" and cab.x>=(-11.1 if wharf else -9.8):
						await view(g._point(cab)+Vector2(1.3,-.3),"Road")
						picked=true
					if not watch and cab.type=="hauler" and cab.x>=(5.5 if wharf else 12.5):
						await view(Vector2(8.6,-.25) if wharf else Vector2(13.,-5.3),"Watch")
						watch=true
					if picked and watch:return
			g.events.clear()
			if g.phase!="wave":break
	push_error("Vehicle missed its survey mark")
	quit(1)
	await process_frame
