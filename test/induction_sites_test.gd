extends SceneTree
## A novice can pick another card. The suggested site must still work.
const Game=preload("res://src/game.gd")
const Lesson=preload("res://src/lesson.gd")
var checks:=0
var failed:=0

func check(ok:bool,note:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(note)

func _initialize():
	var lesson:=Lesson.new()
	for stop in 4:
		var g:=Game.new(stop)
		var key:=Lesson.suggestion(g)
		check(key in g.loadout and g.tower_spec(key).cost<=g.scrap,"First suggestion in the issue book")
		var initial:=lesson.working_site(g,key)
		# The Works opening moved upstream of surveyed site 6. Pin the
		# exact firing position independently of the lesson's lookup.
		var expected:Vector2=Vector2(5.12,-2.53) if g.map.id=="coast" else g.map.sites[[2,10,8][stop]]
		check(key==["mortar","repeater","sight","repeater"][stop],"Approved crew on "+g.map.title)
		check(initial==expected and lesson.first_site(g.map)==expected,"Keep the approved first post on "+g.map.title)
		check(Lesson.Chalk.covers(g,key,initial),"The recommended crew can reach traffic on "+g.map.title)
		for crew in Game.Stock.available(stop):
			var point:=lesson.working_site(g,crew)
			var reason:=g.site_reason(point,crew)
			var why:=g.map.title+" "+str(crew)+" "+str(point)
			check(reason.is_empty(),"Legal post for "+why+" "+reason)
			check(not lesson._survey.quiet(g,point),"The first post reaches a lane on "+why)
			if stop==2:check(point in g.map.sites,"Salt always names a real pad")
			if crew=="comb":check(not g.comb_site(point).is_empty(),"Strip reaches both verges on "+why)
			if crew=="standpipe" and g.map.equipment.has("pressure"):
				check(g.map.feed_at(point).is_finite(),"Connected post on "+why)
		check(g.build(initial,key),"The recommended crew can be bought and placed on "+g.map.title)
		g.scrap=0
		check(Lesson.suggestion(g)=="","No order to buy an unaffordable crew")
	lesson.free()
	print("Induction sites: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
