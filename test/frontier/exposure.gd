extends RefCounted
## Reproduce the working shifts in each site's order book, including the
## different command clocks. No spawns, stat changes or teleportation.
const Map=preload("res://src/map.gd")
const Surveyor=preload("res://src/surveyor.gd")
const WINDOWS:={"Fit":Vector2(.5,.5),"NW":Vector2.ZERO,"NE":Vector2.RIGHT,"SW":Vector2.DOWN,"SE":Vector2.ONE}
const FRAME:=Vector2(1280,720)
var order
var rope:bool
var regional:bool
var branch:int
var seconds:=0.
var shots:={}
var best:={}
var job:=""

func _init(site:String,index:int):
	rope=site=="canal"
	regional=site in ["dock","thaw"]
	branch=index
	var script=load("res://test/frontier/"+site+("/orders.gd" if rope else "/order.gd"))
	order=script.new(index,true) if rope else script
	job=order.TITLE[index] if rope else order.NAMES[index]

var commissioned:=false

func issue_line(g,short:bool)->bool:
	var runner=load("res://test/frontier/line/east_runs.gd")
	var book=runner.Book.new(false)
	var site:String=g.map.id
	var at:int=runner.Book.IDS.find(site)
	for i in at:book.results[runner.Book.IDS[i]]={"Standard":Vector2i(1,1)}
	if not rope and not book.assign(at,runner.SECOND[site]):return false
	if not preload("res://src/regional/line/commission.gd").issue(g,book,at,short):return false
	job=runner.LABELS[site][0 if rope else 1]

	commissioned=true
	return true

func window(g,tick:int):
	if not shots or g.towers.size()<4:return
	var counts:=[0,0,0]
	var special:=false
	var outside:=0.
	var n:=0
	for cab in g.enemies:
		if abs(cab.x)>26. or g.airborne(cab):continue
		n+=1
		if cab.get("machine","")=="dredger" or cab.type in ["press","shop","boiler"]:special=true
		var index:int
		if regional:index=order.section(g,cab)
		elif rope:
			index=0 if cab.distance<g.map.traffic.near-3 else (2 if cab.distance>g.map.traffic.far+3 else 1)
		else:index=2 if cab.distance>=g.map.merge else cab.grade
		counts[index]+=1
		outside=maxf(outside,cab.x)
	var coverage:int=3-counts.count(0)
	var score:float=coverage*10000+min(9,n)*60+min(2,counts[2])*90+min(2,counts[1])*40+int(special)*120+shots.size()*8+outside*2+g.wave
	if regional or commissioned:
		if g.wave!=10 or not special or coverage!=3 or n<8:return
		for e in g.enemies:
			if e.type=="shop" and e.get("height",0.)>.01:score+=155.
			if e.type=="boiler" and e.get("valve",0.)>0:score+=155.
	if not best or score>best.score:
		best={"map":g.map.id,"order":job,"branch":branch,"wave":g.wave,"tick":tick,"seconds":tick/60.,"shooters":shots.keys(),"score":score,"occupied":counts,"road_users":n,"heavy":special,"water":g.water,"scrap":g.scrap}

func drive(g,until:=0,limit:=10,player=null):
	while g.phase=="build" and g.wave<=limit:
		if commissioned:g.clear_yard()
		if rope and commissioned:
			while load("res://test/frontier/line/east_runs.gd").hire(g,"repeater"):pass
		elif rope:order.buy(g)
		else:order.issue(g,branch)
		if not g.start_wave():return false
		var tick:=0
		while g.phase=="wave":
			if tick>60*210:return false
			var expose:bool=player!=null and g.wave==limit and tick>=absi(until)-120
			if commissioned and g.wave>=3 and tick>0 and tick%720==0:
				if rope:
					while load("res://test/frontier/line/east_runs.gd").hire(g,"repeater"):pass
				else:order.issue(g,branch)
				if g.wave<=8 and g.can_repair() and g.scrap>=g.repair_cost()+84:g.repair()
			if not rope and tick%6==0:order.attend(g)
			var step:int=3 if g.wave>=8 or g.wave==limit else 6
			tick+=step
			seconds+=step/60.
			g.step(step/60.)
			if rope and tick%12==0:order.act(g)
			if g.wave>=8:
				shots.clear()
				for ev in g.events:
					if ev.kind=="shot" and not ev.get("jump",false):shots[ev.tower_id]=true
				if until==0 and g.phase=="wave":window(g,tick)
			if expose:
				player.elapsed=seconds
				player.show_step(step/60.)
			g.events.clear()
			if player!=null and (tick==until or (until<0 and tick>=-until)) and g.wave==limit and g.phase=="wave":
				window(g,tick)
				if until>=0 or best:return not best.is_empty()
				# A single Play view needs traffic and an active crew. Unlike
				# four-quadrant QA it need not fill all three roads with a boss.
				if shots and g.enemies.size()>=8 and g.towers.size()>=4:
					best={"map":g.map.id,"wave":limit,"tick":tick,"shooters":shots.keys(),"water":g.water,"scrap":g.scrap}
					return true
		if not rope:
			for w in g.wrecks.duplicate():g.collect(w.id)
	return until==0 and not best.is_empty()

static func cell(p:Vector2)->String:
	if not Rect2(0,0,1280,720).has_point(p):return ""
	return "ABCDEFGHI"[floori(p.y/80.)]+str(1+floori(p.x/80.))

func capture(player,at:int,wave:int)->bool:
	var g=player.g
	if not drive(g,at,wave,player):return false
	if commissioned:
		best.campaign="Regional Line"
		if g.map.id=="mill":
			best.aircraft=["service"]
	var details={"simulation":best,"size":[1920,1080],"play":Surveyor.PLAY_ZOOM,"tilt":roundi(-rad_to_deg(player.rigs.stage_camera.rotation.x)),"views":{}}
	for view in WINDOWS:
		var cam=player.lens
		if view=="Fit":cam.reset()
		else:player.goto((WINDOWS[view]*FRAME-Map.ORIGIN)/Map.pixels(1.),Surveyor.PLAY_ZOOM)
		player.rigs.set_view(cam.zoom,cam.offset)
		var ratio:=Map.pixels(1.)/Map.pixels(cam.zoom)
		var rect:=Rect2(Map.ORIGIN-(Map.ORIGIN+cam.offset)*ratio,FRAME*ratio)
		if not rect.has_point(FRAME*.5) or not rect.grow(.002).has_point(WINDOWS[view]*FRAME):return false
		var refs:={}
		for e in g.enemies+g.towers:
			var code:=cell(Map.actor(e))
			if code:refs["%s %s"%[e.type,e.id]]=code
		var page={"fit_bounds":[rect.position.x,rect.position.y,rect.size.x,rect.size.y],"actors":refs}
		# Resolve the real camera once per pan. HUD and indicators are
		# separate canvas items and share the identical native 3D frame.
		player.rigs.render_target_update_mode=SubViewport.UPDATE_ONCE
		for suffix in ["HUD","Clear"]:
			var name_:String=view+"-"+suffix+".png"
			await player.shot(name_,suffix=="Clear")
			page[name_]=FileAccess.get_sha256(player.folder.path_join(name_))
			if not page[name_]:return false
		if page[view+"-HUD.png"]==page[view+"-Clear.png"]:return false
		details.views[view]=page
	var out:=FileAccess.open(player.folder.path_join("Frame.json"),FileAccess.WRITE)
	out.store_line(JSON.stringify(details,"  "))
	out.close()
	return true
