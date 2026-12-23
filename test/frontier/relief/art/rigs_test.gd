extends SceneTree
const Dock=preload("res://src/regional/dock/definition.gd")
const W=preload("res://src/regional/relief/works.gd")
var works:=W.new()
var checks:=0
var failed:=0

func check(ok:bool,note:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(note)

func _initialize():call_deferred("run")

# Sweep the actual rotating faces at the closest service points. The
# bearings are allowed to meet their spindle inside its measured radius.
func sweep(bed,part,tag:String):
	var fixed:=TriangleMesh.new()
	fixed.create_from_faces(bed.paint.mesh.get_faces())
	var hub:Vector3=part.pivot
	var span:float={"wheel":.773,"drum":1.16,"scale":.24,"cover":1.148,"auger":2.26}[part.kind]
	for sample in 3:
		var theta:=span*sample*.5
		var axis:=Vector3.BACK
		if part.kind=="cover":
			axis=Vector3.RIGHT
			theta*=part.radius
		if part.kind=="drum":axis=Vector3.UP
		part.swing(Basis(axis,theta))
		var data:PackedVector3Array=part.transform*part.mesh.get_faces()
		var clash:=Vector3.INF
		for i in range(0,data.size(),3):
			for j in 3:
				var a:=data[i+j]
				var b:=data[i+(j+1)%3]
				if a==b:continue
				var hit=fixed.intersect_segment(a,b)
				if not hit:continue
				var point:Vector3=hit.position
				var d:=(point-hub).cross(axis).length()
				if part.kind=="wheel" and tag=="sled" and absf(point.z)<.261:continue
				if d<={"wheel":.079,"drum":.116,"scale":.075,"cover":.073,"auger":.088}[part.kind]:continue
				clash=point
				break
			if clash!=Vector3.INF:break
		check(clash==Vector3.INF,"%s %s on fixed body at %s"%[tag,part.kind,clash])
	part.swing(Basis.IDENTITY)

func catalogue():
	var unique:={}
	for job in W.POSTS+W.ROAD.keys():
		for level in [1] if job in W.ROAD else [1,2,3]:
			for branch in [-1] if level==1 else [0,1]:
				var model:=works.model(job,level,branch)
				var bed:=model.get_node("Bed") as W.Fleet.Bed
				var limits:AABB=bed.transform*bed.limits
				var label:=String(model.name)
				check(limits.position.y>-.001 and limits.position.y<.001,label+" ground contact")
				if job in W.ROAD:
					# Ice runner was enlarged at Play. Verify the scaled hull
					# and the road separation used for live queues.
					var expected:float=W.ROAD[job]*(1.13 if job=="sled" else 1.)
					var allowed:=Dock.Game._span({"type":job,"length":W.ROAD[job]})
					check(is_equal_approx(limits.size.x,expected),label+" fitted length")
					check(limits.size.x<=allowed+.001,label+" fits its traffic envelope")
					check(limits.size.z<.94,label+" lane gauge")
				else:
					check(limits.size.z<1.35 and limits.size.x<1.58,label+" footprint")
				if level==1 or (level==3 and branch==0):
					var seen:={}
					for part in bed.joints:
						if part.kind not in ["scale","drum","cover","wheel","auger"] or seen.has(part.kind):continue
						sweep(bed,part,label)
						seen[part.kind]=true
				var assembly:=0
				for part:MeshInstance3D in bed.get_children():
					var arrays:=part.mesh.surface_get_arrays(0)
					var n:int=arrays[Mesh.ARRAY_VERTEX].size()
					assembly+=n
					check(n==arrays[Mesh.ARRAY_TEX_UV2].size() and n==arrays[Mesh.ARRAY_COLOR].size(),label+" enamel and cavity attributes")
				check(assembly>15000,label+" detail")
				check(not unique.has(bed.paint.mesh),label+" distinct hardware")
				unique[bed.paint.mesh]=true
				if level==3 and branch==0:check(bed.joints.size()>=2,label+" second station")
				model.free()
	check(unique.size()==18,"all jobs and fittings")

func moving():
	var host:=Node3D.new()
	root.add_child(host)
	# A real site supplies the district finish and all three road
	# fields used to aim a mooring eye, even on a two-road map.
	var g:={"towers":[],"enemies":[],"map":Dock.make().map}
	for i in 3:
		g.towers.append({"id":i+1,"type":W.POSTS[i],"level":1,"branch":-1,"x":0.,"z":.3*i,"rate":1.,"cooldown":0.})
		g.enemies.append({"id":i+1,"type":W.ROAD.keys()[i],"x":i*1.2,"z":.3*i,"angle":.19,"height":.33 if i==2 else 0.,"hp":45,"max_hp":75,"distance":0.})
	works.sync(host,g,0.,2)
	check(works.fixtures.size()==6,"all fixtures")
	var heights:={}
	for id in [1,2,3]:
		var bed=works.fixtures[-id].get_node("Bed")
		heights[id]=bed.joints[0].transform
		g.towers[id-1].cooldown=.917
	g.enemies[0].unfolded=true
	g.enemies[1].distance=.38
	g.enemies[2].shielded=true
	works.sync(host,g,.1,1)
	works.sync(host,g,.5,1)
	for id in [1,2,3]:
		var bed=works.fixtures[-id].get_node("Bed")
		check(bed.joints[0].transform!=heights[id],"stroke %d"%id)
	check(is_equal_approx(works.fixtures[3].position.y,.371),"van rides the ferry")
	var open:={}
	for id in [1,2,3]:
		var bed=works.fixtures[id].get_node("Bed")
		for j in bed.joints:
			if j.kind in ["pouch","cover","grip"]:open[j]=j.transform
	check(open.size()==5,"all visible counter joints")
	g.enemies[0].purged=true
	g.enemies[0].unfolded=false
	g.enemies[1].gritted=true
	g.enemies[2].moored=true
	g.enemies[2].shielded=false
	works.sync(host,g,.6,0)
	works.sync(host,g,1.1,0)
	for j in open:
		check(j.transform!=open[j],"changed "+j.kind)
		var limits:AABB=j.get_parent().transform*j.transform*j.mesh.get_aabb()
		check(limits.position.y>-.04,"ground clearance "+j.kind)
	for id in [1,2,3]:
		g.towers[id-1].level=3
		g.towers[id-1].branch=0
	works.sync(host,g,1.2,1)
	check(host.get_child_count()==6,"upgrade did not duplicate structures")
	for id in [1,2,3]:
		check(works.fixtures[-id].get_node("Bed").joints.size()==2,"second tool %d"%id)
	g.enemies.clear()
	g.towers.clear()
	works.sync(host,g,1.3,1)
	check(not works.fixtures and not host.get_child_count(),"finished shifts detach all fittings")
	works.reset()
	host.free()

func ice_spray():
	var host:=Node3D.new()
	root.add_child(host)
	var order=preload("res://test/frontier/relief/order.gd").new("thaw",1,0)
	var g=order.g
	g.start_wave()
	var sled:Dictionary=g._make_enemy(g.convoy.n,104)
	g.towers.clear()
	for q in 3:
		works.sync(host,g,.071*(q+1),q)
		var spray=works.fixtures[sled.id].get_node("SnowKick")
		var m:MultiMesh=spray.multimesh
		check(spray.visible and m.visible_instance_count==(14 if q==0 else 28),"Snow scales with preset")
		var inside:=true
		var dry:=true
		for i in m.visible_instance_count:
			var at:=W.Powder.kick(.071*(q+1),sled.id,i).origin
			inside=inside and absf(at.x)<.56 and absf(at.z)<.53 and at.y>0.
			dry=dry and absf(at.z)>=.161
		check(inside and dry,"Depth-tested snow clears the skis and the next bumper")
		sled.jammed=true
		works.sync(host,g,.322,q)
		check(not spray.visible,"No snow in a queue")
		sled.jammed=false
	works.sync(host,g,.54,1)
	sled.gritted=true
	works.sync(host,g,.64,1)
	check(not works.fixtures[sled.id].get_node("SnowKick").visible,"Grit permanently drops powder")
	works.reset()
	host.free()

func run():
	catalogue()
	moving()
	ice_spray()
	print("Relief fittings: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)
