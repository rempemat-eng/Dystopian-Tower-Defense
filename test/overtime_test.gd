extends SceneTree
## Every generated dispatch uses the ordinary cursor and traffic controller.
## See overtime_replay_test.gd for uninterrupted player actions and saves.
const Game:=preload("res://src/game.gd")
var checks:=0
var failed:=0

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(label)

func _initialize():
	quit(1)
	for stop in Game.Map.MAPS.size():
		for mode in Game.MODES.size():
			_book(stop,mode)
		_finish(stop)
		_spawn_list(stop)
	_replacement_seals()
	_cap()
	_local_tools()
	print("Overtime: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))

func _road(stop:int,mode:=1)->Game:
	return Game.new(stop,mode,0,{},false,true)

func _valid(g:Game,row:Dictionary)->bool:
	var order:String=row.formation
	if order.is_empty() or order.strip_edges()!=order or "  " in order:return false
	if order.count("X")!=int(g.inspection()):return false
	if row.name.is_empty() or row.spacing<=0. or row.gap<=0. or not is_finite(row.scale) or row.scale<=0.:return false
	var classes:={}
	var count:=0
	var dual:=g.map.merge>=0
	if dual and (row.grades.length()!=order.length() or not "0" in row.grades or not "1" in row.grades):return false
	for i in order.length():
		var code:=order[i]
		if code==" ":
			if dual and row.grades[i]!=" ":return false
			continue
		if not g.convoy.has(code):return false
		if dual and (row.grades[i] not in ["0","1"] or (code=="k" and row.grades[i]!="0")):return false
		classes[code]=true
		count+=1
	if g.mode==2:
		var at:=order.find("h")
		if at<0 or order[at+1]!="h" or (dual and row.grades[at]!=row.grades[at+1]):return false
	if g.stop in [1,3] and not classes.has("t"):return false
	if g.stop==2 and not classes.has("d"):return false
	return classes.size()<=8 and count==g.remaining and count<=65

func _book(stop:int,mode:int):
	var g:=_road(stop,mode)
	var other:=_road(stop,mode)
	var campaign:=Game.new(stop,mode)
	var label:="%s / %s "%[g.map.title,Game.MODES[mode]]
	check(g.overtime and not g.challenge and g.waves==campaign.waves,label+"opening ten preserved")
	var first:=[]
	var second:=[]
	var aligned:=true
	var sorted:=true
	var repeatable:=true
	for n in range(1,26):
		g.wave=n
		var ticket:=g.dispatch()
		if n<=10:
			aligned=aligned and ticket==campaign.waves[n-1]
		else:
			other.wave=101
			other.dispatch()
			other.wave=n
			repeatable=repeatable and ticket==other.dispatch()
			aligned=aligned and _valid(g,ticket)
			sorted=sorted and g.inspection()==(n%5==0)
			if n<=15:first.append(ticket.name)
			elif n<=20:second.append(ticket.name)
	check(aligned and sorted,label+"timing, class limits, escorts and grade assignments")
	first.sort()
	second.sort()
	check(repeatable and first==second and first[0]!=first[1] and first[1]!=first[2] and first[2]!=first[3]
		and first[3]!=first[4],label+"five named orders per book, independent of preview history")
	g.wave=11
	other.wave=16
	check(g.dispatch().formation!=other.dispatch().formation and g.dispatch().scale<other.dispatch().scale,
		label+"different second opening and increasing pressure")
	g.wave=101
	other.wave=101
	check(g.dispatch()==other.dispatch() and g.waves==campaign.waves and _valid(g,g.dispatch()),
		label+"restore past one hundred without growing the authored list")
	g.wave=999999
	check(_valid(g,g.dispatch()) and g.waves.size()==10,label+"high book remains bounded")
	if mode==0:
		check(g.preview_train()==g.dispatch().formation.get_slice(" ",0),label+"Relief forecasts first train")
	else:check(g.preview_train().is_empty(),label+"no Relief-only preview")

func _finish(stop:int):
	var plain:=Game.new(stop)
	plain.wave=10
	plain.start_wave()
	plain._finish_wave()
	check(plain.phase=="won" and not plain.stand_down() and plain.run_summary().stars>0,"Ordinary finale still awards stars")
	var trial:=Game.new(stop,1,0,{},true,true)
	check(trial.challenge and not trial.overtime,"Challenge takes precedence over an invalid combined order")
	var g:=_road(stop)
	check(not g.stand_down(),"No score before a single clear")
	g.wave=10
	var w:=g._make_enemy(g.convoy.h,1)
	g._kill(w)
	g.start_wave()
	check(not g.wrecks and not g.stand_down(),"Launch clears old loads and cannot cash out")
	g._kill(g._make_enemy(g.convoy.h,1))
	g.charged=false
	g._finish_wave()
	check(g.wave==11 and g.phase=="build" and g.charged and g.ledger.waves==Game.CLEAR_BONUS
		and g.wrecks.size()==1 and g.collect(g.wrecks.front().id),"Tenth clear pays, rearms and leaves salvage")
	g.wave=15
	g.start_wave()
	g._finish_wave()
	check(g.wave==16 and g.stand_down() and g.phase=="won" and not g.start_wave()
		and not g.stand_down() and g.wave-1==15 and g.run_summary().stars==0,"Second inspection permits one starless receipt")
	var loss:=_road(stop)
	loss.wave=15
	loss.start_wave()
	loss.water=0
	loss._finish_wave()
	check(loss.phase=="lost" and loss.wave-1==14 and not loss.stand_down() and not loss.ledger.waves,"Loss credits completed waves only")

func _spawn_list(stop:int):
	var g:=_road(stop,2)
	g.wave=15
	var row:=g.dispatch()
	var total:=g.remaining
	g.start_wave()
	var accurate:=true
	var arrivals:=0
	var inspection:=false
	# Isolate entry logic. Remove each arrival before releasing the next.
	for i in row.formation.length():
		var code:String=row.formation[i]
		if code==" ":continue
		g._spawn_in=0.
		g._spawn()
		if g.enemies.size()!=1:
			accurate=false
			break
		var e:Dictionary=g.enemies.pop_front()
		accurate=accurate and e.type==g.convoy[code].type and e.grade==g.map.traffic.grade(row,i)
		accurate=accurate and e.hp==roundi(g.convoy[code].hp*row.scale)
		if code=="X":
			inspection=e.get("machine","pass")==g.convoy.X.get("machine","pass") and e.has("drought_line")
		arrivals+=1
	check(accurate and inspection and total==arrivals and g.remaining==0,"Forecast matches grade, strength and Drought machine")
	g.step(Game.TICK)
	check(g.phase=="build" and g.wave==16 and g.remaining>0,"Last cursor moves to next book")

func _cap():
	var g:=_road(0)
	g.wave=12
	g.start_wave()
	for i in Game.Overtime.LIMIT:
		var e:=g._make_enemy(g.convoy.b,10)
		e.distance=20.
	g._spawn()
	check(g.enemies.size()==Game.Overtime.LIMIT and g._cursor==0,"Capacity holds dispatch without losing its head")
	g.enemies.pop_back()
	g._spawn()
	check(g.enemies.size()==Game.Overtime.LIMIT and g._cursor==1,"Opening a slot releases the waiting unit")

func _local_tools():
	var salt:=_road(2)
	salt.wave=101
	salt.start_wave()
	salt._kill(salt._make_enemy(salt.convoy.h,1))
	var load:Dictionary=salt.wrecks.front()
	var bed:=salt._make_enemy(salt.convoy.d,10000)
	bed.distance=load.distance-1.
	salt.rules.step(salt)
	for i in 151:salt.rules.step(salt)
	check(bed.type=="buggy" and bed.max_hp==roundi(salt.convoy.r.hp*salt.dispatch().scale),
		"Recovered chassis reads its live dispatch past wave 100")
	salt.enemies.clear()
	salt._kill(salt._make_enemy(salt.convoy.h,1))
	check(salt.rules.bank(salt,salt.wrecks[0].id) and salt.rules.tool_status(salt)=="SPENT","One crane lift")
	salt._finish_wave()
	salt.start_wave()
	check(salt.rules.tool_status(salt)=="READY","New absolute wave reopens crane")
	var coast:=_road(3)
	coast.wave=15
	coast.start_wave()
	check(coast.rules.pump(coast,1) and coast.use_spill(coast.map.road[coast.map.equipment.pockets[0].x]),"Pump and Spillway independent")
	coast._finish_wave()
	check(coast.wave==16 and coast.charged and coast.rules.pumped==-1 and not coast.spill,"Tide and tools reset at inspection")

func _replacement_seals():
	var g:=_road(0)
	g.wave=15
	g.water=5
	g._earn("bounty",1500)
	for i in 3:check(g.repair(),"Earlier allowances still present")
	check(not g.repair() and g.repair_limit()==3,"Inspection in progress cannot pay out")
	g.wave=16
	var cash:=g.scrap
	check(g.repair() and g.scrap==cash-240 and not g.repair(),"One return seal from the first extra inspection")
	g.wave=20
	check(not g.repair(),"No double claim before the next inspection")
	g.wave=21
	check(g.repair() and not g.repair(),"One more spare on the second return")
	var g5:=Game.new(3,1,5,{},false,true)
	g5.wave=500
	check(g5.repair_limit()==1,"Portable kit has no depot resupply")
	var save:=preload("res://src/profile.gd").new("")
	var regular:=Game.new()
	regular.phase="won"
	save.finish(regular)
	check(save.save_run(g),"Allow receipts for repairs after wave 15")
	var restored=save.restore()
	check(restored!=null and restored.repairs==5 and restored.scrap==g.scrap,"Exact multi-book repair bill after Continue")
	save.checkpoint.wave=20
	save.checkpoint.completed=19
	check(save.restore()==null,"Reject a seal paid for by a future inspection")
