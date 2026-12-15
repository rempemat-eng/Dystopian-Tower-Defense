extends SceneTree
## Exercise the actual model joints, atlas layout and per-instance attachments.
const Rigs = preload("res://src/rigs.gd")
const Game = preload("res://src/game.gd")
var checks := 0
var failed := 0
var rigs := Rigs.new()

func _initialize():
	call_deferred("run")

func check(condition:bool,label:String):
	checks += 1
	if not condition:
		failed += 1
		push_error(label)

func _in_slot(portrait:Node3D,slot:Rect2) -> bool:
	var camera := rigs.portraits.get_camera_3d()
	for part in portrait.find_children("*","MeshInstance3D",true,false):
		var pose:Transform3D = part.global_transform
		var dense:=Rect2(camera.unproject_position(pose.origin),Vector2.ZERO)
		var rim:=dense
		var inner:=slot.grow(-3)
		var vertices:PackedVector3Array=part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for v in vertices:
			var point := camera.unproject_position(pose*v)
			if not inner.has_point(point):
				return false
			dense=dense.expand(point)
		if part.has_meta("assembly"):
			if not part.mesh.has_meta("portrait_vertices"):return false
			var support:PackedVector3Array=part.mesh.get_meta("portrait_vertices")
			check(support.size()>=4 and support.size()<vertices.size(),portrait.name+" compact portrait support")
			for v in support:rim=rim.expand(camera.unproject_position(pose*v))
			check(rim.position.distance_to(dense.position)<.01 and rim.end.distance_to(dense.end)<.01,
				portrait.name+" projected hull matches the full assembly")
	return true

# Limit each family's most elaborate variant, as well as total stock.
# A simpler crew cannot hide a runaway bevel count on a more complex one.
const FULL_LIMITS:={
	"repeater":46000,"pitch":66000,"mortar":37000,"sight":58000,"rack":34000,
	"flak":64000,"comb":50000,"winch":62000,"standpipe":34000,"watch":54000
}
var full_count:=0
var fit_count:=0
var materials:=0

# Free sheet between the Pitch pot's bands needs its own sky samples.
# Interpolation from both shaded edges darkens the tank right across.
func _panel(part:MeshInstance3D,data:Array):
	var vs:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
	var ns:PackedVector3Array=data[Mesh.ARRAY_NORMAL]
	var tags:PackedVector2Array=data[Mesh.ARRAY_TEX_UV2]
	var paint:PackedColorArray=data[Mesh.ARRAY_COLOR]
	var scale:float=part.get_meta("assembly").size
	var skylight:=0
	for i in vs.size():
		var v:=vs[i]/scale
		if v.x<-.35 and v.y>1.2 and v.y<1.86 and v.z>.02 and ns[i].z>.65:
			if tags[i].x==3. and paint[i].g<.2 and paint[i].a>.85:skylight+=1
	check(skylight>=5,"Exposed tank enamel has unshaded samples between the bands")

# On Backdraught, both ends of each long board are under the raised
# walkways. At least one lit point must remain on the exposed middle.
func _deck(part:MeshInstance3D,data:Array):
	var vs:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
	var ns:PackedVector3Array=data[Mesh.ARRAY_NORMAL]
	var tags:PackedVector2Array=data[Mesh.ARRAY_TEX_UV2]
	var paint:PackedColorArray=data[Mesh.ARRAY_COLOR]
	var scale:float=part.get_meta("assembly").size
	var free:=0
	for i in vs.size():
		var v:=vs[i]/scale
		if v.x>.73 and v.x<1.04 and v.y>1.17 and v.y<1.21 and absf(v.z)<1. and ns[i].y>.99:
			if tags[i].x==1. and paint[i].a>.7:free+=1
	check(free>2,"Bay boards retain daylight between the walkways")

