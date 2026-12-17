extends SceneTree
## Exercise the same commission and launch path used for the reference
## shifts. Survey marks are hints, never snap points.
const Run=preload("res://test/frontier/line/modes_runs.gd")
const Wash=preload("res://src/site_wash.gd")
const Notes=preload("res://src/field_notes.gd")
const Map=preload("res://src/map.gd")
var failures:=0
var checks:=0

func check(ok:bool,issue:String):
	checks+=1
	if ok:return
	failures+=1
	if failures<=12:push_error(issue)

func district(index:int):
	var g=Run.issue(index,0)
	var where:String=g.map.title+" / "
	check(not Notes.numbered(g),where+"free placement")
	var desk:=Wash.new()
	for role:String in ["repeater","blade","comb","standpipe"]:
		desk.prepare(g,role)
		var label:=where+role
		check(desk.lines.size()>=4,label+" has visible ground")
		for i in range(0,desk.lines.size()-1,2):
			var left:=desk.lines[i]
			var right:=desk.lines[i+1]
			check(g.legal_site(left,role) and g.legal_site(right,role),label+" edges "+str(left))
			check(g.legal_site(left.lerp(right,.5),role),label+" clear run "+str(left))
	# The atlas buckets shorten lookups but may not omit either grade.
	for x in range(-22,23,3):
		for y in range(-11,11,2):
			var p:=Vector2(x+.137,y-.027)
			check(g.map.blocks_footing(p)==(g.map.distance_to_road(p)<g.map.clearance),where+"both road grades "+str(p))
	for at:Vector2 in g.map.sites:
		check(g.map.buildable(at),where+"pre-existing site "+str(at))
	desk.prepare(g,"repeater")
	var original:=desk.lines.duplicate()
	var at:=Vector2.INF
	for end in original:
		var point:Vector2=end+Vector2(.117,-.072)
		if g.legal_site(point,"repeater"):
			at=point
			break
	check(at.is_finite(),where+"continuous ground")
	if not at.is_finite():return
	for tilt in Map.TILTS:
		Map.pitch=tilt
		for zoom in [1.,1.65,3.]:
			Map.magnification=zoom
			Map.translation=Vector2(630,339)-Map.screen(at)+Map.translation
			var under:=Notes.foot(g,Map.screen(at))
			check(g.rules.snap(g.map,under).distance_to(at)<.0001,where+"no redirect")
	Map.pitch=Map.PITCH
	Map.magnification=1.
	Map.translation=Vector2.ZERO
	g.scrap=1000
	if not "repeater" in g.loadout:g.loadout[0]="repeater"
	check(g.build(at,"repeater"),where+"buy between marks at "+str(at))
	var last:Dictionary=g.towers.back()
	check(Vector2(last.x,last.z)==at,where+"pointer is purchase")
	var cash:int=g.scrap
	check(not g.build(at,"repeater") and g.scrap==cash,where+"occupied footprint")
	desk.prepare(g,"repeater")
	check(original!=desk.lines,where+"punch footprint")
	g.sell(last.id)
	desk.prepare(g,"repeater")
	check(original==desk.lines,where+"release footprint")

func _initialize():
	for stop in 8:district(stop)
	var salt=Run.issue(2,1)
	var east:Vector2=salt.map.sites[1]+Vector2(.32,-.27)
	check(salt.site_reason(east,"repeater")=="Upper yard closed","The whole east bank closes")
	var desk:=Wash.new()
	desk.prepare(salt,"repeater")
	var before:=desk.lines.size()
	salt.phase="won"
	salt.wave=salt.waves.size()
	check(salt.keep_going() and salt.legal_site(east,"repeater"),"Infinite reopens the yard")
	desk.prepare(salt,"repeater")
	check(desk.lines.size()>before,"The survey follows the contract change")
	check(not salt.can_build(Vector2(-7.08,-3.85)) and not salt.can_build(Vector2(0.,3.2)),"Brine and working freight excluded")
	var port=Run.issue(6,0)
	check(not port.can_build(Vector2(-18.,7.)) and not port.can_build(Vector2(-5.,2.15)),"Water and ferry lift excluded")
	print("Open ground: %d checks, %d failed"%[checks,failures])
	quit(int(failures>0))
