extends SceneTree
## Automatic recovery windows, shared bridge and bank ownership.
const Gate=preload("res://test/season/gate.gd")
const Stop=preload("res://src/regional/beds/register.gd")
var checks:=0
var failed:=0

func check(ok:bool,message:String):
	checks+=1
	if ok:return
	failed+=1
	push_error(message)

func _initialize():
	var g=Gate.issue("beds")
	var wash=g.rules
	var upper:={"grade":0,"distance":20.,"owner":-1,"hooked":false,"id":8}
	var lower:Dictionary=upper.duplicate()
	lower.grade=1
	lower.id=11
	var span:Dictionary=upper.duplicate()
	span.distance=g.map.merge+1.
	span.id=12
	for p:Vector2 in g.map.sites:
		check(g.map.reason(p).is_empty(),"Invalid survey site "+str(p))
	for p in [Vector2(-14.,.2),Vector2(-4.3,-.45),Vector2(14.99,-3.81),Vector2(18.,8.)]:
		check(not g.map.buildable(p),"Footing in a settling tank, channel or marsh")
	check(g.site_reason(g.map.sites[3],"blade").is_empty(),"No blade site on sand bend")
	check(g.map.lower.back()==g.map.road.back(),"Bridge outlet not shared")
	check(g.map.merge>0. and g.map.merge<g.map.distances.back(),"Merge missing")
	for i in 60*37:
		wash.step(g)
		var bank:=0 if i+1>=660 and i+1<990 else (1 if i+1>=1500 and i+1<1830 else -1)
		check(wash.bank==bank,"Bad bank state on tick "+str(i+1))
		check(wash.can_collect(g,upper)==(bank!=0),"Wrong silt-bank lock")
		check(wash.can_collect(g,lower)==(bank!=1),"Wrong sand-bank lock")
		check(wash.can_collect(g,span),"Bridge closed")
	wash.finish_wave(g)
	check(wash.bank==-1 and wash.clock==0. and wash.side==0,"Wash not reset")
	g.wrecks.append(upper)
	var jack:={"machine":"jack","type":"boss","grade":0,"distance":17.7}
	var turn:={"grade":1,"distance":19.,"type":"buggy","id":2}
	g.enemies.append(turn)
	check(wash.windup(g,jack),"Opposite bank blocked the Rail jack")
	turn.grade=0
	check(not wash.windup(g,jack),"Lift line through traffic")
	turn.grade=1
	upper.owner=2
	turn.type="flatbed"
	check(not wash.can_collect(g,upper),"Recovery claimed twice")
	check(not wash.windup(g,jack),"Jack lifted under a flatbed")
	turn.type="hauler"
	upper.owner=-1
	g.challenge=true
	wash.commission_cycle(g)
	for i in 445:wash.step(g)
	check(wash.bank==1,"Heavy did not trigger its own bank")
	g.enemies.clear()
	check(not wash.can_collect(g,lower),"Brief gap ended the wash")
	g._cursor=g.dispatch().formation.length()
	check(wash.can_collect(g,lower),"Uncontested wreck lost at wave clear")
	print("Filter beds | %d checks | %d errors"%[checks,failed])
	quit(int(failed>0))