func _geometry(model:Node3D,key:String,full:bool):
	var total:=0
	var draws:=0
	var solid:=true
	var shadow:=false
	for part:MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
		rigs.depot.detail(part,full)
		var data:=part.mesh.surface_get_arrays(0)
		var ids:PackedInt32Array=data[Mesh.ARRAY_INDEX]
		var vs:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
		var tint:PackedColorArray=data[Mesh.ARRAY_COLOR]
		check(ids.size()>0 and part.mesh.get_surface_count()==1,key+" one indexed surface per joint")
		var tags:PackedVector2Array=data[Mesh.ARRAY_TEX_UV2]
		var valid:=tags.size()==vs.size() and tint.size()==vs.size()
		if valid:
			for i in tags.size():
				var t:=tags[i]
				var sky:=tint[i].a
				if sky<.8:shadow=true
				if sky<.5 or t.x<1 or t.x>8 or t.x!=floorf(t.x) or (t.y!=0 and t.y!=1):
					valid=false
					break
				if full:materials|=1<<int(t.x)
			if full and key=="pitch1" and part.name=="Plinth":_panel(part,data)
		check(valid,key+" material, grain direction and packed sky visibility")
		for j in range(0,ids.size(),3):
			var a:=vs[ids[j]]
			var area:=(vs[ids[j+1]]-a).cross(vs[ids[j+2]]-a)
			if not area.is_finite() or area.length_squared()<1e-16:
				solid=false
				break
		total+=ids.size()/3
		draws+=1
	check(shadow,key+" baked sky visibility")
	check(solid,key+" no collapsed or invalid faces")
	check(total>(12000 if full else 100) and total<=(FULL_LIMITS[key.left(-1)] if full else 2200),key+" triangle budget "+str(total))
	check(draws in [2,3],key+" two or three rigid joints")
	if full:full_count+=total
	else:fit_count+=total

func _models():
	for i in Game.CONVOY.size():
		var key:String=Game.CONVOY.values()[i].type
		var name_plate:String="PumpTruck" if key=="boss" else key.capitalize()
		check(_in_slot(rigs.portraits.get_node(name_plate),Rect2((5+i)*100,0,100,100)),key+" stays inside its atlas cell")
	var footprints:={}
	var variants:={}
	check(Game.TYPES.size()==10,"Ten crews in the depot")
	for i in Game.TYPES.size():
		var type:String=Game.TYPES.keys()[i]
		for branch in 2:
			for level in [1,2,3]:
				if level==1 and branch==1:continue
				var key:=type+str(level)
				var model:=rigs.spawn(key,rigs.world,branch)
				var base:MeshInstance3D=model.get_node("Plinth")
				var head:MeshInstance3D=model.get_node("Head")
				check(base and head and head.position.y>0,key+" real deck and live pivot")
				for close in [false,true]:
					_geometry(model,key,close)
					var radius:=0.
					for v:Vector3 in base.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
						radius=maxf(radius,Vector2(v.x,v.z).length())
					check(radius*1.12<=Game.TOWER_SPACING*.5,key+" clearance at all zooms")
				var feet:PackedVector3Array=base.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
				if level==1:footprints[hash(feet)]=true
				variants[hash(feet)]=true
				var slot:=rigs.depot.stock_slot(i) if level==1 else Rect2((i*2+branch)*120,100+(level-2)*116,120,116)
				var portrait:Node3D
				for child in rigs.portraits.get_children():
					if not child is Node3D:continue
					var copy:=child.find_child("Head",true,false) as MeshInstance3D
					if copy and copy.mesh==head.mesh:portrait=child
				check(portrait!=null,key+" preview reuses live model")
				if portrait:check(_in_slot(portrait,slot),key+" portrait clear of neighboring cells")
				if type=="pitch" and level==3 and branch==0:_deck(base,base.mesh.surface_get_arrays(0))
				for k in 8:
					var point:=rigs.depot.origin(type,level,branch,k*TAU/8.)
					check(point.is_finite() and point.y>0. and point.length()<2.6,key+" graphic anchor")
				model.free()
	check(footprints.size()==10 and variants.size()==50,"Distinct foundations across ten crews and 40 refits")
	check(materials==0x1fe,"All eight surface classes, including lettering, on full crews")
	check(full_count<=1900000 and fit_count<=61000 and fit_count*15<full_count,
		"Both mesh budgets, "+str([full_count,fit_count]))
	rigs.preview("mortar",Vector2.ZERO,true)
	var ghost:MeshInstance3D=rigs.ghost.find_child("Plinth",true,false)
	var live:=rigs.spawn("mortar1")
	check(ghost.mesh==live.find_child("Plinth",true,false).mesh and ghost.material_override!=live.find_child("Plinth",true,false).material_override,"Ghost retains live footprint with independent paint")
	live.free()

