extends SceneTree
const Game=preload("res://src/game.gd")
const Auger=preload("res://src/auger.gd")
const Rewind=preload("res://src/wave_start.gd")
const Canal=preload("res://src/regional/canal/definition.gd")
const Dock=preload("res://src/regional/dock/definition.gd")
var checks:=0
var failed:=0

func check(ok:bool,what:String):
	checks+=1
	if not ok:
		push_error(what)
		failed+=1

func run(g:Game)->Game:
	g.towers.clear()
	g.scrap=500
	g.start_wave()
	g._spawn_in=120.
	return g

func unit(g:Game,key:String,d:float,hp:=100)->Dictionary:
	var e:=g._make_enemy(Game.CONVOY[key],hp)
	e.distance=d
	g._position(e)
	return e

func tap(g:Game,e:Dictionary,damage:int):
	g._hit({"id":1,"type":"repeater"},e,damage,false)

const Water=preload("res://src/flood_fx.gd")
const Winter=preload("res://src/regional/thaw/register.gd")
const Mill=preload("res://src/regional/mill/register.gd")

func _verge_widths():
	var f:=Water.new()
	check(Water.BANK>Water.KERB,"Spray has space to soak the verge")
	var world:=Node3D.new()
	f._setup({"world":world})
	for game in [Game.new(),Game.new(1),Game.new(2),Game.new(3),Canal.make(1),Mill.make(1),Dock.make(1),Winter.make(1)]:
		var bank:=0
		var rail:=0
		for i in range(0,game.map.route(0).size(),15):
			var c:Vector2=game.map.route(0)[i]
			game.spill={"x":c.x,"z":c.y,"height":game.spill_height(c),"radius":2.4}
			f._pour=game.spill
			f._pool(game,c)
			if not f.sheet.mesh:continue
			var mesh:=f.sheet.mesh.surface_get_arrays(0)
			for coords in mesh[Mesh.ARRAY_TEX_UV]:
				if coords.y > .5:
					check(is_equal_approx(absf(coords.x),Water.BANK),"edge clearance")
					bank+=1
				else:
					check(is_equal_approx(absf(coords.x),Water.KERB),"deck clearance")
					rail+=1
		check(bank>0,"Solid ground")
		if game.map.id in ["dock","coast","canal"]:check(rail>0,"Rails")
	world.free()

