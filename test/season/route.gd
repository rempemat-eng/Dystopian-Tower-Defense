extends SceneTree
## Independent entry point, including in the Godot export template.
## Reuses the window and yard driver. Never opens a profile or the signed Line.
const Gate=preload("res://test/season/gate.gd")
func _initialize():
	var desk:=Selector.new()
	root.add_child.call_deferred(desk)

class Selector extends Control:
	# Static dependencies let a copied survey fail at import with the exact
	# missing script instead of losing the SceneTree driver during begin().
	const DRIVERS:={
		"siphon":preload("res://test/season/grey/siphon/play.gd"),
		"draw":preload("res://test/season/grey/draw/play.gd"),
		"registry":preload("res://test/season/grey/registry/play.gd"),
		"ferry":preload("res://test/season/grey/ferry/play.gd"),
		"beds":preload("res://test/season/grey/beds/play.gd"),
		"gallery":preload("res://test/season/grey/gallery/play.gd"),
		"zero":preload("res://test/season/grey/zero/play.gd"),
		"taps":preload("res://test/season/grey/taps/play.gd")
	}
	const Title=preload("res://art/fonts/barlow-condensed.ttf")
	const Map=preload("res://src/map.gd")
	const NAMES:=["The long siphon","First draw","Wind registry","Chain ferry","Filter beds","Snow gallery","Kilometre zero","Tap street"]
	const DUTY:=["Water    /    Ride the pressure wash","Medicine    /    Guard the two doors","Water    /    Catch the shortcut riders","Diesel    /    Split the defence","Water    /    Read the backwash","Oil    /    Guard the ski lanes","Water    /    Watch the beam","Water    /    Break the road train"]
	const GOLD:=Color("e4ac58")
	const PAPER:=Color("d7d0b7")
	const TEAL:=Color("85c4b5")
	const INK:=Color("141e20")
	var moving:=false
	var selected:=0
	var order_index:=0
	const ISSUE:=["good","a","b"]
	# Name a signature hire in the tested order, even where two kits
	# share an opener. The desk never spends the rest of the budget.
	const ANCHOR:=[
		["sight","blade","rack"],
		["ball","mortar","pitch"],
		["sight","winch","pitch"],
		["ferry_hand","mortar","rack"],
		["blade","mortar","watch"],
		["bore","sight","grit"],
		["watch","blade","sorter"],
		["bore","flak","nest"]]
	const POSTS:={"bore":"Bore gun","grit":"Gritter","sorter":"Rag picker","comb":"Road comb","standpipe":"Standpipe","scale":"Checkweigher","condenser":"Condenser","repeater":"Ratchet","nest":"Gun nest","mortar":"Stovepipe","sight":"Long sight",
		"flak":"Cloudburst","watch":"Night watch","ferry_hand":"Quay runner","rack":"Bottle rack","winch":"Tow hook",
		"gang":"Line gang","blade":"Blade crew","pitch":"Pitch pot","decant":"Stand scale","capstan":"Mooring post","ball":"Wrecking ball"}
	var shift:=[]
	var zone:=Transform2D.IDENTITY
	var prefs:={}

	func _ready():
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		resized.connect(queue_redraw)
		get_window().title="Dustline    /    Field stops"
		var args:=OS.get_cmdline_user_args()
		if args and args[0] in Gate.SITES:
			selected=Gate.SITES.find(args[0])
			begin.call_deferred()

	func _row(i:int)->Rect2:return Rect2(178,173+80*i,924,66)
	func _order(i:int)->Rect2:return Rect2(178+312*i,528,300,68)
	func _issue_name(i:int)->String:
		var site:String=Gate.SITES[selected]
		var issue:String=Gate.starter(site,ISSUE[i])
		var order:Array=Gate._file(site,"orders").get_script_constant_map()[ISSUE[i].to_upper()]
		for pick in order:
			if pick[1] is String and pick[1]!=issue and pick[1]==ANCHOR[selected][i]:
				return POSTS[issue]+"  +  "+POSTS[pick[1]]
		return POSTS[issue]
	func _write(point:Vector2,text:String,span:int,tint:Color):
		draw_string(Title,point,text,HORIZONTAL_ALIGNMENT_LEFT,-1,span,tint)

	func _draw():
		var scale_:=minf(size.x/1280.,size.y/720.)
		draw_rect(Rect2(Vector2.ZERO,size),INK)
		zone=Transform2D(0.,Vector2.ONE*scale_,0.,(size-Vector2(1280.,720.)*scale_)*.5)
		draw_set_transform_matrix(zone)
		_write(Vector2(178,104),"FIELD STOPS",52,PAPER)
		_write(Vector2(178,144),"Survey shift    /    No campaign progress or profile changes",24,TEAL)
		for cell in 4:
			var i:=cell+4*int(selected>=4)
			var r:=_row(cell)
			draw_rect(r,GOLD if i==selected else Color("263538"))
			var at:=r.position+Vector2(24,42)
			_write(at,"%d    /    %02d"%[cell+1,9+i],22,INK if i==selected else TEAL)
			_write(at+Vector2(120,0),NAMES[i].to_upper(),28,INK if i==selected else PAPER)
			_write(at+Vector2(460,0),DUTY[i],22,INK if i==selected else PAPER)
		_write(Vector2(178,513),"CHOOSE A KIT     /     Starter  +  suggested partner",20,TEAL)
		for i in 3:
			var r:=_order(i)
			draw_rect(r,Color("304344") if order_index==i else Color("222f32"))
			if order_index==i:draw_rect(r,GOLD,false,2.)
			_write(r.position+Vector2(15,24),["Q    /    LEAD KIT","W    /    ORDER A","E    /    ORDER B"][i],17,GOLD if i==order_index else TEAL)
			_write(r.position+Vector2(15,51),_issue_name(i),22,PAPER)
		draw_line(Vector2(178,625),Vector2(1102,625),TEAL)
		_write(Vector2(178,665),"↑ ↓   Choose stop          Q W E   Choose kit          Enter or 1–4   Play          Esc   Exit",21,PAPER)

	func _input(e:InputEvent):
		if not visible or moving:return
		if e is InputEventMouse:
			var p:Vector2=zone.affine_inverse()*e.position
			if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
				for i in 3:
					if _order(i).has_point(p):
						order_index=i
						queue_redraw()
						return
			for i in 4:
				if _row(i).has_point(p):
					selected=i+4*int(selected>=4)
					queue_redraw()
					if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:begin.call_deferred()
					return
		if e is InputEventKey and e.pressed and not e.echo:
			get_viewport().set_input_as_handled()
			match e.keycode:
				KEY_ESCAPE:get_tree().quit()
				KEY_Q,KEY_W,KEY_E:order_index=[KEY_Q,KEY_W,KEY_E].find(e.keycode)
				KEY_ENTER,KEY_SPACE:begin.call_deferred()
				KEY_UP:selected=(selected+7)%8
				KEY_DOWN:selected=(selected+1)%8
				_:
					if e.keycode>=KEY_1 and e.keycode<=KEY_4:
						selected=e.keycode-KEY_1+4*int(selected>=4)
						begin.call_deferred()
			queue_redraw()

	func begin():
		if moving or not visible:return
		moving=true
		var site:String=Gate.SITES[selected]
		var scene:Script=DRIVERS.get(site)
		if not scene or not scene.can_instantiate() or scene.get_instance_base_type()!=&"SceneTree":
			push_error("Unavailable survey controller for "+site)
			moving=false
			return
		hide()
		var line=get_tree()
		var before:Array=line.root.get_children()
		line.set_script(scene)
		if line.get_script()!=scene or not line.has_method("_boot"):
			push_error("Could not mount "+scene.resource_path+" on the survey tree")
			show()
			moving=false
			return
		line.field_order=ISSUE[order_index]
		line.line_home=home
		if prefs:
			line.prefs.merge(prefs,true)
			line.tilt=prefs.tilt
			line.preset=prefs.graphics
			line.fade_hud=prefs.fade_hud
		line._boot()
		line.muted=line.prefs.muted
		line.audio.set_levels(line.prefs.music,line.prefs.effects)
		line.audio.mute(line.muted)
		for n:Node in line.root.get_children():
			if n not in before:shift.append(n)
		get_window().title="Dustline    /    "+NAMES[selected]
		var args:=OS.get_cmdline_user_args()
		if args.size()>=2 and args[0] in Gate.SITES:
			var capture=load("res://test/season/bench.gd" if args[1]=="bench" else "res://test/season/camera.gd").new()
			add_child(capture)
			capture.run.call_deferred(args)
		moving=false

	func home():
		if moving:return
		moving=true
		_unmount.call_deferred()

	func _unmount():
		var line=get_tree()
		line.live=false
		line.audio.mute(true)
		line.audio._music.stop()
		prefs=line.prefs.duplicate()
		line.root.size_changed.disconnect(line._size)
		line.line_issue=Callable()
		line.line_home=Callable()
		for node in shift:node.queue_free()
		shift.clear()
		await line.process_frame
		line.set_script(null)
		Map.pitch=Map.PITCH
		get_window().title="Dustline    /    Field stops"
		show()
		moving=false
		queue_redraw()
