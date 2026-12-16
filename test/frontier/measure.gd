extends RefCounted
## Render a fixed length of live traffic just after the inspection photograph.
## Frame times are wall-clock intervals, not a graphics-card timer.
const WARM:=12
const SAMPLE:=20

static func run(port,observer,wave:int,at:int)->bool:
	var count:=3*SAMPLE if "--long" in port.grid else SAMPLE
	port.key(KEY_G)
	port.key(KEY_G)
	if port.preset!=1 or port.rigs._quality!=1 or port.rigs.size!=port.HD:return false
	if not observer.drive(port.g,at,wave,port):return false
	port.goto(Vector2.ZERO,1.65)
	port.rigs.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	if port.rigs.sun.shadow_enabled:return false
	var file:=FileAccess.open(port.folder.path_join("Medium.csv"),FileAccess.WRITE)
	if not file:return false
	file.store_line("map,tick,actors,crews,ms")
	file.flush()
	var intervals:=[]
	var start:=0
	var elapsed:=0
	for frame in WARM+count:
		if frame==0 or frame==WARM:print("Medium ",port.g.map.id," ",frame,"/",WARM+count)
		await port.process_frame
		if port.g.phase!="wave" or port.g.wave!=wave:return false
		if observer.rope:
			if at%12==0:observer.order.act(port.g)
		elif at%6==0:observer.order.attend(port.g)
		port.tick(.05)
		at+=3
		await RenderingServer.frame_post_draw
		var now:=Time.get_ticks_usec()
		if frame>=WARM:
			if not port.rigs.plate or not port.rigs.plate.matches(port.rigs.stage_camera):return false
			var dt:=now-start
			elapsed+=dt
			intervals.append(dt)
			file.store_line("%s,%d,%d,%d,%.3f"%[port.g.map.id,at,port.g.enemies.size(),port.g.towers.size(),dt*.001])
			if intervals.size()%SAMPLE==0:file.flush()
		start=now
	file.close()
	intervals.sort()
	print("MEDIUM %s %s  %s  %d frames  mean %.2f  p95 %.2f  max %.2f ms"%[
		port.g.map.id,RenderingServer.get_video_adapter_name(),port.rigs.size,count,
		elapsed*.001/count,intervals[ceili(.95*count)-1]*.001,intervals[-1]*.001])
	await port.shot("Medium.png")
	return true

static func stats(port,observer,wave:int,at:int)->bool:
	if not observer.drive(port.g,-mini(at,1050),wave,port):return false
	print("LIVE ",JSON.stringify(observer.best))
	port.goto(Vector2.ZERO,1.65)
	port.rigs.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	var photo:="--photo" in OS.get_cmdline_user_args()
	for tier in ([2] if photo else [2,1]):
		if tier==1:
			port.key(KEY_G)
			port.key(KEY_G)
		if port.preset!=tier or port.rigs._quality!=tier or port.rigs.size!=port.HD:return false
		port.tick(0.)
		for i in 4:await RenderingServer.frame_post_draw
		if not photo:preload("res://src/render_stats.gd").census(port.rigs,port.g,tier)
		if tier==2:await port.shot("Play.png")
	return true
