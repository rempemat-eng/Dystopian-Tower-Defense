extends RefCounted
## An in-memory copy at dispatch. No scene nodes, user files, score cards
## or unlocks enter this snapshot. Keep typed collections and restore the
## same local controllers, including fan bearings and water levels.
var _pages:={}
var wave:=0
var clock:=0.

func forget():
	_pages.clear()
	wave=0

func take(game,now:float):
	forget()
	if game.phase!="build" or game.line_contract==3:return
	wave=game.wave
	clock=now
	_copy(game)

func _copy(obj:RefCounted):
	if _pages.has(obj):return
	var fields:={}
	_pages[obj]=fields
	for prop in obj.get_property_list():
		if not (prop.usage & PROPERTY_USAGE_SCRIPT_VARIABLE):continue
		var key:String=prop.name
		var value=obj.get(key)
		if value is RefCounted and not value is Resource:
			_copy(value)
		# Drawing and audio consume events only once.
		if key=="events" and value is Array:fields[key]=value.slice(0,0)
		else:fields[key]=value.duplicate(true) if value is Array or value is Dictionary else value

func ready(game)->bool:
	return _pages.has(game) and game.wave==wave and game.phase in ["wave","lost"]

func restore(game)->bool:
	if not ready(game):return false
	for item in _pages:
		var values:Dictionary=_pages[item]
		for key in values:item.set(key,values[key])
	forget()
	return true
