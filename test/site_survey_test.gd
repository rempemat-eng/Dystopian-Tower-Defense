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
func _crossings(g:Game,survey:Survey):
	const Ground:=preload("res://src/ground.gd")
	var near:=true
	var washes:=0
	for q in survey.spots:
		var strip:=g.comb_site(q)
		var center:=Vector2(strip.x,strip.z)
		var end:=Ground.strip_end(q,strip)
		if not is_equal_approx(end.distance_to(center),strip.width) or (end-center).dot(q-center)<0.:
			near=false
		if g.rules.has_method("pocket") and g.rules.pocket(g,strip)>=0:
			washes+=1
			var bank:int=g.rules.pocket(g,strip)
			g.rules.ticks=g.rules.START+bank*g.rules.INTERVAL
			check(survey.quiet(g,q) and "Flooded" in Survey.caution(g,"comb",q,strip),"A strip in the advancing tide will retract")
			g.rules.pumped=bank
			g.rules.left=30
			check(not survey.quiet(g,q) and "high tide" in Survey.caution(g,"comb",q,strip),"The pump reopens this verge")
			g.rules.pumped=-1
			g.rules.left=0
			g.rules.ticks=0
		else:
			check(not Survey.caution(g,"comb",q,strip),"Unexposed crossing stays clear")
	check(near,"Reel ends at the near edge of every surveyed crossing")
	if g.rules.has_method("pocket"):check(washes>0 and washes<survey.spots.size(),"Wet and dry alternatives")

func _air(g:Game,survey:Survey):
	for wave in [1,g.map.high_from]:
		g.wave=wave
		survey.prepare(g,"flak")
		var path:=g.map.sky if Survey.flight_wave(g)<g.map.high_from else g.map.ridge
		var warnings:=0
		var consistent:=true
		for p in survey.spots:
			var nearest:=INF
			for i in path.size()-1:
				var q:=Geometry2D.get_closest_point_to_segment(p,path[i],path[i+1])
				if absf(q.x)<=Game.Map.ENTRY_LIMIT:nearest=minf(nearest,p.distance_to(q))
			var misses:=nearest>Game.TYPES.flak.range+.000001
			if misses:warnings+=1
			if misses!=survey.limited.has(p) or misses!=(Survey.caution(g,"flak",p,{})!=""):consistent=false
		check(consistent and warnings<survey.spots.size(),"Chalk follows the next scheduled Glider route on "+g.map.title)
		if g.stop==1:check(warnings>0,"Legal but out-of-range Cut plots look different")
	g.wave=1

func _initialize():
	var survey:=Survey.new()
	for i in 4:
		var g:=Game.new(i)
		for key in ["repeater","comb","standpipe"]:
			survey.prepare(g,key)
			check(survey.spots.size()>0,"At least one open site at "+str([i,key]))
			for p in survey.spots:
				check(g.legal_site(p,key) and g.site_reason(p,key)=="","Mark agrees with pointer")
			if key=="comb":_crossings(g,survey)
			var post:Vector2=g.map.start_site
			check(post not in survey.spots and g.site_reason(post,key)!="","Occupied footing")
			check(g.site_reason(Vector2.INF,key)!="","Invalid coordinate")
		_air(g,survey)
		if i==2:
			survey.prepare(g,"pitch")
			var q:Vector2=g.map.sites[1]
			check(q in survey.spots and survey.limited.has(q),"Legal pad can only cover a shoulder at base range")
			check(g.legal_site(q,"pitch") and Survey.caution(g,"pitch",q,{})!="","Weak coverage never refuses the purchase")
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