class MenuHost extends Node:
	var rigs:Rigs

func _has_ink(part:MeshInstance3D,swatch:Color)->bool:
	var paint:PackedColorArray=part.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	var expected:=swatch.srgb_to_linear()
	for c:Color in paint:
		if absf(c.r-expected.r)+absf(c.g-expected.g)+absf(c.b-expected.b)<.015:return true
	return false

func _mainline():
	var host := MenuHost.new()
	host.rigs = rigs
	root.add_child(host)
	var menu := preload("res://src/title.gd").new()
	host.add_child(menu)
	var camera := menu.view.get_camera_3d()
	var marker:MeshInstance3D = menu.view.get_node("MainMarker/Paint")
	var tanker:MeshInstance3D = menu.rig.get_node("Paint")
	var in_frame := true
	for part in [marker,tanker]:
		var pose:Transform3D = part.global_transform
		for v in part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			if not Rect2(14,14,1252,692).has_point(camera.unproject_position(pose*v)):
				in_frame = false
	check(in_frame,"Block 01 marker and pump truck inside the title safe area")
	var runner:MeshInstance3D = menu.view.get_node("Bike/Paint")
	var rider_clear:=true
	for point in runner.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		var screen:=camera.unproject_position(runner.global_transform*point)
		for zoom in [.9,1.,1.15]:
			var local:Vector2=(screen-Vector2(66,510))/zoom+Vector2(66,510)
			if Rect2(338,355,112,28).has_point(local):rider_clear=false
	check(rider_clear,"Title Runner clears the keyboard prompt at every interface size")
	var pass_marker:Node3D = rigs.world.find_child("MainMarker",true,false)
	check(marker.mesh==pass_marker.get_node("Paint").mesh,"Menu and road carry the same enamel panel")
	check(tanker.mesh==rigs.portraits.get_node("PumpTruck/Paint").mesh,"Convoy portrait reuses the menu truck")
	var icon := Image.new()
	var path:String = ProjectSettings.get_setting("application/config/icon")
	var decoded := icon.load_svg_from_string(FileAccess.get_file_as_string(path))
	check(decoded==OK and icon.get_size()==Vector2i(256,256),"Application seal renders at full size")
	for item in [[108,Color("fff0ca")],[162,Color("7de4d8")]]:
		var ink := icon.get_pixel(128,item[0])
		check(ink.to_html()==item[1].to_html(),"App seal carries both waterline colors")
	# Union issue is painted at the stop. The opponent's grille and roof
	# carry their own Board ticket, including in the guide portrait.
	var union=preload("res://src/mainline.gd")
	var board=preload("res://src/dispatch.gd")
	check(_has_ink(marker,union.IVORY) and _has_ink(marker,union.WATERLINE),"Two muted waterline colours on the Union sign")
	check(not _has_ink(tanker,union.WATERLINE) and not _has_ink(tanker,Color("7de4d8")),"No Union stamp on Board property")
	check(_has_ink(tanker,board.STOCK) and _has_ink(tanker,board.RUST),"The Board patrol carries a perforated dispatch ticket")
	check(not _has_ink(marker,board.RUST),"The roadside marker is never a Board ticket")
	host.free()

