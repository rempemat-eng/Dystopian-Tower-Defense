extends SceneTree
## Archived Standard orders, separate from frontier/line/references.gd.
## Keep their purchases and priorities, including the failed orders.
const Defense=preload("res://test/defense.gd")
const Game=preload("res://src/game.gd")
# Wave reached, water, remaining scrap and paid Spillway casts. A zero
# water entry is a defeat, even when the order reached the final wave.
const ARCHIVE:={
	"Needle":[7,0,99,0],"Brake":[8,0,163,0],"Blast":[7,0,110,0],"Chain":[8,0,110,0],
	"Lift":[9,0,85,1],"Pier":[10,0,29,3],"Latch":[10,12,128,1],
	"High":[9,0,35,2],"Bus":[10,20,162,1],"Prism":[10,20,57,2],
	"Stock":[10,0,310,3],"Fixed":[9,0,59,2],"Pivot":[9,0,59,2],"OffAxis":[9,0,71,2]}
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
	_fan_check()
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
		var finish:=[g.wave,g.water,g.scrap,d.spills]
		check(finish==ARCHIVE[name],name+" archived finish changed to "+str(finish))
		check(g.phase==("won" if ARCHIVE[name][1] else "lost"),name+" archived result")
		check(g.spell_casts.get("spill",0)==d.spills and d.spills<=g.wave,name+" paid casts match the log")
		if not active:
			check(not d.spills and not l.salvage and g.towers.all(func(t):return t.priority=="first"),name+" no wave actions")
			check(g.phase=="lost" and g.wave in [7,8],name+" defeated by the eighth train")
		elif name in ["Fixed","Pivot"]:
			check(not l.repairs and g.bursts==0 and d.logs.back()[5].get("crawler")==1,name+" the Auger stops this order before the last fan adjustment")
			if name=="Fixed":stock_trace=d.logs.duplicate(true)
			elif stock_trace:check(stock_trace==d.logs,"A change booked after a loss never alters the first nine waves")
		elif name=="OffAxis":
			check(not l.repairs and g.bursts==0 and d.logs.back()[5]=={"hauler":1},"Changing aim early lets a Bowser through instead")
		elif name=="Stock":
			check(g.wave==10 and g.bursts>0 and not l.repairs,name+" leaves the Rake and repair account untouched")
			check(g.clouds==5*g.bursts,"The fixed return bearing leaves all five vents exposed")
			check(g.phase=="lost" and g.scrap>300,"Unspent stock cannot turn back the final machine")
		else:
			if g.phase=="won":
				clears+=1
				check(d.elapsed>=720 and d.elapsed<=900,name+" clears in 12 to 15 minutes")
			match name:
				"Lift":check(d.logs[7][5].get("crawler")==3 and d.logs.back()[5]=={"crawler":1},"Lift lacks the Listening set and loses to the next Auger")
				"High":check(d.logs[7][5].get("tipper")==2 and d.logs.back()[5].has("crawler"),"The high line leaks tippers, then an Auger")
				"Pier":check(d.logs.back()[5]=={"kite":4,"boss":1},"The unprotected last flight and Rake reach the depot")
				"Bus":check(d.logs.all(func(row):return row[5].is_empty()),"The direct fire order holds every load")
			if name=="Pier":
				check(l.salvage==828 and l.salvage>gross*.41,"Pier banks more wrecks but still loses the depot")
			else:
				check(l.salvage>=gross*.27 and l.salvage<=gross*.41,name+" salvage matters")
			check(l.tags<=gross*.09,name+" marks remain a side income")
			print("  Pickups ",g.pickups,"  Auto ",d.reels,"  Medal ",g.run_summary().best)
	if not filter:
		check(clears==3,"Recorded active clears from the retired quarry orders")
	print("Kiln balance: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)

# Both archived gauge orders now fall before wave ten. Keep the final
# windup and the fan comparison covered without modifying either replay.
func _fan_check():
	for fixed in [true,false]:
		var g:=Observed.new(1)
		if not fixed:g.aim_fan(-2.36)
		var rake:=g._make_enemy(g.convoy.X,g.convoy.X.hp)
		rake.distance=g.map.merge
		g._position(rake)
		g._boss(rake)
		check(rake.warning>0.,"A Rake approaching the fan warns before venting")
		for tick in 151:g._boss(rake)
		check(g.bursts==1 and g.clouds==(5 if fixed else 1),"Turning the fan across the scale clears four of the five vents")

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(label)
