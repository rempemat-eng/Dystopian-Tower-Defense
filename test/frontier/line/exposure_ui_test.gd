extends SceneTree
## No rendered scene required. Campaign gauge, manifests and live debits
## must agree even after a trailer drops or the last exposed unit goes.
const Runs=preload("res://test/frontier/line/references.gd")
const HUD=preload("res://src/hud.gd")
const Ledger=preload("res://src/regional/ledger.gd")
const Books=preload("res://src/regional/books.gd")
var checks:=0
var failures:=0

func check(ok:bool,why:String):
	checks+=1
	if not ok:
		failures+=1
		push_error(why)

func inspect(ui,g,limit:int):
	ui.game=g
	ui.app={"game":g,"spilling":false,"aimed_spell":""}
	var stock:String=HUD.Reserve.unit(g.reserve_id)
	var tag:="%s %d "%[g.map.id,g.mode]
	check(g.limited() and "%d %s at risk"%[limit,stock] in ui.reserve_hint(),tag+"reserve hover")
	check("%d "%limit+stock in ui.limit_note() and HUD.book.get_string_size(ui.limit_note(),HORIZONTAL_ALIGNMENT_LEFT,-1,18).x<=400,tag+"field guide limit")
	check("Standpipe surges" in ui.reserve_hint() and "surges" in ui.limit_note(),tag+"only Standpipe surges share the raid limit")
	for wave in range(1,11):
		g.wave=wave
		if g.map.id=="salt" and wave==3:
			check("press T " in ui.lesson_tip(),tag+"western targeting key")
		var forecast:=Books.preview(g)
		for code in g.convoy:
			var spec:Dictionary=g.convoy[code]
			var amount:int=mini(limit,spec.damage)
			check(HUD.gate_debit(spec,g)=="−%d"%amount,tag+"manifest "+code)
			check(HUD.gate_terms(spec,g.water,g.reserve_id,g)=="Up to %d "%amount+stock,tag+"arrival hint "+code)
			if code in g.dispatch().formation.get_slice(" ",0):
				check("−%d"%amount in forecast,tag+"first group")
			if spec.has("toll_line"):
				check("%.1f s"%spec.ram_seconds in ui.behavior(g.convoy.keys().find(code)),tag+"ram instructions")
	g.phase="wave"
	if g.convoy.has("D") and g.convoy.D.get("trial","")=="train":
		for count in 3:
			var debit:int=g.train_load(count)
			g.tractor={"tanks":count,"damage":debit}
			check(ui.arrival_load(g.convoy.D)==debit and "%d "%debit+stock in ui.vehicle_hint(g.convoy.keys().find("D")),tag+"Last Draw changes its load")
		g.tractor={}
	var cab:={"damage":20,"type":"buggy","hp":9,"max_hp":10}
	g._debit(limit-1)
	check("−1 "+stock in HUD.cab_receipt(g,cab),tag+"no false fatal debit")
	g.charged=true
	g.scrap=g.spell_cost("spill")-1
	check(not ui.can_spill(),tag+"short by one scrap")
	g.scrap+=1
	check(ui.can_spill(),tag+"can buy a wash with one unit exposed")
	if g.map.id=="deadwater":
		g.enemies.append({"toll_line":1.,"warning":1.})
		check("Press B now" in ui.spell_hint("spill"),tag+"direct ram counter ready")
		g.scrap-=1
		check("Press B now" not in ui.spell_hint("spill") and "Need 1 more scrap" in ui.spell_hint("spill"),tag+"ram counter unaffordable")
		g.scrap+=1
		g.spell_timers.spill=5.
		check("Press B now" not in ui.spell_hint("spill") and "Ready in 5 s" in ui.spell_hint("spill"),tag+"ram counter recharging")
		g.spell_timers.clear()
		g.enemies.pop_back()
	g._debit(1)
	check("sealed" in ui.reserve_hint() and "sealed" in HUD.cab_receipt(g,cab),tag+"seal")
	check(HUD.gate_debit(cab,g)=="0" and "sealed" in HUD.gate_terms(cab,g.water,g.reserve_id,g),tag+"sealed forecast")
	check(ui.can_spill() and ui.spill_status()!="SEALED" and ui.surge_state({})=="SEALED",tag+"only reserve-powered actions close")
	g.phase="build"
	g.water=1
	check("Takes all remaining "+stock==HUD.gate_terms(cab,g.water,g.reserve_id,g),tag+"fresh wave and low reserve")

func _initialize():
	for index in 8:
		var ui=HUD.new() if index<4 else Ledger.new()
		for mode in 3:inspect(ui,Runs.commission(index,mode),[4,6,5][mode])
		ui.free()
	for label in ["4 AT RISK","5 AT RISK","6 AT RISK","SEALED"]:
		check(HUD.heavy.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,13 if label=="SEALED" else 12).x<=44,"Reserve label fits "+label)
	print("Campaign exposure UI: %d checks, %d failed"%[checks,failures])
	quit(1 if failures else 0)