func _initialize():
	quit(1)
	_verge_widths()
	for two in [false,true]:
		var g:=run(Game.new())
		g.auger_twice=two
		var e:=unit(g,"c",14.)
		tap(g,e,32 if two else 49)
		check(not e.burrowed,"Surface just before first threshold")
		tap(g,e,1)
		check(e.burrowed and e.digs==1,"Trigger exactly at first threshold")
		var hp:int=e.hp
		tap(g,e,50)
		check(e.hp==hp,"Ordinary fire cannot follow")
		var w:=unit(g,"h",16.)
		g._kill(w)
		g.step(1.95)
		check(not g.contested(g.wrecks.front()) and e.burrowed,"No wreck claim below ground")
		g.step(.05)
		check(not e.burrowed and absf(e.distance-19.)<.01 and g.wrecks.size()==1,"Exit after five metres with the wreck intact")
		tap(g,e,hp-33)
		check(e.burrowed==two,"Only the second prototype dives again")
		g.step(2.1)
		check(not e.burrowed and e.digs==(2 if two else 1),"One dive per threshold")
		e.hp=99
		tap(g,e,76)
		check(not e.burrowed,"A repaired drill cannot rearm")
	var g:=run(Game.new())
	g.auger_twice=true
	var drill:=unit(g,"c",g.map.traffic.cuts[0])
	tap(g,drill,80)
	check(not drill.burrowed and drill.dig_due,"Wait inside the crossing")
	g.step(.7)
	check(not drill.burrowed and drill.dig_due,"Wait for the rear tread to clear the crossing")
	g.step(.25)
	check(drill.burrowed,"Dive after leaving the box")
	g.step(4.2)
	check(drill.digs==1 and not drill.burrowed,"A single strike never queues a second run")
	g=run(Game.new())
	g.auger_twice=true
	drill=unit(g,"c",14.)
	tap(g,drill,35)
	g._hit({"id":1,"type":"mortar","branch":1,"level":2},drill,35,false)
	check(drill.dig_used==3 and not drill.dig_due,"A Listening hit spends the second threshold without queuing another dive")
	g.step(2.1)
	drill.hp=60
	tap(g,drill,30)
	check(drill.digs==1 and not drill.burrowed,"Repairs cannot rearm the consumed threshold")
	for site in [Game.new(),Game.new(1),Game.new(2),Game.new(3),Canal.make(1),Dock.make(1)]:
		var e:=unit(site,"c",site.map.distances.back()-4.)
		check(not Auger.clear_run(site.map,e),site.map.id+" cannot enter the depot underground")
		match site.map.id:
			"deadwater":e.distance=site.map.traffic.cuts[1]
			"limekiln":e.distance=site.map.merge+2.
			"salt":e.distance=site.map.distances[site.map.equipment.crossings[0]]
			"coast":e.distance=site.map.distances[316]
			"canal":e.distance=site.map.traffic.near
			"dock":e.distance=26.
		site._position(e)
		check(not Auger.clear_run(site.map,e),site.map.id+" structure blocks digging")
		var edge:float
		match site.map.id:
			"deadwater":edge=site.map.traffic.cuts[1]+1.55
			"limekiln":edge=site.map.merge+Auger.Scale.SCALE_EXIT
			"salt":edge=site.map.distances[site.map.equipment.crossings[0]]+2.55
			"coast":
				# The lower road crosses the elevated arm between controls 6 and 7.
				var centre:float=site.map.distances[6*site.map.STEP]+4.4
				e.distance=centre-4.
				site._position(e)
				check(not Auger.clear_run(site.map,e),"A dive cannot run underneath the flyover")
				edge=centre+1.31
			"canal":edge=site.map.traffic.far+site.map.traffic.HALF_DECK
			"dock":edge=Auger.Lift.MID+Auger.Lift.EDGE
		e.distance=edge+.5
		site._position(e)
		check(not Auger.clear_run(site.map,e),site.map.id+" rear tread stays out of the structure")
		e.distance=edge+1.2
		site._position(e)
		check(Auger.clear_run(site.map,e),site.map.id+" resumes digging beyond the structure")
	g=run(Game.new())
	var p:Vector2=g.map.road[100]
	check(not g.cast_spell("charge",p) and not g.cast_spell("blockade",p),"Progression locks")
	check(not g.cast_spell("unknown",p) and not g.cast_spell("spill",Vector2.INF) and g.scrap==500,"Bad cast costs nothing")
	g.water=1
	check(g.cast_spell("spill",p) and g.water==1 and g.ledger.spent==60 and g.scrap==440,"One reserve and paid cast")
	check(not g.cast_spell("spill",p),"No key-repeat double debit")
	var debris:={"x":p.x,"z":p.y,"height":0.,"value":34}
	check(preload("res://src/road_crews.gd").wet(g,debris),"Pitch pot leaves a flooded wreck intact without requiring a vehicle type")
	debris.x+=8.
	check(not g._wet(debris),"A loose wreck outside the pool can still scorch")
	check(not g._wet({"x":p.x,"z":p.y,"type":"kite"}),"Aircraft above a wet wreck remain dry")
	g.step(27.99)
	check(not g.spill_ready(),"Cooldown runs on the combat clock")
	g.step(.02)
	check(g.spill_ready() and g.cast_spell("spill",p) and g.ledger.spent==120,"Available again after 28 seconds")
	g=run(Game.new(2))
	var here:=unit(g,"h",18.,500)
	var near:=unit(g,"r",19.,500)
	var far:=unit(g,"h",34.,500)
	var air:=unit(g,"k",18.,500)
	air.x=here.x
	air.z=here.z
	check(g.cast_spell("charge",g._point(here)) and g.scrap==420,"Arm a charge")
	for i in 71:Game.Spells.step(g)
	check(here.hp==500 and near.hp==500,"Fuse delays damage")
	Game.Spells.step(g)
	check(here.hp==285 and near.hp==285 and far.hp==500 and air.hp==500,"Cluster, outside and aircraft")
	check(not g.charge and not g.spell_ready("charge") and g.spell_ready("spill"),"Independent clocks")
	g=run(Canal.make(1))
	var leader:=unit(g,"h",10.,900)
	var site:=unit(g,"r",13.)
	p=g._point(site)
	g.enemies.erase(site)
	check(g.cast_spell("blockade",p) and g.scrap==430,"Drag a chassis onto the lane")
	g.step(1.6)
	check(g.blockade and leader.distance<13. and g.blockade.strength<g.blockade.maximum,"Truck brakes and damages barrier")
	g.step(2.5)
	check(not g.blockade and leader.distance>13.,"Heavy breaks the barrier before timeout")
	g._finish_wave()
	check(not g.spell_timers and not g.charge and not g.blockade,"No equipment carried to the next dispatch")
	g=run(Dock.make(1))
	g.spell_levels={"spill":7,"charge":7,"blockade":7}
	check(g.spell_cost("charge")==70 and g.spell_damage()==241 and g.spell_radius("charge")>3.,"Charge upgrades")
	check(g.spell_cost("spill")==53 and g.spill_seconds()>6. and g.spill_radius()>5.,"Spill upgrades")
	var at:=Vector2(-14.,2.15)
	check(g.cast_spell("blockade",at) and g.blockade.maximum>16. and g.blockade.time>5. and g.blockade.height>1.6,"Refitted high-deck barrier")
	check(g.cast_spell("charge",at) and g.cast_spell("spill",at),"Overlapping spells keep separate timers")
	check(g.water==20 and g.ledger.spent==185 and g.scrap==315,"All three casts paid in scrap")
	# A retry restores the dispatch ledger, not a free second chassis.
	g=Canal.make(1)
	g.scrap=400
	var before:=Rewind.new()
	before.take(g,0.)
	check(g.start_wave(),"Funded retry fixture")
	var road:Vector2=g.map.road[70]
	for id in Game.Spells.IDS:
		check(g.cast_spell(id,road),"Paid before retry: "+id)
	check(g.scrap==190 and g.spell_casts.size()==3,"All three paid exactly once")
	check(before.restore(g) and g.scrap==400 and g.phase=="build","Restore money and phase")
	check(not g.spell_timers and not g.spell_casts and not g.charge and not g.blockade and not g.spill,"Restore spell state on retry")
	check(not before.restore(g),"No repeat refund")
	print("Drills and last resorts: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
