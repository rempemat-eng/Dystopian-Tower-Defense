extends SceneTree
## Use the real title, guide, shop and checkpoint API. Only the traffic is
## omitted for the fast clear fixture. Whole runs live in matrix_test.gd.
const G=preload("res://src/game.gd")
var app
var checks:=0
var failed:=0

func check(ok:bool,detail:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(detail)

func key(code:Key):
	var e:=InputEventKey.new()
	e.keycode=code
	e.pressed=true
	root.push_input(e,true)
	e.pressed=false
	root.push_input(e,true)

func _initialize():
	call_deferred("run")

func finish():
	app.tutor.close()
	app.game.phase="wave"
	app.game.wave=10
	app.game._cursor=app.game.waves.back().formation.length()
	app._process(.05)

func run():
	app=preload("res://main.tscn").instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.sound.mute(true)
	await process_frame
	await process_frame
	var p=app.profile
	check(not p.seen_intro and app.overlay.controls.begin_line.position.y<app.overlay.controls.regional.position.y,"Direct first dispatch above route")
	app.action("help")
	check(app.guide and app.guide.entries.is_empty(),"Unvisited title cannot reveal entries")
	key(KEY_ESCAPE)
	check(app.modal=="menu" and not app.guide,"Guide key never launches a game")
	# The Classic profile owns discovery, its checkpoint and the old ending.
	# The title now starts the linked profile, verified by the line tests.
	app.action("play")
	check(app.game.stop==0 and p.seen_intro and app.lesson=="place","Classic starts the placement exercise")
	check(p.knows("t:repeater") and p.knows("e:Spillway") and not p.knows("v:bike"),"Only supplied equipment recorded")
	app.action("comb")
	app.click(G.Map.screen(app.game.map.sites[2]))
	check(p.knows("t:comb") and not p.knows("b:comb:0"),"Building keeps branches sealed")
	app.selected=1
	app.action("alternate")
	check(p.knows("b:repeater:1") and not p.knows("b:repeater:0"),"Only the fitted branch opens")
	app.action("launch")
	app._process(.1)
	check(p.knows("v:bike") and not p.knows("v:boss"),"Dispatch reveals only vehicles that arrived")
	var at:float=app.game.enemies[0].age
	key(KEY_L)
	app._process(.1)
	check(app.guide and app.game.enemies[0].age==at and "v:bike" in app.guide.entries,"Browsing freezes traffic and shows new sightings")
	key(KEY_L)
	check(app.modal=="" and not app.guide,"Close back to battle")
	app.action("pause")
	app.action("menu")
	app.action("leave_now")
	app.action("route")
	app.action("challenge")
	check(not app.challenge,"Challenge unavailable before clear")
	for i in 4:
		p.set_lesson_complete(i)
		app.new_run(false,[i,1,0])
		var g:G=app.game
		check(g.map.star_water==[10,11,11,13][i],"Reserve calibrated against the local service goal")
		var hard:=G.new(i,2)
		var gear:=g.map.equipment
		check(gear.late_from==[9,7,6,6][i] and is_equal_approx(gear.late_hp,[1.03,1.08,1.075,1.09][i]),"Late escort contracts")
		check(("W%d+"%gear.late_from) in gear.hard_rule and ("+%s%%"%String.num((gear.late_hp-1.)*100.,1).trim_suffix(".0")) in gear.hard_rule,"Briefing states actual Drought ramp")
		for wave in g.waves.size():
			var expected:float=gear.late_hp if wave+1>=gear.late_from else 1.
			check(is_equal_approx(hard.waves[wave].scale/g.waves[wave].scale,expected),"No early or double escort increase")
		var star:=G.new(i)
		star.phase="won"
		star.wave=10
		star.pickups.saved=star.map.goal
		star.water=star.map.star_water
		check(star.run_summary().stars==3,"Water star is inclusive")
		star.water-=1
		check(star.run_summary().stars==2,"A short delivery costs one star")
		# The Cut was tightened to 92–100% on the existing road. Pin all
		# ten dispatches rather than checking only a stale opening value.
		var relief:=G.new(i,0)
		var first:float=[.53,.92,.75,.90][i]
		var end:float=[.53,1.,.90,.99][i]
		for wave in 10:
			var factor:=lerpf(first,end,[0.,0.,0.,0.,0.,0.,.25,.5,.75,1.][wave])
			check(is_equal_approx(relief.waves[wave].scale,g.waves[wave].scale*factor),
				"Relief pressure on %s wave %d"%[g.map.title,wave+1])
		if i==0:
			g.pickups.saved=g.map.goal
			g.ledger.salvage=g.pickups.saved*18
		else:
			var tool:String=["","FAN","CRANE","PUMP"][i]
			check(p.knows("e:"+tool),"Local tool discovered")
		var boss:=g._make_enemy(g.convoy.X,1)
		g._kill(boss)
		app._process(0.)
		check(p.knows("v:"+boss.get("machine","boss")),"Short lived boss discovery survives removal")
		finish()
		check(p.can_challenge(i) and app.modal=="won","Result banked before story")
		if i==3:
			check(app.ending and p.seen_ending,"Water reaches the sea")
			for page in 4:
				check(app.ending.page==page,"Illustration or credit plate "+str(page))
				key(KEY_SPACE)
			check(not app.ending and app.modal=="won","Return to the Works result")
		else:check(not app.ending,"No early ending")
		app.action("route")
		app.action("stop"+str(i))
		app.action("challenge")
		check(app.challenge,"Select unlocked restriction")
		var stars:int=p.total_stars()
		app.action("shop")
		app.action("fit"+str(mini(5,stars/2)))
		app.action("resume")
		app.action("depart")
		if i==0:
			app.action("pause")
			app.action("menu")
			app.action("leave_now")
			app.action("route")
			app.action("stop1")
			app.action("resume")
			app.action("continue")
			check(app.game.challenge and app.game.stop==0,"Continue preserves the saved challenge")
			check(app.stop==1 and not app.challenge,"A saved challenge cannot lock or alter another departure")
		g=app.game
		check(g.challenge and g.stop==i and g.fitting==mini(5,stars/2) and p.restore().challenge,"Constraint survives workshop and checkpoint")
		match i:
			0:
				g._place(Vector2(-14,0),"winch")
				check(not g.toggle_reel(2) and not g.toggle_sweep(),"Manual quota blocks both automations")
				var miss:=G.new(0,0,0,{},true)
				miss.wave=10
				miss.pickups.saved=miss.map.equipment.quota-1
				miss._finish_wave()
				check(miss.phase=="lost" and miss.water>0 and not miss.sweep,"Missing quota loses even on Relief")
				g.pickups.saved=g.map.equipment.quota
				g.ledger.salvage=g.pickups.saved*18
			1:check(not g.aim_fan(.5),"Fan remains fixed")
			2:check(not g.can_build(g.map.sites[1]) and g.can_build(g.map.sites[2]),"Only pad two closed")
			3:
				g.start_wave()
				check(not g.rules.pump(g,1) and g.rules.tool_status(g)=="LOCKED","No pump")
		finish()
		check(p.challenge_wins(i)==1 and p.total_stars()==stars and not app.ending,"Independent challenge score and no repeat ending")
		app.action("route")
		await process_frame
	check(p.total_stars()==12 and p.can_fit(5),"All stops and all workshop tiers")
	app.action("stop0")
	app.action("shop")
	app.action("fit4")
	app.action("resume")
	check(app.fitting==4,"Quick winch fits on the regular Pass")
	app.action("challenge")
	app.action("shop")
	app.action("fit4")
	check(app.fitting==0 and app.fitting_blocked(4),"No dead fitting during a manual-only challenge")
	app.action("resume")
	app.action("resume")
	app.action("credits")
	check(app.ending and app.ending.page==0,"Harbour replay from title")
	key(KEY_ESCAPE)
	key(KEY_ESCAPE)
	check(not app.ending and app.modal=="menu","Skip to credits then close")
	print("Completed line: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
