extends Control
## The controller is idle with rendering suspended while a child takes a reading.
const Audit=preload("res://audit.gd")
const Head=preload("res://art/fonts/barlow-900.ttf")
const Body=preload("res://art/fonts/barlow-500.ttf")
const Gold:=Color("e7af64")
const Paper:=Color("eae5d8")
const Teal:=Color("87bbae")
var folder:=""
var active:=false
var verdict:Label
var actions:=[]
var open:Button

func _ready():
	var args:=OS.get_cmdline_user_args()
	if args.size()==7:
		visible=false
		run_child.call_deferred(args)
		return
	if args.size()==1 and args[0]=="self-check":
		visible=false
		preload("res://check.gd").new().test(get_tree())
		return
	if args.size()==1 and args[0]=="preflight":
		begin.call_deferred(false,false,true)
		return
	if args.size()==1 and args[0]=="smoke-pair":
		begin.call_deferred(false,true,false)
		return
	if not args.is_empty():
		get_tree().quit(2)
		return
	get_window().title="Dustline   /   High Gate"
	Engine.max_fps=30
	var base:=ColorRect.new()
	base.color=Color("142127")
	base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(base)
	text_block("UNION FIELD TEST      /      GRAPHICS",28,Teal,62,true)
	text_block("Uncapped High",68,Paper,109,true)
	text_block("Keep the game in front. Leave the Mac plugged in and use the built-in display.",26,Paper,223)
	text_block("Each stop runs twice at 3456 × 2168, with the full crew bar and sound.",26,Paper,263)
	text_block("The four new stops take at least eight minutes. Include all 12 for a release check.",26,Paper,303)
	actions.append(button("Run stops 9–12",92,392,374,Gold,func():begin(false)))
	actions.append(button("Run all 12",484,392,374,Paper,func():begin(true)))
	verdict=text_block("Results stay on this Mac. No campaign progress is read or changed.",23,Teal,510)
	open=button("Open report folder",92,593,374,Paper,open_folder)
	open.disabled=true
	button("Quit",986,593,202,Paper,func():
		if not active:get_tree().quit())
	actions[0].grab_focus()

func text_block(caption:String,point:int,ink:Color,y:int,bold:=false)->Label:
	var label:=Label.new()
	label.text=caption
	label.position=Vector2(92,y)
	label.add_theme_font_override("font",Head if bold else Body)
	label.add_theme_font_size_override("font_size",point)
	label.add_theme_color_override("font_color",ink)
	add_child(label)
	return label

func button(caption:String,x:int,y:int,width:int,ink:Color,cb:Callable)->Button:
	var obj:=Button.new()
	obj.text=caption
	obj.position=Vector2(x,y)
	obj.size=Vector2(width,64)
	obj.add_theme_font_override("font",Body)
	obj.add_theme_font_size_override("font_size",26)
	for state in ["normal","hover","pressed","disabled","focus"]:
		var frame:=StyleBoxFlat.new()
		frame.bg_color=Color("23353a") if state=="normal" else Color("37494a")
		frame.border_color=ink
		frame.border_width_left=5
		if state=="disabled":frame.bg_color=Color("192a2f")
		if state=="focus":
			frame.draw_center=false
			frame.set_border_width_all(2)
		obj.add_theme_stylebox_override(state,frame)
	obj.add_theme_color_override("font_color",ink)
	obj.pressed.connect(cb)
	add_child(obj)
	return obj

func open_folder():
	if not folder.is_empty() and not active:
		OS.shell_open(ProjectSettings.globalize_path("user://"+folder))

func run_child(args:PackedStringArray):
	if args[0] not in Audit.LIVE+Audit.STUDY or args[1] not in ["full","smoke"] or args[4]!="good" or args[6] not in ["1","2"] or not args[5].is_valid_filename() or not args[5].begins_with("Gate-"):
		get_tree().quit(2)
		return
	var file:="res://trial/sampler.gd" if args[0] in Audit.STUDY else "res://sampler.gd"
	var probe=load(file)
	if not probe or not probe.can_instantiate():
		get_tree().quit(3)
		return
	var instrument=probe.Sampler.new()
	get_tree().root.add_child(instrument)
	instrument.run.call_deferred()
	queue_free()

