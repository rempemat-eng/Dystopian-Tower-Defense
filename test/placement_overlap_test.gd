extends SceneTree
## Free purchases between paint marks. These points were legal despite
## triangle intersections between the completed decks and real scenery.
const Game=preload("res://src/game.gd")
const Survey=preload("res://src/site_survey.gd")
const Profile=preload("res://src/profile.gd")
const Replay=preload("res://test/defense.gd")
const CONTACTS:=[
	[Vector2(-10.75,3.25),Vector2(-8.5,-4.75),Vector2(-8.25,-.25),
		Vector2(15.5,-3.5),Vector2(-3.5,10.25),Vector2(-2.5,5.75),Vector2(-10,10.5)],
	[Vector2(-24.5,-7.5),Vector2(-2,-.25),Vector2(-3.5,-5),Vector2(-2.75,.25),
		Vector2(5.,12.75),Vector2(16,-5.5),
		Vector2(-21,-2),Vector2(-24.25,-1.25)],
	[], # Every legal Salt Exchange pad passed the mesh survey.
	[Vector2(-25.5,-9.25),Vector2(-18.25,-5),Vector2(-9,8),Vector2(6.25,-9.75),
		Vector2(3.75,-13),Vector2(-14,13),Vector2(9,11),Vector2(11.25,12.75),
		Vector2(22.25,7.25),Vector2(22.75,-13),Vector2(19.25,-5.5)]
]
# Retired Auger warning posts used to reserve these otherwise valid
# positions. Check purchases separately so the new posts do not occupy
# neighbouring survey points in the refusal and preview tests.
const RELEASED:={0:[Vector2(9,-7.25)],1:[Vector2(3.5,6.5),Vector2(-6.25,1.25)]}
var checks:=0
var failed:=0
func check(ok:bool,what:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(what)

func _initialize():
	quit(1)
	for stop in 4:
		for point:Vector2 in RELEASED.get(stop,[]):
			var free_site:=Game.new(stop)
			var label:=free_site.map.title+" "+str(point)
			check(free_site.map.reason(point).is_empty() and free_site.legal_site(point,"repeater"),label+" preview clears former sign")
			var before:=free_site.scrap
			check(free_site.build(point,"repeater") and free_site.scrap==before-free_site.tower_spec("repeater").cost,label+" buys once on released ground")
			check(not free_site.legal_site(point,"repeater"),label+" newly installed crew occupies the footing")
		var g:=Game.new(stop)
		g.towers.clear() # Every sign and plot must remain accessible after a sale.
		for point:Vector2 in CONTACTS[stop]:
			var site:=g.map.title+" "+str(point)
			var why:=g.site_reason(point,"repeater")
			check(not why.is_empty() and why==g.map.reason(point),site+" previews refusal")
			check(g.site_reason(point,"repeater",true).is_empty(),site+" installed crew survives")
			var before:=g.scrap
			check(not g.build(point,"repeater") and before==g.scrap and not g.towers,site+" rejected before payment")
		var survey:=Survey.new()
		for key in ["repeater","comb","standpipe"]:
			survey.prepare(g,key)
			for p in g.map.sites:
				if key=="repeater" or g.legal_site(p,key):
					check(survey.spots.has(p),g.map.title+" keeps "+key+" site "+str(p))
		# Use the same shop interpreter, including sales and all three tiers.
		# Fund the complete orders here. Combat replays cover earning the money.
		var plans:Dictionary=[Replay.PLANS,Replay.QUARRY,Replay.SALT,Replay.COAST][stop]
		for plan in plans:
			var run:=Replay.new(plans[plan],true)
			run.g=Game.new(stop)
			run.g.scrap=99999
			run.buy()
			check(run.orders.is_empty(),g.map.title+" order "+plan+" halted at "+str(run.orders))
	_legacy()
	print("Placement clearances: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))

func _legacy():
	var path:="user://footing-%d-%d.json"%[OS.get_process_id(),Time.get_ticks_usec()]
	var profile:=Profile.new(path)
	var g:=Game.new()
	var old:Vector2=CONTACTS[0][0]
	check(g.build(g.map.sites[2],"mortar"),"Install before saving")
	g.towers[-1].x=old.x
	g.towers[-1].z=old.y
	check(profile.save_run(g),"Stage pre-survey shift")
	var saved:=Profile.new(path).restore()
	check(saved and saved.towers.size()==2 and Vector2(saved.towers[-1].x,saved.towers[-1].z)==old,"Existing save resumes in place")
	if saved:
		check(saved.sell(saved.towers[-1].id) and not saved.legal_site(old,"mortar"),"Fresh purchase observes new survey")
	for file in [path,path+".tmp"]:
		if FileAccess.file_exists(file):DirAccess.remove_absolute(file)
