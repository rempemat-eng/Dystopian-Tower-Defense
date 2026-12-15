extends RefCounted
## Separate route stamp book. A next stop is earned by a full duty on
## any level. No inherited route, user path or Continue slot is read.
const FILE="user://line-eight.cfg"
const IDS:=["deadwater","limekiln","canal","mill","salt","coast","dock","thaw"]
const NAMES:=["Deadwater Pass","Limekiln Cut","Ropewalk","Rag mill","Salt Exchange","Low Tide Works","Dry Dock 12","The thaw line"]
const BASE:=[0,1,-1,-1,2,3,-1,-1]
const STOCK:=["water","water","water","water","water","water","fuel","oil"]
const UNITS:=["WATER","WATER","WATER","WATER","WATER","WATER","DIESEL","HEATING OIL"]
const AREA:=["DRY COUNTRY","DRY COUNTRY","DRY COUNTRY","DRY COUNTRY","DRY COUNTRY","THE HARBOUR","THE HARBOUR","THE NORTH"]
const MODES:=["Relief","Standard","Drought"]
const TITLES:=["The first draw","Chalk on the glass","No road across","Paper money","Last freight","Salt in the main","A drum for the pumps","Boilers at first light"]
const BEAT:=[
	"The Board sent its empty tankers back. The lower farms still need their morning water.",
	"Both quarry benches are emptying. The kilns need clean water to put the fires out.",
	"The old canal ran dry. The lock crew still hauls traffic across the cut, one load at a time.",
	"The mill makes paper for ration books. A covered load has slipped into the sorting yard.",
	"The next water train is due at dawn. Keep the exchange open until the last wagon loads.",
	"The sea gate is leaking. Salt water in the main would ruin all five inland deliveries.",
	"The pumps have one night of fuel. Keep the diesel here until the northbound ship clears.",
	"The railhead has gone quiet. One boiler charge will keep the infirmary warm until dawn."]
const MOVE:=[
	"Build beside the junction. The same tanker comes past twice.",
	"Turn the fan before the wave. Keep dust out of the sight line at the scales.",
	"Cut the water cart. Cash it in or let it block the next crossing.",
	"Switch the blinds. Expose the short road or cover both returns.",
	"Spend each pad carefully. Lift a wreck before it turns into another truck.",
	"Read the tide board. Drain the bank where tenders can pass the queue.",
	"Hold a sling on the way down or save the brake for the floating workshop.",
	"Clear one bend of steam. Stop the travelling boiler before it opens the shoulder."]
const LEVELS:=["Crossing","Two grades","Queues","Sight lines","Limited pads","Rising tide","Lift timing","Steam & ice"]
var results:={}
var warning:=""
var persist:=true

func _path()->String:
	return FILE

func _init(save_records:=true):
	persist=save_records
	if not persist:return
	var path:=_path()
	if _load(path):return
	if not FileAccess.file_exists(path) and _load(path+".new"):
		warning="Recovered the interrupted route stamp"
	elif _load(path+".old"):
		warning="Recovered the previous route book"
	elif FileAccess.file_exists(path):
		warning="Unreadable trial book. Starting at the Pass."

func _load(path:String)->bool:
	var data:=ConfigFile.new()
	if not FileAccess.file_exists(path) or data.load(path)!=OK:return false
	var edition=data.get_value("line","edition",-1)
	if not edition is int or edition!=1:return false
	for section in data.get_sections():
		if section!="line" and not section in IDS:return false
	var restored:={}
	var open:=true
	for id in IDS:
		if not data.has_section(id):
			open=false
			continue
		if not open:return false
		var modes:={}
		for key in data.get_section_keys(id):
			var slip=data.get_value(id,key)
			if not key in MODES or not slip is Vector2i:return false
			if slip.x<1 or slip.x>3 or slip.y<1 or slip.y>(15 if key=="Drought" else 20):return false
			modes[key]=slip
		if modes.is_empty():return false
		restored[id]=modes
	results=restored
	return true

func _save()->bool:
	var data:=ConfigFile.new()
	data.set_value("line","edition",1)
	for id in results:
		for mode in results[id]:data.set_value(id,mode,results[id][mode])
	var folder:=DirAccess.open("user://")
	var path:=_path()
	var name:=path.get_file()
	if not folder or folder.is_link(name) or folder.is_link(name+".old") or folder.is_link(name+".new"):return false
	if data.save(path+".new")!=OK:return false
	# Only displace the last known good backup with a valid book.
	if FileAccess.file_exists(path) and warning=="":
		# A live edit or partial write to the old book must never cost the fallback.
		var check=get_script().new(false)
		if check._load(path) and folder.rename(name,name+".old")!=OK:return false
	if folder.rename(name+".new",name)!=OK:return false
	warning=""
	return true

func cleared(index:int)->bool:
	return index>=0 and index<IDS.size() and results.has(IDS[index])

func available(index:int)->bool:
	return index>=0 and index<IDS.size() and (index==0 or cleared(index-1))

func best(index:int,mode:int)->Vector2i:
	return results.get(IDS[index],{}).get(MODES[mode],Vector2i.ZERO)

func stars(index:int)->int:
	var count:=0
	for mode in MODES.size():count=maxi(count,best(index,mode).x)
	return count

func total()->int:
	var count:=0
	for i in IDS.size():count+=stars(i)
	return count

func stamp(index:int,g)->bool:
	if not available(index) or g.map.id!=IDS[index] or g.reserve_id!=STOCK[index]:return false
	if g.mode not in range(3) or g.phase!="won" or g.challenge or g.overtime or g.waves.size()!=10 or g.wave!=10 or g.water<=0:return false
	var slip:=Vector2i(g.run_summary().stars,g.water)
	var old:=best(index,g.mode)
	if slip.x<=0 or slip.x<old.x or (slip.x==old.x and slip.y<=old.y):return false
	if not results.has(g.map.id):results[g.map.id]={}
	results[g.map.id][MODES[g.mode]]=slip
	if persist and not _save():warning="Route held in memory. Could not write the trial book."
	return true
