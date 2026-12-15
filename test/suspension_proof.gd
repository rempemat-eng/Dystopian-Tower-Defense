extends SceneTree
## Reproduce one controlled stop on the live south bank. Native crop at
## 3840 × 2160 density, 300% inspection, standard 35° camera.
## Run with -- /absolute/output/directory. No change to campaign traffic.
const Rigs=preload("res://src/rigs.gd")
const Map=Rigs.Map
const SIZE:=Vector2i(974,360)
const ZOOM:=3.
const FRAMES:=[23,28,70,76]
var board:=Rigs.new()
var canvas:=SubViewport.new()
var g:=Rigs.Game.new()

func _initialize():
	root.unfocusable=true
	call_deferred("run")

func run():
	var out:=OS.get_cmdline_user_args()[0]
	if DirAccess.make_dir_recursive_absolute(out)!=OK:quit(1);return
	canvas.size=SIZE
	canvas.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(canvas)
	canvas.add_child(board)
	board.size=SIZE
	board.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	board.set_quality(2)
	var image:=Sprite2D.new()
	image.centered=false
	image.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	image.texture=board.get_texture()
	var grade:=ShaderMaterial.new()
	grade.shader=preload("res://src/ink.gdshader")
	image.material=grade
	canvas.add_child(image)
	g.towers.clear()
	var truck:=g._make_enemy(g.convoy.h,100)
	var cab:=g._make_enemy(g.convoy.r,100)
	var halt:float=g.map.distances[15*Map.STEP]+4.08
	truck.distance=halt-truck.speed*.4
	cab.distance=truck.distance-Rigs.Game._gap(cab,truck)
	var focus:=Vector2(9.52,9.29)
	var offset:=Vector2(640,360)-Map.ORIGIN-focus*Map.pixels(ZOOM)
	board.set_view(ZOOM,offset)
	board.stage_camera.size=SIZE.x/(Map.pixels(ZOOM).x*3.)
	for i in 77:
		# Engine speed stays requested when the queue closes up. Displace
		# both vehicles only by the step the traffic controller granted.
		var advance:float=truck.speed*Rigs.Game.TICK if i<24 or i>=72 else 0.
		for e in [truck,cab]:
			e.prior=e.distance
			e.distance+=advance
			e.velocity=truck.speed
			g._position(e)
		board.sync(g,i*Rigs.Game.TICK)
		if i not in FRAMES:continue
		if i==23:
			for frame in 2:await process_frame
		await RenderingServer.frame_post_draw
		var shot:=canvas.get_texture().get_image()
		if shot.get_size()!=SIZE or shot.save_png(out.path_join(str(i)+".png"))!=OK:
			quit(1)
			return
		print("Queue step ",i,"  ",cab.x,"  ",truck.x)
	canvas.free()
	quit()
