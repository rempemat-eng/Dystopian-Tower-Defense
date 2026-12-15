extends SceneTree
## Reproducible native stills. Play the first Standard wave with the opening
## post, no extra purchases and no administrative warps or simulated cues.
## godot -s test/frontier/feel/proof.gd -- /absolute/path [canal|dock|thaw|mill]

# Advance in fixed real-time steps between shutter releases. The wall clock
# may take several seconds per rendered frame on the software renderer.
class Canal extends "res://test/frontier/canal/play.gd":
	func _process(_delta:float)->bool:return false
class Mill extends "res://test/frontier/mill/play.gd":
	func _process(_delta:float)->bool:return false
class Dock extends "res://test/frontier/dock/play.gd":
	func _process(_delta:float)->bool:return false
class Thaw extends "res://test/frontier/thaw/play.gd":
	func _process(_delta:float)->bool:return false

func _initialize():
	var desk := Recorder.new()
	root.add_child(desk)
	desk.call_deferred("play")

class Recorder extends Node:
	var port
	func photo(label: String):
		port.rigs.render_target_update_mode=SubViewport.UPDATE_ONCE
		await port.shot(port.g.map.id+"-"+label+".png")

	func play():
		var args := OS.get_cmdline_user_args()
		if args.is_empty() or not args[0].is_absolute_path() or DirAccess.make_dir_recursive_absolute(args[0])!=OK:
			push_error("An absolute output directory is required after --")
			get_tree().quit(1)
			return
		port=get_tree()
		var shared:Array=port.root.get_children()
		var jobs:= {"canal":Canal,"mill":Mill,"dock":Dock,"thaw":Thaw}
		if args.size()>1 and not jobs.has(args[1]):
			push_error("Unknown trial site")
			port.quit(1)
			return
		for site in jobs:
			if args.size()>1 and site!=args[1]:continue
			port.set_script(jobs[site])
			port.root.size=port.HD
			port._boot()
			port.folder=args[0]
			port.audio.mute(true)
			port.board.set_process(false)
			await port.process_frame
			port.key(KEY_SPACE)
			var clock:=0
			var raided:=false
			var clear:=false
			while clock<1600 and not clear:
				clock+=1
				port.tick(.05)
				port.board._process(.05)
				if clock==9:await photo("Bell")
				if not raided and port.signals.amount>0:
					raided=true
					port.goto(port.g.map.DEPOT,2.45)
					for i in 2:
						port.tick(.05)
						port.board._process(.05)
					await photo("Loss")
				if port.g.phase=="build" and port.announcement<1.24 and not port.signals.amount:
					port.goto(port.g.map.DEPOT,1.65)
					port.tick(0.)
					await photo("Clear")
					clear=true
				if port.g.phase=="lost":break
			if not clear or not raided:
				push_error("%s receipt sequence incomplete"%site)
				port.quit(1)
				return
			port.root.size_changed.disconnect(port._size)
			for child in port.root.get_children():
				if child not in shared:child.queue_free()
			await port.process_frame
		port.quit()
