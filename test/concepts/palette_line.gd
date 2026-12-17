extends "res://test/concepts/kit.gd"
## 1920-wide comparison study. The same three live vehicles hold their
## spacing, geometry, heading and light. Only the material changes.
const CABS=["scrapper","hauler","breaker"]
const LABELS=["THE LONG SIPHON","FIRST DRAW","WIND REGISTRY","CHAIN FERRY","FILTER BEDS","SNOW GALLERY","KILOMETRE ZERO","TAP STREET"]
const SUBS=["VERDIGRIS   /   BLOWN SAND","OLIVE   /   BRICK DUST","OCHRE   /   SALT CRUST","NAVY   /   SEA SALT AND RUST","FLAX   /   MOSS AND MUD","GRAPHITE   /   FROST AND SOOT","SLATE   /   RED DUST","TAR   /   DUSK REFLECTIONS"]
const PANEL=Vector2i(916,298)

class Contact extends Node2D:
	var photos:=[]
	func _draw():
		draw_rect(Rect2(0,0,1920,1576),Color("161f21"))
		draw_string(Caption.Heavy,Vector2(36,52),"BOARD LIVERIES     /     THE RETURN LINE",HORIZONTAL_ALIGNMENT_LEFT,-1,38,Caption.PAPER)
		draw_string(Caption.Regular,Vector2(948,47),"SAME CABS     /     FIXED LIGHT     /     35°     /     DETAIL",HORIZONTAL_ALIGNMENT_RIGHT,932,23,Caption.TAPE)
		for i in photos.size():
			var p:=Vector2(36+(i%2)*932,80+floori(i*.5)*371)
			draw_rect(Rect2(p,Vector2(916,2)),Caption.TAPE)
			draw_string(Caption.Heavy,p+Vector2(0,36),"%02d   /   %s"%[9+i,LABELS[i]],HORIZONTAL_ALIGNMENT_LEFT,-1,27,Caption.PAPER)
			draw_string(Caption.Regular,p+Vector2(420,35),SUBS[i],HORIZONTAL_ALIGNMENT_RIGHT,496,23,Caption.TAPE)
			draw_texture(photos[i],p+Vector2(0,52))

func run():
	id="shutter"
	lighting()
	var sun:=view.get_child(1) as DirectionalLight3D
	var page:=Contact.new()
	var out:=SubViewport.new()
	out.size=Vector2i(1920,1576)
	out.render_target_update_mode=SubViewport.UPDATE_ONCE
	root.add_child(out)
	out.add_child(page)
	view.size=PANEL
	var axis:=Basis(Vector3.UP,.17)*Basis.looking_at(-Plan.EYE,Vector3.UP)
	cam.basis=axis
	cam.size=PANEL.x/(Plan.pixels(ZOOM).x*2.7)
	cam.position=Vector3(0.,.54,0.)+axis.z*18.
	cam.environment.ambient_light_color=Color.WHITE
	cam.environment.ambient_light_energy=.76
	sun.position=Vector3(-7.,12.,7.)
	sun.look_at(Vector3.ZERO)
	sun.light_color=Color.WHITE
	sun.light_energy=.92
	var floor_plate:=MeshInstance3D.new()
	var concrete:=StandardMaterial3D.new()
	concrete.albedo_color=Color("545354")
	concrete.roughness=1.
	floor_plate.mesh=PlaneMesh.new()
	floor_plate.scale=Vector3.ONE*16.
	floor_plate.material_override=concrete
	view.add_child(floor_plate)
	for i in LABELS.size():
		world=Lot.new()
		view.add_child(world)
		for c in CABS.size():
			var rigged:=stock.rolling(CABS[c],"deadwater")
			Light.finish(rigged,i+9,CABS[c])
			world.add_child(rigged)
			rigged.transform=Transform3D(Basis.from_scale(Vector3(1.,Plan.vehicle_height(ZOOM),1.05)),Vector3([-3.06,0.,3.06][c],.015,0.))
		view.render_target_update_mode=SubViewport.UPDATE_ONCE
		await process_frame
		await RenderingServer.frame_post_draw
		page.photos.append(ImageTexture.create_from_image(view.get_texture().get_image()))
		world.free()
	page.queue_redraw()
	out.render_target_update_mode=SubViewport.UPDATE_ONCE
	await process_frame
	await RenderingServer.frame_post_draw
	var ok:=out.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
	out.free()
	view.free()
	quit(int(ok!=OK))
