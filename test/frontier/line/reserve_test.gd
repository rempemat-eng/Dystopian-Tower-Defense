extends SceneTree
## Drive the campaign depot through real arrivals and retry snapshots.
## No training, player saves, clock advancement or crew damage are involved.
const Ref=preload("res://test/frontier/line/references.gd")
const Save=preload("res://src/wave_start.gd")
const LIMIT:=[4,6,5]
var checks:=0
var failures:=0
var tag:=""

func check(ok:bool,note:String):
	checks+=1
	if not ok:
		failures+=1
		push_error(tag+" / "+note)

func road_point(g)->Vector2:
	for p:Vector2 in g.map.road:
		if g.map.spill_site(p):return p
	check(false,"No legal Spillway point")
	return Vector2.INF

func arrive(g,amount:int,name_:String):
	var cab:Dictionary=g._make_enemy(g.convoy.b,10)
	cab.distance=g.map.distances.back()
	cab.damage=amount
	cab.name=name_

# Three leaks in one simulation tick. The second truck can only take
# what remains in this wave's tank. The third cannot sound another loss.
func rush(g,available:int):
	var before:int=g.water
	g.events.clear()
	arrive(g,1,"First")
	arrive(g,15,"Second")
	arrive(g,3,"Third")
	g._departures()
	var receipts:=[]
	for e in g.events:
		if e.kind in ["leak","cutoff"]:receipts.append([e.kind,e.value,e.get("lost",0)])
	check(receipts==[["leak",1,1],["leak",15,available-1],["cutoff",0,0]],"Actual receipts for one tick: "+str(receipts))
	check(g.water==before-available and g.exposure()==0 and g.take_at_gate(15)==0,"One shared tank")
	check(g.last_leak=="Second" and not g.enemies,"Only actual withdrawals update the loss explanation")
	arrive(g,2,"Later")
	g._departures()
	check(g.events.back().kind=="cutoff" and g.water==before-available and g.last_leak=="Second","Later arrivals cannot reopen the gate")

func shift(index:int,mode:int):
	tag=Ref.Book.IDS[index]+" / "+Ref.Book.MODES[mode]
	var g=Ref.commission(index,mode)
	check(g!=null,"Campaign issue")
	if not g:return
	var stock:int=[20,20,15][mode]
	var cap:int=LIMIT[mode]
	var site:=road_point(g)
	check(g.water==stock and g.wave_limit()==cap and g.exposure()==cap,"Starting stock and exposed amount")
	check(g.start_wave(),"Open wave one")
	rush(g,cap)
	var price:int=g.spell_cost("spill")
	var cash:int=g.scrap
	check(g.use_spill(site) and g.water==stock-cap and g.scrap==cash-price,"A sealed gate still permits a scrap purchase")
	g._finish_wave()
	check(g.phase=="build" and g.wave==2 and g.exposure()==cap and g.water==stock-cap,"Build preview shows a fresh allowance without restoring stock")
	var save:=Save.new()
	save.take(g,19.)
	check(g.start_wave() and g.drawn_this_wave==0 and g.charged,"Dispatch resets the meter")
	cash=g.scrap
	check(g.use_spill(site) and not g.use_spill(site) and g.scrap==cash-price,"Only one payment during cooldown")
	check(g.exposure()==cap and g.water==stock-cap,"A skill never changes the depot allowance")
	rush(g,cap)
	check(g.water==stock-2*cap,"Two waves, two tanks")
	check(save.restore(g) and not save.restore(g) and g.phase=="build","Retry restores exactly one snapshot")
	check(g.water==stock-cap and g.exposure()==cap and g.charged and not g.spill and not g.events,"No leaked charge, debit or receipt after retry")
	check(g.start_wave() and g.drawn_this_wave==0 and g.scrap==cash and g.spell_cooldown("spill")==0.,"Retry restores cost and cooldown")
	arrive(g,cap-1,"Light freight")
	g._departures()
	g.scrap=price-1
	check(not g.use_spill(site) and g.charged and g.exposure()==1,"Insufficient scrap never consumes the charge")
	g.scrap=cash
	check(g.use_spill(site) and g.exposure()==1 and g.water==stock-2*cap+1,"The final exposed unit remains at risk")
	g._finish_wave()
	g.water=1
	save.take(g,30.)
	check(g.start_wave() and g.use_spill(site) and g.water==1 and g.take_at_gate(15)==1,"A wash can protect the final unit")
	arrive(g,15,"Last")
	g._departures()
	check(g.events.back().lost==1 and g.water==0,"Last receipt is capped by actual stock")
	g._finish_wave()
	check(g.phase=="lost" and save.restore(g) and g.water==1 and g.phase=="build","Defeat and retry preserve the last unit")

func train(mode:int):
	tag="Dry Dock 12 / "+Ref.Book.MODES[mode]
	var loads:Array=[[2,3,4],[2,4,6],[2,3,5]][mode]
	for attached in 3:
		var g=Ref.commission(Ref.Book.IDS.find("dock"),mode)
		g.wave=9
		check(g.start_wave(),"Train launch")
		var cab:Dictionary=g._make_enemy(g.convoy.D,340,1)
		check(cab.damage==loads[2] and g.train_load(2)==loads[2],"Fully loaded train")
		for i in range(2,attached,-1):
			g._kill(g.coupling)
			check(cab.tanks==i-1 and cab.damage==loads[i-1] and g.train_load(i-1)==loads[i-1],"Detached trailer lowers actual load")
		var before:int=g.water
		cab.distance=g.map.distances.back()
		g._departures()
		check(before-g.water==loads[attached] and g.events.back().lost==loads[attached],"Debit matches attached trailers")
		check(not g.tractor and not g.coupling and g.wrecks.size()==2-attached,"Only detached trailers stay in play")

func _initialize():
	for mode in 3:
		for index in 8:shift(index,mode)
		train(mode)
	print("Service tanks: %d checks, %d failed"%[checks,failures])
	quit(int(failures>0))
