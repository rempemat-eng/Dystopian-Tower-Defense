extends SceneTree
const Fx=preload("res://src/fx.gd")
const Patch=preload("res://src/regional/mill/patch.gd")
const Game=preload("res://src/game.gd")
var checks:=0
var failures:=0

func check(ok:bool,what:String):
	checks+=1
	if not ok:
		failures+=1
		if failures<5:push_error(what)

func _initialize():
	var rig:=Patch.make()
	var target:={"id":3,"x":1.83,"z":-.67,"height":.14,"length":2.}
	var e:={"fix":3,"service_left":0.,"id":2}
	var world:={"enemies":[target]}
	rig.position=Vector3(0,3.16,0)
	rig.rotation.y=.176
	var line=rig.get_node("Fall")
	for step in 16:
		target.angle=TAU*step/16.
		var patch:=Patch.seam(target)-Vector3(target.x,target.height,target.z)
		check(patch.rotated(Vector3.UP,target.angle).is_equal_approx(Vector3(0,1.285,.142)),"Seam follows the hull")
		var anchor:=Fx.fairlead({"x":-1.,"z":.2},target)
		var local:=(anchor-Vector2(target.x,target.z)).rotated(-target.angle).abs()
		check(is_equal_approx(maxf(local.x/.76,local.y/.39),1.),"Line ends on the near face")
		for frame in 117:
			e.service_left=maxf(0.,1.92-frame/60.)
			Patch.drift(rig,world,e,frame/60.)
			if line.visible:
				check((line.transform*Vector3.DOWN).distance_to(rig.get_node("Fitter").position)<.0001,"Fall meets harness")
			if rig.get_node("Work").visible:
				check((rig.transform*rig.get_node("Work").position).distance_to(Patch.seam(target))<.0001,"Repair belongs to tanker")
		check(not line.visible and not rig.get_node("Work").visible,"Repair finishes")
	rig.free()
	var sim:=Game.new()
	sim.towers.clear()
	sim._place(Vector2.ZERO,"mortar")
	var enemy:=sim._make_enemy(Game.CONVOY.b,1200)
	enemy.x=3.
	enemy.z=0.
	sim.events.clear()
	sim._shoot(sim.towers[0])
	check(sim.pending.size()==1 and sim.events.back().extra=="lob","Lob on release")
	var ticks:=ceili(Game.LOB_TIME/Game.TICK)
	for i in ticks-1:
		sim._delayed()
		check(enemy.hp==1200 and sim.pending.size()==1,"No blast in flight")
	sim.events.clear()
	sim._delayed()
	check(enemy.hp<1200 and sim.events.front().kind=="impact" and sim.pending.is_empty(),"Damage on arrival")
	print("Attachments and timing: ",checks," checks, ",failures," failed")
	quit(int(failures>0))
