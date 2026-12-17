extends RefCounted
## A child page of Settings, using its exact transform and hit rectangles.
## Binding edits are atomic. No gameplay event is sent while listening.
const Keys=preload("res://src/access/bindings.gd")
const Words=preload("res://src/access/words.gd")
const Groups:=[
	["launch","speed","pause","help","sound","tilt","fade_hud"],
	["crew1","crew2","crew3","crew4","crew5","crew6","upgrade","left","right"],
	["spill","charge","blockade","tool","surge","priority","sell"]]
const Heads:=["SHIFT","CREWS","ROAD"]
var active:=false
var pending:=""
var notice:=""
var error:=false
var focus:=""
var ids:=[]
var resetting:=false

func open(page):
	active=true
	pending=""
	focus=""
	resetting=false
	notice=""
	error=false
	ids.clear()
	if page.menu_cursor:page.menu_cursor.clear()
	page.controls.clear()
	page.queue_redraw()

func _save(page,changes:Dictionary):
	var parent=page.app
	parent.prefs.bindings=changes
	if parent.remember_access.is_valid():
		parent.remember_access.call("bindings",changes)
	elif "profile" in parent and parent.profile and not parent.profile.save():
		error=true
		notice="Keys changed for this session. Could not save the profile."

func _restore(page):
	resetting=false
	pending=""
	focus=""
	error=false
	notice=""
	page.queue_redraw()

func _choose(page,id:String):
	_restore(page)
	if id=="keys_back":
		active=false
		page.controls.clear()
		return
	if id=="keys_reset":
		resetting=true
		focus=id
		return
	if id.begins_with("bind/"):
		pending=id.trim_prefix("bind/")
		focus=id

func _capture(page,e:InputEventKey):
	var code:=Keys.event_code(e)
	error=true
	if e.alt_pressed or e.ctrl_pressed or e.meta_pressed or e.shift_pressed or not Keys.allowed(pending,code):
		notice="Use a single letter or 1–9. Esc cancels. System and menu keys are reserved."
		return
	var updated:Dictionary=page.app.prefs.get("bindings",{}).duplicate()
	var conflict:=Keys.owner(updated,code)
	if conflict and conflict!=pending:
		notice=Words.line("{key} already controls {action}. Choose another key.",{"key":Keys.name_for(code),"action":Words.text(Keys.TITLES[conflict])})
		return
	if code==Keys.DEFAULT[pending]:updated.erase(pending)
	else:updated[pending]=code
	notice=Words.line("{action} now uses {key}.",{"action":Words.text(Keys.TITLES[pending]),"key":Keys.name_for(code)})
	error=false
	pending=""
	_save(page,updated)

func input(page,e:InputEvent):
	if not active:return
	if e is InputEventMouse:
		page.app.cursor=e.position
		if e is InputEventMouseMotion:
			if not pending and not resetting:focus=""
			page.queue_redraw()
		if not e is InputEventMouseButton or not e.pressed:return
		if e.button_index==MOUSE_BUTTON_RIGHT:_restore(page)
		elif e.button_index==MOUSE_BUTTON_LEFT:
			for id in ids:
				if not page.controls.has(id) or not page.controls[id].has_point(e.position):continue
				if id=="keys_reset" and resetting:
					_restore(page)
					notice="Standard road keys restored."
					_save(page,{})
				else:_choose(page,id)
				return
		return
	if not e is InputEventKey or not e.pressed or e.echo:return
	var code:=int(e.keycode)
	if code==KEY_ESCAPE:
		if pending or resetting:_restore(page)
		else:_choose(page,"keys_back")
	elif pending:_capture(page,e)
	elif resetting:
		if code in [KEY_ENTER,KEY_KP_ENTER]:
			_restore(page)
			notice="Standard road keys restored."
			_save(page,{})
		else:_restore(page)
	elif code in [KEY_TAB,KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT] and ids:
		var backward:bool=code in [KEY_UP,KEY_LEFT] or (code==KEY_TAB and e.shift_pressed)
		var i:=ids.find(focus)
		if i<0 and backward:i=0
		focus=ids[posmod(i+(-1 if backward else 1),ids.size())]
	elif code in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE] and focus:_choose(page,focus)
	page.queue_redraw()

func paint(page):
	page._fascia(Rect2(152,8,976,704),"KEYBOARD","SETTINGS")
	var changes:Dictionary=page.app.prefs.get("bindings",{})
	page.label(188,111,"Choose an action and press a key. Changes apply during play. Menu shortcuts stay the same.",18,page.PAPER,-1,page.book)
	for i in 3:
		var x:=188+312*i
		page.box(x,132,280,2,page.BRASS)
		page.label(x,163,Heads[i],20,page.AQUA,-1,page.heavy)
		for j in Groups[i].size():
			var id:String=Groups[i][j]
			var y:int=176+44*j
			var label:String=Keys.TITLES[id]
			var editing:=pending==id
			var caption:="PRESS KEY" if editing else Keys.caption(changes,id)
			page.label(x,y+24,label,page.fit_size(label,page.book,page._setting_size(18),172),page.PAPER,-1,page.book)
			page._setting_choice("bind/"+id,Rect2(x+180,y,100,36),caption,editing)
			if changes.has(id):page.box(x+184,y+6,3,24,page.BRASS)
	# The last right-hand row stays clear of the refits and Back.
	page._setting_choice("keys_reset",Rect2(812,528,280,36),"CONFIRM RESET" if resetting else "RESTORE DEFAULT KEYS",resetting)
	page.box(188,584,904,1,page.RULE)
	var tip:=notice
	if resetting:tip="Restore every road shortcut? Press Enter to restore or Esc to cancel."
	elif pending and not error:tip=Words.line("{action}    /    Press a letter or 1–9. Esc cancels.",{"action":Words.text(Keys.TITLES[pending])})
	elif not tip:tip="Tab moves focus. Enter chooses a key. Shift + arrows moves the sight. Shift + Enter clicks the road."
	page.label(188,619,tip,page.fit_size(tip,page.book,18,896),page.ORANGE if error else page.ICE,-1,page.book)
	page.box(188,640,904,1,page.EDGE)
	page.button("keys_back",544,656,192,"ESC    /    BACK",true)
	page._space()
	ids=page.Focus.order(page.controls)
	if focus and focus in page.controls:
		var frame:Rect2=page.controls[focus].grow(-2)
		page.draw_rect(frame,page.INK,false,4.)
		page.draw_rect(frame,page.IVORY,false,2.)
