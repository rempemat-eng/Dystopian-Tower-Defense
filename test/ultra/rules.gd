extends SceneTree
## Simulation and ground-wash regression, independent of presentation.
const Entry=preload("res://test/ultra/entry.gd")
const Ultra=preload("res://src/regional/line/ultra.gd")
const Wash=preload("res://src/site_wash.gd")
var checks:=0
var errors:=0
func verify(ok:bool,msg:String):
	checks+=1
	if not ok:
		if errors<20:push_error(msg)
		errors+=1

func card(index:int):
	var book:=Entry.signed_book()
	var id:String=Entry.Book.IDS[index]
	var loadout:=book.ultra_loadout(index)
	var ordinary=Entry.fresh(index,book)
	ordinary.line_contract=0
	var current:Array=ordinary.waves.duplicate(true)
	Ultra.apply(ordinary,index,0)
	verify(ordinary.waves==current and not ordinary.map.equipment.has("ultra_leg"),id+" campaign changed")
	var kit:=loadout.duplicate()
	kit.reverse()
	verify(book.ultra_assign(index,kit),id+" alternate roster")
	for leg in 3:
		var g=Entry.fresh(index,book)
		var original:Array=g.waves
		Ultra.apply(g,index,leg)
		Entry.Commission.open_ground(g)
		var spec:Dictionary=g.map.equipment
		verify(original==current,id+" edited base book")
		verify(spec.ultra_leg==leg and spec.ultra_note==Ultra.notes(index)[leg],id+" wrong card")
		var waves:Array=g.waves.duplicate(true)
		Ultra.apply(g,index,(leg+1)%3)
		Entry.Commission.open_ground(g)
		verify(g.waves==waves and g.scrap==Ultra.SPEND[leg],id+" two starts")
		verify(g.tower_types()==kit and not g.dispatch_relief(0,"repeater",book.unlocked_jobs()),id+" crew lock")
		verify(not g.can_repair() and not g.keep_going(),id+" side effects")
		for w in g.waves:
			for k in w.formation.length():
				if w.formation[k]==" ":continue
				var track:int=g.map.traffic.grade(w,k)
				verify(track>=0 and track<g.map.grade_count(),id+" road")
			if w.has("escorts"):
				for pos in w.escorts:
					verify(pos>0 and w.formation[pos-1]==" " and w.formation[pos]!=" ",id+" escort index")
		match leg:
			0:
				var yard:Rect2=spec.ultra_closed
				var admissible:=false
				for p:Vector2 in g.map.sites:
					if not yard.has_point(p):continue
					if not ordinary.legal_site(p,"repeater"):continue
					admissible=true
					verify(g.site_reason(p,"repeater")=="Yard closed" and not g.build(p,"repeater"),id+" no site refusal")
				verify(admissible,id+" yard had no legal sites")
				var mask:=Wash.new()
				mask.prepare(g,"repeater")
				verify(not mask.lines.is_empty(),id+" no placement choices")
				for at in range(0,mask.lines.size(),2):
					verify(not yard.has_point(mask.lines[at]) and not yard.has_point(mask.lines[at+1]),id+" lit closed ground")
			1:
				var pos:Vector2=g.map.sites.front()
				verify(g.build(pos,"repeater"),id+" dial footing")
				var t:Dictionary=g.towers.back()
				verify(g.upgrade(t.id) and g.upgrade(t.id) and g.upgrade(t.id,0),id+" locked fitting")
				verify(t.priority==Ultra.PRIORITY[index] and not g.can_change_priority(t),id+" refit broke dial")
				verify(not g.set_priority(t.id,"smart") and t.priority==Ultra.PRIORITY[index],id+" changed dial")
				verify(g.sell(t.id) and g.build(pos,"repeater") and g.towers[0].priority==Ultra.PRIORITY[index],id+" sale bypass")
			2:
				var a:Dictionary=original[-1]
				var b:Dictionary=g.waves[-1]
				var marker:String=Ultra.ESCORT[index][0]+" "
				var gate:int=b.formation.find(Ultra.ESCORT[index][2])
				verify(b.formation.left(gate).contains(marker),id+" late escort")
				verify(b.formation.length()==a.formation.length()+marker.length(),id+" replaced boss convoy")
		g.phase="won"
		verify(g.run_summary().stars==0,id+" awarded campaign stars")
	ordinary.phase="won"
	verify(ordinary.run_summary().stars==3,id+" campaign award changed")

func _initialize():
	for i in 16:card(i)
	print("Ultra rules: %d checked, %d failed"%[checks,errors])
	quit(int(errors>0))
