extends SceneTree
## Tests live commissioning in every mode. Pass a comma-separated list
## of sites to split challenge clocks between independent runners.
const Pilot=preload("res://test/season/gate.gd")
const Commission=preload("res://src/regional/line/commission.gd")
const Book=Commission.Book
const Shifts=preload("res://src/regional/line/shifts.gd")
const Books=preload("res://src/regional/books.gd")
var failures:=0
var checks:=0

func expect(ok:bool,where:String):
	checks+=1
	if ok:return
	failures+=1
	push_error(where)

func verify(site:String,mode:int):
	var index:int=Book.IDS.find(site)
	var profile:=Book.new(false)
	for i in index+int(mode!=0):
		profile.results[Book.IDS[i]]={Book.CAMPAIGN:Vector2i(2,15)}
	var g=Pilot._file(site,"register").make(Shifts.mode(index,mode))
	Books.start(g,mode)
	expect(Commission.issue(g,profile,index),site+" issue")
	Shifts.apply(g,index,mode)
	var before:int=g.scrap+g.towers[0].paid
	Commission.open_ground(g)
	expect(g.scrap==before and not g.towers and not g.ledger.sales,site+" allowance")
	expect(g.tower_types().size()==6 and g.waves.size()==Shifts.count(index,mode),site+" book")
	expect(g.map.id==site and g.reserve_id==Book.STOCK[index],site+" stock")
	expect(g.build(g.map.sites[0],g.loadout[0]),site+" first choice")
	var after:int=g.scrap
	Commission.open_ground(g)
	expect(g.scrap==after and g.towers.size()==1 and g.ledger.spent>0,site+" single issue")
	if mode!=1:return
	if site=="gallery":
		expect(g.rules.build_reason(g.map,Vector2(10.,-2.))=="Upper turnout closed","Snow gallery loses the high site")
	var hand:=Pilot.new()
	hand.plan=Pilot._file(site,"orders").get_script_constant_map().get("CHALLENGE",Pilot.order(g,"good")).duplicate(true)
	var elapsed:=0
	var held:=[]
	var doors:=[]
	while g.phase=="build" and held.size()<8:
		var w:Dictionary=g.dispatch()
		expect(w.brief!="" and w.name!="",site+" briefing")
		hand.prepare(g,false)
		if not g.start_wave():
			expect(false,site+" start")
			return
		var tick:=0
		var reversed:=false
		var local_effect:=false
		while g.phase=="wave" and tick<2200:
			hand.act(g,tick)
			for frame in 6:
				g.step(1./60.)
				elapsed+=1
				if g.phase!="wave":break
			if site=="beds":local_effect=local_effect or g.rules.following
			if site=="taps":local_effect=local_effect or g.rules.released==2
			if site=="zero" and g.rules.beam!=0:
				expect(false,"Lamp failure left the pump gate")
				return
			if site=="siphon" and g.rules.open>0.:
				expect(false,"Dry header ran the wash")
				return
			if site=="registry":reversed=reversed or g.rules.reversed
			if site=="ferry" and tick==0:expect(g.enemies.size()==2 and g.enemies[0].grade!=g.enemies[1].grade,"Same tide pair")
			tick+=1
		expect(not hand.failure,site+" "+hand.failure)
		expect(tick<2200,site+" unresolved roll")
		match site:
			"beds":expect(local_effect,"Backwash followed the first loaded truck")
			"taps":
				if held.size() in [4,7]:expect(local_effect,"Both coupling releases served")
			"registry":expect(reversed,site+" wind failed to turn")
			"draw":
				for j in w.formation.length():
					if w.formation[j]=="q":doors.append(w.grades[j])
				expect(doors.size()==2 and doors[0]!=doors[1],"Cold chain doors")
				doors.clear()
		held.append(g.water)
	var duration:=elapsed/3600.
	print("Contract ",site," ",g.phase," ",held," scrap ",g.scrap," minutes ",snappedf(duration,.01))
	expect(duration>=8. and duration<=10.,site+" time")
	expect(g.phase=="won" and held.size()==8,site+" contract")
	expect(g.water>=12 and g.water<=17,site+" reserve")
	expect(g.spell_casts.is_empty(),site+" no spell")
	expect(profile.stamp(index,g) and profile.challenges.has(site),site+" challenge receipt")
	expect(not profile.stamp(index,g),site+" duplicate stars")

func _initialize():
	var args:=OS.get_cmdline_user_args()
	for site in (Pilot.SITES if not args else Array(args[0].split(","))):
		for mode in [0,2,1]:verify(site,mode)
	print("Upper contracts: %d checks, %d failures"%[checks,failures])
	quit(int(failures>0))
