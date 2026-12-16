extends SceneTree
## Native Play contact prints. A narrower orthographic window cuts out the
## surroundings without changing pixel density or magnifying a screenshot.
const Rigs=preload("res://src/rigs.gd")
const Game=preload("res://src/game.gd")
const Plan=preload("res://src/map.gd")
const EAST=[preload("res://src/regional/canal/definition.gd"),preload("res://src/regional/mill/register.gd"),preload("res://src/regional/thaw/register.gd"),preload("res://src/regional/dock/definition.gd")]
const FRAMES={
	"deadwater":Vector2(-11.7,-3.6),"limekiln":Vector2(-19.85,-1.58),
	"salt":Vector2(18.92,-3.6),"coast":Vector2(-4.1,-6.35),
	"canal":Vector2(-3.43,-1.32),"mill":Vector2(-21.1,1.28),
	"thaw":Vector2(-20.71,-5.45),"dock":Vector2(-6.,1.)
}
const WINDOW=Vector2i(672,408)
func _initialize():call_deferred("run")
func run():
	var args:=OS.get_cmdline_user_args()
	var dest:=args[0]
	DirAccess.make_dir_recursive_absolute(dest)
	Plan.magnification=Plan.PLAY_ZOOM
	var lens:=Rigs.new()
	root.add_child(lens)
	lens.render_target_update_mode=SubViewport.UPDATE_DISABLED
	lens.size=WINDOW
	lens.set_quality(1)
	for n in 8:
		var g:Game=Game.new(n) if n<4 else EAST[n-4].make(1)
		var name:String=g.map.id
		if args.size()>1 and name not in args:continue
		var centre:Vector2=FRAMES[name]
		print("VISIT ",name)
		var offset:=Vector2(640,360)-Plan.ORIGIN-centre*Plan.pixels()
		Plan.translation=offset
		lens.set_view(Plan.PLAY_ZOOM,offset)
		lens.sync(g,4.2)
		if n>=4:lens.scenery.sync_local(g,4.2)
		lens.stage_camera.size=WINDOW.x/(1.5*Plan.pixels().x)
		lens.render_target_update_mode=SubViewport.UPDATE_ONCE
		await RenderingServer.frame_post_draw
		var im:=lens.get_texture().get_image()
		if im.get_size()!=WINDOW or im.save_png(dest.path_join(name+".png"))!=OK:
			quit(1)
			return
		print("PRINT ",name)
	quit()
