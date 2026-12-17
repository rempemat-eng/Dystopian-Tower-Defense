extends RefCounted
## Hardware events are remapped only on the road. UI clicks, menu navigation,
## save identifiers and the simulation continue to use the ordinary commands.
const Words=preload("res://src/access/words.gd")
const DEFAULT:={
	"launch":KEY_SPACE,"speed":KEY_F,"pause":KEY_P,"help":KEY_H,
	"sound":KEY_M,"tilt":KEY_K,"fade_hud":KEY_F8,
	"crew1":KEY_1,"crew2":KEY_2,"crew3":KEY_3,"crew4":KEY_4,"crew5":KEY_5,"crew6":KEY_6,
	"upgrade":KEY_U,"left":KEY_Q,"right":KEY_E,
	"spill":KEY_B,"charge":KEY_A,"blockade":KEY_Z,"tool":KEY_C,
	"surge":KEY_S,"priority":KEY_T,"sell":KEY_DELETE,
}
const TITLES:={
	"launch":"Start wave","speed":"Change speed","pause":"Pause","help":"Quick help",
	"sound":"Mute sound","tilt":"Camera tilt","fade_hud":"Hide bars",
	"crew1":"Crew slot 1","crew2":"Crew slot 2","crew3":"Crew slot 3",
	"crew4":"Crew slot 4","crew5":"Crew slot 5","crew6":"Crew slot 6",
	"upgrade":"Upgrade","left":"Left refit","right":"Right refit",
	"spill":"Spillway","charge":"Blasting charge","blockade":"Roadblock","tool":"Local equipment",
	"surge":"Standpipe surge","priority":"Change target","sell":"Sell post",
}
# The district controller still accepts these codes from button clicks and
# standalone tools. Campaign keycaps use the same default on every route.
const DISTRICT:={"speed":KEY_X,"tilt":KEY_T,"tool":KEY_F,"priority":KEY_TAB}
const RESERVED:=[KEY_G,KEY_J,KEY_L,KEY_R,KEY_V,KEY_Y]

static func name_for(code:int)->String:
	match code:
		KEY_SPACE:return "SPACE"
		KEY_DELETE:return "DEL"
		KEY_F8:return "F8"
		KEY_TAB:return "TAB"
	return OS.get_keycode_string(code).to_upper()

static func caption(changes:Dictionary,id:String,standalone:=false)->String:
	if not id in DEFAULT:return id.trim_prefix("crew")
	if standalone:return name_for(DISTRICT.get(id,DEFAULT[id]))
	return name_for(changes.get(id,DEFAULT[id]))

static func allowed(id:String,code:int)->bool:
	if id not in DEFAULT:return false
	if code==DEFAULT[id]:return true
	return (code>=KEY_1 and code<=KEY_9) or (code>=KEY_A and code<=KEY_Z and code not in RESERVED)

static func clean(raw:Variant)->Dictionary:
	# Save only changes. Treat a corrupt layout as a single failed edit,
	# preserving the rest of the profile and all the standard controls.
	if not raw is Dictionary or raw.size()>DEFAULT.size():return {}
	var changes:={}
	var used:={}
	for id in DEFAULT:
		var value=raw.get(id,DEFAULT[id])
		if not (value is int or value is float) or not is_finite(value) or value!=int(value):return {}
		var code:=int(value)
		if code in used or not allowed(id,code):return {}
		used[code]=true
		if code!=DEFAULT[id]:changes[id]=code
	return changes

static func event_code(event:InputEventKey)->int:
	# Prefer the label supplied by the keyboard layout. A physical-only
	# event or a non-Latin layout can still address a letter position.
	var code:=int(event.keycode)
	var physical:=int(event.physical_keycode)
	if (not code or code>=128 and code<KEY_SPECIAL) and physical:code=physical
	return KEY_DELETE if code==KEY_BACKSPACE else code

static func owner(changes:Dictionary,code:int)->String:
	for id in DEFAULT:
		if changes.get(id,DEFAULT[id])==code:return id
	return ""

static func road_code(changes:Dictionary,code:int,district:bool)->int:
	var id:=owner(changes,code)
	if id:return DISTRICT.get(id,DEFAULT[id]) if district else DEFAULT[id]
	# Do not allow a reassigned key to keep invoking its old action.
	if code in DEFAULT.values():return KEY_NONE
	if code==KEY_I and "right" in changes:return KEY_NONE
	if district and code==KEY_X:return KEY_X if "speed" not in changes else KEY_NONE
	if district and code==KEY_TAB and "priority" in changes:return KEY_NONE
	return code

static func road_input(event:InputEvent,prefs:Dictionary,district:bool)->InputEvent:
	if not event is InputEventKey or not event.pressed or event.echo:return event
	if event.ctrl_pressed or event.meta_pressed or event.alt_pressed:return event
	var translated:=road_code(prefs.get("bindings",{}),event_code(event),district)
	if translated==event.keycode:return event
	var copy:InputEventKey=event.duplicate()
	copy.keycode=translated as Key
	return copy
