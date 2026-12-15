extends SceneTree
## Verify the in-world clocks against the gameplay predicates. In
## particular the end of a surge is not always the next dry instant.
const Board:=preload("res://src/tide_signs.gd")
const MapDef:=preload("res://src/map.gd")
const Signs:=preload("res://src/soft_ground.gd")
var checks:=0
var failed:=0

func _check(ok:bool,label:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(label)

func _duration(rules,i:int)->int:
	var start:int=rules.ticks
	var surge:int=rules.surge
	while rules.flooded(i) and rules.ticks-start<2400:
		rules.ticks+=1
		rules.surge=maxi(0,rules.surge-1)
	var result:int=rules.ticks-start
	rules.ticks=start
	rules.surge=surge
	return result

func _clocks(map:MapDef):
	var rules=map.rules
	for i in 3:
		var first:int=rules.START+i*rules.INTERVAL
		rules.ticks=first-181
		_check(Board.readout(rules,i,false)[0]=="DRY","A distant dry bank stays quiet")
		_check(Board.readout(rules,i,true)[0]=="RISE 4 s","Choosing a pump exposes even distant openings")
		rules.ticks+=1
		_check(Board.readout(rules,i,false)==["RISE 3 s",Board.WARN],"Warning starts on the same tick as the tide cue")
		rules.ticks=first
		_check(Board.readout(rules,i,false)==["WET 16 s",Board.WET],"Opening changes the forecast to time remaining")
		rules.ticks+=rules.LENGTH-1
		_check(Board.readout(rules,i,true)[0]=="WET 1 s","Never display zero while flooded")
		rules.ticks+=1
		_check(Board.readout(rules,i,false)[0]=="DRY","No stale wet label after ebb")
		var matches:=true
		for offset in [-601,-600,-84,0,241,801,960,1712,2160]:
			rules.ticks=first+offset+rules.INTERVAL*3
			rules.surge=600
			if Board.wet_left(rules,i)!=_duration(rules,i): matches=false
		_check(matches,"Countdown bridges scheduled openings and the Gate tug surge")
		rules.pumped=i
		rules.left=61
		_check(Board.readout(rules,i,false)==["PUMP 2 s",Board.RUN],"Active pump overrides a surge")
		rules.left=0
		_check(Board.readout(rules,i,false)[1]==Board.WET,"Spent pump yields to live conditions")
		rules.surge=0
		rules.pumped=-1

func _position(map:MapDef,visible_banks:=3):
	var shake:=Vector2(0,3)
	var app:={"game":{"map":map},"layer":{"position":shake},"lifting":true}
	for i in visible_banks:
		var box:=Board.plate(map,i,true)
		_check(Rect2(6,97,1268,517).encloses(box),"Pump selection fits the board at the largest HUD scale")
		var clickable:=true
		for at in [box.position,box.end,box.get_center()]:
			if Board.hit(app,at+shake)!=i: clickable=false
		_check(clickable,"Full sign remains clickable through camera kick")
		var clear:=true
		var pocket:Vector2i=map.equipment.pockets[i]
		for j in map.road.size()-1:
			var p:=map.road[j]
			if box.grow(25).has_point(MapDef.screen(p)-MapDef.lift(map.rules.elevation(map,map.distances[j]))): clear=false
			if j>=pocket.x and j<pocket.y:
				var n:Vector2=p.direction_to(map.road[j+1]).orthogonal()*map.equipment.sides[i]
				if box.grow(17).has_point(MapDef.screen(p+n*1.41)): clear=false
		_check(clear,"Widest sign leaves the road and Tender path clear")
		var valve:=Signs.spill_anchor(map.SPILL_SITES[i],map)
		var pixel:=MapDef.screen(Vector2(valve.x,valve.z))
		_check(not box.grow(24).has_point(pixel),"No cover over the existing valve icon")
	app.lifting=false
	_check(Board.hit(app,Board.plate(map,1,true).get_center())==-1,"Passive indicators do not capture input")

func _compact(map:MapDef):
	var rules=map.rules
	var face:=preload("res://art/fonts/barlow-condensed.ttf")
	for size in [false,true]:
		var span:=Board.plate(map,1,size).size.x
		for i in 3:
			_check(face.get_string_size("BANK %d"%(i+1),HORIZONTAL_ALIGNMENT_LEFT,-1,14).x<=46.-8.,"Complete bank number fits")
		for seconds in range(1,61):
			for action in ["WET","PUMP","RISE"]:
				_check(face.get_string_size("%s %d s"%[action,seconds],HORIZONTAL_ALIGNMENT_LEFT,-1,13).x<=span-46.+3.-8.,"Two-digit bank countdown fits")
	var app:={"game":{"map":map,"rules":rules},"layer":{"position":Vector2(0,3)},"lifting":false,"cursor":Vector2.ZERO}
	_check(Board.focus_bank(app)==-1,"No countdown until a bank is inspected")
	for i in 3:
		var first:int=rules.START+i*rules.INTERVAL
		var counter:=Board.plate(map,i,false)
		var marker:=Board.hover_zone(map,i)
		_check(counter.get_center()==marker.get_center() and marker.get_area()<counter.get_area()*.4,"Hover wakes within 40 percent of the plate")
		app.cursor=counter.get_center()+app.layer.position
		_check(Board.focus_bank(app)==i and Board.hit(app,app.cursor)==-1,"Hover inspects a single bank without capturing clicks")
		rules.ticks=first-181
		_check(Board.signal_paint(rules,i)==Board.DRY,"No premature rising arrow")
		rules.ticks+=1
		_check(Board.signal_paint(rules,i)==Board.WARN,"Arrow starts with the HUD forecast")
		rules.ticks=first
		_check(Board.signal_paint(rules,i)==Board.WET,"Waterline follows the actual shoulder")
		rules.pumped=i
		rules.left=1
		_check(Board.signal_paint(rules,i)==Board.RUN,"Pumped bank takes precedence over the wet shoulder")
		rules.left=0
		rules.pumped=-1
		app.lifting=true
		app.cursor=Board.plate(map,i,true).end+app.layer.position
		_check(Board.focus_bank(app)==i,"Full-size click target remains active at the edge")
		app.lifting=false

func _tracking(map:MapDef):
	var app:={"game":{"map":map},"layer":{"position":Vector2(1,3)},"lifting":true}
	for i in 3:
		# Project the pump marker from its site, independently of the sign's
		# 2D projection. Fit stretches ground depth, never post height.
		var index:int=map.SPILL_SITES[i]
		var site:Vector2=map.road[index]
		var peg:=Vector3(site.x,.61,site.y)-Signs.edge(index,map.road)*2.689*float(map.equipment.sides[i])
		if i==0:peg=Vector3(-10.47,0.,-4.18) # surveyed P04 elbow
		var origin:=Board.plate(map,i,true)
		for zoom in [1.,1.4,MapDef.PLAY_ZOOM,2.,3.]:
			MapDef.magnification=zoom
			var world:=MapDef.stage(peg,zoom)
			var offset:=Vector2(world.x,world.z*MapDef.eye().y-world.y*MapDef.eye().z)
			MapDef.translation=Vector2(64,-27)-offset*MapDef.SCALE.x*zoom
			var board:=Board.plate(map,i,true)
			var expected:Vector2=MapDef.ORIGIN+Vector2(64,-27)+Board.OFFSETS[i]
			_check(board.get_center().distance_to(expected)<.8 and board.size==origin.size,
				"Zoom and pan follow the pump circuit without enlarging text")
			_check(Board.hit(app,board.get_center()+app.layer.position)==i,"Pump clicks follow the moving plate")
			_check(Board.hit(app,origin.get_center()+app.layer.position)!=i,"No stale pump target at the old position")
		MapDef.magnification=1.
		MapDef.translation=Vector2.ZERO

func _west_gate(map:MapDef):
	var shift:=Vector2(2,-3)
	var app:={"game":{"map":map},"layer":{"position":shift},"lifting":true}
	for zoom:float in [1.,1.2,MapDef.PLAY_ZOOM,2.3,3.]:
		MapDef.magnification=zoom
		var target:=Board.plate(map,0,true)
		var quiet:=Board.hover_zone(map,0)
		_check(quiet.get_center()==target.get_center() and not map.buildable(MapDef.ground(target.get_center())),
			"The number stays over the reserved service walk")
		_check(Board.hit(app,target.get_center()+shift)==0,"Pump hit follows the service walk")
		var old:=Signs.spill_anchor(map.SPILL_SITES[0],map)
		var retired:=MapDef.screen(Vector2(old.x,old.z))+Vector2(-55,51)
		_check(Board.hit(app,retired+shift)<0,"Old label is no longer a pump target")
		# The Lock opening fills the three adjoining sites. Test generous
		# footings through to the mast, including the wider aiming plate.
		for j in 3:
			var base:=MapDef.screen(map.sites[j])
			var half:=MapDef.pixels()*MapDef.tower_scale()*Vector2(.96,.76)
			var post:=Rect2(base-half,2.*half).grow_side(SIDE_TOP,MapDef.lift(2.1).y)
			_check(not target.grow(4).intersects(post),"First gauge clears Lock site "+str(j))
		app.lifting=false
		_check(Board.hit(app,target.get_center()+shift)<0,"Placement keeps control of the ground")
		_check(not Board.clears_preview(quiet,quiet.get_center()+MapDef.lift(1.1),"watch") and
			Board.clears_preview(quiet,MapDef.screen(map.sites[0]),"watch"),"Only the gauge over a preview steps aside")
		app.lifting=true
	MapDef.magnification=1.

func _edge_calls(map:MapDef):
	var navigator:=preload("res://src/navigation.gd").new()
	var lens:=preload("res://src/surveyor.gd").new()
	lens.play_view(3,true)
	_position(map,2)
	for i in [0,1]:
		var sign:=Board.plate(map,i,true)
		_check(Rect2(6,97,1268,517).encloses(sign),"Full plate fits when inspecting a pump visible from Play")
	# Pan so the flight cue would land on top of the relocated plate.
	# The initial Play lens now puts it well away from the edge.
	lens.goto(Vector2(4.65,-1.11),MapDef.PLAY_ZOOM)
	for i in 12:lens.advance(.15)
	navigator.app={"effects":[],"layer":{"position":Vector2.ZERO},"lesson":""}
	for z in [.90,1.,1.15]:
		var board:=Rect2(0,83*z,1280,720-158*z)
		var bank:=Board.plate(map,0,true)
		# Send an off-screen wing along the direction through Bank 1.
		var point:=MapDef.ground(board.get_center().lerp(bank.get_center(),2.)+Vector2(0,MapDef.glider_lift(1.)))
		var wing:={"type":"kite","distance":20.,"speed":1.,"x":point.x,"z":point.y}
		var game:={"map":map,"wave":9,"enemies":[wing],"wrecks":[]}
		navigator.calls.clear()
		navigator._watch(game,z)
		_check(navigator.calls.size()==1 and navigator.calls[0].title=="GLIDER","The wing still has an edge cue")
		for cue in navigator.calls:
			_check(not cue.rect.intersects(bank.grow(6.)),"Keep the pump tap target free of edge arrows")
	lens.reset()
	navigator.free()

func _initialize():
	quit(1)
	var map:=MapDef.new(3)
	_clocks(map)
	_compact(map)
	for pitch:float in MapDef.TILTS:
		MapDef.pitch=pitch
		_position(map)
		_tracking(map)
		_west_gate(map)
		_edge_calls(map)
	MapDef.pitch=MapDef.PITCH
	print("Tide signs: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)