func _animation():
	_mainline()
	var g := Game.new()
	g._place(Vector2.ZERO,"mortar")
	var boss := g._make_enemy(Game.CONVOY.X,1000)
	boss.armor = 4
	rigs.sync(g,0)
	var truck = rigs.instances[boss.id]
	var t = rigs.instances[-2]
	rigs.sync(g,1)
	check(truck.plates.size()==4 and truck.plates.all(func(p):return p.visible),"Four visible panels")
	boss.armor = 2
	rigs.animate({"kind":"shot","tower_id":2,"target_id":boss.id},1.03)
	rigs.sync(g,1.03)
	check(truck.plates.filter(func(p):return p.visible).size()==2,"Panel loss follows armor")
	check(t.head.position.y<t.seat.y-.007 and t.head.position.y>=0. and t.head.rotation.z>.06,"Stovepipe recoils while its pivot stays above the pit floor")
	rigs.sync(g,1.64)
	check(t.head.position.is_equal_approx(t.seat),"Stovepipe returns to seat")
	check(t.shade.visible and t.shade.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"Ground shadow does not cast a second shadow")
	var crawler := g._make_enemy(Game.CONVOY.c,100)
	crawler.burrowed = true
	rigs.sync(g,2)
	check(not rigs.instances[crawler.id].shade.visible,"Buried Auger has no surface shadow")

func _buggies():
	var g := Game.new()
	var first := g._make_enemy(Game.CONVOY.r,84)
	var second := g._make_enemy(Game.CONVOY.r,84)
	first.chute = 0.0
	first.jammed = true
	rigs.sync(g,0)
	var leader: Rigs.Buggy = rigs.instances[first.id].racer
	var follower: Rigs.Buggy = rigs.instances[second.id].racer
	check(not leader.brake.visible, "A jam alone does not raise the warning board")
	var shell:MeshInstance3D = rigs.instances[first.id].head
	var portrait := rigs.portraits.get_node("Buggy") as Rigs.Buggy
	check(shell.mesh==portrait.get_node("Paint").mesh and not portrait.brake.visible,
		"Convoy portrait reuses the driving model with its tailboard down")
	first.distance = .23
	first.chute = 1.42
	rigs.sync(g,.08)
	var start := leader.brake.basis
	check(leader.brake.visible and not follower.brake.visible and leader.brake.mesh==follower.brake.mesh,
		"Independent deployment even with a shared board mesh")
	check(leader.front.rotation.z < leader.rear.rotation.z and leader.rear.rotation.z < 0 and follower.front.rotation.z==0,
		"Wheel travel follows distance and tire radius")
	first.chute = .8
	rigs.sync(g,.7)
	var open := leader.brake.basis
	check(open.y.y>.97 and open.y.y>start.y.y+.24 and is_equal_approx(open.determinant(),1.), "Rigid board hinges upright")
	first.chute = .77
	rigs.sync(g,.73)
	check(leader.brake.basis.is_equal_approx(open) and leader.brake.position==Rigs.Buggy.PACK,
		"Latched board holds on its hinge")
	var reach := 0.0
	for yaw in [0.0,PI*.5,-PI*.5]:
		for t in 8:
			leader.advance(t*.14,.9-t*.036,yaw)
			for part in leader.get_children():
				for v in part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
					var point:Vector3 = part.transform*v
					reach = maxf(reach,absf(point.x))
	check(reach<=first.length*.5, "Even when braking, the Buggy stays inside its convoy spacing")
	first.chute = .05
	rigs.sync(g,1.45)
	check(leader.brake.visible and leader.brake.basis.y.y<.42, "Board folds before release")
	first.chute = 0.0
	rigs.sync(g,1.5)
	check(not leader.brake.visible and not portrait.brake.visible,"Release hides the board even if still jammed")

func _envelope(model:Node3D,round_base:bool) -> float:
	var reach := 0.0
	for part in model.find_children("*","MeshInstance3D",true,false):
		if part.name.begins_with("Streamer"): continue
		var pose:Transform3D = model.global_transform.affine_inverse()*part.global_transform
		for v in part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			var p:Vector3 = pose*v
			reach = maxf(reach,Vector2(p.x,p.z).length() if round_base else absf(p.x))
	return reach

