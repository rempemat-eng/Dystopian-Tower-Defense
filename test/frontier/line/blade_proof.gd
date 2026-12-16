extends "res://src/regional/canal/play.gd"
const Shift=preload("res://test/frontier/line/extra_runs.gd")
var folder:=""

func photograph(file:String):
	await process_frame
	await RenderingServer.frame_post_draw
	await preload("res://test/frontier/yard_camera.gd").shot(self,file+".png")

func _initialize():call_deferred("_shoot_proof")

func _shoot_proof():
	print("Begin lock run")
	folder=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(folder)
	root.size=HD
	root.unfocusable=true
	line_issue=Shift.assign_crew
	_mount_yard()
	var pilot=Shift.rope(g,0)
	print(g.map.title," ",g.tower_types())
	var at:Vector2=g.map.sites[5]
	goto(at,1.65)
	var built:=false
	var tail:Array=pilot.queue.slice(12)
	pilot.queue=pilot.queue.slice(0,12)
	while g.phase=="build":
		print("Build ",g.wave," ",g.scrap)
		if not built:
			pilot.buy(g)
			if pilot.queue.is_empty() and tail and g.scrap>=g.tower_spec("blade").cost:
				tick(0.)
				await photograph("Blade-Before")
				pilot.queue=tail
				tail=[]
				pilot.buy(g)
			for t in g.towers:
				if t.type=="blade":
					built=true
					break
			if built:
				tick(0.)
				await photograph("Blade-After")
		else:pilot.buy(g)
		if not g.start_wave():break
		var j:=0
		print("Dispatched ",g.wave)
		while g.phase=="wave" and j<2000:
			pilot.act(g)
			g.step(.1)
			elapsed+=.1
			if built:
				var post:=g.tower_at(6)
				if post.lock>0 and post.drop>.21 and post.drop<.34 and not post.shots:
					show_step(.1)
					await photograph("Blade-Spool")
				for e in g.events:
					if e.kind=="shot" and e.type=="blade":
						show_step(.1)
						await photograph("Blade-Play")
						tick(.22)
						await photograph("Blade-Lift")
						quit()
						return
			g.events.clear()
			j+=1
	push_error("No blade contact")
	quit(1)
