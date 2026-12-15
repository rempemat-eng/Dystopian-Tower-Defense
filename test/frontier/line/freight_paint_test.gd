extends SceneTree
const Shift=preload("res://test/frontier/line/local_freight.gd")
const Back=preload("res://test/frontier/return/works.gd")
const Second=preload("res://test/frontier/relief/works.gd")
const Game=preload("res://src/game.gd")
const Thaw=preload("res://test/frontier/thaw/register.gd")
const Span=preload("res://src/bank_span.gd")
var checks:=0
var failed:=0

func check(ok:bool,note:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(note)

func _initialize():
	quit(1)
	var host:=Node3D.new()
	root.add_child(host)
	var support:=Back.new()
	for key in ["sorter","block"]:
		var preview:=support.post_model(key)
		check(preview.has_node("Drum" if key=="sorter" else "Bed"),"Can preview "+key+" before first hire")
		preview.free()
	var g:=Game.new(3)
	Shift.apply(g)
	# A coastal deployment with both back-shift crews on foreign soil.
	for key in ["sorter","block"]:
		g.towers.append({"id":g.towers.size()+1,"type":key,"level":3,"branch":0,"x":0.,"z":4.,"cooldown":0.,"rate":1.})
	support.sync(host,g,0.,2)
	check(support.fixtures[-2].has_node("Second") and support.fixtures[-3].has_node("Bed"),"Different workshops in one loadout")
	support.reset()
	var models:=Second.new()
	var van:=g._make_enemy(g.convoy.n,100)
	var x:=lerpf(Span.WEST,Span.LEFT,.43)
	van.distance=g.map.distances[Span.LEVEL]-(g.map.road[Span.LEVEL].x-x)
	g._position(van)
	g.rules.after_move(g)
	models.sync(host,g,0.,2)
	var body:=models.fixtures[van.id] as Node3D
	check(van.incline>.10 and is_equal_approx(van.incline,body.rotation.z),"Van rides up the approach")
	check(is_equal_approx(body.position.y,van.height+van.axle_rise+Second.Fleet.SEAT),"Both axles rest on deck")
	var bed:=body.get_node("Bed")
	check(body.has_node("Underside"),"Low and Medium still have a contact patch")
	var lid:Node3D
	for j in bed.joints:
		if j.kind=="cover":lid=j
	var start:=lid.transform
	for i in 3:
		van.shielded=true
		var now:float=i+1.
		models.sync(host,g,now,i)
		check(lid.transform!=start,"Open on flooded bank "+str(i+1))
		van.shielded=false
		models.sync(host,g,now+.4,i)
		check(lid.transform.is_equal_approx(start),"Stow on dry road "+str(i+1))
	van.hp-=25
	models.sync(host,g,4.,0)
	check(bed.strike>.25 and bed.low and bed.wear==.25,"Local glint tracks actual damage")
	models.sync(host,g,4.2,1)
	check(bed.strike==0. and not bed.low,"Impact fades independently of preset")
	models.reset()
	var winter:=Thaw.make(1)
	Shift.apply(winter)
	var sled:=winter._make_enemy(winter.convoy.n,80)
	models.sync(host,winter,0.,1)
	var plume:=models.fixtures[sled.id].get_node("SnowKick") as MultiMeshInstance3D
	check(plume.visible,"Plume without a Second call contract")
	sled.gritted=true
	models.sync(host,winter,.02,0)
	check(not plume.visible,"Fitting removed, spray gone")
	models.reset()
	check(not host.get_child_count(),"No body, tyre mark or spray leaks into the next shift")
	host.free()
	print("Freight models     ",checks," checks, ",failed," failures")
	quit(1 if failed else 0)
