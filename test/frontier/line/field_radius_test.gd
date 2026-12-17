extends "res://test/frontier/line/field_test.gd"
## Invert the exact projected vertices sent to the two boards. A ground
## ray ends at the first wall, even if its aircraft ring carries on.
const Field=preload("res://src/field_radius.gd")
const Map=preload("res://src/map.gd")
var covered:=0
var planes:=0
var rays:=0
var mortars:=0

func _survey(g,job:String,at:Vector2,stats:Dictionary):
	var ring:=Field.sample(g.map,at,job,stats)
	var reach:float=stats.range
	var strip:=job=="comb"
	var level:int=stats.get("level",1)
	var branch:int=stats.get("branch",-1)
	var flies:=job in ["repeater","watch","flak"] or (job=="nest" and level==3 and branch==0)
	var air_only:=job=="flak" and not (level==3 and branch==1)
	var size:=Field.STEPS
	var cut:=false
	var lob:=job=="mortar"
	expect(ring.points.size()==size+1,"Open survey")
	for i in size:
		var ray:=Vector2.from_angle(TAU*i/size)
		var edge:=Map.ground(ring.points[i])
		var end:=at+ray*reach
		rays+=1
		if strip or lob or air_only or g.map.line_clear(at,end):
			expect(edge.distance_to(end)<.0001,"Open reach and installation disagree")
		else:
			cut=true
			covered+=1
			# Points before the edge must be visible. Points just past
			# it must fall into cover even at a rotated building.
			expect(g.map.line_clear(at,edge-ray*.00025),"Mark goes through cover")
			expect(not g.map.line_clear(at,edge+ray*.00025),"Mark stops short")
			if flies and not ring.sky.is_empty():
				planes+=1
				expect(Map.ground(ring.sky[i]).distance_to(end)<.0001,"Clipped aircraft reach")
	expect((not ring.sky.is_empty())==(flies and cut),"Missing or redundant overhead arc")
	expect((not ring.blind.is_empty())==lob,"Incorrect blind mark")
	if lob:
		mortars+=1
		var inner:float=g.BLIND+stats.get("practice",{}).get("blind",0.)
		for p in ring.blind:expect(absf(Map.ground(p).distance_to(at)-inner)<.0001,"Wrong blind distance")

func _initialize():
	for index in Book.IDS.size():
		var jobs:=Book.ISSUE.keys().filter(func(job):return Book.ISSUE[job]==index)
		for training in [-1,3,4]:
			var g=_issue(index,jobs)
			if training>=0:
				var tips:={}
				for job in jobs:tips[job]=training
				expect(Commission.Training.apply(g,tips),"Training refused")
			for job in jobs:
				# Prefer a position with a wall in sight.
				var at:=_site(g,job)
				for pos in g.map.sites:
					if not g.legal_site(pos,job):continue
					for i in g.map.BLOCKERS:
						var wall:Vector2=g.map.SCENERY[i][1]
						if pos.distance_to(wall)<g.tower_spec(job).range:
							at=pos
							break
				for step in 9:
					var stage:=step+1 if step<6 else step-2
					var side:=-1 if stage<4 else int(step>=6)
					context="%s %s step %d"%[Book.IDS[index],job,step]
					var panel:Dictionary=g.field_stats(job,stage,side)
					for camera in 3:
						Map.magnification=[1.,1.65,3.][camera]
						Map.pitch=Map.TILTS[(camera+step)%3]
						Map.translation=Vector2(82,-31)*camera
						_survey(g,job,at,panel)
					if stage==1:
						expect(is_equal_approx(g.tower_spec(job).range,panel.range),"Wrong placement reach")
						_survey(g,job,at,g.tower_spec(job))
					poses+=1
	expect(covered>0 and planes>0 and mortars>0,"No coverage for blocked arcs")
	expect(poses==Book.ISSUE.size()*9*3,"Missing trained cases")
	print("Survey | %d poses | %d rays | %d blocked | %d aircraft | %d checks | %d failed"%[poses,rays,covered,planes,checks,failed])
	quit(int(failed>0))
