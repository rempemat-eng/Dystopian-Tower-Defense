extends SceneTree
## godot --audio-driver Dummy -s test/fleet_proof.gd -- /tmp/Fleet.png
## Photograph the issued fleet in five marked positions on the Pass.
## The same actor and a single 1080p window supply both native crops.
const Game=preload("res://src/game.gd")
const Road=Game.Map
const Main=preload("res://main.tscn")
const ZOOM:=[1.65,3.]
const SIZE:=[Vector2i(204,220),Vector2i(340,340)]
const SITES:=[Vector2(-7.2,1.84),Vector2(-3.57,0),Vector2(0,0),Vector2(3.57,0),Vector2(7.2,-2.02)]
const HEADINGS:=[2.18,3.02,PI,3.,2.34]
# Site and dispatch code. The final two Bowsers are photographed after
# destruction, loose and under tension respectively.
const CALLS:=[
	[0,"b"],[0,"r"],[0,"k"],[0,"s"],[0,"h"],
	[0,"c"],[1,"t"],[2,"d"],[3,"t"],[0,"h"],
	[0,"X"],[1,"X"],[2,"X"],[3,"X"],[0,"h"]
]
const SHAPE:=Vector2i(2010,2264)
var shots:=[[],[]]
var names:=[]
var app
var places:Array[Vector2]=[]
var out:="/tmp/Fleet.png"

func _initialize():
	call_deferred("run")

func fail(msg:String):
	push_error(msg)
	quit(1)

func stage(row:int):
	var g:Game=app.game
	g.enemies.clear()
	g.wrecks.clear()
	places.clear()
	for column in 5:
		var index:=5*row+column
		if index==14:break
		var call:Array=CALLS[index]
		var spec:Dictionary=Road.MAPS[call[0]].definition().convoy[call[1]]
		var e:=g._make_enemy(spec,spec.hp)
		e.x=SITES[column].x
		e.z=SITES[column].y
		e.angle=HEADINGS[column]
		e.distance=15.35
		var name:String=e.get("name",Game.LEAK_NAMES.get(e.type,e.type))
		if e.type=="kite":
			# Cruise on the wing route above the return leg.
			e.z=2.48
			e.height=2.55
			e.flight=1.
		if e.type=="boss":
			e.warning=.9
		if index==9:
			g._kill(e)
			e=g.wrecks.back()
			name="LOOSE WRECK"
		if names.size()<=index:names.append(name.to_upper())
	# Hold one instant for evaluation. Sample both contact and warning
	# animations at this time instead of ticking through a live wave.
	g.events.clear()
	app.rigs.sync(g,0.)
	app.rigs.sync(g,.72)

func fits(row:int,zoom:int)->bool:
	var actors:Array=app.game.enemies+app.game.wrecks
	for i in actors.size():
		var e:Dictionary=actors[i]
		var id:int=e.id if e.has("hp") else (1<<32)+e.id
		var rig:Node3D=app.rigs.instances[id]
		# Every visible surface must fit its actual crop with a margin.
		var lower:=Vector2.INF
		var upper:=-Vector2.INF
		for part:MeshInstance3D in rig.find_children("*","MeshInstance3D",true,false):
			if not part.visible:continue
			var vertices:PackedVector3Array=part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
			for point in part.global_transform*vertices:
				var foot:=Road.projected_foot(point)
				var projected:=Road.screen(foot)
				lower=lower.min(projected)
				upper=upper.max(projected)
		var extent:=(upper-lower)*1.5+Vector2(8.,8.)
		if extent.x>SIZE[zoom].x or extent.y>SIZE[zoom].y:
			push_error("Clipped %s at %s, needs %s"%[names[row*5+i],ZOOM[zoom],extent])
			return false
		if not lower.is_finite() or not upper.is_finite():return false
		places.append((lower+upper)*.5)
	return true