func launch_child(key:String,lap:int,screen:int,smoke:bool)->int:
	var size:=Vector2i(1280,720) if smoke else Audit.FULL
	var args:=PackedStringArray()
	if OS.has_feature("editor"):
		args.append_array(["--path",ProjectSettings.globalize_path("res://")])
	if smoke:args.append_array(["--audio-driver","Dummy"])
	args.append_array(["--windowed","--screen",str(screen),"--resolution","%dx%d"%[size.x,size.y],
		"--disable-vsync","--max-fps","0","--",key,"smoke" if smoke else "full",str(size.x),str(size.y),"good",folder,str(lap)])
	return OS.create_process(OS.get_executable_path(),args)

func begin(include_controls:bool,smoke:=false,preflight:=false):
	if active:return
	active=true
	for item in actions:item.disabled=true
	if open:open.disabled=true
	var screen:=get_window().current_screen
	folder="Gate-"+Time.get_datetime_string_from_system().replace(":","-")+"-"+str(Time.get_ticks_msec())
	var path:="user://"+folder
	if DirAccess.make_dir_recursive_absolute(path)!=OK:
		push_error("No output folder")
		if verdict:verdict.text="Cannot create the report folder. Check free space."
		active=false
		if preflight or smoke:get_tree().quit(2)
		return
	if verdict:verdict.text="Checking the display and graphics device…"
	await get_tree().process_frame
	var host:=Audit.audit(screen)
	host["controls"]=include_controls
	host["measured"]="smoke" if smoke else ("preflight" if preflight else "full")
	if not Audit.save(path+"/host.json",JSON.stringify(host,"  ")):
		push_error("No output file")
		get_tree().quit(2)
		return
	var sites:=["deadwater","siphon"] if smoke else (Audit.LIVE+Audit.STUDY if include_controls else Audit.STUDY)
	var errors:=[]
	if preflight:errors.append("Preflight only. No traffic timed.")
	var failed:=false
	if smoke or (not preflight and Audit.unsuitable(host).is_empty()):
		var original_sleep:=OS.low_processor_usage_mode_sleep_usec
		var original_low:=OS.low_processor_usage_mode
		var previous_limit:=Engine.max_fps
		OS.low_processor_usage_mode=true
		OS.low_processor_usage_mode_sleep_usec=250000
		Engine.max_fps=2
		RenderingServer.render_loop_enabled=false
		for key in sites:
			for lap in ([1] if smoke else [1,2]):
				var which:="%s · run %d"%[Audit.title(key),lap]
				var pid:=launch_child(key,lap,screen,smoke)
				if pid<0:
					errors.append(which+" did not launch.")
					failed=true
					break
				var deadline:=Time.get_ticks_msec()+900000
				while OS.is_process_running(pid):
					await get_tree().create_timer(.5).timeout
					if Time.get_ticks_msec()>deadline:
						errors.append(which+" exceeded 15 minutes. Close the stalled measurement window.")
						failed=true
						break
				if failed:break
				var row:=Audit.read_file(path+"/%s-%d.json"%[key,lap])
				if not row.has("watch"):
					errors.append(which+" did not finish.")
					failed=true
					break
			if failed:break
		RenderingServer.render_loop_enabled=true
		OS.low_processor_usage_mode_sleep_usec=original_sleep
		OS.low_processor_usage_mode=original_low
		Engine.max_fps=previous_limit
	if smoke:errors.append("Small smoke pair, outside the hardware gate.")
	var result:=Audit.report(path,host,include_controls,errors)
	print(result,"   ",ProjectSettings.globalize_path(path))
	if preflight or smoke:
		get_tree().quit(2 if failed else 0)
		return
	active=false
	verdict.text=result+"   /   Open High Gate.txt for results and any issues."
	for item in actions:item.disabled=false
	open.disabled=false
	get_window().grab_focus()
	open.grab_focus()
