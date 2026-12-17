extends SceneTree
## Replay a dispatch twice. A refund, a spill or a lost final wave must not
## copy anything into the next attempt or destroy a previous receipt.
const Matrix=preload("res://test/frontier/line/west_matrix.gd")
const Issue=preload("res://src/regional/line/commission.gd")
const Stage=preload("res://src/regional/line/linked.gd")
const Save=preload("res://src/wave_start.gd")
const Extra:=[preload("res://src/regional/canal/definition.gd"),
	preload("res://src/regional/mill/register.gd"),preload("res://src/regional/dock/definition.gd"),
	preload("res://src/regional/thaw/register.gd")]
var failed:=0
var checks:=0

func check(ok:bool,why:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(why)

func _initialize():
	call_deferred("exercise")

func check_ram(mode:int)->int:
	var g:=Matrix.Game.new(0,mode)
	var tag:String=Matrix.Book.MODES[mode]+" Toll collector"
	var cap:int=[4,6,5][mode]
	var seconds:float=[4.5,3.4,2.5][mode]
	check(Issue.issue(g,Matrix.Book.new(false),0),tag+" campaign issue")
	var hud:=preload("res://src/hud.gd").new()
	hud.game=g
	g.wave=8
	check("Guard the last bend" in hud.lesson_tip() and "press B" not in hud.lesson_tip(),tag+" teach a defence without spells")
	g.wave=9
	check(("%d water"%cap) in hud.lesson_tip(),tag+" advance warning")
	g.wave=10
	var hp:=roundi(g.convoy.X.hp*g.dispatch().scale)
	for interrupt in [true,false]:
		check(g.start_wave(),tag+" launch")
		var cab:=g._make_enemy(g.convoy.X,hp)
		check(cab.damage==cap and hud.arrival_load(g.convoy.X)==cap,tag+" forecast agrees with cab")
		cab.distance=cab.get("drought_line",cab.toll_line)
		g._position(cab)
		g._boss(cab)
		check(g.charging_ram()==cab and cab.warning==seconds and cab.warning_seconds==seconds,tag+" charge countdown")
		for tick in range(1,roundi(seconds/g.TICK)):g._boss(cab)
		check(g.charging_ram()==cab and hud.spill_status()=="STOP RAM",tag+" prompt through final tick")
		var expected:=cap
		if interrupt:
			var held:=g.water
			var funds:=g.scrap
			check(g.use_spill(Vector2(cab.x,cab.z)) and not g.charging_ram() and not cab.rush,tag+" last tick interrupt")
			check(g.water==held and g.scrap==funds-g.spill_cost(),tag+" pay for interrupt in scrap")
		else:
			g._boss(cab)
			check(not g.charging_ram() and cab.rush>0.,tag+" release closes B window")
			g._wash(cab)
			check(cab.rush>0.,tag+" late wash cannot stop a committed ram")
		var before:=g.water
		cab.distance=g.map.distances.back()
		g._departures()
		check(before-g.water==expected and g.events.back().lost==expected,tag+" debit and receipt")
		# Restore the same full depot and release for the next attempt.
		if interrupt:
			g=Matrix.Game.new(0,mode)
			check(Issue.issue(g,Matrix.Book.new(false),0),tag+" fresh shift")
			hud.game=g
			g.wave=10
	hud.free()
	return hp

# Inspect the text actually drawn. A previous check of lesson_tip() alone
# missed an early return that suppressed the tip after dispatch.
func check_spill(app):
	var g:Matrix.Game=app.game
	var hud=app.overlay
	var captions:=[]
	hud.text_probe=func(_face,_at,text,_align,_width,_size,_zone):captions.append(text)
	g.wave=4
	var checkpoint:=Save.new()
	checkpoint.take(g,0.)
	check(g.start_wave(),"Spillway teaching wave")
	var advice:String=hud.lesson_tip()
	check("Click the road" in advice and "scrap" in advice and "B" in advice,"Wave four teaches the Spillway on ordinary road")
	hud.queue_redraw()
	for frame in 2:await process_frame
	check(advice in captions,"The live tip reaches the dispatch strip")
	captions.clear()
	var key:=InputEventKey.new()
	key.keycode=KEY_B
	key.pressed=true
	app._input(key)
	var at:Vector2=g.map.road[g.map.road.size()/2]
	app.cursor=Matrix.Game.Map.screen(at)+app.layer.position
	hud.queue_redraw()
	for frame in 2:await process_frame
	check(app.spilling and captions.any(func(text):return "Click the road" in text and "scrap" in text and "cancel" in text),"Aim uses the road and names the cancel key")
	var held:=g.water
	var funds:=g.scrap
	app.click(app.cursor)
	check(g.water==held and g.scrap==funds-g.spill_cost(),"Teaching the Spillway spends scrap only")
	check(not hud.can_spill() and hud.lesson_tip()=="" and "Ready in" in hud.spell_hint("spill"),"Spent spills hide the active tip")
	check(g.spill.radius==g.spill_radius() and g.spill.duration==g.spill_seconds(),"Spills always use the issue fittings")
	check(Vector2(g.spill.x,g.spill.z).is_equal_approx(at),"Spill centred on the road click")
	hud.text_probe=Callable()
	check(checkpoint.restore(g),"Restore the test watch")

func exercise():
	var prior:=0
	for mode in 3:
		var hp:=check_ram(mode)
		check(hp>prior,"The Toll collector has more health on harder shifts")
		print("Toll collector / ",Matrix.Book.MODES[mode]," / ",hp," HP")
		prior=hp
	var records:=Matrix.Book.new(false)
	for index in Matrix.Book.IDS.size():
		var g:Matrix.Game
		if index<4:g=Matrix.Game.new(index,1)
		elif index<8:g=Extra[index-4].make(1)
		else:g=load("res://src/regional/%s/register.gd"%Matrix.Book.IDS[index]).make(1)
		var name:String=g.map.title
		check(Issue.issue(g,records,index),name+" issue")
		var save:=Save.new()
		var cash:=g.scrap
		var stock:=g.water
		var towers:=g.towers.size()
		for fail in [false,true]:
			save.take(g,154.)
			check(g.start_wave() and save.ready(g),name+" start")
			g.step(.5)
			g._place(g.map.start_site,"repeater")
			g.ledger.sales+=20
			g.scrap+=20
			g.charged=false
			g.water=0
			if fail:g.phase="lost"
			check(save.restore(g) and not save.restore(g),name+" restore exactly once")
			check(g.water==stock and g.scrap==cash and g.ledger.sales==0 and g.charged,name+" no double credit")
			check(g.phase=="build" and g.towers.size()==towers and not g.enemies and not g.pending and not g.events,name+" no stale actors")
			check(g.wave==1 and save.clock==154.,name+" same time")
		save.take(g,0.)
		g.phase="won"
		check(not save.restore(g),name+" wins stay final")
		records.results[Matrix.Book.IDS[index]]={Matrix.Book.CAMPAIGN:Vector2i(1,1)}
	var app:=Stage.new()
	app.commission=func(g,short):Issue.issue(g,Matrix.Book.new(false),0,short)
	root.add_child(app)
	app.set_process(false)
	app.sound.mute(true)
	app.profile.set_lesson_complete(0)
	app.new_run()
	var g:=app.game
	var hud:=app.overlay
	hud.game=g
	await check_spill(app)
	g._place(g.map.start_site,"repeater")
	var post:Dictionary=g.towers.back()
	check("7 to 14" in hud.refit_benefit(post,0) and "3× faster" in hud.refit_benefit(post,1),"Different Ratchet refits")
	check("+" in hud.refit_delta(post,0),"Signed gains against current post")
	g._place(g.map.start_site,"mortar")
	post=g.towers.back()
	check("Bigger blast" in hud.refit_benefit(post,0) and "Augers" in hud.refit_benefit(post,1),"Different Stovepipe refits")
	var jobs=g.TYPES.keys()+g.postings.specs.keys()
	check(jobs.size()==preload("res://src/regional/line/trade.gd").KEYS.size()-g.Siege.BASE.size(),"All legacy crews and archived posts in refit comparison")
	for job in jobs:
		var issued=g.tower_stats(job,1)
		issued.type=job
		issued.level=1
		var q=g.tower_stats(job,2,0)
		var e=g.tower_stats(job,2,1)
		check(q.damage!=e.damage or q.rate!=e.rate or q.range!=e.range,job+" changes a live stat")
		check(hud.refit_delta(issued,0)!=hud.refit_delta(issued,1),job+" gains differ on screen")
		for b in 2:
			var help=hud.refit_benefit(issued,b)
			check(" ms" not in help and " m " not in help and "°" not in help,job+" uses player terms")
	check(g.tower_stats("mortar",2,0).max_damage==roundi(90.*g.JAM_MULTIPLIER),"Crowd hit follows actual damage")
	check(g.tower_stats("repeater",2,1).range==4.8 and g.tower_stats("repeater",2,0).rate==4.65,"Reach versus sustained fire")
	g.wave=10
	var purse:=g.scrap
	g.scrap=249
	check(hud.ready_refit().is_empty(),"Below the spending threshold")
	g.scrap=1070
	var offered:=hud.ready_refit()
	check(not offered.is_empty() and offered.upgrade_cost<=g.scrap and g.tower_spec(offered.type).name in hud.idle_tip(),"Wave ten suggests a specific upgrade")
	app.action("view_refit")
	check(app.selected==offered.id and g.scrap==1070 and offered.level==1,"Ticket selects without charging scrap")
	app.cancel()
	g.scrap=purse
	var stock:=g.water
	for lost in [false,true]:
		app.action("launch")
		var cab:=g._make_enemy(g.convoy.X,1200)
		check(cab.damage==6,"Max Standard depot take")
		cab.distance=cab.toll_line
		g._position(cab)
		g._boss(cab)
		check(g.charging_ram()==cab and cab.warning>=3. and g._drive(cab)==0.,"Brake in front of crews")
		post=g.towers.back()
		post.x=cab.x-3.
		post.z=cab.z
		check(g._target(post)==cab,"Smart direct fire can engage a halted cab")
		app.action("spill")
		check(not g.charging_ram() and not g.spell_ready("spill") and g.water==stock and g.scrap==purse-g.spill_cost() and not app.spilling,"Spill key directly arrests the charge")
		if lost:
			g.phase="lost"
			g.water=0
			app.modal="lost"
		else:app.action("pause")
		check(app.can_retry_wave(),"Retry offered")
		if lost:app.action("retry_wave")
		else:
			var shortcut:=InputEventKey.new()
			shortcut.pressed=true
			shortcut.keycode=KEY_Y
			app._input(shortcut)
		check(app.modal=="" and g.wave==10 and g.phase=="build" and g.water==stock and g.charged and not g.enemies,"Reopen wave ten preparation")
	app.free()
	print("Playtest: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
