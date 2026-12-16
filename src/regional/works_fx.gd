extends "res://src/fx.gd"
## Keep physical effects in Clear photographs. The isolated player supplies
## local signs, flight strips and instruments independently of the route.
func _ready():
	super._ready()
	app=get_tree()
	flights.hide()
	set_process(false)

func _draw():
	if not app.g:return
	_edge.half_pixel=.5/maxf(.5,get_screen_transform().get_scale().x)
	_particles=0
	tier=app.preset
	var g:Game=app.g
	_surface(g.map.palette)
	_survey(g)
	if g.spill:_wash(g.spill,app.elapsed)
	_drivers.clear()
	for e in g.enemies:
		_dust(e,app.elapsed)
		if e.get("burn",0.)>0.:_embers(e,app.elapsed)
		if e.type=="scrapper" and (e.hook!=-1 or e.tow!=-1):_drivers[e.id]=e
	for w in g.wrecks:
		# A severed water cart has no burning engine at the cut point.
		if not w.get("cart",false):_smoke(w,app.elapsed)
	for fx in app.slips:
		var p:=_point(fx)
		var t:float=fx.age/fx.duration
		match fx.kind:
			"shot":
				if fx.type in Game.TYPES or fx.type in ["blade","nest"]:_shot(fx,p,t)
			"act":_work(fx,t)
			"impact":_shock(p,t,fx.radius,_pressure(p))
			"kill":_blast(p,t,_impact_lift(fx),Chips.seed_for(fx.x,fx.z))
			"salvage":_pickup(fx,p,t)
			"build","upgrade","sell":_construction(p,fx.kind,t)
			"drop":_snap(p,t)
			"spill":_splash(p,t,_wash_radius(g.spill))
	# Live attachments outlast the impact event. Keep them in Clear views.
	_live_tethers(g)
	for w in g.wrecks:
		_reel_line(w)
		if _drivers.has(w.owner):_cable(w,_drivers[w.owner],app.elapsed)
