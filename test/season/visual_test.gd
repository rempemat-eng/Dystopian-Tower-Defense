extends SceneTree
## Headless load and run of each detached stop, then return to the selector.
## This exercises the real desk and controller. No frame rate from this test.
const Gate=preload("res://test/season/gate.gd")
const Menu=preload("res://test/season/route.gd").Selector
const Camera=preload("res://test/season/camera.gd")
func _initialize():
	var client:=Proof.new()
	root.add_child.call_deferred(client)
	client.check.call_deferred()

class Proof extends Node:
	func check():
		var line:Variant=get_tree()
		for key in ["camera","bench","mesh_work","route","siege_frame","yard"]:
			var scene=load("res://test/season/"+key+".gd")
			if not scene or not scene.can_instantiate():return line.quit(2)
		var desk:=Menu.new()
		line.root.add_child(desk)
		await line.process_frame
		for i in Gate.SITES.size():
			var site:String=Gate.SITES[i]
			var world=Gate._file(site,"scenery")
			if not world or not world.can_instantiate():return line.quit(1)
			desk.selected=i
			desk.begin()
			if line.get_script()!=Menu.DRIVERS.get(site) or not line.has_method("_boot"):
				push_error("Survey entry failed for "+site)
				return line.quit(2)
			line.live=false
			var game=line.g
			if not game or game.map.id!=site or game.line_contract!=0 or game.waves.size()<25:return line.quit(1)
			var cam:=Camera.new()
			var ok:bool=cam._at(line,1,30)
			cam.free()
			if not ok or game.enemies.is_empty() or game.towers.is_empty():return line.quit(1)
			var yard=line.rigs.scenery
			if yard._skids.is_empty():return line.quit(1)
			for slot in yard._skids:
				var stock:Node3D=slot[0]
				var at:Vector2=slot[1].get_center()
				if stock.get_parent()!=yard:return line.quit(1)
				yard._clear_stock([])
				yard.survey_foot(true,at)
				if stock.visible:return line.quit(1)
				yard._clear_stock([{"x":at.x,"z":at.y}])
				yard.survey_foot(false,at)
				if stock.visible:return line.quit(1)
				yard._clear_stock([])
				if not stock.visible:return line.quit(1)
			yard._clear_stock(game.towers)
			print("Mounted ",site," with ",game.waves.size()," waves, ",game.enemies.size()," vehicles, ",game.towers.size()," posts")
			desk.home()
			for j in 3:await line.process_frame
			if desk.moving or not desk.visible:return line.quit(1)
		line.quit()
