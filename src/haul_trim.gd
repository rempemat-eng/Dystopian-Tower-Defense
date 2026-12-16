extends RefCounted
## Board salvage marks. Built in road metres, then attached in the donor
## frame so the kit follows pitch, banking, recoil and detachable loads.
const Tailor=preload("res://src/tailor.gd")
const B=preload("res://src/quarry_mesh.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const BLACK=Color("201f21")
const IRON=Color("3c3734")
const LIP=Color("948775")
const OX=Color("753724")
const WHITE=Color("e1d0a7")
const EDGE=Color("564a40")
const ASH=preload("res://src/stack_heat.gdshader")
static var tools:={}
var b:=B.new()
var vents:=PackedVector3Array()
var lookout:=B.new()
var bearing:=Vector3.ZERO

static func fit(body:Node3D,job:String,seat:=Transform3D.IDENTITY):
	if not tools.has(job):
		var shop=new()
		shop._work(job)
		if shop.b.verts.is_empty():return
		var master:=shop.b.finish("BoardIron") as MeshInstance3D
		var template:=[master.mesh,master.material_override,null,null]
		if not shop.lookout.verts.is_empty():
			var hand:MeshInstance3D=shop.lookout.finish("WatchPlatform")
			template.append_array([hand.mesh,hand.material_override,shop.bearing])
			hand.free()
		if shop.vents.size()>0:
			var ribbon:=B.new()
			for p in shop.vents:
				var lip:Vector3=p-X*.012+Y*.008
				var tip:Vector3=p-X*.179+Y*.293
				# The edge-on strip vanished at head-on crossings. A second
				# intersecting wisp always presents an oblique face.
				for axis in [X,Z]:
					ribbon.quad(lip-axis*.058,lip+axis*.058,tip+axis*.112,tip-axis*.112,Color.WHITE)
			var draft:=ribbon.mesh()
			var heat:=ShaderMaterial.new()
			heat.shader=ASH
			heat.set_shader_parameter("hot",job in ["breaker","buggy","pinch","bike","collector","press","boiler"])
			template[2]=draft.mesh
			template[3]=heat
			draft.free()
		tools[job]=template
		master.free()
	var parts:Array=tools[job]
	var iron:=MeshInstance3D.new()
	iron.name="BoardIron"
	iron.mesh=parts[0]
	iron.material_override=parts[1]
	iron.transform=seat.affine_inverse()
	body.add_child(iron)
	if parts.size()>4:
		var watch:=MeshInstance3D.new()
		watch.name="WatchPlatform"
		watch.mesh=parts[4]
		watch.material_override=parts[5]
		watch.set_meta("hinge",parts[6])
		iron.add_child(watch)
	if parts[2]:
		var draft:=MeshInstance3D.new()
		draft.name="StackHeat"
		draft.mesh=parts[2]
		draft.material_override=parts[3].duplicate()
		draft.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		iron.add_child(draft)

# Carry the cupola, hands and lamp through one bearing. The engine
# pulse is a change in speed, never a flash tied to map coordinates.
static func ride(root:Node3D,e:Dictionary,now:float,stop:=""):
	if stop!="" and not root.has_meta("finish_district"):
		preload("res://src/district_finish.gd").dress(root,e.type,stop)
	if not root.has_meta("road_motion"):
		root.set_meta("road_motion",root.find_children("StackHeat","MeshInstance3D",true,false)+root.find_children("WatchPlatform","MeshInstance3D",true,false))
	var pieces:Array=root.get_meta("road_motion")
	if pieces.is_empty():return
	var dt:=now-float(root.get_meta("prior_time",now))
	if dt<=0. and root.has_meta("prior_time"):return
	var speed:=float(e.get("velocity",e.get("speed",0.)))
	if dt>0.:speed=maxf(0.,(float(e.distance)-float(root.get_meta("chainage",e.distance)))/dt)
	var hit:=float(root.get_meta("impact",0.))*exp(-dt*9.)
	if e.hp<root.get_meta("condition",e.hp):hit=1.
	var accel:float=(speed-root.get_meta("road_speed",speed))/maxf(.001,dt)
	var surge:=maxf(smoothstep(.96,6.1,accel),float(root.get_meta("boost",0.))*exp(-dt*4.05))
	if speed<.05:surge=0.
	root.set_meta("boost",surge)
	root.set_meta("prior_time",now)
	root.set_meta("condition",e.hp)
	root.set_meta("impact",hit)
	root.set_meta("road_speed",speed)
	root.set_meta("chainage",e.distance)
	var phase:=now*1.63+float(e.id)*2.47
	for item in pieces:
		if item.has_meta("hinge"):
			var p:Vector3=item.get_meta("hinge")
			var r:=Basis(Y,(.05 if p.y<.3 else .26)*sin(phase)*cos(.413*phase))*Basis(Z,.009*sin(phase*3.71)+hit*.082)
			item.transform=Transform3D(r,p-r*p)
		else:
			item.material_override.set_shader_parameter("engine",Vector3(phase,surge,clampf(1.-float(e.hp)/maxf(1.,e.max_hp),0.,1.)))

static func seat(bed,unit:float,box:AABB,job:String):
	var foot:=box.get_center()
	foot.y=box.position.y
	var axes:=Basis(Y,PI).scaled(Vector3.ONE*unit)
	fit(bed.paint,job,Transform3D(axes,-(axes*foot)))

func _bits(p:Vector3,u:Vector3,v:Vector3,c:Color):
	b.quad(p,p+u,p+u+v,p+v,c)

func _tally(p:Vector3,d:float,side:float):
	for j in 3:
		var h:float=d*[1.,.86,.94][j]
		_bits(p+X*(j-.98)*d*.34+Z*side*.002,X*d*.157,Y*h+X*.031,WHITE if j!=1 else Color("c3b392"))

# A cut-down length of rail or a two-piece blade. Sweep the cheeks back
# inside the tyres. Bright edges are scraped steel, not hazard lights.
func _nose(x:float,width:float,y:float,depth:float,sweep:float,paint:Color,blade:=true):
	var p:=Vector3(x,y,0.)
	for s:float in [-1.,1.]:
		var end:=p+Vector3(-sweep,.005,s*width)
		var step:=end-p
		var lift:=Vector3(-depth*.32,depth,0.)
		var pad:=p+step*.6
		b.beam(pad-X*.22-Z*s*width*(.41 if width<.36 else 0.),pad+lift*.56,.046,.052,IRON)
		b.beam(p+Y*.01,end,.036,.035,LIP)
		_bits(p,step,lift,paint)
		b.beam(p+Y*.038+X*.002,end+Y*.038+X*.002,.012,.012,EDGE)
		b.beam(p+lift,end+lift,.037,.055,BLACK)
		var rib:=step*.048
		for j:int in [1,4,7]:
			var at:=p+step*j/8.+X*.006
			_bits(at,rib,lift,OX if blade else LIP)
			b.pipe(at+lift*.78,at+lift*.78+X*.008,.009,LIP,6)
		if blade:
			var corner:=end-X*(.043 if width<.36 else .13)-Z*s*.04
			_bits(end,corner-end,lift,IRON)
			b.beam(corner+lift,end+lift,.023,.025,EDGE)
			b.beam(end,end+lift,.022,.03,EDGE)

# Slit running board along the lower flank. Suspend it from the sill,
# never from the wheels or a moving recovery arm.
func _sill(x:float,y:float,a:float,w:float,h:float,c:Color):
	for s:float in [-1.,1.]:
		var p:=Vector3(x,y,w*s)
		for j in [-.34,.34]:
			b.beam(p+X*j*a-Z*w*s*.59+Y*h*.18,p+X*j*a,.024,.04,IRON)
		b.block(p,Vector3(a,h,.028),.011,c)
		b.beam(p-X*.49*a+Y*.4*h,p+X*.49*a+Y*.4*h,.014,.046,LIP)
		_tally(p+Z*s*.015-Y*h*.38,h*.65,s)
		for j in [-.43,.43]:
			b.pipe(p+X*a*j,p+X*a*j+Z*.022*s,.009,BLACK,6)

func _stack(x:float,z:float,y:float,dy:float,r:=.04):
	var p:=Vector3(x,y,z)
	var bend:=p+Y*dy*.86
	var tip:=bend+Vector3(-dy*.085,dy*.14,0.)
	b.pipe(p-Z*z*.65,p,r*1.31,OX,9)
	b.pipe(p,bend,r,IRON,10)
	b.pipe(p+Y*dy*.12,p+Y*dy*.57,1.22*r,EDGE,10)
	for off:float in [.16,.53,.77]:
		var lug:=p+Y*dy*off
		b.pipe(lug,lug+Y*.016,r*1.31,LIP if off<.75 else OX,9)
	b.pipe(bend-Y*.025,tip,r*1.13,BLACK,10)
	b.pipe(tip-Y*.014,tip,r*1.19,LIP,10)
	b.pipe(tip,tip+Y*.005,r*.97,BLACK,10)
	vents.append(tip)

# A work-specific shield or roof rail. Only the fighter pair keep bars.
func _canopy(key:String,x:float,y:float,w:float,h:float):
	var top:=Vector3(x,y,0)
	var edge:=top-X*.083
	match key:
		"tender","raft","bladder":
			for i in 3:
				var p:=top+Z*w*(i-1)*.61
				b.pipe(p-Z*.053,p+Z*.053,.034,WHITE if i==1 else OX,9)
			b.pipe(top-Z*w,top+Z*w,.019,LIP,10)
		"pinch","bike","sled":
			# Low wrapped deflector with a single white cut.
			b.beam(top-Z*w,top+Z*w,.024,.031,OX)
			b.beam(top-Z*w*.33,top+Z*w*.05,.028,.035,WHITE)
		"rake","jack","tractor","collector":
			var slope:=Vector3(.074,-h*.81,0.)
			for sign_:float in [-1.,1.]:
				var start:=top+Z*w*sign_
				var stop:=top+Z*w*sign_*.4+slope
				b.beam(start,stop,.035,.044,OX if sign_>0 else LIP)
				b.beam(start-X*.218,start,.039,.041,EDGE)
			b.beam(top-Z*w,top+Z*w,.044,.044,WHITE)
		"picker","scrapper","flatbed":
			var end:=edge-X*(w*.51)
			b.pipe(edge-Z*w,edge+Z*w,.021,OX)
			for side:float in [-1.,1.]:
				b.beam(end+Z*side*w-Y*.035,edge+Z*side*w,.041,.031,IRON)
			_fall(edge-Z*w*.87,edge+Z*w*.56,.089)
		_:
			var sail:=Color("a98055") if key in ["crawler","tipper"] else WHITE
			b.block(edge,Vector3(.206,.028,w*2.),.012,sail)
			for side:float in [-1.,1.]:
				var p:=top+Z*side*(w-.035)
				b.beam(p-X*.163,p-Y*h*.67,.021,.029,OX)
				b.pipe(p-X*.188+Y*.017,p+X*.008+Y*.017,.013,EDGE)

func _visor(x:float,y:float,w:float,height:float,mesh:bool):
	var top:=Vector3(x,y,-w)
	var skirt:=Vector3(.034,-height,0.)
	for s:float in [-1.,1.]:
		var cheek:=top+Z*w*(1.+s)
		b.beam(cheek,cheek+skirt,.025,.029,OX)
		b.beam(cheek-X*.2,cheek,.031,.032,IRON)
		b.beam(cheek+skirt-X*.2,cheek+skirt,.024,.03,IRON)
	var length:=minf(.166,w*.52)
	b.block(top+Z*w-X*.024,Vector3(length,.029,w*2+.041),.014,IRON)
	b.beam(top+X*(length*.5-.023),top+Z*w*2+X*(length*.5-.023),.011,.018,EDGE)
	for j in [-.79,-.52,.52,.79]:
		var rivet:Vector3=top+Z*w*(j+1.)
		b.pipe(rivet,rivet+Y*.021,.009,LIP,6)
	_bits(top,2*w*Z,skirt*.28,EDGE)
	_bits(top+skirt*.59,2*w*Z,skirt*.41,IRON)
	b.beam(top+skirt*.28,top+Z*2*w+skirt*.28,.012,.022,LIP)
	for j in range(1,10 if mesh else 2):
		var at:=top+Z*w*(j*.2 if mesh else 1.)
		b.beam(at,at+skirt,.014,.015,BLACK)
	if mesh:b.beam(top+skirt*.42,top+Z*2*w+skirt*.42,.009,.009,BLACK)

func _cage(x:float,y:float,z:float,span:float,rise:float):
	for side in [-1.,1.]:
		var back:=Vector3(x,y,side*z)
		var p:=back+Y*rise-X*.042
		var q:=p+X*span+Vector3(.0,-.028,0)
		b.pipe(back,p,.021,IRON)
		b.pipe(p,q,.024,EDGE)
		b.pipe(q,back+X*(span+.078),.02,IRON)
		b.pipe(back+Y*.044,q,.011,OX)
		b.pipe(p,p-Z*side*z,.024,BLACK)
		b.pipe(q,q-Z*side*z,.021,IRON)
		b.pipe(p+X*.04,q-Z*side*z*2.,.012,EDGE)
		if side>0.:
			b.block((p+q)*.5+Y*.014,Vector3(span*.689,.018,.128),.006,OX)
			for j in [-1.,0.,1.]:
				var point:Vector3=(p+q)*.5+X*j*.047+Y*.026
				b.beam(point-Z*.046-X*.015,point+Z*.046+X*.015,.009,.017,WHITE)

func _intake(at:Vector3,d:float):
	b.block(at,Vector3(.28,.16,.28)*d,.033*d,EDGE)
	b.block(at+Y*.095*d,Vector3(.205,.048,.32)*d,.016*d,IRON)
	for i in [-1.,0.,1.]:
		var p:=at+Vector3(.05,.058,.085*i)*d
		b.pipe(p,p+X*.104*d,.046*d,LIP,10)
		b.pipe(p+X*.104*d,p+X*.11*d,.038*d,BLACK,10)
		b.pipe(p+X*.11*d,p+X*.113*d,.019*d,OX,8)

# Low open coaming, hinged lid and a pale sheepskin jacket. The larger
# wreck crews search the queue by lamp. The others carry binoculars.
# Same underlying cloth, faces and work gloves as on the Union deck.
# Bake into the existing moving batch so the garments follow the hinge.
static func _garment(batch,part,at:Vector3,scale_:float):
	for i in part.verts.size():
		batch.verts.append(at+part.verts[i]*scale_)
	batch.colors.append_array(part.colors)
	batch.normals.append_array(part.normals)

func _coat(at:Vector3,roof:bool,jacket:Color,scarf:Color,d:float):
	var shape:=B.new()
	Tailor.jacket(shape,jacket,scarf,1.05 if roof else .93)
	var face:=Vector3(.042,.264,.0)
	# An old bleached scarf sits between the respirator and the shoulder tabs.
	var wrap:=Color("b96439") if not roof else Color("b8b18a")
	shape.pipe(Y*.181,Y*.212+X*.017,.055,wrap,11,.049)
	shape.pipe(Y*.194+X*.006,Y*.2+X*.01,.056,Color("ded0a8"),11,.052)
	shape.beam(Y*.199-Z*.041,Y*.159-X*.115-Z*.041,.015,.038,wrap)
	Tailor.face(shape,face,X,Y,scarf,"hood" if roof else "wrap",1 if roof else 3,true)
	shape.beam(Vector3(.07,.072,-.058),Vector3(.066,.169,.047),.025,.029,EDGE)
	for i in 4:
		var p:=Vector3(.086,.087+i*.022,-.046+i*.024)
		shape.pipe(p-X*.008,p+X*.004,.005,WHITE,7)
	var carry:=Vector3(.167,.143,.056)
	preload("res://src/board_props.gd").model(shape,carry,roof)
	for side:float in [-1.,1.]:
		var pad:=Z*side*.09+Y*.18
		var brass:=Color("c6ad7a") if side>0 else EDGE
		var cap:=pad-Y*.027+Z*.018*side
		shape.pipe(cap-Y*.021,cap+Y*.027,.043,scarf,12,.053)
		shape.pipe(cap+Y*.024,cap+Y*.042,.052,OX,12,.031)
		shape.pipe(cap+Y*.013,cap+Y*.02,.054,brass,12,.052)
		shape.beam(pad-X*.048,pad+X*.048,.022,.059,EDGE)
		for k in [-1.,1.]:
			var rivet:Vector3=pad+X*k*.033
			shape.pipe(rivet,rivet+Y*.018,.005,LIP,6)
		var elbow:=Vector3(.051,.049,.143) if side>0 else Vector3(.152,.046,-.099)
		var grip:=carry+Vector3(-.008,-.042,.006) if side>0 else carry+Vector3(.126,-.032,-.009)
		shape.pipe(cap,elbow,.04,jacket,12,.031)
		shape.pipe(cap.lerp(elbow,.32),cap.lerp(elbow,.41),.041,wrap,12,.039)
		shape.pipe(elbow,elbow+Z*side*.036,.027,EDGE,10,.023)
		shape.pipe(elbow+Z*side*.035,elbow+Z*side*.042,.017,OX,10,.013)
		shape.pipe(pad.lerp(elbow,.69),elbow,.032,EDGE,10,.028)
		shape.pipe(elbow-Y*.003,grip,.032,jacket,11,.017)
		shape.pipe(elbow.lerp(grip,.16),elbow.lerp(grip,.36),.033,jacket.darkened(.16),12,.029)
		shape.pipe(elbow.lerp(grip,.82),elbow.lerp(grip,.91),.022,wrap,10,.02)
		shape.pipe(elbow.lerp(grip,.51),grip,.026,Color("754631"),10,.017)
		shape.pipe(elbow.lerp(grip,.62),elbow.lerp(grip,.7),.026,LIP,10)
		var glove:=B.new()
		Tailor.glove(glove,side)
		_garment(shape,glove,grip,1.12)
	_garment(lookout,shape,at,d)

func _watch(p:Vector3,d:float,search:=false):
	d*=.95
	var frame:=b
	b=lookout
	bearing=p
	b.pipe(p-Y*.099*d,p+Y*.019*d,.155*d,IRON,16)
	b.pipe(p+Y*.019*d,p+Y*.042*d,.165*d,LIP,16)
	b.pipe(p+Y*.042*d,p+Y*.045*d,.139*d,BLACK,16)
	var hinge:=p+Vector3(-.144,.036,0.)*d
	b.pipe(hinge-Z*.089*d,hinge+Z*.089*d,.015*d,OX)
	# The hatch folds nearly flat behind the shoulders.
	var lid:=hinge+Vector3(-.126,.043,0)*d
	var n:=Vector3(.326,.946,0.)*d
	b.pipe(lid-n*.016,lid+n*.012,.136*d,EDGE,16)
	b.pipe(lid+n*.011,lid+n*.02,.103*d,OX,16)
	for i in 10:
		var pin:=p+X.rotated(Y,i*TAU/10)*.152*d
		b.pipe(pin+Y*.04*d,pin+Y*.05*d,.006*d,WHITE,6)
	# The coat continues below the gunwale. Avoid a bare cylindrical
	# stalk between the lookout and the open hatch.
	Tailor.section(b,p,X*d,Y*d,[[.019,.061,.073,0.],[.066,.069,.089,.0],[.114,.061,.074,.001]],Color("8b633f"),12)
	b.pipe(p+Y*.076*d,p+Y*.094*d,.083*d,EDGE,12)
	for side:float in [-1.,1.]:
		b.block(p+Vector3(.026,.089,side*.073)*d,Vector3(.057,.061,.027)*d,.008*d,OX)
		b.block(p+Vector3(.026,.109,side*.076)*d,Vector3(.058,.015,.029)*d,.004*d,LIP)
	_coat(p+Y*.101*d,true,Color("e0bb72"),Color("633631"),d)
	# Small bolt-down inspection light on the far lip of the hatch.
	if search:
		var lamp:=p+Vector3(.199,.096,-.138)*d
		b.beam(p+Vector3(.092,.026,-.095)*d,lamp,.028*d,.045*d,OX)
		b.pipe(lamp-X*.052*d,lamp+X*.021*d,.037*d,IRON,14,.054*d)
		b.pipe(lamp+X*.018*d,lamp+X*.033*d,.058*d,Color("bb7739"),16)
		b.pipe(lamp+X*.032*d,lamp+X*.036*d,.047*d,WHITE,16)
	b=frame

# Recovered mine conveyor teeth, pipe bumpers and bolted corner returns.
# Ends fold back at the corners so the tyres can still occupy one lane.
func _rake(edge:Vector3,w:float,high:float,overhang:float,c:Color):
	for s:float in [-1.,1.]:
		var side:=Vector3(-overhang,0,w*s)
		var heel:=Vector3(-high*.49,high,0.)
		# Only the struck surfaces lose the mill scale. Break the polished
		# edge at the joint instead of outlining the whole vehicle.
		b.beam(edge,edge+side,.056,.053,LIP)
		var lip:=edge+X*.022+Y*.014
		var scrape:=Color("eedcba")
		b.beam(lip,lip+side*.53,.052,.044,scrape)
		b.beam(lip+side*.594,lip+side*.987,.046,.042,Color("c6c1ad"))
		b.beam(edge+heel+Y*.028,edge+heel+Y*.028+side*.97,.05,.03,Color("d5bc90"))
		b.beam(edge+heel,edge+heel+side,.052,.064,c)
		for k in 4:
			var at:=edge+side*((k+.33)/4.)
			var top:=at+heel+Y*(.03 if k==3 else -.006)
			b.beam(at-X*.044,top,.064,.067,IRON)
			b.beam(at+X*.012,top+X*.019,.048,.032,c)
			b.beam(at+heel*.66+X*.02,top+X*.022,.051,.037,WHITE if k==2 else LIP)
			b.pipe(at-X*.016,at+X*.039,.021,BLACK,6)
		if w<.36:
			b.beam(edge+side*.43+heel,edge+side*.21-X*.298,.057,.068,IRON)
		else:b.beam(edge+side+heel,edge+side-X*.295,.061,.074,IRON)

func _cheek(mid:Vector3,w:float,h:float,tint:Color,side:=1.):
	# An outer repair plate bent over the original sill. Rivets at old seams.
	var l:=mid-X*w*.495
	var r:=mid+X*w*.49+Y*h*.091
	var tl:=l+Vector3(-.056,h,.022*side)
	var tr:=r+Vector3(-.112,.756*h,.022*side)
	b.quad(l,r,tr,tl,tint)
	b.beam(l,r,.032,.041,IRON)
	b.beam(tl,tr,.026,.027,LIP)
	b.beam(tl,l,.025,.03,OX)
	for i in range(4):
		var p:=tl.lerp(tr,.089+i*.268)
		b.pipe(p,p+Z*side*.028,.014,LIP,6)
	for p in [l,r]:
		b.beam(p,p-Z*side*.169-Y*.064,.034,.034,IRON)
	_tally(mid+Z*.022*side+Y*h*.159,h*.45,side)

func _fall(p:Vector3,q:Vector3,drop:float):
	var a:=p
	for i in range(1,12):
		var ratio:=float(i)/11.
		var end:=p.lerp(q,ratio)-Y*(4.*ratio*(1.-ratio)*drop)
		b.pipe(a,end,.016 if i%2 else .022,LIP if i%2 else IRON,6)
		a=end

func _rim(at:Vector3,r:float,d:float):
	# A spare hangs from the side of the tray, strapped down at the hub.
	b.pipe(at-Z*d,at+Z*d,r,BLACK,20)
	b.pipe(at,at+Z*d*1.13,r*.63,EDGE,16)
	b.pipe(at+Z*d,at+Z*d*1.23,r*.343,OX,14)
	for i in 16:
		var v:=X.rotated(Z,i*TAU/16.)
		b.beam(at+v*r-Z*d,at+v*r+Z*d,.038,.045,IRON)
	b.beam(at-X*r+Z*d,at+X*r+Z*d,.031,.027,LIP)

# Crew braced on a folded step. The foot, hand and rail rotate as a
# single sprung assembly about the lower frame bolts.
func _outrider(at:Vector3,jacket:Color,scarf:Color):
	var stock:=b
	b=lookout
	bearing=at
	b.block(at,Vector3(.341,.046,.191),.016,EDGE)
	for s:float in [-1.,1.]:
		var foot:=at+X*s*.103+Z*s*.014
		b.beam(foot,foot-Z*.22,.034,.042,IRON)
		b.block(foot+Y*.052,Vector3(.105,.047,.061),.011,BLACK)
		b.block(foot+Y*.03,Vector3(.111,.013,.063),.005,IRON)
		b.pipe(foot+Y*.046,foot+Y*.077,.043,EDGE,11,.039)
		var knee:=foot+Vector3(.039,.166,s*.054)
		b.pipe(foot+Y*.054,knee,.036,IRON,10)
		b.pipe(foot+Y*.054,foot.lerp(knee,.73),.039,Color("614431"),10,.041)
		var hip:=at+Vector3(.004,.267,s*.047)
		b.pipe(knee,hip,.039,Color("897352") if s>0 else Color("695545"),12,.046)
		b.pipe(knee.lerp(hip,.19),knee.lerp(hip,.301),.043,BLACK,10)
		b.pipe(knee+X*.019,knee+X*.056,.037,OX,10,.025)
		b.pipe(knee+X*.053,knee+X*.061,.021,LIP,10,.019)
		b.pipe(foot.lerp(knee,.53),foot.lerp(knee,.61),.042,Color("bb9662"),10)
		b.pipe(knee.lerp(hip,.48),knee.lerp(hip,.58),.044,Color("9e7552"),10)
	# Rear bracing stays on the inboard edge, clear of both sleeves.
	var cleat:=at+Vector3(-.154,.306,-.094)
	b.pipe(at-X*.15-Z*.064,cleat,.017,OX)
	b.pipe(cleat,cleat-Z*.15,.014,IRON)
	b.beam(cleat,at+Vector3(-.046,.316,-.027),.028,.032,EDGE)
	_coat(at+Y*.252,false,jacket,scarf,1.)
	b=stock

func _ironwork(key:String):
	var clay:=Color("b75835")
	var flax:=Color("cf9c53")
	var enamel:=Color("457470")
	match key:
		"bike":
			# Forward-raked number shield and two trailing filters, with a
			# battered kidney plate tucked inside the rider's boot.
			for s:float in [-1.,1.]:
				var arm:=Vector3(.152,.335,s*.118)
				var tip:=Vector3(.361,.454,s*.064)
				b.beam(arm,tip,.036,.039,OX)
				b.quad(arm,tip,tip+Y*.061-X*.091,arm+Y*.123-X*.041,flax if s>0 else clay)
				b.pipe(Vector3(-.182,.276,s*.026),Vector3(-.534,.393,s*.027),.022,IRON,9,.026)
				b.pipe(Vector3(-.514,.386,s*.027),Vector3(-.553,.402,s*.027),.027,LIP,10)
			_cheek(Vector3(-.134,.332,.229),.193,.12,OX)
		"buggy":
			_outrider(Vector3(-.056,.223,.399),Color("edd6a0"),enamel)
			_rake(Vector3(.811,.078,0),.323,.219,.112,clay)
			_visor(.221,.646,.235,.159,true)
			_stack(-.393,-.169,.328,.463,.036)
			_cheek(Vector3(-.014,.344,.333),.411,.176,clay)
			_fall(Vector3(-.191,.361,.353),Vector3(.192,.377,.353),.114)
			for side in [-1.,1.]:
				var foot:=Vector3(-.622,.376,side*.177)
				b.beam(foot,foot+Vector3(.353,.429,.013),.043,.044,IRON)
				b.beam(foot,foot+Vector3(-.009,.199,0.),.058,.066,OX)
			_rim(Vector3(-.541,.519,.267),.173,.059)
		"breaker":
			_rake(Vector3(.791,.058,0),.353,.304,.184,OX)
			_visor(.177,.45,.201,.119,true)
			for s:float in [-1.,1.]:
				var v:=Vector3(.544,.315,s*.284)
				var guard:=Vector3(-.632,.435,s*.298)
				b.beam(guard,v,.059,.047,IRON)
				b.beam(guard-Y*.093,guard,.042,.047,clay)
				for i in 3:
					var outlet:=guard+X*.064*i
					b.pipe(outlet+Vector3(.157,-.112,-.107*s),outlet+Y*(.138-i*.028),.034,EDGE,10)
					b.pipe(outlet+Y*(.117-i*.028),outlet+Y*(.142-i*.028),.038,LIP,10)
				_cheek(Vector3(-.039,.247,.32*s),.456,.173,OX if s<0 else enamel,s)
		"collector":
			_rake(Vector3(1.352,.095,0),.506,.407,.218,clay)
			_canopy(key,.982,.954,.372,.306)
			for s:float in [-1.,1.]:
				_cheek(Vector3(.371,.569,s*.478),.912,.333,OX if s<0 else enamel,s)
				var top:=Vector3(.727,.957,s*.418)
				b.beam(top,Vector3(1.104,.421,s*.471),.081,.079,IRON)
				b.beam(top,Vector3(-.146,.793,s*.411),.052,.048,LIP)
			_fall(Vector3(-.126,.826,.523),Vector3(.604,.862,.523),.398)
		"pinch":
			# Narrow split prow lets the cable crew race the transfer stop.
			_fall(Vector3(-.21,.43,.293),Vector3(.051,.414,.306),.057)
			_rake(Vector3(.755,.114,0),.289,.222,.292,flax)
			_stack(-.291,-.182,.257,.619,.047)
			_canopy(key,.312,.698,.187,.189)
			_cheek(Vector3(-.081,.322,.296),.516,.243,clay)
			_fall(Vector3(-.359,.447,.337),Vector3(.129,.478,.337),.222)
		"tipper":
			# A bruised stone guard takes the first impact at the nose.
			# Braces run back to the canopy rather than piercing the tip bed.
			_rake(Vector3(1.139,.115,0),.427,.361,.21,Color("926132"))
			var top:=Vector3(.921,1.116,0)
			b.beam(top-Z*.373,top+Z*.373,.079,.073,OX)
			for side:float in [-1.,1.]:
				var brace:=top+Z*side*.356
				var toe:=Vector3(1.046,.348,.375*side)
				b.beam(toe,brace,.063,.067,IRON)
				b.beam(toe+X*.018,brace+X*.018,.037,.046,Color("c69242"))
				b.beam(brace,Vector3(.391,.915,.284*side),.07,.052,EDGE)
				b.beam(toe+X*.031,toe+Y*.188,.055,.071,LIP)
			for i in 3:
				var lug:=top+Z*(i-1)*.205
				b.beam(lug-X*.197-Y*.107,lug+X*.102+Y*.069,.081,.059,IRON)
				b.beam(lug+X*.04+Y*.032,lug+X*.106+Y*.073,.083,.06,WHITE)
		"raft":
			# Two cut-down quay knees pin the bow against a floating gate.
			# Everything stays inboard of the hinged floats.
			for side:float in [-1.,1.]:
				var heel:=Vector3(.79,.21,.222*side)
				var head:=Vector3(.887,.729,.246*side)
				b.beam(heel,head,.123,.085,Color("80432f"))
				b.beam(heel+X*.057,head+X*.054,.057,.099,BLACK)
				b.beam(head,Vector3(.515,.389,.257*side),.063,.079,LIP)
				b.beam(head-Y*.087,head+Y*.012,.135,.097,Color("d2b476"))
				b.pipe(head-Z*.066,head+Z*.066,.042,EDGE,10)
			_fall(Vector3(.943,.717,-.246),Vector3(.943,.717,.246),.158)
			_rim(Vector3(-.387,.445,.445),.173,.054)
		"sling":
			# Lifting links are dogged to the bow for the road crossing.
			var head:=Vector3(.907,.79,-.219)
			b.beam(head,Vector3(.746,.4,-.23),.144,.117,OX)
			b.beam(head,Vector3(.47,.553,-.18),.087,.091,IRON)
			b.pipe(head-Z*.162,head+Z*.059,.083,EDGE,12)
			for side:float in [-1.,1.]:
				var leg:=head+Z*.11*side
				var end:=leg+Vector3(.108,-.31,0.)
				b.beam(leg,end,.065,.05,IRON)
				b.beam(end,end+Vector3(-.164,-.082,.009),.051,.06,LIP)
				b.pipe(leg-X*.021,leg+X*.079,.036,WHITE,8)
			_fall(head+Z*.05,Vector3(.838,.289,.327),.121)
			_cheek(Vector3(.036,.285,-.44),.624,.244,Color("415a56"),-1.)
		"dray":
			_fall(Vector3(-.765,.687,.391),Vector3(-.12,.659,.39),.087)
		"carrier":
			_sill(-.545,.517,1.137,.483,.064,OX)
			# A salvaged mill gate folds round the bonnet, sloped at the
			# front and tied into the sides. The cloth feed remains clear.
			for side:float in [-1.,1.]:
				var nose:=Vector3(1.076,.362,.316*side)
				var sill:=Vector3(.57,.872,.339*side)
				b.beam(nose,sill,.076,.054,IRON)
				b.beam(nose+X*.031,sill+X*.034,.076,.027,Color("8a5141"))
				b.beam(sill,Vector3(.082,.846,.318*side),.052,.052,EDGE)
				b.beam(nose,nose-X*.168-Y*.224,.08,.054,LIP)
				for i in 3:
					var at:=nose.lerp(sill,.183+.229*i)
					b.pipe(at,at+Z*side*.049,.024,LIP,8)
			_outrider(Vector3(.467,1.048,.139),Color("c7ab87"),Color("783731"))
			_fall(Vector3(-.52,.522,.512),Vector3(.27,.562,.462),.144)
		"press":
			# Keep the outside faces clear of the travelling felt curtains.
			var shaft:=Vector3(-.437,1.632,.503)
			b.beam(shaft-Y*.247,shaft,.098,.146,IRON)
			b.pipe(shaft-Z*.091,shaft+Z*.122,.105,OX,14)
			for i in 16:
				var ring:=shaft+Z*.108
				var a:=X.rotated(Z,i*TAU/16.)
				var d:=X.rotated(Z,(i+1)*TAU/16.)
				b.beam(ring+a*.286,ring+d*.286,.067,.047,clay)
				if not i%2:b.beam(ring,ring+a*.262,.047,.044,flax)
			_stack(.274,-.486,.64,1.091,.056)
		"boiler":
			_rake(Vector3(1.274,.102,0),.574,.421,.371,OX)
			_cheek(Vector3(.721,.454,.536),.841,.456,enamel)
			_fall(Vector3(.424,.855,.58),Vector3(1.079,.762,.563),.342)
			var chimney:=Vector3(-.614,1.841,0)
			b.pipe(chimney-Y*.323,chimney+Y*.273,.178,IRON,17,.207)
			for i in 4:
				var band:=chimney+Y*(.186-i*.066)
				b.pipe(band,band+Y*.033,.214,flax,18)
			b.pipe(chimney+Y*.261,chimney+Y*.286,.176,BLACK,18)

func _work(key:String):
	_ironwork(key)
	match key:
		"bike":
			_sill(-.052,.205,.219,.203,.107,BLACK)
			_stack(-.398,.037,.408,.274,.025)
			_canopy(key,.185,.417,.084,.104)
		"buggy":
			_cage(-.177,.31,.228,.309,.405)
			_intake(Vector3(.42,.435,0.),.86)
			_nose(.771,.322,.133,.126,.092,BLACK,false)
			_sill(.005,.312,.411,.354,.134,OX)
		"bowser","hauler":
			_canopy(key,.823,.72,.288,.209)
			_sill(-.162,.491,1.243,.402,.195,IRON)
			_stack(.311,.353,.585,.764)
			_nose(.995,.364,.206,.237,.095,IRON)
		"picker","scrapper":
			_canopy(key,.363,.594,.14,.126)
			_sill(.113,.274,.399,.186,.091,IRON)
			_stack(.017,-.188,.3,.469,.024)
		"collector":
			_nose(1.303,.468,.136,.386,.176,IRON)
			_watch(Vector3(.535,1.124,.049),1.03,true)
			_stack(.062,.419,.64,.82,.052)
			_sill(.2,.48,1.07,.481,.21,OX)
		"kite":
			_cage(-.284,.345,.163,.519,.267)
			_sill(.036,.266,.53,.148,.091,BLACK)
		"crawler":
			_sill(-.372,.424,.85,.332,.14,IRON)
			_stack(-.673,-.232,.415,.374,.038)
			_canopy(key,.147,.594,.224,.147)
		"tipper":
			# A louvred quarry screen and an asymmetric near-side ladder.
			_visor(.956,.836,.292,.175,true)
			_cheek(Vector3(.547,.581,.401),.557,.241,Color("816236"))
			for rung in 4:
				var grip:=Vector3(.32,.378+.147*rung,.439)
				b.beam(grip-X*.124,grip+X*.121,.029,.036,LIP)
				for side:float in [-1.,1.]:
					b.pipe(grip+X*.113*side,grip+X*.113*side-Z*.123,.017,IRON,8)
			_canopy(key,1.033,.957,.344,.253)
			_nose(1.07,.406,.152,.27,.11,IRON)
			_stack(.287,-.396,.474,.667)
		"breaker":
			_nose(.783,.352,.079,.232,.189,BLACK)
			_sill(-.038,.215,.481,.291,.108,IRON)
			_intake(Vector3(.378,.38,0),.728)
			_cage(-.264,.307,.185,.365,.194)
			_stack(-.439,-.176,.33,.258,.032)
		"rake":
			_stack(-.742,.365,.571,.741,.052)
			_watch(Vector3(.544,1.021,0.),.914,true)
			_sill(-.127,.483,1.491,.451,.23,BLACK)
			_canopy(key,.805,.912,.292,.234)
			_nose(1.298,.48,.095,.223,.12,OX)
		"flatbed":
			# A chain guard protecting the cab from the sliding load.
			_cage(.128,.532,.306,.427,.458)
			_fall(Vector3(.145,.922,.318),Vector3(.622,.925,.312),.208)
			_rim(Vector3(.196,.624,.326),.139,.041)
			_canopy(key,.703,.627,.28,.184)
			_stack(.2,.313,.301,.527)
			_sill(.388,.293,.434,.34,.15,OX)
			_nose(1.073,.309,.164,.145,.098,IRON,false)
		"chief":
			# Staff car keeps the black coachwork. One pale marshal rides
			# the step, sheltered by a swept-back front plate.
			_outrider(Vector3(-.166,.139,.374),Color("b7aaa0"),Color("492f24"))
			_rake(Vector3(.895,.081,0),.348,.178,.187,BLACK)
			_visor(.139,.477,.224,.131,false)
			_sill(-.067,.203,.634,.341,.072,BLACK)
		"jack":
			_nose(1.291,.439,.151,.242,.23,IRON)
			_sill(.025,.419,1.49,.451,.173,BLACK)
			_canopy(key,-.35,.935,.274,.26)
			_stack(-.473,-.316,.551,.636,.044)
		"tender":
			_nose(.912,.369,.289,.239,.274,OX)
			_cage(-.298,.491,.273,.475,.412)
		"raft":
			_rake(Vector3(.831,.139,0.),.416,.203,.212,OX)
			_fall(Vector3(.486,.764,.367),Vector3(-.532,.81,.398),.248)
			_rim(Vector3(.254,.462,.413),.158,.049)
			_canopy(key,.836,.754,.369,.228)
			_stack(-.591,-.368,.552,.543)
		"tug":
			_nose(1.284,.41,.281,.336,.284,IRON)
			_sill(0.,.529,1.432,.446,.192,OX)
			_stack(-.621,-.372,.636,.772,.055)
			_watch(Vector3(.284,1.124,-.013),.91,true)
		"tractor":
			_nose(.907,.432,.209,.244,.093,BLACK)
			_canopy(key,.628,.971,.346,.313)
			_stack(-.428,.387,.47,.871,.057)
		"lead","rear":
			_sill(0.,.495,1.083,.358,.127,OX if key=="lead" else IRON)
		"pinch":
			_cage(-.214,.31,.183,.349,.495)
			_sill(-.183,.325,.634,.304,.126,IRON)
		"bladder":
			# Tarred side net keeps the skin load inside the Board's cage.
			_cage(-.691,.394,.372,.59,.658)
			for n in 5:
				var end:=Vector3(-.714+n*.152,1.034,.397)
				b.pipe(end,end-X*.055-Y*.554,.014,IRON,8)
			_fall(Vector3(-.719,.941,.392),Vector3(-.1,.937,.392),.12)
			_canopy(key,.751,.94,.334,.282)
			_nose(.763,.326,.164,.19,.074,OX,false)
		"dredger":
			_sill(-.29,.573,1.744,.552,.204,IRON)
			_stack(-1.231,.47,.966,1.023,.062)
			# The dredger needs a clear arc under the travelling hook.
			_cage(-.875,1.024,.424,.674,.604)
			_nose(1.235,.548,.197,.257,.206,IRON)
		"dray":
			_stack(.102,-.333,.339,.321,.031)
		"carrier":
			_visor(.576,.771,.235,.177,true)
			_rake(Vector3(1.305,.133,0),.376,.292,.242,Color("574956"))
			_cheek(Vector3(.253,.661,.396),.471,.259,Color("6f6550"))
			_stack(.692,-.282,.449,.832,.041)
		"press":
			_watch(Vector3(.635,1.319,0),.968,true)
		"sling":
			# Dock hand on the step beside the travelling sling.
			_outrider(Vector3(.164,.299,.481),Color("d4a04e"),Color("584739"))
			_rake(Vector3(.961,.133,0),.409,.213,.184,IRON)
			_stack(.48,-.31,.573,.406)
		"train":
			_nose(3.274,.431,.14,.314,.147,IRON)
			_watch(Vector3(2.418,1.39,.04),.92,true)
			_stack(1.774,.411,.588,1.029,.052)
			_stack(1.774,-.407,.592,.937,.049)
			_sill(2.314,.468,.832,.444,.182,OX)
		"shop":
			_stack(-.454,.457,.811,1.064,.063)
		"flush":
			_stack(.113,-.333,.516,.651,.039)
		"sled":
			_sill(-.243,.181,.556,.147,.084,OX)
			_canopy(key,.142,.351,.098,.124)
		"boiler":
			_nose(1.221,.55,.076,.38,.337,IRON)
			_canopy(key,1.182,1.09,.327,.272)
			_stack(.295,-.465,.541,.972,.056)
			_cage(.451,.897,.352,.297,.382)
			_sill(-.127,.479,1.197,.554,.211,BLACK)
	# Keep roofs asymmetric. An observer rides on the cab, and job-specific
	# tools stay out on the working side of the tray.
	match key:
		"boiler":
			_watch(Vector3(.868,1.2,.061),.927,true)
			_hose(Vector3(.099,.727,.556),.261)
			for k in 3:
				var top:=Vector3(-.28-.171*k,1.431,.412)
				b.pipe(top-Y*.83,top,.059,OX,12)
				b.pipe(top,top-Z*.466,.057,LIP,10)
		"sled":
			for side in [-1.,1.]:
				var ski:=Vector3(.413,.056,side*.179)
				b.beam(ski-X*.332,ski,.064,.038,BLACK)
				b.beam(ski,ski+Vector3(.15,.059,0.),.061,.035,OX)
				b.pipe(ski-X*.101,Vector3(.121,.209,side*.078),.018,LIP)
			_stack(-.379,-.111,.115,.245,.023)

func _bales(foot:Vector3,d:float):
	# Folded felt and the webbing which holds it down.
	for row in 3:
		var p:=foot+Y*d*(.041+row*.081)
		b.block(p,Vector3(.59-.047*row,.106,.66)*d,.039,[EDGE,Color("74523a"),Color("877352")][row],.038*row)
	for side in [-1.,1.]:
		var p:Vector3=foot+X*.157*side*d+Y*.27*d
		b.beam(p-Z*.339*d,p+Z*.339*d,.044,.02,BLACK)
		for end in [-1.,1.]:
			b.beam(p+Z*end*.339*d,p+Z*end*.393*d-Y*.446*d,.039,.025,BLACK)

func _hose(p:Vector3,r:float):
	b.pipe(p-Z*.177,p+Z*.08,r*.86,OX,14)
	b.pipe(p-Z*.04,p+Z*.108,r*.74,BLACK,16)
	b.pipe(p,p+Z*.143,r*.262,LIP,10)
	for i in 5:
		var direction:=X*cos(i*TAU/5.)+Y*sin(i*TAU/5.)
		b.beam(p+Z*.124,p+Z*.118+direction*r*.824,.024,.023,EDGE)

func _boom(p:Vector3,d:float):
	var tip:=p+Vector3(-.712,.419,0)*d
	b.beam(p-Y*.25,tip,.082,.091,IRON)
	b.beam(p-X*.41-Y*.156,tip+X*.186,.056,.064,OX)
	b.pipe(tip-Z*.061,tip+Z*.061,.065,LIP,12)
	b.pipe(tip,tip-Y*.21,.012,BLACK)
	b.pipe(tip-Y*.201,tip-Y*.268,.038,OX,8)
