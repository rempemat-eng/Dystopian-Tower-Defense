extends RefCounted
## A route book is independent of the four-stop profile and older line trial.
## Its check digit catches torn writes and accidental edits. No balances or
## unlock flags are stored. The receipts are the only source of stamps.
const EDITION:=9
const MAX_BYTES:=65536
const PREVIOUS_PAGES:=["challenges","met","lessons","ranks","active","rosters"]
const SPELL_PAGES:=PREVIOUS_PAGES+["spell_levels"]
const RECEIPTS:=SPELL_PAGES+["infinite"]
const BASE_PAGES:=RECEIPTS+["archive"]
const ULTRA_PAGES:=["ultra_runs","ultra_seals"]
const PAGES:=BASE_PAGES+ULTRA_PAGES

static func safe(path:String)->bool:
	var folder:=DirAccess.open("user://")
	if not folder or path!="user://"+path.get_file():return false
	for suffix:String in ["",".old",".new",".pending"]:
		var name:=path.get_file()+suffix
		if folder.is_link(name) or folder.dir_exists(name):return false
	return true

static func exists(path:String)->bool:
	for suffix in ["",".new",".old"]:
		if FileAccess.file_exists(path+suffix):return true
	return false

static func newer_edition(path:String)->bool:
	# Read only the plain format header. Do not parse unfamiliar save
	# contents as Godot variants or attempt a downgrade.
	for suffix in ["",".new",".old"]:
		if not FileAccess.file_exists(path+suffix):continue
		var file:=FileAccess.open(path+suffix,FileAccess.READ)
		if not file:return true
		var head:=file.get_buffer(mini(file.get_length(),256)).get_string_from_ascii()
		file.close()
		if not head.begins_with("[line]"):continue
		for key in head.split("\n"):
			if key.begins_with("edition=") and key.trim_prefix("edition=").to_int()>EDITION:return true
	return false

static func version(path:String)->String:
	if not FileAccess.file_exists(path):return ""
	var file:=FileAccess.open(path,FileAccess.READ)
	if not file or file.get_length()>MAX_BYTES:return "oversize"
	file.close()
	return FileAccess.get_sha256(path)

static func read(path:String,ids:Array,legacy:=false)->Dictionary:
	if not FileAccess.file_exists(path):return {}
	var source:=FileAccess.open(path,FileAccess.READ)
	if not source or source.get_length()>MAX_BYTES:return {}
	var text:=source.get_as_text()
	source.close()
	# Only Vector2i is a valid constructor in a handoff. Never pass object
	# expressions from a broken or foreign file to the variant parser.
	if not text.begins_with("[line]") or "(" in text.replace("Vector2i(",""):return {}
	var data:=ConfigFile.new()
	if data.parse(text)!=OK:return {}
	var edition=data.get_value("line","edition",0)
	if not edition is int or (edition!=1 if legacy else edition not in [2,3,4,5,6,7,8,EDITION]):return {}
	var state:={"results":{},"imported":false,"spell_levels":{},"infinite":{},"overtime_imported":false,"archive":{},"ultra_runs":{},"ultra_seals":{}}
	if legacy:
		if data.get_section_keys("line").size()!=1:return {}
		for key in PAGES:state[key]={}
	else:
		if edition<5:state.old_training=true
		if edition<6:state.old_issue=true
		# Check the old signed pages as written. New pages start empty.
		var pages:Array=PREVIOUS_PAGES if edition==2 else SPELL_PAGES if edition==3 else RECEIPTS if edition<6 else BASE_PAGES if edition<9 else PAGES
		if data.get_section_keys("line").size()!=pages.size()+(4 if edition>=4 else 3):return {}
		var seal=data.get_value("line","seal","")
		if not seal is String or seal.length()!=64:return {}
		data.erase_section_key("line","seal")
		if seal!=data.encode_to_text().sha256_text():return {}
		if not data.has_section_key("line","imported"):return {}
		var imported=data.get_value("line","imported")
		if not imported is bool:return {}
		state.imported=imported
		if edition>=4:
			var carried=data.get_value("line","overtime_imported",null)
			if not carried is bool:return {}
			state.overtime_imported=carried
		for key in pages:
			if not data.has_section_key("line",key):return {}
			var page=data.get_value("line",key)
			if not page is Dictionary:return {}
			state[key]=page
	for id in data.get_sections():
		if id=="line":continue
		if id not in ids:return {}
		var slips:={}
		for key in data.get_section_keys(id):
			if edition<4 and key=="Campaign":return {}
			slips[key]=data.get_value(id,key)
		state.results[id]=slips
		if legacy:state.lessons[id]=true
	return state

static func stage(path:String,state:Dictionary)->bool:
	var data:=ConfigFile.new()
	data.set_value("line","edition",EDITION)
	data.set_value("line","imported",state.imported)
	data.set_value("line","overtime_imported",state.overtime_imported)
	for key in PAGES:data.set_value("line",key,state[key])
	for id in state.results:
		for mode in state.results[id]:
			data.set_value(id,mode,state.results[id][mode])
	data.set_value("line","seal",data.encode_to_text().sha256_text())
	return data.save(path+".pending")==OK

static func install(path:String,rotate:bool,reset:bool)->bool:
	var folder:=DirAccess.open("user://")
	var name:=path.get_file()
	# Keep a verified .new across both renames. Never rotate a bad primary
	# over the fallback. A reset writes an empty fallback as well.
	if folder.rename(name+".pending",name+".new")!=OK:return false
	if reset or (not rotate and not FileAccess.file_exists(path+".old")):
		if folder.copy(path+".new",path+".pending")!=OK:return false
		if version(path+".pending")!=version(path+".new"):return false
		if folder.rename(name+".pending",name+".old")!=OK:return false
	elif rotate and folder.rename(name,name+".old")!=OK:return false
	return folder.rename(name+".new",name)==OK
