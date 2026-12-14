extends SceneTree
## A full run per restriction, with inputs routed through the normal rules.
const G=preload("res://src/game.gd")
const D=preload("res://test/defense.gd")
var failed:=0
var checks:=0

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(label)

func _initialize():
	quit(1)
	var args:=OS.get_cmdline_user_args()
	var plans:=[D.PLANS.Air,D.QUARRY.Latch,D.SALT.Ballast,D.COAST.Cable]
	for i in 4:
		if args and int(args[0])!=i:continue
		var d:=D.new(plans[i],true)
		d.g=G.new(i,1,0,{},true)
		d.run()
		var g:=d.g
		print("TRIAL ",JSON.stringify([i,g.phase,g.water,g.scrap,g.pickups,d.logs]))
		check(g.phase=="won" and g.run_summary().stars==0,g.map.title+" challenge clear without farming stars")
		match i:
			0:check(g.pickups.saved>=24 and not d.swept and not d.reels,"At least 24 personal collections")
			1:check(is_equal_approx(g.fan.angle,g.map.equipment.fan.angle),"Fixed bearing")
			2:check(g.towers.all(func(t):return Vector2(t.x,t.z)!=g.map.sites[1]),"Pad 02 stayed unoccupied")
			3:check(g.rules.tool_status(g)=="LOCKED","Mechanical isolation")
	print("Road challenges: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
