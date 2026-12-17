extends SceneTree
const Canal=preload("res://src/regional/canal/scenery.gd")
const Dock=preload("res://src/regional/dock/scenery.gd")
const Van=preload("res://src/line_vehicle.gd")
const Issue=preload("res://src/regional/regions/issue.gd")
const Relief=preload("res://src/regional/relief/works.gd")
const Bed=preload("res://src/trial_fleet.gd").Bed
const Lock=preload("res://src/regional/return/lock_model.gd")
const Mill=preload("res://src/regional/mill/stock.gd")
const Thaw=preload("res://src/regional/thaw/stock.gd")
const Kit=preload("res://src/regional/return/mill_kit.gd")
var failed:=0
var checks:=0
func verify(ok:bool,what:String):
	checks+=1
	if not ok:
		push_error(what)
		failed+=1

var baked:={}
func socket(bed:Bed,key:String):
	# Test a fresh first impact each time. Even donor meshes that two
	# controllers share must be ready when either one is used first.
	var mesh:=bed.paint.mesh
	var mounted=Bed.seams.get(mesh)
	Bed.seams.erase(mesh)
	bed.finish(2,0.,.4)
	bed.loose_plate(4.)
	var v:=bed.skirt.position
	Bed.seams.erase(mesh)
	if "emit-hinges" in OS.get_cmdline_user_args() and not baked.has(key):
		print('		"%s":Vector3(%.9f,%.9f,%.9f),'%[key,v.x,v.y,v.z])
	baked[key]=true
	verify(mounted!=null,key+" must not scan geometry on impact")
	verify(mounted==v,key+" baked damage socket "+str(v))

func hinges():
	# Enumerate the issued stock rather than iterating the table under
	# test. A missing socket should fail even for a new truck or trailer.
	Lock.prepare()
	var shadow:=Canal.Rigs._shadow_mesh()
	var relief:=Relief.new()
	for key in Canal.SPANS:
		var rig:=Canal.Assembly.new(key,shadow)
		socket(rig.bed,key)
		rig.free()
	var cab:=Lock.model("pinch")
	socket(cab.get_node("Bed"),"pinch")
	cab.free()
	for key in Relief.ROAD:
		var body:=relief.model(key)
		socket(body.get_node("Bed"),key)
		body.free()
	for key in Dock.LENGTH:
		var rig:=Dock.Actor.new(key,shadow)
		socket(rig.bed,key)
		rig.free()
	for key in Van.SHARED.keys()+Van.LOCALS+Van.FINALS:
		var van:=Van.new(key)
		socket(van.bed,key)
		van.free()
	for region in ["snow","coast"]:
		for key in Issue.CODES.values():
			var van:=Van.new(key)
			verify(Issue.fit(van,region),region+" fitted "+key)
			socket(van.bed,region+key if key=="hauler" else key)
			van.free()
	for job in load(Van.Stock.BOOK).get_meta("fleet"):
		var drive:=Van.Stock.make(job)
		var alias=Van.SHARED.find_key(job)
		for i in drive.beds.size():
			var key:String=job if alias==null else alias
			if drive.beds.size()>1:key+=str(i)
			socket(drive.beds[i],key)
		drive.free()
	for k in 3:
		var drop:=Van.Stock.make("train",k)
		socket(drop.beds[0],"train"+str(k))
		drop.free()
	verify(baked.size()==Bed.HINGE.size(),"No missing or stale impact sockets")
	shadow.free()

func patterns():
	Thaw.prepare_fleet()
	verify(Thaw.patterns.size()==3,"Both frost liveries and boiler pre-cut")
	for k in 3:
		var first:=Thaw.vehicle(k==2,k)
		var other:=Thaw.vehicle(k==2,k+2)
		var fresh:=Thaw._fabricate(k==2,k)
		verify(first.get_node("Bed/Truck").mesh==other.get_node("Bed/Truck").mesh,"Reuse chassis mesh")
		var donor:=fresh.get_node("Bed/Truck") as MeshInstance3D
		verify(first.get_node("Bed/Truck").mesh.surface_get_arrays(0)==donor.mesh.surface_get_arrays(0),"Keep donor vertices, colour and normals")
		verify(first.get_node("Contact").cast_shadow==fresh.get_node("Contact").cast_shadow,"Contact shadow unchanged")
		if k<2:
			verify(first.get_node("Bed/Hose").has_meta("drum"),"Reel motion retained")
			first.get_node("Bed/Hose").rotation.z=1.
			verify(other.get_node("Bed/Hose").rotation.z==0.,"Independent hose positions")
			var belts:=first.get_children().filter(func(c):return c is Thaw.Crawler)
			var next:=other.get_children().filter(func(c):return c is Thaw.Crawler)
			verify(belts[0].multimesh!=next[0].multimesh and belts[0].multimesh.mesh==next[0].multimesh.mesh,"Independent tread transforms with shared links")
		else:verify(first.has_node("Bed/Damper"),"Boiler regulator retained")
		first.free()
		other.free()
		fresh.free()

func _initialize():
	hinges()
	patterns()
	for key in ["dray","press","carrier"]:
		var rig:Node3D=Kit.model(key,1,-1) if key=="carrier" else Mill.convoy(key,0)
		var pairs:=0
		var singles:=0
		for child in rig.get_children():
			if not child.has_meta("wheel"):continue
			if absf(child.position.z)<.001:singles+=1
			else:pairs+=1
		verify([singles,pairs]=={"dray":[1,2],"press":[1,4],"carrier":[0,6]}[key],key+" contact layout")
		if key=="press":verify(rig.has_node("Compactor"),"Rolling compactor")
		rig.free()
	var rig:=Thaw.vehicle(false,2)
	var count:=0
	for belt in rig.get_children():
		if not belt is Thaw.Crawler:continue
		count+=1
		var m:MultiMesh=belt.multimesh
		verify(m.instance_count==26,"Complete tread")
		var start:=Thaw.Crawler.link(0,0.)
		var contact:=Thaw.Crawler.link(13,0.)
		belt.roll(.1)
		verify(absf(Thaw.Crawler.link(13,.1).origin.x-contact.origin.x+.1)<.001,"No slip at contact")
		belt.roll(Thaw.Crawler.LOOP)
		verify(Thaw.Crawler.link(0,Thaw.Crawler.LOOP).is_equal_approx(start),"No snap across return")
	verify(count==2,"A crawler on each side")
	rig.free()
	print("Haul Board profiles: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
