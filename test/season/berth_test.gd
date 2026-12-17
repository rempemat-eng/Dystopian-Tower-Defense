extends SceneTree
## Exercise the spare chassis before it joins a live route, including a
## recovered cab reusing a number, a zoom change and an abandoned wave.
const Gate=preload("res://test/season/gate.gd")
const Yard=preload("res://src/regional/line/return_yard.gd")
func _initialize():
	var count:=0
	for site in ["beds","zero","taps"]:
		var stage=Yard.LocalStage.new()
		var g=Gate.issue(site)
		g.phase="wave"
		g.wave=g.waves.size()
		var sequence:String=g.dispatch().formation
		var tested:={}
		for i in sequence.length():
			if sequence[i]==" ":continue
			var key:String=g.convoy[sequence[i]].type
			if tested.has(key) or key not in ["buggy","bike","hauler","scrapper"]:continue
			tested[key]=true
			g._next_id+=1
			g._cursor=i
			g._spawn_in=.41
			var before=g._next_id
			stage._berth(g)
			assert(stage.waiting==null)
			stage._berth(g)
			var spare=stage.waiting
			assert(spare!=null and not spare.visible and spare.seen==0)
			assert(stage.instances.is_empty() and spare.get_meta("survey_paint")==Yard.DISTRICTS[site])
			assert(g._cursor==i and g._next_id==before and g.enemies.is_empty())
			stage._berth(g)
			assert(stage.waiting==spare and stage.world.get_child_count()>=1)
			stage._zoom=1.65
			var actor=stage._obtain(before,key,before)
			assert(actor==spare and actor.visible and actor.van.key==key)
			assert(stage.waiting==null and stage.instances[before]==actor)
			assert(stage._obtain(before,key,before)==actor)
			stage.instances.clear()
			actor.free()
			count+=1
		assert(tested.size()>=2)
		g._next_id+=1
		stage._berth(g)
		stage._berth(g)
		var prior=stage.waiting
		assert(prior!=null)
		# A flatbed rebuild may claim the same key as the next entrant.
		var other:String="bike" if prior.van.key=="hauler" else "hauler"
		assert(stage._obtain(g._next_id,other,g._next_id)!=prior)
		g.phase="build"
		stage._berth(g)
		assert(stage.waiting==null and prior.is_queued_for_deletion())
		for n in [stage.terrain,stage.dust.veils,stage.dust,stage.pass_world,stage.world,stage.portraits,stage.contacts]:
			if is_instance_valid(n) and not n.get_parent():n.free()
		stage.free()
	print("PASS · staged chassis handoffs ",count," · retries, replacements and zoom")
	quit()
