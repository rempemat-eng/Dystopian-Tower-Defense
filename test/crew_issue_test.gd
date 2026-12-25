extends SceneTree
## Read the actual issued plinths, independent of Blender. The placement
## and atlas tests check clearances. Here we check the details that distinguish
## the nearest three silhouettes and the previously unsupported offcuts.
const Depot:=preload("res://src/depots.gd")
const Paint:=preload("res://src/traffic_paint.gd")
var checks:=0
var failures:=0

func check(ok:bool,why:String):
	checks+=1
	if not ok:
		push_error(why)
		failures+=1

# Check the fixed collar and its matching rotating bearing, in the
# author's metre coordinates. The marksman has an open field of fire.
func inspect_sight(k:int,parts:Dictionary,full:bool):
	var stamp:="sight/%d/%s"%[k,"High" if full else "Low"]
	var deck:float=1.899 if k==2 else (.389 if k==4 else .747)
	var pivot:=Vector3(0.,deck+.942,.211)
	check((parts.Head.at/parts.Head.size).distance_to(pivot)<.003,stamp+" displaced swivel axis")
	var shoes:={}
	for part in ["Plinth","Head"]:
		var mesh:ArrayMesh=parts[part].full if full else parts[part].small
		var data:=mesh.surface_get_arrays(0)
		var vs:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
		var tags:PackedVector2Array=data[Mesh.ARRAY_TEX_UV2]
		var steel:=0
		for i in vs.size():
			var p:=vs[i]/float(parts[part].size)
			var grain:=int(tags[i].x)
			if part=="Plinth":
				if grain==5 and absf(absf(p.z)-1.002)<.22 and absf(absf(p.x)-1.305)<.22 and p.y<.24:
					shoes[Vector2(signf(p.x),signf(p.z))]=true
				var radius:=Vector2(p.x,p.z-pivot.z).length()
				if grain==2 and absf(radius-.207)<.006 and absf(p.y-deck-.194)<.08:steel+=1
			elif grain==2 and absf(Vector2(p.x,p.z).length()-.234)<.006 and absf(p.y+.543)<.062:
				steel+=1
		check(steel>=3,stamp+" missing steel swivel on "+part)
	check(shoes.size()==4,stamp+" missing concrete corner shoe")

func inspect(type:String,k:int,plinth:Dictionary,full:bool):
	var mesh:ArrayMesh=plinth.full if full else plinth.small
	var data:=mesh.surface_get_arrays(0)
	var vs:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
	var tags:PackedVector2Array=data[Mesh.ARRAY_TEX_UV2]
	var paint:PackedColorArray=data[Mesh.ARRAY_COLOR]
	var sample:=Paint._linear(Paint.PAINT[type][0])
	var stock:=0
	var teeth:={}
	var folded:={}
	var outlet:=false
	var stamp:="%s/%d/%s"%[type,k,"High" if full else "Low"]
	for i in vs.size():
		var p:=Vector3(vs[i].x,-vs[i].z,vs[i].y)/float(plinth.size)
		var grain:=int(tags[i].x)
		var c:=paint[i]
		match type:
			"repeater":
				if grain==6 and p.z<.67 and p.x>.67:stock+=1
			"pitch":
				# The drum itself must receive the shader's livery mark.
				# A refit can also carry unrelated painted trim.
				if grain==3 and p.x<-.58 and p.z>1.36 and c.r>.29 and c.g>.138 and c.g<.35 and c.b<.08:
					var delta:=(Vector3(c.r,c.g,c.b)-sample).abs()
					if delta[delta.max_axis_index()]<.005:stock+=1
			"mortar":
				if k==4:
					if grain==1 and p.x<-.61 and absf(p.z-.795)<.052:stock+=1
				elif grain==4 and p.y< -1.55 and p.z<.431:stock+=1
			"rack":
				if grain==4 and absf(p.z-.85)<.06 and absf(absf(p.x)-.513)<.053:stock+=1
			"flak":
				if k==1:
					if grain==1 and p.y< -1. and p.z<.081:stock+=1
				elif k==4:
					if grain==4 and p.x>1.15 and p.z>.86 and p.z<1.49:stock+=1
				else:return
			"comb":
				if grain==1 and p.y>.05 and p.x<.16 and p.z<.016:stock+=1
				# Count separated points higher than the reel. The ferrule at
				# the other end must enclose the splice used by the live lead.
				var v:=vs[i]/float(plinth.size)
				if v.distance_to(Depot.MOUTH)<.1 and v.x>Depot.MOUTH.x:outlet=true
				if absf(v.z-Depot.MOUTH.z)<.09 and v.y>1.29:
					var tooth:=roundi((v.x+.123)/.402)
					if tooth>=0 and tooth<5 and absf(v.x+.123-.402*tooth)<.08:
						teeth[tooth]=true
				if k==0 and v.z<-.70 and v.y>.31:
					for x:float in [.344,.746]:
						if absf(v.x-x)<.04:folded[x]=true
			"winch":
				if grain==4 and p.x<-.922 and p.y<-.5 and absf(p.z-.461)<.089:stock+=1
			"standpipe":
				if grain==2 and p.x<-.41 and p.y<-.87 and p.z<.016:stock+=1
			"watch":
				# Four concrete corner shoes carry the open mast. The shed in the middle is gone.
				if grain==5 and absf(absf(p.y)-.716)<.215 and absf(absf(p.x)-.847)<.215 and p.z<.018:stock+=1
	if type=="comb":
		check(teeth.size()==5,stamp+" five deployed teeth above the drum")
		check(outlet,stamp+" return line ends inside the cable ferrule")
		if k==0:check(folded.size()==2,stamp+" both return links folded back across the skid")
	check(stock>=3,stamp+" missing crew hardware ("+str(stock)+" samples)")

func check_landing():
	# Neither refit needs an overhead carrier now. Keep the pawl on
	# its low bearing at every stage, including the two intermediate rigs.
	var hands=preload("res://src/shift_hands.gd")
	for k in 5:
		var post:=Node3D.new()
		hands.attend(post,"comb",[1,2,3,2,3][k],[-1,0,0,1,1][k])
		var watch=post.get_node("Watch")
		var landing:MeshInstance3D=watch.platform.get_child(-1)
		check(landing.mesh.get_aabb().end.y<.4 and watch.trigger.position.y<.4,
			"comb/%d roof fittings above the pawl"%k)
		post.free()

func _initialize():
	check_landing()
	var stock=Depot.new()
	for type in ["repeater","pitch","sight","mortar","rack","flak","comb","winch","standpipe","watch"]:
		for k in 5:
			var parts:Dictionary=stock.catalog[type+str(k)]
			for detail in [true,false]:
				if type=="sight":inspect_sight(k,parts,detail)
				else:inspect(type,k,parts.Plinth,detail)
	print("Issue stock: ",checks," checks, ",failures," failed")
	quit(int(failures>0))
