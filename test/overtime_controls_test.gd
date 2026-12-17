extends SceneTree
## Follow launch, pause, Continue and replace through the live action router.
const Game=preload("res://src/game.gd")
var checks:=0
var failed:=0
var app
func _initialize():
	call_deferred("run")

func check(ok:bool,msg:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(msg)

func fork_save():
	var old:="user://issued-%d.json"%OS.get_process_id()
	var path:="user://return-%d.json"%OS.get_process_id()
	var original:=preload("res://src/profile.gd").new(old)
	original.prefs.music=19
	check(original.save_run(Game.new(0)),"Prepare a regular shift")
	var rc:=FileAccess.get_file_as_string(old)
	var fork:=preload("res://src/profile.gd").new(path,old)
	check(fork.has_run() and fork.prefs.music==19 and fork.path==path,"First start inherits a valid profile")
	fork.prefs.music=31
	fork.clear_run()
	var again:=preload("res://src/profile.gd").new(path,old)
	check(again.prefs.music==31 and not again.has_run(),"Returning to development never resurrects the old checkpoint")
	check(FileAccess.get_file_as_string(old)==rc,"Changes do not reach the source file")
	DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(old)

func run():
	fork_save()
	app=preload("res://main.tscn").instantiate()
	app.profile_path=""
	app.test_difficulties=true
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.sound.mute(true)
	app.action("route")
	app.action("overtime")
	check(not app.overtime,"A fresh profile cannot bypass the regular contract")
	var g:=Game.new(3)
	g.phase="won"
	check(app.profile.finish(g),"Work order opens after a regular clear")
	var stars:int=app.profile.total_stars()
	var before:Dictionary=app.profile.record_for(3).duplicate(true)
	app.action("stop3")
	app.action("challenge")
	app.action("overtime")
	check(app.overtime and not app.challenge,"Long shift supersedes the pump restriction")
	app.action("challenge")
	check(app.challenge and not app.overtime,"Restrictions restore the finite contract")
	app.action("overtime")
	app.action("mode0")
	app.action("depart")
	check(not app.modal and app.game.overtime and not app.game.challenge and app.game.stop==3 and app.game.mode==0,"The issued order reaches the simulation")
	check(not app.tutor.practicing() and not app.lesson and not app.game.restriction,"A fresh drill cannot overwrite the extended shift")
	app.action("pause")
	app.action("stand_down")
	check(app.modal=="pause" and app.game.phase=="build","No score for a shift without a completed wave")
	app.action("resume")
	app.game.start_wave()
	app.action("pause")
	app.action("stand_down")
	check(app.modal=="pause" and app.game.phase=="wave","No stand-down during traffic")
	app.action("resume")
	# Fast-forward a clear without a synthetic vehicle or a new crew.
	app.game._finish_wave()
	app.checkpoint()
	check(app.has_save and app.save_wave==2 and app.profile.overtime_best(3,0)==1,"First receipt at the next build")
	app.action("pause")
	app.action("route")
	app.action("leave_now")
	check(app.modal=="route" and app.overtime and app.stop==3,"Returning to the line keeps the order visible")
	app.action("stop1")
	check(not app.overtime and not app.challenge,"Changing destinations resets the dispatch type")
	app.action("mode2")
	app.action("depart")
	check(app.modal=="confirm" and app.checkpoint_preview().overtime,"Replacement shows the held shift")
	app.action("resume")
	app.action("continue")
	check(app.game.overtime and app.game.stop==3 and app.game.wave==2 and app.game.mode==0,"Continue ignores the other stop and its difficulty")
	app.action("pause")
	app.action("restart")
	check(app.modal=="confirm" and app.launch_setup[5],"Restart retains Overtime")
	app.action("resume")
	app.action("stand_down")
	check(app.modal=="won" and not app.has_save and not app.ending,"Standing down closes the order without starting the film")
	check(app.profile.total_stars()==stars and app.profile.record_for(3)==before and app.profile.challenge_wins(3)==0,"Overtime cannot award stars, a victory or a challenge")
	check(app.profile.overtime_best(3,0)==1 and app.profile.overtime_best(3,2)==0,"Keep only the completed shift under its own mode")
	app.action("route")
	check(app.stop==3 and app.mode==0 and app.overtime,"Return to the same best score")
	app.action("depart")
	app.action("pause")
	app.action("restart")
	app.action("replace")
	check(app.game.overtime and app.game.wave==1 and app.profile.overtime_best(3,0)==1,"Starting over cannot erase a better record")
	app.sound._music.stop()
	app.queue_free()
	await create_timer(.12).timeout
	print("Overtime controls: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
