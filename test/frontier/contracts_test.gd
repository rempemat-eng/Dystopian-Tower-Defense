extends "res://test/frontier/desk_test.gd"
## Play through both regional interfaces on the same renderer as the desert trials.
const Dock=preload("res://test/frontier/dock/play.gd")
const Thaw=preload("res://test/frontier/thaw/play.gd")

func _initialize():
	var desk := Regional.new()
	root.add_child(desk)
	desk.call_deferred("run")

class Regional extends Desk:
	func lift_number() -> void:
		var g: Game=port.g
		var footing:Vector2=g.map.sites[1]
		port.lens.tilt(2,true)
		port.goto(Vector2(-9.2,-1.7),3.)
		key(KEY_6)
		port.cursor=port.Notes.pad_box(footing).get_center()
		check(port.Notes.foot(g,port.cursor)==footing,"Screen target and underlying dock footing agree")
		port.tick(0.)
		var mark:=port.rigs.stake as Node3D
		check(mark and port.rigs.green.no_depth_test and
			Vector2(mark.position.x,mark.position.z)==footing,"The Checkweigher preview clears the raised lift")
		press(port.cursor)
		var post:Dictionary=g.tower_at(port.selected)
		check(post and Vector2(post.x,post.z)==footing,"Buy on the same footing by clicking its screen target")
		port.lens.tilt(0,true)
		restart()

	func freight() -> void:
		key(KEY_P)
		await redraw()
		button(KEY_S)
		await redraw()
		button(KEY_F8)
		check(port.hold and port.fade_hud,"Regional pause toggles fade without resuming")
		key(KEY_P)
		key(KEY_F8)
		check(not port.hold and not port.fade_hud,"F8 restores both bars")
		var g: Game=port.g
		var unit: String="diesel" if site=="dock" else "heating oil"
		var region: String="coast" if site=="dock" else "snow"
		check(port.unit()==unit and Books.preview(g).ends_with(unit+" each"),"Debit terms name the right stock")
		key(KEY_N)
		check(port.g==g and not port.back,"No desert Back shift")
		key(KEY_SPACE)
		key(KEY_F)
		key(KEY_F)
		if site=="dock":
			check(g.rules.queued and g.rules.last_call==1,"Single ferry call")
		else:
			check(port.valve_tag("flush")=="VENT" and port.valve_tag("boiler")=="THAW","Vent and thaw have distinct effects")
			check(g.rules.lock>4. and g.rules.diverted==1,"Steam has one destination")
		var machine:=g._make_enemy(g.convoy.w if site=="dock" else g.convoy.B,200)
		machine.warning=1.5
		if site=="dock":g.rules.occupant=machine.id
		else:
			machine.working=true
			machine.valve=1.5
		port.say("Salvaged    +18 scrap")
		if site=="dock":
			check(port.pending_order().contains("Checkweigher"),"After the brake is spent, show the crew counter during salvage")
			g.rules.last_call=0
			check(port.pending_order().contains("Press "+port.board.key_label("tool")) and port.pending_order().contains("twelve plates"),"An unused brake offers the tool and states the cost of delay")
			g.rules.last_call=g.wave
		else:
			check(port.pending_order().contains("Boiler") and port.pending_order().contains("1.5 s"),"Boiler countdown stays legible during salvage")
		if site=="dock":g.rules.occupant=-1
		g.enemies.erase(machine)
		check(port.pending_order().is_empty(),"Release the strip when the machine leaves")
		var cabs:=[]
		for code in ["b","h","s"]:
			var e:=g._make_enemy(g.convoy[code],50)
			e.distance=3.+4.*cabs.size()
			g._position(e)
			cabs.append(e)
		port.tick(0.)
		var rigs: Dictionary=port.rigs.instances
		for e in cabs:
			check(rigs.has(e.id) and rigs[e.id].get_meta("district","")==region,"Running regional "+e.type)
		var van=rigs[cabs[0].id].van
		var original=van.bed.paint.mesh
		g._kill(cabs[1])
		port.tick(0.)
		check(original==van.bed.paint.mesh,"Sync retains the moving refit")
		var regional_wreck:=false
		for id in rigs:
			if id>=(1 << 32) and rigs[id].get_meta("district","")==region:regional_wreck=true
		check(regional_wreck,"Scrap keeps the correct local tank")
		finish()
		check(port.announcement>1. and g.wave==2 and port.receipt>=Game.CLEAR_BONUS,"Paid once on release")
		restart()

	func run() -> void:
		port=get_tree()
		var original:=campaign()
		var shared:Array=port.root.get_children()
		for script in [Dock,Thaw]:
			site="dock" if script==Dock else "thaw"
			print("Booting ",site)
			port.set_script(script)
			port._boot()
			await redraw()
			await opening()
			survey()
			for branch in 2:await shop(branch,"scale" if site=="dock" else "condenser",1 if site=="dock" else 4)
			if site=="dock":lift_number()
			await freight()
			await alternate("w" if site=="dock" else "B")
			await results()
			check(campaign()==original,"Regional shifts leave the campaign and saves unchanged")
			print(site," through results, ",checks," checks")
			await release(shared)
		print("Regional desk: %d checks, %d failed" % [checks,failed])
		port.quit(1 if failed else 0)
