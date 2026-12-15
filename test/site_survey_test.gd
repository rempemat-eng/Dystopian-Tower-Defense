extends SceneTree
const Game=preload("res://src/game.gd")
const Survey=preload("res://src/site_survey.gd")
var checks:=0
var failed:=0
func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(label)
func _initialize():
	var survey:=Survey.new()
	for i in 4:
		var g:=Game.new(i)
		for key in ["repeater","comb","standpipe"]:
			survey.prepare(g,key)
			check(survey.spots.size()>0,"At least one open site at "+str([i,key]))
			for p in survey.spots:
				check(g.legal_site(p,key) and g.site_reason(p,key)=="","Mark agrees with pointer")
			var post:Vector2=g.map.start_site
			check(post not in survey.spots and g.site_reason(post,key)!="","Occupied footing")
			check(g.site_reason(Vector2.INF,key)!="","Invalid coordinate")
		survey.prepare(g,"repeater")
		var chosen:=survey.spots[-1]
		check(g.build(chosen,"repeater"),"Visible site accepts its crew")
		survey.prepare(g,"repeater")
		check(chosen not in survey.spots,"Installation refreshes sites")
		check(g.sell(2),"Recover the post")
		survey.prepare(g,"repeater")
		check(chosen in survey.spots,"Sale refreshes sites")
	var g:=Game.new(3)
	for index in [6,8]:
		check(g.legal_site(g.map.sites[index],"standpipe"),"Existing Works intake order fits")
	survey.prepare(g,"repeater")
	var refused:=false
	for p in survey.spots:
		if g.map.feed_at(p)==Vector2.INF:
			refused=true
			var cost:int=g.scrap
			check(not g.build(p,"standpipe") and cost==g.scrap,"Unconnected riser refused without charge")
			check(g.site_reason(p,"standpipe",true)=="","Original installation retains its old connection")
			break
	check(refused,"Dry ground and pressure service are distinct")
	print("Site survey: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
