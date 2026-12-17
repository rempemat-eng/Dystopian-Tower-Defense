extends RefCounted
## Isolated orders for recording and regression. Use the same commissioning
## as the route desk with a fresh in-memory book and no training.
const UPPER:=["siphon","draw","registry","ferry"]
const RETURN:=["beds","gallery","zero","taps"]
const SITES:=UPPER+RETURN
# The return visit to the bore uses the original mill trailer intact.
# Match the real type when the closing vehicle is a returning crew.
static func finale(site:String)->String:return "press" if site=="zero" else "boss"

static func closing(site:String,entry:Dictionary)->bool:
	# Other returning machines can lead the midpoint or penultimate convoy.
	if site=="taps":return entry.get("machine","")=="mainhead"
	return entry.type==finale(site)

const STYLES:=["good","a","b","weak","spam","mortar"]
const Book=preload("res://src/regional/line/book.gd")
const KIT:=["repeater","mortar","winch","sight","comb","flak"]

static func _file(site:String,part:String):
	if site not in SITES:return null
	var base:="test/season/grey" if part in ["orders","play"] else "src/regional"
	var path:="res://%s/%s/%s.gd"%[base,site,part]
	return load(path) if ResourceLoader.exists(path) else null

static func issue(site:String,style:="good"):
	var stop=_file(site,"register")
	var orders=_file(site,"orders")
	if not stop or not orders or style not in STYLES:return null
	var g=stop.make(1)
	if not g or g.map.id!=site:return null
	var plan:=order(g,style)
	var opening:String=starter(site,style)
	var kit:=[opening]
	for step in plan:
		if step[1] is String and step[1] not in kit:kit.append(step[1])
	for crew in orders.ROSTER+KIT:
		if kit.size()>=6:break
		if crew not in kit:kit.append(crew)
	var records:=Book.new(false)
	var index:=Book.IDS.find(site)
	for i in index:records.results[Book.IDS[i]]={}
	if not records.assign(index,kit):
		push_error("Invalid issue for %s %s %s"%[site,style,kit])
		return null
	if not preload("res://src/regional/line/commission.gd").issue(g,records,index):return null
	preload("res://src/regional/line/shifts.gd").apply(g,index,0)
	preload("res://src/regional/line/commission.gd").open_ground(g)
	var berth:int=orders.get_script_constant_map().get("BERTH",{}).get(style,0)
	if not g.build(g.map.sites[berth],opening):return null
	return g

static func starter(site:String,style:String)->String:
	var book:Dictionary=_file(site,"orders").get_script_constant_map()
	return book.get("OPENERS",{}).get(style,"repeater")

static func order(g,style:String)->Array:
	var data:Dictionary=_file(g.map.id,"orders").get_script_constant_map()
	if data.has(style.to_upper()):return data[style.to_upper()].duplicate(true)
	var out:=[]
	if style=="weak":
		# Start with the issued Ratchet and three paid posts. Cap refits at four.
		var hired:=[0]
		var refits:=0
		for s in data.GOOD:
			if s[1] is String:
				if hired.size()>=4 or s[0] in hired:continue
				hired.append(s[0])
			else:
				if s[0] not in hired or refits>=4:continue
				refits+=1
			out.append(s)
	elif style in ["spam","mortar"]:
		# Prefer the same sites as GOOD. Give both one-type orders every
		# opportunity to spend before extending to other legal sites.
		var sites:=[0]
		for s in data.GOOD:
			if s[0] not in sites:sites.append(s[0])
		for i in g.map.sites.size():
			if i not in sites:sites.append(i)
		for i in sites:
			if i!=0 or style=="mortar":out.append([i,"mortar" if style=="mortar" else "repeater"])
			out.append_array([[i,i%2],[i,i%2]])
	return out

var refits:=preload("res://test/frontier/line/refit_order.gd").new()
var plan:=[]
var cursor:=0
var failure:=""
func buy(g,full:=true):
	while cursor<plan.size():
		var step:Array=plan[cursor]
		if step[0]<0 or step[0]>=g.map.sites.size():
			failure="Unknown site %d"%step[0]
			return
		var here:Vector2=g.map.sites[step[0]]
		if step[1] is String:
			if not g.build(here,step[1]):return
		else:
			var matched:=false
			for t in g.towers:
				if not g._point(t).is_equal_approx(here):continue
				if not refits.fit(g,t.id,step[1],full):return
				matched=true
				break
			if not matched:
				failure="No crew at site %d"%step[0]
				return
		cursor+=1

func prepare(g,weak:bool):
	if not weak:g.clear_yard()
	refits.visit()
	buy(g,not weak)

func act(g,tick:int):
	if refits.ready(tick,g.wave>=3 and tick>0 and tick%120==0):buy(g)
	for w in g.wrecks.duplicate():
		if w.value>=26 or w.get("owner",-1)>=0 or g.contested(w):g.collect(w.id)
