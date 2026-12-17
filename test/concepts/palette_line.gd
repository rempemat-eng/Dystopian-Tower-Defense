extends "res://test/concepts/kit.gd"
## 1920-wide comparison study. The same three live vehicles hold their
## spacing and heading while we change the work light, dust and cab finish.
const REGIONS=["deadwater","limekiln","salt","dock","canal","thaw","deadwater","deadwater"]
const LABELS=["THE LONG SIPHON","FIRST DRAW","WIND REGISTRY","CHAIN FERRY","FILTER BEDS","SNOW GALLERY","KILOMETRE ZERO","TAP STREET"]
const SUBS=["HIGH NOON","CLINIC ARCADES","SALT STORM","SEA MIST","WET REEDS","ICE SHADE","CANYON DAWN","MARKET DUSK"]
const PANEL=Vector2i(916,298)

class Contact extends Node2D:
	var photos:=[]
	func _draw():
		draw_rect(Rect2(0,0,1920,1576),Color("161f21"))
		draw_string(Caption.Heavy,Vector2(36,52),"BOARD LIVERIES     /     THE RETURN LINE",HORIZONTAL_ALIGNMENT_LEFT,-1,38,Caption.PAPER)
		draw_string(Caption.Regular,Vector2(948,47),"SAME CABS     /     35°    ·    165%     /     REGION STUDY",HORIZONTAL_ALIGNMENT_RIGHT,932,23,Caption.TAPE)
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
	var axis:=Basis(Vector3.UP,.22)*Basis.looking_at(-Plan.EYE,Vector3.UP)
	cam.basis=axis
	cam.size=PANEL.x/(Plan.pixels(ZOOM).x*1.5)
	cam.position=Vector3(0.,.54,0.)+axis.z*18.
	for i in REGIONS.size():
		var region:String=REGIONS[i]
		Light.light(i+9,cam,sun)
		world=Lot.new()
		view.add_child(world)
		world.yard(region,false,i+9)
		world.scale.z=Plan.depth(ZOOM)
		world.route(Vector3.ZERO,0.)
		for c in 3:
			var rigged:=stock.rolling(["scrapper","hauler","breaker"][c],region)
			Light.finish(rigged,i+9)
			world.add_child(rigged)
			rigged.transform=Transform3D(Basis.from_scale(Vector3(1.,Plan.vehicle_height(ZOOM),1.05)),Vector3([-4.,0.,4.][c],.015,0.))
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
