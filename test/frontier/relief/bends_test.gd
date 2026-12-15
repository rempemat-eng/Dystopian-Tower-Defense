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

func attempt(site:int)->Array:
	var duty:=Order.new("thaw",2,0)
	# The first post after Split chute is deliberately a Long sight.
	# Stop here at level two. No extra funds or changes to the convoy.
	duty.left=duty.left.slice(0,9)
	duty.left[6]=["sight",site]
	duty.left[8]=[4,0]
	var g=duty.g
	var trail:=[]
	for wave in 4:
		duty.buy()
		if not g.start_wave():break
		var ticks:=0
		while g.phase=="wave" and ticks<1400:
			duty.attend()
			g.step(.1)
			g.events.clear()
			ticks+=1
		trail.append(g.water)
		check(ticks<1400 and (g.phase=="build" if wave<3 else g.phase in ["won","lost"]),"Completed call")
		if g.phase!="build":break
	check(g.towers.size()==4 and g.tower_at(2).type=="grit" and g.tower_at(2).level==3 and g.tower_at(2).branch==0,"Paid for Split chute")
	check(g.tower_at(4).type=="sight" and g.tower_at(4).level==2 and g._point(g.tower_at(4)).is_equal_approx(g.map.sites[site]),"Confirmed site for Long sight")
	check(g.rules.served==31,"Both catches cover all 31 sleds")
	print("Return ",site,"  ",trail,"  ",g.phase,"  ",g.scrap," scrap")
	return trail

func _initialize():
	var east:=attempt(6)
	var west:=attempt(8)
	check(east.slice(0,3)==west.slice(0,3),"Equal stakes before the last train")
	check(east.size()==4 and east.back()>0 and west.back()==0,"Crossfire at the steam pit saves the last charge")
	print("Winter placement: %d checks, %d failed"%[checks,errors])
	quit(1 if errors else 0)
