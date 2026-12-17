extends RefCounted
## Local shift options never touch the production route, profile or dispatch books.
const MODES:=["Relief","Standard","Drought"]
const TERMS:=["Duty","Dry shift","Overtime"]

static func start(g,contract:int):
	g.challenge=contract==1
	g.overtime=contract==2
	if g.challenge:
		g.restriction="dry_shift"
		g.charged=false

static func advance(g):
	if g.phase!="build" or g.line_contract>=0:return
	if g.challenge:g.charged=false
	# The campaign's Overtime deck only contains the four signed stops.
	# Extend this detached copy five tickets at a time before the next
	# dispatch is read. Keep a local machine as the fifth call in each book.
	if not g.overtime or g.wave<=g.waves.size():return
	var book:int=(g.wave-11)/5+1
	var roster:=[6,8,5,7]
	for index in 5:
		var slot:int=9 if index==4 else roster[(index+book)%4]
		var next:Dictionary=g.waves[slot].duplicate(true)
		next.scale=maxf(next.scale,g.waves[9].scale*.91)*(1.+.14*book)
		next.spacing=maxf(.54,next.spacing*pow(.95,book))
		next.gap=maxf(1.45,next.gap*pow(.94,book))
		next.name="OT %02d    %s"%[g.wave+index-10,next.name]
		g.waves.append(next)

static func unit(g)->String:
	return preload("res://src/reserve.gd").unit(g.reserve_id)

static func preview(g)->String:
	var group:String=g.dispatch().formation.get_slice(" ",0)
	var labels:=PackedStringArray()
	for code in g.convoy:
		var n:=group.count(code)
		if not n:continue
		var spec:Dictionary=g.convoy[code]
		var amount:int=g.take_at_gate(spec.damage) if g.limited() else spec.damage
		labels.append("%d× %s −%d"%[n,spec.get("name",g.LEAK_NAMES.get(spec.type,spec.type)),amount])
	return "First in    /    "+"     ".join(labels)+"    "+unit(g)+" each"