func expose(zoom:int,row:int)->bool:
	stage(row)
	if not fits(row,zoom):return false
	if DisplayServer.get_name()=="headless":return true
	await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	if image.get_size()!=Vector2i(1920,1080) or app.rigs.size!=image.get_size():return false
	var size:Vector2i=SIZE[zoom]
	for p:Vector2 in places:
		var r:=Rect2i(Vector2i((p*1.5-Vector2(size)*.5).round()),size)
		if not Rect2i(Vector2i.ZERO,image.get_size()).encloses(r):return false
		var crop:=image.get_region(r)
		if row>0:
			var earlier:Image=shots[zoom][shots[zoom].size()-5]
			if earlier.get_data()==crop.get_data():return false
		shots[zoom].append(crop)
	print("Fleet row ",row+1," at ",ZOOM[zoom])
	return true

# Use the live hook clock and trailing distance. The truck pulls clear of
# the load on the straight return. This crop needs both actors and the FX.
func photograph_tow(zoom:int)->bool:
	var g:Game=app.game
	g.enemies.clear()
	g.wrecks.clear()
	var tanker:=g._make_enemy(g.convoy.h,g.convoy.h.hp)
	# Pick the point closest to the middle of the westbound return.
	var target:=Vector2(-3.,.06)
	var index:=0
	for i in g.map.route(0).size():
		if g.map.route(0)[i].distance_to(target)<g.map.route(0)[index].distance_to(target):index=i
	tanker.distance=g.map.lengths(0)[index]-1.24
	g._position(tanker)
	g._kill(tanker)
	var w:Dictionary=g.wrecks[0]
	var e:=g._make_enemy(g.convoy.s,g.convoy.s.hp)
	e.distance=w.distance-.95
	g._position(e)
	g._start_hook(e,w)
	for n in 600:
		var speed:=g._drive(e)
		g._advance_vehicle(e,e.distance+speed*Game.TICK)
		if e.tow==w.id and absf(e.distance-w.distance-g.map.traffic.TRAILER)<.001 and absf(w.weave)<.0001:break
	print("Lead ",e.id," ",e.tow," Wreck ",w.id," ",w.owner," gap ",e.distance-w.distance, " weave ",w.weave)
	if not w.hooked or w.owner!=e.id or e.tow!=w.id or absf(e.distance-w.distance-g.map.traffic.TRAILER)>.001:return false
	g.events.clear()
	var spot:=Vector2(e.x+w.x,e.z+w.z)*.5
	app.surveyor.goto(spot,ZOOM[zoom])
	for n in 12:app.surveyor.advance(.15)
	app.rigs.set_view(ZOOM[zoom],app.surveyor.offset)
	app.rigs.sync(g,0.)
	app.rigs.sync(g,.72)
	g.phase="wave"
	app.effects_layer.show()
	app.effects_layer.queue_redraw()
	if names.size()==14:names.append("PICKER TOWING")
	var size:=Vector2i(284,220) if zoom==0 else Vector2i(422,340)
	var c:=Road.screen(spot)*1.5-Vector2(0,23 if zoom==0 else 35)
	var r:=Rect2i(Vector2i((c-Vector2(size)*.5).round()),size)
	for id in [e.id,(1<<32)+w.id]:
		var unit:Node3D=app.rigs.instances[id]
		for mesh:MeshInstance3D in unit.find_children("*","MeshInstance3D",true,false):
			if not mesh.visible:continue
			for point in mesh.global_transform*mesh.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
				var pixel:=Vector2i((Road.screen(Road.projected_foot(point))*1.5).round())
				if not r.grow(-2).has_point(pixel):
					print("Actor ",id," outside ",r," at ",pixel)
					return false
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		var image:=root.get_texture().get_image()
		shots[zoom].append(image.get_region(r))
		if image.save_png(out.get_base_dir().path_join("Recovery%d.png"%roundi(ZOOM[zoom]*100)))!=OK:return false
		await process_frame
	app.effects_layer.hide()
	g.phase="build"
	print("Picker pulling wreck ",w.id," at ",e.distance-w.distance," m, left of the box")
	return true

const HEAVY=preload("res://art/fonts/barlow-900.ttf")
const FACE=preload("res://art/fonts/barlow-condensed.ttf")
const GOLD:=Color("deb974")
const TEAL:=Color("97c6c0")
const PAPER:=Color("e3dbcb")
var textures:=[]
func letter(panel:Node2D,x:int,y:int,line:String,size:int,tint:Color,face:=FACE):
	panel.draw_string(face,Vector2(x,y),line,HORIZONTAL_ALIGNMENT_LEFT,-1,size,tint)

