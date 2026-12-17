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
	occupied.clear()
	tier=app.preset
	var g:Game=app.g
	_surface(g.map.palette)
	_survey(g)
	if app.hud_visible and g.tag_mode!=2:
		app.signals.reserve_plate_space(occupied,g)
		preload("res://src/stage_plate.gd").paint(self,g)
	if g.spill:_wash(g)
	RoadKit.paint(self,g)
	_drivers.clear()
	for e in g.enemies:
		_dust(e,app.elapsed)
		_damage(e,app.elapsed)
		if e.get("burn",0.)>0.:_embers(e,app.elapsed)
		if e.type=="scrapper" and (e.hook!=-1 or e.tow!=-1):_drivers[e.id]=e
	for w in g.wrecks:
		# A severed water cart has no burning engine at the cut point.
		if not w.get("cart",false):_smoke(w,app.elapsed)
	for fx in app.slips:
		var p:=_point(fx)
		if fx.kind=="shot" and not fx.get("jump",false):
			var shift:Vector3=app.rigs.footing_offset(fx.type,Vector2(fx.x,fx.z))
			p+=Vector2(shift.x,shift.z)*Map.pixels()-Map.lift(shift.y)
		var t:float=fx.age/fx.duration
		match fx.kind:
			"shot":
				if fx.type in Game.TYPES or fx.type in ["blade","nest"]:_shot(fx,p,t)
			"act":_work(fx,t)
			"impact":
				if fx.type=="mortar":_shell_cloud(p,fx.age,_pressure(p),Chips.seed_for(fx.x,fx.z))
				else:_shock(p,t,fx.radius,_pressure(p))
			"detonate","breach":RoadKit.end_effect(self,fx,p)
			"kill":_blast(p,t,_impact_lift(fx),Chips.seed_for(fx.x,fx.z))
			"salvage":_pickup(fx,p,t)
			"build","upgrade","sell":_construction(p,fx.kind,t)
			"shunt":_bumper(p,t,fx.get("angle",0.))
			"drop":_snap(p,t)
		if fx.kind in Game.Spells.IDS and app.hud_visible:_reward(fx)
