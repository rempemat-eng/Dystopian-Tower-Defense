extends SceneTree
## Play the opening using only the public play controls and board clicks.
var Map := preload("res://src/map.gd").new()
var checks:=0
var failures:=0
var app
func _initialize():call_deferred("run")

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		push_error(label)
		failures+=1

func frame():
	app._process(0)
	await process_frame

func run():
	app=preload("res://main.tscn").instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	await frame()
	app.action("settings")
	await frame()
	check(app.modal=="settings","Menu settings")
	app.action("effects_down")
	app.action("music_up")
	check(app.prefs.effects==80 and app.prefs.music==70 and app.sound._music_level==70 and app.sound._effects_level==80,"Volume channels update the mixer independently")
	app.cursor=app.overlay.controls.music.get_center()
	app.action("music")
	check(app.prefs.music==50 and app.prefs.effects==80,"Meter seeks to half")
	app.action("colorblind")
	app.action("scale_up")
	app.action("scale_up")
	check(app.prefs.colorblind and app.prefs.scale==115,"Maximum scale and contrast")
	for i in 3:app.action("scale_down")
	check(app.prefs.scale==90,"Minimum scale")
	app.action("fullscreen")
	check(app.prefs.fullscreen,"Fullscreen preference")
	app.action("fullscreen")
	app.action("resume")
	check(app.modal=="menu","Return to title")
	app.action("play")
	await frame()
	check(app.lesson=="place" and app.has_save and app.save_wave==1,"First-run placement and initial checkpoint")
	app.action("mortar")
	app.click(Map.screen(Map.LAKE))
	check(app.lesson=="place","A refusal leaves the drill active")
	app.cursor=Map.screen(Vector2.ZERO)
	app.click(app.cursor)
	check(app.tutor.refused_site().begins_with(app.notice) and app.notice=="Keep the road clear","The lesson explains the same refusal as the shop")
	var surveyed:Vector2=app.tutor.first_site(app.game.map)
	app.cursor=Map.screen(surveyed)
	check(not app.tutor.refused_site(),"The first legal position restores the original placement hint")
	app.surveyor.goto(surveyed,2.)
	for i in 8:app._process(.1)
	await frame()
	var ring:Vector2=Map.screen(surveyed)
	check(app.surveyor.zoom>1.9 and app.tutor._focus_area.has_point(ring),"Placement ring follows the camera")
	app.click(ring)
	check(app.lesson=="launch" and app.game.scrap==app.game.START_SCRAP-app.game.TYPES.mortar.cost,"Build instruction uses real shop")
	var tower:Dictionary=app.game.towers.back()
	for approach in app.game.map.traffic.cuts:
		var driver:Dictionary=app.game._make_enemy(app.game.convoy.r,1)
		driver.distance=approach
		app.game._position(driver)
		check(app.game._target(tower)==driver,"The marked site covers each trip through the crossing")
		app.game.enemies.erase(driver)
	app.action("pause")
	app.action("settings")
	app.action("resume")
	check(app.modal=="pause","Pause settings back")
	app.action("help")
	app.action("resume")
	check(app.modal=="pause","Pause guide back")
	app.action("menu")
	app.action("play")
	check(app.modal=="confirm","Starting over checks for saved progress")
	app.action("resume")
	app.action("continue")
	check(app.game.towers.size()==2 and app.lesson=="launch","Resume with purchased defenses")
	app.action("launch")
	for i in 720:app._process(.1)
	check(app.game.wave==2 and app.save_wave==2 and app.game.phase=="build","Clean transition to second shop")
	app.selected=1
	app.action("alternate")
	var live=app.game
	var funds:int=live.scrap
	var ledger:Dictionary=live.ledger.duplicate()
	app.surveyor.goto(live.map.DEPOT,3.)
	for i in 8:app._process(.1)
	check(app.surveyor.zoom>2.9,"Tow drill starts from a distant view")
	app.action("launch")
	check(app.surveyor.zoom==1. and app.on_board(app.tutor.aim),"The practice grate returns to view")
	check(app.lesson=="hook" and app.tutor.practicing(),"Wave two opens with tow exercise")
	for i in 12: app._process(.1)
	check(app.tutor.driver.hook>0 and not app.game.wrecks[0].hooked,"Winch actually attaches over time")
	app.action("pause")
	var elapsed:float=app.tutor.age
	app._process(.2)
	check(app.tutor.age==elapsed,"Lesson pauses")
	app.action("resume")
	for i in 40:app._process(.1)
	var lineup:=0
	for count in app.overlay.lineup_counts().values():lineup+=count
	check(lineup==live.remaining,"Practice truck never adds a vehicle to the wave display")
	check(app.lesson=="rescue" and app.tutor.driver.tow>0,"Stopped tow waits for action")
	await frame()
	app.action("spill")
	app.click(Map.screen(Map.LAKE))
	check(app.spilling and app.game.charged,"Wrong spot spends nothing")
	app.click(Map.screen(Map.road[Map.SPILL_SITES[1]]))
	check(app.lesson=="take" and not app.game.charged and app.tutor.driver.tow<0,"Real spill severs the cable")
	for i in 12:app._process(.1)
	app.click(app.tutor.aim)
	check(app.lesson=="clear" and app.game.ledger.salvage==18,"Click recovered load")
	for i in 16:app._process(.1)
	check(app.lesson=="" and app.profile.tutorial_complete and app.game==live,"Resume live wave two")
	check(live.water==20 and live.charged and live.scrap==funds and live.ledger==ledger and not live.pickups.saved,"No practice gain, losses, stars or spending")
	app.action("pause")
	app.action("menu")
	app.action("continue")
	check(app.game.phase=="build" and app.game.wave==2 and app.game.towers[0].level==2,"Mid-wave Continue restores pre-launch choices")
	app.action("launch")
	check(not app.tutor.practicing(),"No repeat after completion")
	app.profile.tutorial_complete=false
	app.new_run()
	app.click(app.tutor.skip_rect().get_center())
	check(not app.lesson and app.profile.tutorial_complete,"Skip training")
	app.sound.mute(true)
	await create_timer(.25).timeout
	print("Shell: %d checks, %d failed"%[checks,failures])
	quit(1 if failures else 0)