func compose(panel:Node2D):
	panel.draw_rect(Rect2(Vector2.ZERO,SHAPE),Color("10181a"))
	panel.draw_rect(Rect2(0,0,SHAPE.x,6),Color("2c6c63"))
	letter(panel,40,47,"MAIN    06      /      FIELD PROOF       •       HAUL BOARD",25,TEAL)
	letter(panel,40,106,"DISPATCH REGISTER",56,PAPER,HEAVY)
	letter(panel,1418,52,"DEADWATER PASS      /      INSPECTION",25,GOLD)
	letter(panel,1418,91,"%d°     •     MEDIUM     •     1920 × 1080"%roundi(rad_to_deg(Road.PITCH)),24,TEAL)
	for i in 15:
		var at:=Vector2i(40+i%5*371,138+floori(i/5.)*676)
		var wide:=i%5==4
		panel.draw_rect(Rect2i(at,Vector2i(438 if wide else 356,662)),Color("192326"))
		letter(panel,at.x+9,at.y+37,"%02d"%(i+1),24,TEAL)
		letter(panel,at.x+53,at.y+37,names[i],26,PAPER,HEAVY)
		letter(panel,at.x+(315 if wide else 232),at.y+112,"PLAY",22,GOLD)
		letter(panel,at.x+(315 if wide else 232),at.y+144,"165%",26,PAPER)
		letter(panel,at.x+10,at.y+304,"INSPECTION       /       300%",22,TEAL)
		for j in 2:
			var texture:=ImageTexture.create_from_image(shots[j][i])
			textures.append(texture)
			panel.draw_texture(texture,at+Vector2i(49 if wide and i!=14 else 8,52 if j==0 else 316))
	letter(panel,40,2207,"11–14     FINAL MACHINES      /      Toll collector at the Pass     •     Kiln rake at the Cut     •     Rail jack at the Exchange     •     Gate tug at the Works",26,PAPER)
	letter(panel,40,2244,"10   Loose Bowser wreck         /         15   A Picker has hooked a Bowser and is hauling it away.  The cable and salvage value are live.",23,TEAL)
	letter(panel,1658,2226,"NATIVE     /     1 PX",26,GOLD)

func run():
	if OS.get_cmdline_user_args().size():out=OS.get_cmdline_user_args()[0]
	app=Main.instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.sound.mute(true)
	app.profile.set_lesson_complete(0)
	app.prefs.graphics=1
	app.prefs.auto_graphics=false
	app.quality.configure(1,false)
	app.new_run()
	app.overlay.hide()
	app.navigation.hide()
	app.effects_layer.hide()
	app.cursor=Vector2(-999,-999)
	root.size=Vector2i(1920,1080)
	await process_frame
	app._apply_graphics()
	for j in 2:
		app.surveyor.goto(Vector2.ZERO,ZOOM[j])
		for n in 12:app.surveyor.advance(.15)
		if Road.magnification!=ZOOM[j]:return fail("Unexpected camera")
		app.rigs.set_view(ZOOM[j],app.surveyor.offset)
		for n in app.rigs.REST_FRAMES+1:app.rigs.sync(app.game,0.)
		for n in 2:await process_frame
		for row in 3:
			if not await expose(j,row):return fail("Missing native image")
			await process_frame
		if not await photograph_tow(j):return fail("Incomplete tow at "+str(ZOOM[j]))
	if DisplayServer.get_name()=="headless":
		print("Fleet framing: 30 checks, 0 failed")
		quit()
		return
	app.hide()
	var proof:=SubViewport.new()
	proof.size=SHAPE
	proof.render_target_update_mode=SubViewport.UPDATE_ONCE
	root.add_child(proof)
	var page:=Node2D.new()
	page.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	page.draw.connect(compose.bind(page))
	proof.add_child(page)
	await RenderingServer.frame_post_draw
	var sheet:=proof.get_texture().get_image()
	if textures.size()!=30 or sheet.save_png(out)!=OK:return fail("Fleet sheet incomplete")
	print("PLATE ",out)
	app.sound._music.stop()
	quit()
