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
const SHAPE:=Vector2i(1920,2264)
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
		if index in [9,14]:
			g._kill(e)
			e=g.wrecks.back()
			e.hooked=index==14
			e.weave=.9 if e.hooked else 0.
			name="TAUT LINE" if e.hooked else "LOOSE WRECK"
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
	letter(panel,1418,52,"DEADWATER PASS      /      FIVE POSITIONS",25,GOLD)
	letter(panel,1418,91,"%d°     •     MEDIUM     •     1920 × 1080"%roundi(rad_to_deg(Road.PITCH)),24,TEAL)
	for i in 15:
		var at:=Vector2i(40+i%5*371,138+floori(i/5.)*676)
		panel.draw_rect(Rect2i(at,Vector2i(356,662)),Color("192326"))
		letter(panel,at.x+9,at.y+37,"%02d"%(i+1),24,TEAL)
		letter(panel,at.x+53,at.y+37,names[i],26,PAPER,HEAVY)
		letter(panel,at.x+232,at.y+112,"PLAY",22,GOLD)
		letter(panel,at.x+232,at.y+144,"165%",26,PAPER)
		letter(panel,at.x+10,at.y+304,"INSPECTION       /       300%",22,TEAL)
		for j in 2:
			var texture:=ImageTexture.create_from_image(shots[j][i])
			textures.append(texture)
			panel.draw_texture(texture,at+Vector2i(8,52 if j==0 else 316))
	letter(panel,40,2207,"Each pair shows the same vehicle in both views. All four final machines are caught during their warning.",26,PAPER)
	letter(panel,40,2244,"Local machinery staged on one stretch for comparison. Signals and HUD hidden.",23,TEAL)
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