func _kiln():
	var game := Game.new(1)
	var e := game._make_enemy(game.convoy.t,game.convoy.t.hp)
	rigs.sync(game,0)
	var truck:Rigs.Kiln.Tipper = rigs.instances[e.id].tipper
	var blower:Rigs.Kiln.Fan = rigs.instances[0].fan
	var truck_icon := rigs.portraits.get_node("Tipper") as Rigs.Kiln.Tipper
	var blower_icon := rigs.portraits.get_node("Fan") as Rigs.Kiln.Fan
	check(_in_slot(truck_icon,Rect2(1200,0,100,100)) and _in_slot(blower_icon,Rect2(1300,0,100,100)),
		"Kiln portraits stay inside the widened atlas")
	check(truck_icon.bed.mesh==truck.bed.mesh and blower_icon.wheel.mesh==blower.wheel.mesh,
		"Kiln portraits share the live bodywork")
	check(blower.global_position.is_equal_approx(Vector3(game.fan.x,0,game.fan.z)),
		"Crosswind fan sits on the preinstalled turntable")
	var idle := truck.bed.rotation.z
	var short_ram := truck.piston.scale.x
	var ribbon := blower.strips[0].rotation.z
	check(ribbon<-.85,"Cotton strips hang when idle")
	for angle in [0.,PI*.5,PI,-.55]:
		game.fan.angle = angle
		rigs.sync(game,0)
		var forward := blower.head.global_basis.x
		check(Vector2(forward.x,forward.z).is_equal_approx(Vector2.from_angle(angle)),
			"Fan outlet tracks the selected direction between waves")
	check(_envelope(blower,true)<=Game.TOWER_SPACING*.5,"Fan housing clears neighboring equipment")
	game.phase = "wave"
	var length := 0.0
	# At 120 Hz the presentation receives two copies of each movement sample.
	for frame in range(1,61):
		if frame%2==0: e.distance += .038
		rigs.sync(game,frame/120.0)
		if frame%10==0: length = maxf(length,_envelope(truck,false))
	check(truck.bed.rotation.z>idle+.16 and truck.gate.rotation.z<-.25 and truck.piston.scale.x>short_ram,
		"Tipper raises its load on the hydraulic piston and opens its gate at 120 Hz")
	check(length<=e.length*.5,"Raised bed and tailgate stay inside convoy spacing")
	var wheel := truck.front.rotation.z
	var rotor := blower.wheel.rotation.y
	check(absf(wheel)>.1 and blower.speed>8 and blower.strips[0].rotation.z>-.25,
		"Wheels roll and cotton strips extend in the wind")
	rigs.sync(game,.5)
	check(is_equal_approx(rotor,blower.wheel.rotation.y),"No impeller motion on a frozen tick")
	rigs.sync(game,.9)
	check(not is_equal_approx(rotor,blower.wheel.rotation.y) and is_equal_approx(wheel,truck.front.rotation.z),
		"Impeller keeps turning while truck is blocked")
	check(is_equal_approx(truck.bed.rotation.z,idle) and truck.gate.rotation.z==0,
		"Stopped tipper lowers its load and closes the gate")
	rigs.sync(Game.new(),0)
	check(not rigs.instances.has(0),"Returning to Deadwater removes the fan")

func _redline():
	var g:=Game.new()
	g.scrap=2000
	for branch in [0,1]:
		g._place(Vector2(3*branch,0),"repeater")
		var id:int=g.towers.back().id
		rigs.sync(g,0.)
		check(not rigs.instances[-id].drum,"Single shot starts without a drum")
		for level in [2,3]:
			check(g.upgrade(id,branch),"Fit branch for preview")
			rigs.sync(g,level)
			var unit:Rigs.Rig=rigs.instances[-id]
			if branch==1:
				check(not unit.drum,"Split shift retains independent watches")
				continue
			var pivot:=unit.drum.position
			rigs.animate({"kind":"shot","target_id":401,"tower_id":id},level+.01)
			rigs.sync(g,level+.05)
			var at:=unit.drum.rotation.x
			check(at>.1 and unit.drum.position==pivot,"Rotary winds up on its own axle")
			rigs.sync(g,level+.05)
			check(at==unit.drum.rotation.x,"Pause freezes winding")
			rigs.sync(g,level+.23)
			var spin:=unit.drum.rotation.x
			rigs.sync(g,level+.6)
			check(not is_equal_approx(at,spin) and spin==unit.drum.rotation.x,"Coast to rest after firing")

func run():
	root.add_child(rigs)
	_models()
	_animation()
	_buggies()
	_kiln()
	_redline()
	rigs.queue_free()
	await process_frame
	print("Tower models: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)
