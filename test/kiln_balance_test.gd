extends SceneTree
## Repeatable Standard replays. No privileged grants or changes to the clock.
const Defense=preload("res://test/defense.gd")
const Game=preload("res://src/game.gd")
# Record the real burst before the frame sweeps up old dust. Reading
# clouds at wave end would always give zero, even if all five vents fire.
class Observed extends "res://src/game.gd":
	var bursts:=0
	var clouds:=0

	func _boss(unit:Dictionary) -> void:
		var before:=dust.size()
		var warning:float=unit.warning
		super._boss(unit)
		if warning>0 and unit.warning==0 and unit.rest>0:
			bursts+=1
			clouds+=dust.size()-before

var checks:=0
var failed:=0

func _initialize():
	quit(1)
	var filter:=OS.get_cmdline_user_args()
	var base:=Game.new(1)
	var drought:=Game.new(1,2)
	for i in base.waves.size():
		var ratio:float=drought.waves[i].scale/base.waves[i].scale
		check(is_equal_approx(ratio,1. if i<6 else base.map.equipment.late_hp),"Escorts gain the advertised protection from wave seven")
	var night:Dictionary=base.waves[8]
	var last:Dictionary=base.waves[9]
	check(last.scale>night.scale and night.formation.count("k")==last.formation.count("k"),"The final firing raises pressure without concentrating wings in train nine")
	check(last.formation.rfind("k")>last.formation.find("X"),"The Rake has a wing escort behind it")
	var stock_trace:=[]
	var clears:=0
	var balances:Array[int]=[]
	for name in ["Needle","Brake","Blast","Chain","Lift","Pier","Latch","High","Bus","Prism","Stock","Fixed","Pivot","OffAxis"]:
		if filter and name not in filter:continue
		var active:bool=name not in ["Needle","Brake","Blast","Chain"]
		var plan:String={"Stock":"Ridge","Fixed":"Gauge","Pivot":"Gauge","OffAxis":"Gauge"}.get(name,name)
		var d:=Defense.new(Defense.QUARRY[plan],active)
		var g:=Observed.new(1)
		d.g=g
		d.aim=name not in ["Stock","Fixed"]
		if name in ["Stock","Fixed","Pivot","OffAxis"]:
			d.field_orders=9
			d.use_repairs=false
			d.late_hold=1.
			d.cancel_local=false
		if name=="OffAxis":d.bearings[6]=2.7
		if name=="Pivot":
			# Match Fixed exactly through wave nine, then rotate across the scale.
			d.bearings.fill(g.fan.angle)
			d.bearings[9]=-2.36
		d.run()
		var l:=g.ledger
		var gross:int=Game.START_SCRAP+l.sales+l.bounty+l.salvage+l.waves+l.tags
		print(name," ",d.logs," ",g.phase," ",l," spills ",d.spills," rake clouds ",g.clouds)
		check(d.signed_out and not d.transferred,name+" uses only crews available on the first visit")
		check(gross-l.spent-l.repairs==g.scrap,name+" balanced books")
		check(d.logs.all(func(row):return row[7]<150),name+" no stalled convoy")
		if not active:
			check(not d.spills and not l.salvage and g.towers.all(func(t):return t.priority=="first"),name+" no wave actions")
			check(g.phase=="lost" and g.wave in [7,8],name+" defeated by the eighth train")
		elif name in ["Pivot","OffAxis"]:
			check(not l.repairs and g.bursts>0 and g.clouds==g.bursts,"A fan across the scale clears four of the five vents")
			if name=="Pivot" and stock_trace:
				check(stock_trace==d.logs.slice(0,9),"Turning the fan on the last shift leaves nine identical dispatches")
		elif name in ["Fixed","Stock"]:
			check(g.wave==10 and g.bursts>0 and not l.repairs,name+" leaves the Rake and repair account untouched")
			check(g.clouds==5*g.bursts,"The fixed return bearing leaves all five vents exposed")
			if name=="Stock":
				check(g.phase=="lost" and g.scrap>300,"Unspent stock cannot turn back the final machine")
			else:
				stock_trace=d.logs.slice(0,9)
		else:
			check(g.phase=="won" and d.elapsed>=720 and d.elapsed<=900,name+" clears in 12 to 15 minutes")
			check(d.spills>=1,name+" uses spillway")
			check(g.water>=5 and g.water<=14+g.repairs,name+" finishes in band")
			balances.append(g.scrap)
			if g.water<=12:clears+=1
			check(l.salvage>=gross*.27 and l.salvage<=gross*.41,name+" salvage matters")
			check(l.tags<=gross*.09,name+" marks remain a side income")
			print("  Pickups ",g.pickups,"  Auto ",d.reels,"  Medal ",g.run_summary().best)
	if not filter:
		check(clears>=4,"Most shifts finish on five to twelve water")
		balances.sort()
		check(balances.size()==6 and balances[2]+balances[3]<130,
			"The median quarry balance buys less than a Feed drum")
	print("Kiln balance: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(label)
