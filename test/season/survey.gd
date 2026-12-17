extends Node
## Only the field package uses this scene. No campaign desk or player profile.
const Route=preload("res://test/season/route.gd")
const Gate=preload("res://test/season/gate.gd")
var desk:=Route.Selector.new()

func _ready():
	add_child(desk)
	if OS.get_cmdline_user_args()==PackedStringArray(["self-check"]):
		run_checks.call_deferred()

func fail(why:String):
	push_error("Survey self-check: "+why)
	get_tree().quit(1)

# Drive the exported route selector, input and actual return path for all four
# yards in the same process. No auto-pilot or budget override is installed.
func run_checks():
	var line=get_tree()
	if OS.get_user_data_dir().get_file()!="Dustline Field Survey Preview":
		return fail("profile directory")
	var sites:=["siphon","draw","registry","ferry"]
	if Gate.SITES!=sites or Gate.Book.IDS.size()<12:return fail("unexpected campaign or survey")
	await line.process_frame
	for i in 4:
		var site:String=sites[i]
		if site not in Gate.Book.IDS or not desk.visible:return fail(site+" isolation")
		desk.selected=i
		var choices:={}
		for branch in 3:
			var label:String=desk._issue_name(branch)
			if not label.contains("  +  ") or choices.has(label) or desk.Title.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x>270:
				return fail(site+" duplicate or missing kit")
			choices[label]=true
		var e:=InputEventKey.new()
		e.pressed=true
		e.keycode=[KEY_Q,KEY_W,KEY_E][i%3]
		desk._input(e)
		e.keycode=KEY_1+i
		desk._input(e)
		await line.process_frame
		if desk.visible or desk.moving or not line.get_script():return fail(site+" selector")
		var g=line.g
		if not g or g.map.id!=site or not line.live or line.contract_title()!="Field test":return fail(site+" boot")
		if g.towers[0].type!=Gate.starter(site,["good","a","b"][i%3]):return fail(site+" kit")
		if not line.rigs.scenery or not line.board or line.board.driver!=line:return fail(site+" desk")
		if g.wave!=1 or g.phase!="build" or g.water!=20 or g.tower_types().size()!=6 or g.waves.size()<25:return fail(site+" setup")
		if line.line_result.is_valid() or line.line_next.is_valid() or line.line_continue.is_valid():return fail(site+" campaign hooks")
		var start:=[g.scrap,g.water,g.towers.duplicate(true)]
		line.key(KEY_SPACE)
		if g.phase!="wave":return fail(site+" dispatch")
		for tick in 240:g.step(1./60.)
		line.elapsed=4.
		line.show_step(0.)
		if not g.enemies.size() or not line.dispatch_save.ready(g):return fail(site+" traffic")
		line.key(KEY_ESCAPE)
		line.key(KEY_Y)
		if g.phase!="build" or g.wave!=1 or g.enemies or [g.scrap,g.water,g.towers]!=start:return fail(site+" retry")
		line.key(KEY_ESCAPE)
		if not line.menu_action("route") or not line.confirming_exit:return fail(site+" leave prompt")
		line.menu_action("leave_now")
		for frame in 4:await line.process_frame
		if line.get_script() or not desk.visible or desk.moving or desk.shift:return fail(site+" return")
		print("Survey checked ",site," ",g.waves.size()," waves")
	for name in DirAccess.get_files_at("user://"):
		if name.begins_with("main-06"):return fail("profile touched")
	print("Survey checked 4 desks, dispatches, retries and returns")
	line.quit()
