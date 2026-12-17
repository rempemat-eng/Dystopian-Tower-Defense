extends SceneTree
## Every assembled vehicle body is swept along the frozen hairpins,
## including the sledge, cutter teeth, service treads and folded fences.
const Stop=preload("res://src/regional/gallery/register.gd")
const Site=preload("res://src/regional/gallery/scenery.gd")
const Clearing=preload("res://src/regional/return/fleet/clearing.gd")
const Cornice=preload("res://src/regional/return/fleet/cornice.gd")
var errors:={}
var poses:=0

func check(ok:bool,label:String):
	if ok or errors.has(label):return
	errors[label]=true
	push_error(label)

func hull(machine:Node3D)->Array:
	var top:=-INF
	var pts:=PackedVector2Array()
	for mesh:MeshInstance3D in machine.find_children("*","MeshInstance3D",true,false):
		if not mesh.visible or not mesh.mesh or mesh.name.begins_with("Spindrift"):continue
		if mesh.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:continue
		var pose:=mesh.transform
		var parent:=mesh.get_parent()
		while parent!=machine:
			pose=parent.transform*pose
			parent=parent.get_parent()
		for v:Vector3 in pose*mesh.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			pts.append(Vector2(v.x,v.z))
			top=maxf(top,v.y)
	check(not pts.is_empty(),"Body scan missing "+machine.name)
	return [Geometry2D.convex_hull(pts),top]

func inspect(g,key:String,machine:Node3D):
	var e:Dictionary=g._make_enemy(g.convoy[key],200)
	var road:Array=g.map.road
	var dist:Array=g.map.distances
	var widest:=0.
	var closest:=INF
	var leg:=INF
	var shoulder:=INF
	var miles:=0.
	var x:=0.
	var survey:=hull(machine)
	var deck:float=Site.SILL-.112-survey[1]-.042
	var cover:float=INF
	var obstruction:=0
	var steps:=ceili(g.map.distances.back()/.072)
	for i in steps+1:
		e.distance=dist.back()*i/steps
		e.segment=clampi(dist.bsearch(e.distance)-1,0,dist.size()-2)
		g._position(e)
		poses+=1
		var center:Vector2=g.map.anchor(e)
		var head:=Vector2.from_angle(e.angle)
		var p:=Vector2.ZERO
		for local:Vector2 in survey[0]:
			p=center+head*local.x-head.orthogonal()*local.y
			var nearest:=INF
			var running:=0.
			# Free at the entry cut and at the loading apron.
			if p.x<Stop.ROAD[0].x or (p.x>Stop.ROAD.back().x and p.y>6.):continue
			for j in range(maxi(1,e.segment-24),mini(road.size(),e.segment+25)):
				var toe:=Geometry2D.get_closest_point_to_segment(p,road[j-1],road[j])
				var sep:=p.distance_squared_to(toe)
				if sep<nearest:
					nearest=sep
					var side:float=(p-toe).dot((road[j]-road[j-1]).orthogonal())
					running=1.29+Site.extra_width(toe,side)
			shoulder=minf(shoulder,running-sqrt(nearest))
			if nearest>widest:
				widest=nearest
				miles=e.distance
				x=p.x
			if absf(p.x+2.)<8.58:
				var across:=absf((p.y+.47+.165*p.x)*.98666)
				cover=minf(cover,1.373-across if absf(p.y+.47+.165*p.x)<2.9 else INF)
			for j in range(1,Stop.SHOPS.size()):
				var house:Array=Stop.SHOPS[j]
				if absf(p.x-house[1].x)>house[2].x+1.:continue
				var gap:Vector2=((p-house[1]).rotated(house[3]).abs()-house[2]).max(Vector2.ZERO)
				if gap.length_squared()<closest:
					closest=gap.length_squared()
					obstruction=j
			for p0:Vector2 in Stop.SITES:
				if absf(p.x-p0.x)>2.3:continue
				var d:=p.distance_squared_to(p0)
				leg=minf(leg,d)
	print("Gallery %s maximum %.3f at %.2f x %.2f, bay side %.3f, beam %.3f, plant %d %.3f, nearest post centre %.3f, hardstanding beyond body %.3f"%[e.name,sqrt(widest),miles,x,cover,deck,obstruction,sqrt(closest),sqrt(leg),shoulder])
	check(deck>.043 and cover>.047,"Inside gallery "+e.name)
	check(closest>.001,"Struck fixed plant "+e.name)
	check(leg>.91,"Post envelope crossed "+e.name)
	check(shoulder>0.,"Outside cleared verge "+e.name)

func shoulders(g,site):
	var nearest:=INF
	var mount:=INF
	for name_ in ["Upper","Lower"]:
		var peak:MeshInstance3D=site.banks[name_]
		check(not peak.visible,"Bank up before arrival")
		g.rules.closure=name_
		g.rules.bank_time=5.
		site.sync_local(g,1.)
		check(peak.visible and peak.scale.y>.999,"Missing fast bank")
		for p:Vector3 in peak.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			if p.y<.064:continue
			var pt:=Vector2(p.x,p.z)
			nearest=minf(nearest,g.map.distance_to_road(pt))
			for site_at:Vector2 in Stop.SITES:mount=minf(mount,pt.distance_to(site_at))
		g.rules.bank_time=.014
		site.sync_local(g,2.)
		check(not peak.visible or peak.scale.y<.02,"Dispersing")
		g.rules.finish_wave(g)
	check(nearest>1.298,"Plough bank clips a passing bike")
	check(mount>.96,"Plough bank covers work area")
	print("Nearest bank to route %.3f, post centre %.3f"%[nearest,mount])

func _initialize():
	var g:=Stop.make()
	var site:=Site.new(g.map)
	shoulders(g,site)
	var train:=Clearing.new()
	var sled:=Cornice.new()
	inspect(g,"q",train)
	inspect(g,"w",sled)
	inspect(g,"B",site.fleet.boiler[0])
	inspect(g,"v",site.fleet.flush[0])
	g.rules.step(g)
	site.sync_local(g,0.)
	for key in site.fleet.keys():
		check(site.fleet[key][0].visible,"Unseated "+key)
		for i in range(1,site.fleet[key].size()):check(not site.fleet[key][i].visible,"Double exposure "+key)
	g.enemies.clear()
	site.sync_local(g,.037)
	check(site.duty.is_empty(),"Retained idle lorry")
	train.free()
	sled.free()
	site.free()
	print("Snow gallery ",poses," poses, ",errors.size()," errors.")
	quit(int(not errors.is_empty()))
