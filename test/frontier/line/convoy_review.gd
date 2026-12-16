extends SceneTree
## Three dynamometer views. Run the campaign suspension and exhaust against
## one distance clock. The cab stays centred to make tyre slip easy to spot.
const Plate=preload("res://src/regional/line/training_plate.gd")
const Trim=preload("res://src/haul_trim.gd")
const FACE=preload("res://art/fonts/barlow-900.ttf")
const SIZE=Vector2i(1536,500)
const CELL=Vector2i(502,361)
const RATE=25

class Board extends Node2D:
	var parts:=[]
	var phase:String
	var speed:float
	func _draw():
		draw_rect(Rect2(Vector2.ZERO,SIZE),Color("172326"))
		draw_string(FACE,Vector2(22,48),"HAUL BOARD    /    ROAD TEST",HORIZONTAL_ALIGNMENT_LEFT,-1,38,Color("eee4cf"))
		draw_string(FACE,Vector2(716,46),phase,HORIZONTAL_ALIGNMENT_RIGHT,793,33,Color("e7b16b"))
		for i in 3:
			var at:=Vector2(8+i*509,66)
			draw_rect(Rect2(at,CELL),Color("aa9f89"))
			draw_texture(parts[i].get_texture(),at)
			draw_string(FACE,at+Vector2(12,403),["RUNNER","BUGGY","BREAKER"][i],HORIZONTAL_ALIGNMENT_LEFT,465,30,Color("eee4cf"))
		draw_rect(Rect2(12,482,1512,5),Color("445353"))
		draw_rect(Rect2(12,482,1512*speed,5),Color("e7b16b"))

func _initialize():call_deferred("run")

func run():
	var page:=SubViewport.new()
	page.size=SIZE
	page.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(page)
	var board:=Board.new()
	for key in ["bike","buggy","breaker"]:
		var viewport:=Plate.new()
		page.add_child(viewport)
		viewport.pose("v:"+key,CELL)
		viewport.camera.size*=1.06
		viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
		board.parts.append(viewport)
	page.add_child(board)
	var file:=FileAccess.open(OS.get_cmdline_user_args()[0],FileAccess.WRITE)
	var distance:=0.
	var dt:=1./RATE
	var previous:=0.
	for frame in range(-1,78):
		var now:=maxi(frame,0)*dt
		var speed:=smoothstep(.28,.84,now)*(1.-smoothstep(1.89,2.54,now))
		distance+=speed*4.2*dt
		var hit:=now-1.28
		var check:=0. if hit<0. else 1.-smoothstep(.0,.113,hit)
		board.speed=speed
		board.phase="IDLE" if now<.28 else "ACCELERATE" if now<.84 else "COAST" if now<1.28 else "IMPACT" if now<1.89 else "BRAKE" if now<2.54 else "HOLD"
		for i in 3:
			var view=board.parts[i]
			var truck=view.mount.get_child(0)
			var e:={"id":i+1,"distance":distance,"speed":4.2,"velocity":4.2*speed,"hp":100 if hit<0. else 52,"max_hp":100,"x":0.,"z":0.,"angle":.53,"length":2.}
			if i==2:
				truck.rotation.y=0.
				truck.advance(null,e,now,dt,2,1.28 if hit>=0. else -INF,frame<1)
				view.mount.position=Vector3.ZERO
			else:
				var ride:=Vector3(.019*sin(distance*3.)*speed,.0,.011*sin(distance*5.+i)*speed+(previous-speed)*.132)
				if hit>=0.:ride+=truck.check_load(hit,.55)
				truck.drive(e,now,dt,2,check,ride,0.,speed)
			Trim.ride(truck,e,now)
		previous=speed
		board.queue_redraw()
		await RenderingServer.frame_post_draw
		if frame<0:continue
		var rgb:=page.get_texture().get_image()
		rgb.convert(Image.FORMAT_RGB8)
		file.store_buffer(rgb.get_data())
	file.close()
	print("Recorded 78 frames at 25 Hz")
	quit()
