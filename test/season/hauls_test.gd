extends SceneTree
const Gallery=preload("res://src/regional/gallery/register.gd")
const Taps=preload("res://src/regional/taps/register.gd")
const Hauls=preload("res://src/regional/return/fleet/hauls.gd")
var checks:=0
var issues:=0
func check(ok:bool,what:String):
	checks+=1
	if not ok:
		issues+=1
		printerr(what)

func _initialize():call_deferred("inspect")

func inspect():
	var host:=Node3D.new()
	root.add_child(host)
	var yard:=Hauls.new()
	for id in ["gallery","taps"]:
		var g:=Gallery.make() if id=="gallery" else Taps.make()
		yard.sync(host,g,0.,0.)
		check(yard.pool.size()==2,"pre-warm "+id)
		if id=="taps":
			# The draw train's baked soot is specific to the boss. It must
			# never darken the neighbouring truck or the town's lamp glass.
			var garage:=Hauls.Livery.Finish.finishes
			var intake:ShaderMaterial=garage.get("survey_16_trainPlate")
			var lorry:ShaderMaterial=garage.get("survey_16Plate")
			check(intake!=null and lorry!=null and intake!=lorry,"separate blackened steel")
			if intake and lorry:
				check(intake.shader==lorry.shader,"shared Tap street shader")
				check(intake.get_shader_parameter("field_shop")==16,"district finish")
				check(intake.get_shader_parameter("char_level")>.5,"boss soot")
				check(not lorry.get_shader_parameter("char_level"),"intake soot stays on the train")
			var bounce:=Color(Hauls.Livery.BOOK[16][1])
			check(bounce.b-bounce.r<.05 and bounce.b>=bounce.g,"cool neutral town fill")
		for rig in yard.groups:
			for row in yard.groups[rig]:
				var ref:MeshInstance3D=row.parts.front()
				for obj:MeshInstance3D in row.parts:
					check(ref.mesh.surface_get_arrays(0)==obj.mesh.surface_get_arrays(0),"moving geometry "+str(obj.name))
					check(obj.layers==0 and row.holder.layers!=0 and row.holder.cast_shadow==row.original_cast,"single light and shadow pass")
					if ref.material_override is ShaderMaterial:
						for prop in ref.material_override.get_property_list():
							var k:String=prop.name
							if k.begins_with("shader_parameter/"):
								check(ref.material_override.get(k)==obj.material_override.get(k),"different paint "+k)
		var w:=g._make_enemy(g.convoy.w,699)
		var v:=g._make_enemy(g.convoy.q if id=="gallery" else g.convoy.m,200)
		var t:Dictionary=g.towers.front().duplicate()
		t.type="mortar"
		if id=="gallery":
			g.rules._plough(g,v)
			check(v.armor==2,"two cheek plates on spawn")
		for tick in 241:
			v.age=tick/30.
			w.age=v.age
			if id=="taps":v.link=sin(PI*tick/240.)
			else:v.banking=sin(PI*tick/240.)
			var f:=tick/240.
			for e in [w,v]:
				e.distance=lerpf(g.map.lengths(e.grade)[0],g.map.lengths(e.grade).back(),f)
				g._position(e)
			yard.sync(host,g,v.age,1./30.)
			check(yard.fleet.size()==2,"actors")
			for actor in yard.fleet.values():
				check(actor.visible and actor.transform.is_finite(),"visibility")
				if tick%15==0:
					for row in yard.groups[actor]:
						var active:=0
						for part:MeshInstance3D in row.parts:
							if part.is_visible_in_tree():active+=1
						check(active==row.copies.visible_instance_count,"moving pieces match post visibility")
			if id=="taps":
				var set_:Array=yard.fleet[w.id].trailers
				for j in 2:
					var left:Transform3D=set_[j].transform
					var right:Transform3D=set_[j+1].transform
					var err:float=(left*Vector3(-1.362,0.,0.)).distance_to(right*Vector3(1.362,0.,0.))
					check(err<.001,"train pin separation %.3f"%err)
					if j==1:
						var here:Vector3=yard.fleet[w.id].transform*right*Vector3(1.362,0.,0.)
						check(Vector2(here.x,here.z).distance_to(g.map.anchor(w))<.001,"aim at active joint")
				for j in 2:
					check(absf(yard.fleet[v.id].collars[j].position.z)<=1.418,"hose overrun")
			elif tick in [0,21,42]:
				var rig=yard.fleet[v.id]
				check(rig.runners.size()==2 and rig.powder.size()==3,"five moving batches")
				var cheeks:int=int(rig.cheeks[0].visible)+int(rig.cheeks[1].visible)
				check(cheeks==v.armor,"plough cheek count")
				if tick<42:g._hit(t,v,50,false)
				check(v.hp==200,"two hits catch the plough")
			elif tick in [49,100,155,222]:
				g._hit(t,w,35,false)
				check(w.hp==(664 if tick==222 else 699),"Cornice stops exactly three mortars")
		if id=="taps":
			t.type="bore"
			w.distance-=13.
			var front:float=w.distance+.5*w.length
			for i in 3:g._hit(t,w,900,false)
			check(w.stage==0 and w.armor==0 and w.hp==699,"intake plate count")
			for s in 2:
				g._hit(t,w,900,false)
				yard.sync(host,g,v.age,1./30.)
				check(w.stage==s+1 and w.hp==233*(2-s),"intake stages")
				check(absf(w.distance+.5*w.length-front)<.001,"no teleport on split")
				check(not yard.fleet[w.id].trailers[2-s].visible,"lost bogie")
		var retired=yard.fleet[w.id]
		g.enemies.clear()
		yard.sync(host,g,8.,1./30.)
		check(not retired.visible and yard.fleet.is_empty(),"retire")
		var other:=g._make_enemy(g.convoy.w,500)
		yard.sync(host,g,8.,1./30.)
		check(yard.fleet[other.id]==retired and retired.visible,"reuse")
	host.free()
	print("Upper fleet: ",checks," checks, ",issues," failures")
	quit(1 if issues else 0)
