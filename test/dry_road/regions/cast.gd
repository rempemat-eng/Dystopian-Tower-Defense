extends SceneTree
## Study only. No profile or vehicle catalogue is touched.
const LENGTHS={"runner":1.2,"bowser":2.05,"picker":1.47}
const ROLES={"runner":"courier","bowser":"freight","picker":"salvage"}

func _initialize():
	var args:=OS.get_cmdline_user_args()
	if args.size()<2:
		push_error("Supply output directory and one or more of runner, bowser, picker")
		quit(1)
		return
	for job in args.slice(1):
		if not ROLES.has(job):
			quit(1)
			return
		for season in ["coast","snow"]:
			var kit=load("res://test/dry_road/regions/"+ROLES[job]+".gd").new()
			kit.winter=season=="snow"
			kit.build()
			var n:int=kit.p.verts.size()
			var aabb:=AABB(kit.p.verts[0],Vector3.ZERO)
			var sound:bool=n>3000 and n%3==0 and n==kit.p.colors.size() and n==kit.p.normals.size()
			for i in n:
				var v:Vector3=kit.p.verts[i]
				sound=sound and v.is_finite() and is_equal_approx(kit.p.normals[i].length(),1.)
				aabb=aabb.expand(v)
			var volume:Vector3=aabb.size*(LENGTHS[job]/aabb.size.x)
			print(job," ",season," triangles ",n/3," contact ",aabb.position.y," bounds ",volume)
			if not sound or absf(aabb.position.y)>.007 or volume.z>.83 or volume.y>1.507:
				push_error("Unsound or oversize stock "+job+" "+season)
				quit(1)
				return
			var f:=FileAccess.open(args[0].path_join(job+"-"+season+".raw"),FileAccess.WRITE)
			for a in [kit.p.verts,kit.p.normals,kit.p.colors]:
				f.store_buffer(a.to_byte_array())
			f.close()
	quit()
