extends SceneTree
## Contract structure and ticket routing without advancing any combat clocks.
const Runs=preload("res://test/frontier/line/modes_runs.gd")
const Shifts=Runs.Shifts
var checks:=0
var errors:=0

func check(ok:bool,why:String):
	checks+=1
	if ok:return
	push_error(why)
	errors+=1

func book(index:int,contract:int):
	var g=Runs.issue(index,contract)
	var tag:="%s %d "%[Runs.Book.IDS[index],contract]
	check(g!=null,tag+"issue")
	if not g:return null
	var stages:int=(7 if index<4 else 8) if contract==1 else (18 if index<4 else 22)
	check(g.waves.size()==stages and g.map.waves==g.waves,tag+"printed and live orders agree")
	check(g.mode==Shifts.mode(index,contract) and g.line_contract==contract,tag+"fixed order")
	check(g.challenge==(contract==1) and g.overtime==(contract==2),tag+"contract flags")
	var expected:String=(["manual","fixed","pad","dry","","","","dry_shift"][index] if contract==1 else "")
	check(g.restriction==expected and g.charged==(expected!="dry_shift"),tag+"local restriction")
	if contract==1:
		match index:
			0:check(g.map.equipment.quota==12 and not g.toggle_sweep(),tag+"hand quota")
			1:check(not g.aim_fan(-1.5),tag+"fan fixed")
			2:check(g.site_reason(g.map.sites[1],"flak")!="",tag+"pad closed")
			3:check(g.rules.tool_status(g)=="LOCKED",tag+"pump locked")
	var names:={}
	var machine:String=["X","X","X","X","X","f","w","B"][index]
	for n in g.waves.size():
		var wave:Dictionary=g.waves[n]
		var label:=tag+"wave "+str(n+1)
		var traffic:String=wave.formation
		check(wave.name!="" and not names.has(wave.name),label+" unique name")
		names[wave.name]=true
		check(wave.scale>0. and wave.spacing>0. and wave.gap>0.,label+" valid timing")
		check(traffic!="" and traffic==traffic.strip_edges() and "  " not in traffic,label+" separated groups")
		check(traffic.count(machine)==int(n==stages-1),label+" final inspection")
		if index in [1,5,6]:check(wave.grades.length()==traffic.length(),label+" both grades issued")
		for j in traffic.length():
			var key:=traffic[j]
			if key==" ":continue
			check(g.convoy.has(key),label+" known vehicle "+key)
			if index==6 and key in ["D","l","w","n","h"]:
				var road:=1 if key in ["D","h"] else 0
				check(g.map.traffic.grade(wave,j)==road,label+" quay / lift for "+key)
		var midpoint:bool=contract!=1 and n==stages/2-1
		check(wave.has("foreman")==midpoint,label+" one reinforced lead at halfway")
		if midpoint:
			check(wave.foreman.length()==1 and wave.foreman in traffic,label+" lead present")
		if contract==1:
			match index:
				4:
					check("k" in traffic and "t" in traffic,label+" wings over the lock")
					if n>=stages-3:check("kkk" in traffic and wave.spacing<.8,label+" close Glider escort")
				5:
					var routes:={}
					for j in traffic.length()-1:
						if traffic.substr(j,2)=="hv" and wave.grades[j]==wave.grades[j+1]:
							routes[wave.grades[j]]=true
					check(routes.size()==2,label+" repair on each road")
				6:
					check("ll" in traffic,label+" two consecutive slings")
					if n>=stages-4:check(wave.spacing<.8,label+" second sling follows before the lift returns")
				7:check("v" in traffic,label+" service van")
	var issued:Array=g.waves.duplicate(true)
	var cash:int=g.scrap
	Shifts.apply(g,index,contract)
	check(g.waves==issued and g.scrap==cash,tag+"no repeat tickets or allowance")
	return g

func halfway(index:int):
	var g=Runs.issue(index,0)
	g.wave=g.waves.size()/2
	var wave:Dictionary=g.dispatch()
	var lead:Dictionary=g.convoy[wave.foreman]
	var index_on_road:int=wave.formation.find(wave.foreman)
	var normal:int=roundi(lead.hp*wave.scale)
	# Isolate arrivals, including a replay of the first one. The next
	# vehicle of that class must have regular health.
	var later:int=wave.formation.find(wave.foreman,index_on_road+1)
	for slot in [index_on_road,index_on_road,later]:
		if slot<0:continue
		g=Runs.issue(index,0)
		g.wave=g.waves.size()/2
		g._cursor=slot
		g._spawn_in=0.
		g._spawn()
		check(g.enemies.size()==1,"Foreman arrival at "+g.map.id)
		if g.enemies.is_empty():continue
		var cab:Dictionary=g.enemies[0]
		var first:bool=slot==index_on_road
		check(cab.get("foreman",false)==first,"Only the marked cab gets the chevrons")
		check(cab.max_hp==(roundi(normal*g.FOREMAN_SCALE) if first else normal),"Retry repeats hull, later cabs keep normal health")
		check(cab.type==lead.type and (cab.has("tanks") or cab.damage==lead.damage),"Reinforcement leaves the job and depot cost intact")

func _initialize():
	for index in 8:
		halfway(index)
		var campaign=book(index,0)
		if not campaign:continue
		var watch:Array=campaign.waves.duplicate(true)
		var short=book(index,1)
		var infinite=book(index,2)
		if not short or not infinite:continue
		check(watch==campaign.waves and watch==infinite.waves and short.waves!=watch,"Independent opening books for "+campaign.map.id)
		if index==0:check(campaign.map.equipment.quota==24,"A short quota cannot leak to the campaign")
		if index==2:
			var pad:Vector2=short.map.sites[1]
			check(campaign.site_reason(pad,"flak").is_empty() and not short.build(pad,"flak"),"Pad 02 can be hired on the regular watch only")
			var tight=Runs.issue(index,3)
			for n in [4,5,6,7]:
				var normal:String=campaign.waves[n].formation
				var packed:String=tight.waves[n].formation
				check(normal.replace(" ","")==packed.replace(" ",""),"Salt keeps every cab in the same order")
				check(normal.count(" ")==packed.count(" ")+(2 if n==7 else 1),"Salt opens reload gaps on wave "+str(n+1))
				for patrol in normal.split(" "):
					check(patrol.length()<=7,"Salt avoids an uninterrupted early column of eight or more")
		check(short.start_wave(),"Challenge launches on "+short.map.id)
		if index==3:check(not short.rules.pump(short,1),"Pump rejects a direct call as well as the button")
		if index>=4:
			for turn in 2:
				if turn:
					short._finish_wave()
					Runs.Books.advance(short)
					check(short.start_wave(),"Local tools reset on the next watch")
				check(short.spill_ready()==(index!=7),"Only Dry return disables the Spillway")
				check(short.spell_ready("charge") and short.spell_ready("blockade"),"Other spells stay available during short watches")
	for picked in [11,12]:
		var pass_order=Runs.issue(0,1)
		pass_order.wave=pass_order.waves.size()
		pass_order.pickups.saved=picked
		pass_order._finish_wave()
		check(pass_order.phase==("won" if picked==12 else "lost"),"Hand salvage requires the twelfth pickup")
	print("24 Regional Line books: %d checks, %d failed"%[checks,errors])
	quit(int(errors>0))
