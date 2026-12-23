extends SceneTree
## Hold crew, costs, local calls, difficulty and path fixed. Change
## only the Long sight position on the return road. The sled count
## alone should not decide whether the infirmary gets its last oil.
const Order=preload("res://test/frontier/relief/order.gd")
var checks:=0
var errors:=0

func check(ok:bool,why:String):
	checks+=1
	if not ok:
		errors+=1
		push_error(why)

func attempt(site:int)->Dictionary:
	var duty:=Order.new("thaw",2,0)
	# The first post after Split chute is deliberately a Long sight.
	# Stop here at level two. No extra funds or changes to the convoy.
	duty.left=duty.left.slice(0,8)
	duty.left[6]=["sight",site]
	var g=duty.g
	var trail:=[]
	var costs:=[]
	for wave in 4:
		duty.buy()
		if not g.start_wave():break
		var ticks:=0
		while g.phase=="wave" and ticks<1400:
			# A Spillway cast now consumes scrap. Reserve the same budget for
			# Long sight on both banks, with identical salvage and steam calls.
			if wave>=2 and duty.left and ticks%60==0:duty.buy()
			preload("res://test/frontier/thaw/order.gd").attend(g,false,true)
			for w in g.wrecks.duplicate():g.collect(w.id)
			g.step(.1)
			g.events.clear()
			ticks+=1
		trail.append(g.water)
		costs.append(g.ledger.spent)
		check(ticks<1400 and (g.phase=="build" if wave<3 else g.phase in ["won","lost"]),"Completed call")
		if g.phase!="build":break
	check(g.towers.size()==4 and g.tower_at(2).type=="grit" and g.tower_at(2).level==3 and g.tower_at(2).branch==0,"Paid for Split chute")
	check(g.tower_at(4).type=="sight" and g.tower_at(4).level==2 and g._point(g.tower_at(4)).is_equal_approx(g.map.sites[site]),"Confirmed site for Long sight")
	check(g.rules.served==31,"Both catches cover all 31 sleds")
	print("Return ",site,"  ",trail,"  ",g.phase,"  ",g.scrap," scrap")
	return {"oil":trail,"spent":costs}

func _initialize():
	var a:=attempt(6)
	var b:=attempt(8)
	check(a.spent==b.spent,"Equal purchase costs by call")
	var east:Array=a.oil
	var west:Array=b.oil
	check(east.slice(0,2)==west.slice(0,2),"Equal oil before the second bend comes under pressure")
	check(east.size()==4 and west.size()==4 and east[2]>west[2],"Steam-pit coverage already protects more oil on the third call")
	check(east.size()==4 and west.size()==4 and east.back()>0 and west.back()==0,"Crossfire at the steam pit saves the last charge")
	print("Winter placement: %d checks, %d failed"%[checks,errors])
	quit(1 if errors else 0)
