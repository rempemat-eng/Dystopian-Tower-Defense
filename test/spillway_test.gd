extends SceneTree
## The same illuminated, clickable castings must work on every dispatch.
const Game=preload("res://src/game.gd")
const Guide=preload("res://src/soft_ground.gd")
const Map=preload("res://src/map.gd")
const Commission=preload("res://src/regional/line/commission.gd")
const Desks=preload("res://test/frontier/relief/order.gd").DESKS
var checks:=0
var failed:=0

func check(ok:bool,note:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(note)

func _initialize():
	call_deferred("run")

func run():
	var book:=Commission.Book.new(false)
	for i in 8:
		var id:String=book.IDS[i]
		var g:Game=Game.new(i) if i<4 else Desks[id].make(1)
		check(Commission.issue(g,book,i),id+" dispatch")
		check(not g.spill_ready() and g.start_wave() and g.spill_ready(),id+" opens on dispatch")
		for index in g.map.SPILL_SITES:
			var b:=Guide.Batch.new()
			Guide.grate(b,g.map,index)
			var target:Vector2=g.map.road[index]
			check(b.colors.has(Guide.BLUE) and b.colors.has(Guide.DROP),id+" blue surround and painted drop")
			for angle in [29,35,48]:
				Map.pitch=deg_to_rad(angle)
				var valid:=true
				for v in b.verts:
					if g.map.valve(Map.projected_foot(v))!=index:valid=false
				check(valid,id+" whole casting targets its own valve at "+str(angle))
			var before:=g.water
			check(g.use_spill(target) and not g.spill_ready(),id+" grate can be used once")
			check(g.spill.radius>g.spill_radius(false) and g.spill.duration==2.*g.spill_seconds(false),id+" bigger, twice as long")
			check(not g.use_spill(target),id+" cannot use a spent grate")
			g.water=before
			g.charged=true
			g.drawn_this_wave=0
		g.drawn_this_wave=g.wave_limit()
		check(not g.spill_ready(),id+" exhausted allowance")
		g.drawn_this_wave=0
		g.water=g.spill_cost()
		check(not g.spill_ready(),id+" last unit protected")
		book.results[id]={"Standard":Vector2i(2,12)}
	Map.pitch=deg_to_rad(35.)
	var rigs:=preload("res://src/rigs.gd").new()
	root.add_child(rigs)
	var game:=Game.new()
	rigs.sync(game,0.)
	var initial:ArrayMesh=rigs.pass_signs.get_child(0).mesh
	var count:=initial.surface_get_array_len(0)
	check(not rigs.grate_lights.visible,"Unlit between waves")
	# A single live session can change from classic to campaign. This
	# also exercises the extra draw on top of a retained terrain plate.
	Commission.issue(game,book,0)
	rigs.sun.shadow_enabled=false
	rigs.set_quality(0)
	rigs.sync(game,0.)
	check(rigs.pass_signs.get_child(0).mesh.surface_get_array_len(0)<count,"Commission removes the actual classic hatches")
	var plate:=rigs.plate
	game.start_wave()
	rigs.sync(game,0.)
	check(rigs.grate_lights.is_visible_in_tree() and plate!=null and rigs.plate==plate,"Lamp live above retained terrain")
	var valve:int=game.map.SPILL_SITES[0]
	check(game.use_spill(game.map.road[valve]),"Select the casting")
	rigs.sync(game,.02)
	check(not rigs.grate_lights.visible and plate==rigs.plate,"Release switches off lamps without a bake")
	rigs.sync(Game.new(),0.)
	check(rigs.pass_signs.get_child(0).mesh.surface_get_array_len(0)==count,"New Quick play shift restores signed galleries")
	rigs.free()
	print("Spillway: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
