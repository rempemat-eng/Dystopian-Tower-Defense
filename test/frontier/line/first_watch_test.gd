extends SceneTree
## Reproduce an under-built first Standard watch. Buy four crews and two
## follow-up refits, then leave the scrap in the ledger. No timed inputs.
const Matrix=preload("res://test/frontier/line/west_matrix.gd")
const Issue=preload("res://src/regional/line/commission.gd")
const Hud=preload("res://src/hud.gd")
var failed:=0
var checks:=0

func check(ok:bool,line:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(line)

func _initialize():
	var g:=Matrix.Game.new(0,1)
	check(Issue.issue(g,Matrix.Book.new(false),0),"First campaign issue")
	var p:=Matrix.Driver.new("m2 v1 u2 u1 w4 r3 u2 v3",true)
	p.g=g
	p.signed_out=true
	p.use_repairs=false
	p.use_spills=false
	p.field_orders=11
	p.run()
	print("Four posts ",p.logs.map(func(row):return "%d/%d"%[row[1],row[2]]))
	check(g.towers.size()==4 and p.logs.size()==10,"Reach the last wave with four posts")
	if p.logs.size()==10:
		check(p.logs[1][1]==20 and p.logs[3][1]<20,"Time to learn, then a leak by wave four")
		check(p.logs[7][1]-p.logs[8][1]<6,"Wave nine avoids a double-digit drop")
	var overlay:=Hud.new()
	overlay.game=g
	check(not overlay.idle_tip().is_empty(),"Unspent scrap gets a next move")
	g.wave=9
	g.phase="build"
	check(overlay.lesson_tip().contains("6 water") and overlay.lesson_tip().contains("10"),"Name the ram cost one wave early")
	check(Hud.ram_fill({})==0. and Hud.ram_fill({"warning":1.25,"warning_seconds":2.5})==.5 and Hud.ram_fill({"rush":1.})==1.,"Track the real warning clock")
	overlay.free()
	# Actively reinvest scrap, but never use B or buy water. An invisible
	# hard requirement to press the counter would fail this replay.
	var defence:=Matrix.Game.new(0,1)
	check(Issue.issue(defence,Matrix.Book.new(false),0),"First visit without training")
	var paid:=Matrix.Driver.new(Matrix.ORDERS[0],true)
	paid.g=defence
	paid.signed_out=true
	paid.use_spills=false
	paid.use_repairs=false
	paid.field_orders=3
	paid.run()
	check(defence.phase=="won" and not paid.spills and not defence.repairs,"A crew defence can win without spending water")
	check(paid.logs.size()==10 and not paid.logs.back()[5].has("boss"),"Defeat the Toll collector on the road")
	check(defence.water>=14 and defence.water<=17,"Good untrained defence feels pressure but has a reserve")
	if paid.logs.size()==10:
		check(paid.logs[5][1]<paid.logs[4][1] and paid.logs[5][1]>=14,"The crossing leaks in the middle without collapsing")
	print("Reinvested / no Spillway ",paid.logs.map(func(row):return "%d/%d"%[row[1],row[2]]))
	print("First watch: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)
