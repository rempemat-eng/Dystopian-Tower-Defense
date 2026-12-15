extends SceneTree
## Exercise the mounted action. Also check end poses without a prior event,
## as on a restored save with part of the wait still to run.
const Rigs=preload("res://src/rigs.gd")
const Stroke=Rigs.Stroke
const Game=Rigs.Game
var checks:=0
var failures:=0

func check(ok:bool,why:String):
	checks+=1
	if not ok:
		failures+=1
		push_error(why)

func _initialize():
	call_deferred("cycle")

func cycle():
	var g:=Game.new()
	var table:=Rigs.new()
	root.add_child(table)
	var roles:={}
	for key in ["watch","sight","winch","mortar","pitch","rack","comb","standpipe","flak","repeater"]:
		var site:Vector2=g.map.sites[roles.size()]
		g._place(site,key)
		var t:Dictionary=g.towers.back()
		roles[key]=t
		t.cooldown=.5/t.rate
		check(Stroke.pose(key,INF,.5,0,false).is_finite(),key+" restored")
		check(Stroke.pose(key,1.,1.,0,false)==Vector4.ZERO,key+" settled")
		table.sync(g,0.)
		check(table.instances[-t.id].head.transform.is_finite(),key+" resumed at seat")
	table.sync(g,.4)
	for key in roles:
		var t:Dictionary=roles[key]
		t.cooldown=.72/t.rate
		var cue={"kind":"shot","tower_id":t.id,"target_id":98,"type":key,"level":t.level,"branch":t.branch}
		table.animate(cue,.45)
		if key=="rack":
			cue.extra="repeat"
			table.animate(cue,.45)
	var contracts:=var_to_bytes(g.towers)
	table.sync(g,.485)
	for key in roles:
		var t:Dictionary=roles[key]
		var rig:Rigs.Rig=table.instances[-t.id]
		check(is_equal_approx(rig.period,t.cooldown),key+" captures adjusted return time")
		if key in ["watch","comb","winch"]:continue
		check(rig.head.position.distance_to(rig.seat)>.004 and rig.head.position.distance_to(rig.seat)<.119,key+" impulse stays attached")
		if key in ["standpipe","pitch"]:
			check(not table.working_tip({"tower_id":t.id,"level":1,"type":key}).is_equal_approx(Rigs.Game.Map.tower_scale()*table.depot.origin(key,1,-1,t.angle)),key+" follows working tip")
	check(contracts==var_to_bytes(g.towers),"Display cannot change the shift")
	check(table.instances[-roles.rack.id].echo,"Paired stroke acknowledged")
	check(Stroke.pose("rack",.15,.06,0,true).x>Stroke.pose("rack",.15,.06,0,false).x,"Second beat lands later")
	check(Stroke.pose("watch",.142,.42,0,false).w>.071 and Stroke.pose("watch",.142,.42,0,false).x==0.,"Spotter searches without striking")
	check(Stroke.comb(1.,.039)>TAU and Stroke.comb(0.,.039)==0. and is_equal_approx(Stroke.comb(1.,.39),TAU),"Mat loads against drum, rests flat")
	check(Stroke.cable(true,false,.029)>0. and Stroke.cable(true,false,.18)<0. and Stroke.cable(false,true,INF)<0. and Stroke.cable(false,false,INF)==0.,"Slack, tension, winding, still")
	roles.rack.cooldown*=.2
	var rack:Rigs.Rig=table.instances[-roles.rack.id]
	var period:=rack.period
	table.animate({"kind":"shot","tower_id":roles.rack.id,"target_id":98,"extra":"notice"},.55)
	table.sync(g,.575)
	check(rack.period==period,"Call box does not reset the previous wait")
	var held:={}
	for t in roles.values():held[t.id]=table.instances[-t.id].head.transform
	table.sync(g,.575)
	for t in roles.values():
		check(held[t.id].is_equal_approx(table.instances[-t.id].head.transform),t.type+" held motion")
		t.cooldown=0.
	table.sync(g,2.5)
	for t in roles.values():
		var actor:Rigs.Rig=table.instances[-t.id]
		check(actor.head.position==actor.seat and actor.recoil==0.,t.type+" supported final pose")
	table.queue_free()
	await process_frame
	print("Crew stroke: ",checks," checks, ",failures," failed")
	quit(int(failures>0))
