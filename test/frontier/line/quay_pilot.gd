extends RefCounted
var release:=true
## Four posts with four refits hold the lift or the two defrost bends.
## The reinvestment order spends salvage every twelve seconds, operates
## the local plant and reserves one Spillway use for the final machine.
const Orders=preload("res://test/frontier/line/east_runs.gd")
const BASIC:={
	"dock":[[1,"scale"],[6,"repeater"],[0,0],[2,"capstan"],[6,0],[0,0],[0,0]],
	"thaw":[[4,"condenser"],[0,0],[0,0],[2,"grit"],[8,"sight"],[8,1],[0,0]]}
var refits:=preload("res://test/frontier/line/refit_order.gd").new()
var cursor:=0

func buy(g,good:bool):
	if good:
		while Orders.hire(g,"repeater",refits):pass
		return
	var plan:Array=BASIC[g.map.id]
	if g.line_contract<0 or not g.has_method("field_stats"):
		plan=plan.duplicate()
		plan[6]=[6,0] if g.map.id=="dock" else [8,1]
	while cursor<plan.size():
		var item:Array=plan[cursor]
		var site:Vector2=g.map.sites[item[0]]
		if item[1] is String:
			if not g.build(site,item[1]):return
		else:
			var bought:=false
			for t in g.towers:
				if g._point(t).is_equal_approx(site):
					bought=refits.fit(g,t.id,item[1],good)
					break
			if not bought:return
		cursor+=1

func prepare(g,good:bool):
	if good:g.clear_yard()
	refits.visit()
	buy(g,good)

func act(g,good:bool,tick:int):
	if not good:return
	if refits.ready(tick,g.wave>=3 and tick>0 and tick%120==0):buy(g,true)
	if g.map.id=="thaw":
		Orders.Thaw.attend(g,false,not release or g.wave!=10)
		return
	var cab:Dictionary=g.rules.passenger(g)
	if cab and g.rules.last_call!=g.wave:
		if cab.warning>0. or (g.wave<10 and cab.type=="sling" and g.rules.fraction<.75):
			g.rules.call_lift(g)
	for w in g.wrecks.duplicate():
		if w.value>=26 or w.owner>=0 or g.contested(w):g.collect(w.id)
	if not release:return
	if g.charged and g.wave==10:
		for e in g.enemies:
			if e.x>2.65 and e.x<8. and e.type=="shop":
				g.use_spill(g._point(e))
				break
