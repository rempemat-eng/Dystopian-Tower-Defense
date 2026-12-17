extends SceneTree
## All three gate roads share one delivery run. Test the third road
## directly, even if a reference defence stops the cabs before the fork.
const Gate=preload("res://test/season/gate.gd")
const Pin=preload("res://src/gate_paint.gd")
const Spell=preload("res://src/spells.gd")
const Comb=preload("res://src/road_crews.gd")
var failed:=0
var count:=0

func expect(ok:bool,why:String):
	count+=1
	if not ok:
		push_error(why)
		failed+=1

func _initialize():call_deferred("_go")

func _go():
	var g=Gate.issue("zero")
	var m=g.map
	for segment in g.rules.RETURN_PIPE:
		for i in 10:
			expect(not m.buildable(segment[0].lerp(segment[1],i*.1)),"Post on a live pipe")
	expect(m.grade_count()==3,"Missing camp road")
	for grade in m.grade_count():
		var points:Array=m.route(grade)
		var metres:Array=m.lengths(grade)
		expect(points.size()==metres.size(),"Broken chainage")
		expect(m.bounds.has_point(Pin.at(m,grade,Pin.entry(m,grade))),"Gate mark off the playfield")
		for i in range(1,metres.size()):
			expect(metres[i]>metres[i-1],"Backwards chainage")
			if metres[i]>=m.merge:expect(points[i].distance_to(Pin.at(m,0,metres[i]))<.001,"Detached tail")
		var mid:Vector2=Pin.at(m,grade,m.merge-11.)
		expect(Spell.site(g,mid,0.).get("grade",-1)==grade,"Spell snapped to wrong road")
		expect(Comb.comb_site(g,mid,1.7).get("grade",-1)==grade,"Strip snapped to wrong road")
		expect(m.blocks_footing(mid),"Allowed a footing on the lane")
		for item in m.SCENERY:
			var closest:=INF
			for p:Vector2 in points:
				var gap:Vector2=(p-item[1]).abs()-item[2]
				closest=minf(closest,gap.max(Vector2.ZERO).length())
			if item[0]!="spring":expect(closest>1.44,"Lane infringed by "+item[0]+" %.2f"%closest)
	for i in 3:
		g.rules.beam=i
		var e:Dictionary=g._make_enemy(g.convoy.d,120,i)
		e.distance=m.merge-10.
		g._position(e)
		g.rules.after_move(g)
		expect(e.lit,"Dray not seen in its own beam "+str(i))
		expect(not e.concealed,"Lit dray still hidden")
		expect(e.get("spot",0.)==0.,"Lamp gave damage bonus")
		g.rules.beam=(i+1)%3
		g.rules.after_move(g)
		expect(not e.lit,"Beam on two gates")
	g.enemies.clear()
	g.challenge=true
	g.rules.commission_cycle(g)
	for i in 1000:g.rules.step(g)
	expect(g.rules.beam==0,"Failed lamp left the bore gate")
	g.challenge=false
	g.rules.commission_cycle(g)
	for i in 303:g.rules.step(g)
	expect(g.rules.beam==1,"Yard lamp did not index")
	# With one cab per grade at the same chainage, no two bodies can
	# reserve the throat on the same tick, including the last approach.
	for i in [2,0,1]:
		var cab:Dictionary=g._make_enemy(g.convoy.h,150,i)
		cab.distance=m.merge-4.01
		g._position(cab)
	for frame in 324:
		g.map.traffic.advance(g)
		var present:=0
		for e in g.enemies:
			g._position(e)
			if e.distance>m.merge-3.9 and e.distance<m.merge:present+=1
		expect(present<=1,"Two simultaneous reservations")
	for e in g.enemies:expect(e.distance>m.merge,"Starved approach "+str(e.grade))
	print("Kilometre zero | %d checks | %d failed"%[count,failed])
	quit(int(failed>0))
