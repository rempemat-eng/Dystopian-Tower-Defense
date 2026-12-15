extends "res://test/frontier/dock/play.gd"
## Revisit the SE grid exposure after the real wave-ten dispatch.
## The optional unlit reference stays in memory and is never published.
const Exposure:=preload("res://test/frontier/exposure.gd")

func samples():
	var proof=Exposure.new("dock",0)
	if not proof.drive(g,2730,10,self):
		push_error("Missing dispatch")
		return
	var vehicle
	for e in g.enemies:
		if e.type=="shop":vehicle=rigs.scenery.hardware[e.id]
	if not vehicle or vehicle.bed.strike<.99:
		push_error("Floating workshop is not taking the recorded hit")
		return
	print("Actual strike ",vehicle.bed.strike," at ",vehicle.position)
	for zoom in [1.65,3.0]:
		goto(Vector2(vehicle.position.x,vehicle.position.z),zoom)
		rigs.render_target_update_mode=SubViewport.UPDATE_ONCE
		await shot(("Play" if zoom<2. else "Close")+".png",true)
	if not "--check" in OS.get_cmdline_user_args():return
	for i in [2,1,0]:
		preset=i
		rigs.set_quality(i)
		await compare(vehicle)

func compare(shape):
	var bed=shape.bed
	var strike:float=bed.strike
	var wear:float=bed.wear
	var images:Array[Image]=[]
	for power in [strike,0.]:
		bed.finish(preset,power,wear)
		rigs.render_target_update_mode=SubViewport.UPDATE_ONCE
		await process_frame
		await RenderingServer.frame_post_draw
		images.append(rigs.get_texture().get_image())
	bed.finish(preset,strike,wear)
	var seen:=0
	var hard:=0
	var peak:=0.
	var center:=Vector2i(rigs.stage_camera.unproject_position(shape.global_position))
	for x in range(center.x-236,center.x+236):
		for y in range(center.y-342,center.y+108):
			var a:=images[0].get_pixel(x,y)
			var b:=images[1].get_pixel(x,y)
			var diff:=a.r-b.r
			if diff>0.01:seen+=1
			if diff>.165:hard+=1
			peak=maxf(peak,diff)
	print("Preset ",preset," changed ",seen," bright ",hard," peak red ",peak)
	if seen<20 or peak<.015 or hard>1000:
		push_error("Check plate response on tier "+str(preset))
