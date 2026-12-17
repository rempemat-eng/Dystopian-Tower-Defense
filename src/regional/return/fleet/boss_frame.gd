extends Node3D
## Parts shared by the three road studies. No runtime or roster registration.
const B=preload("res://src/quarry_mesh.gd")
const Press=preload("res://src/coachwork.gd")
const Trim=preload("res://src/haul_trim.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const DARK=Color("242426")
const IRON=Color("494848")
const EDGE=Color("a99b82")
const CHALK=Color("d6c8a8")
const CLAY=Color("93472e")
const GOLD=Color("af793d")
const RUBBER=Color("24221f")
const SIDES=[-1.,1.]
signal cue(name:String)
var wheels:Array=[]
var lookouts:Array=[]
var clocks:={}
var steel:=ShaderMaterial.new()

func _init(_branch:int=-1):
	steel.shader=preload("res://src/trial_enamel.gdshader")
	steel.set_shader_parameter("surface",preload("res://art/surface.png"))
	steel.set_shader_parameter("fabricated",true)
	steel.set_shader_parameter("char_level",.68)

func mount(root:Node3D,b,tag:String,p:=Vector3.ZERO)->MeshInstance3D:
	var part:MeshInstance3D=b.finish(tag)
	part.material_override=steel
	part.position=p
	root.add_child(part)
	return part

func part_at(root:Node3D,p:Vector3,tag:String)->Node3D:
	var rig:=Node3D.new()
	rig.name=tag
	root.add_child(rig)
	rig.position=p
	return rig

func sound_once(key:String,at:float,now:float,event:String):
	if now<at:clocks.erase(key)
	elif not clocks.has(key):
		clocks[key]=true
		cue.emit(event)

func roll(distance:float,t:float):
	for w in wheels:
		w[0].rotation.z= -distance/w[1]
	for hand in lookouts:
		hand.rotation.y=.24*sin(t*1.21+1.3)*cos(t*.65)
		hand.rotation.z=.018*sin(t*8.36)

func hand_at(root:Node3D,p:Vector3,search:=false):
	var tailor=Trim.new()
	tailor._watch(Vector3.ZERO,1.0,search)
	lookouts.append(mount(root,tailor.lookout,"RoofHand",p))

func panel(b,p:Vector3,size:Vector3,c:Color):
	Press.press(b,p,size,c,minf(.018,minf(size.x,minf(size.y,size.z))*.15))

func bolts(b,start:Vector3,end:Vector3,axis:Vector3,n:int,r:=.009):
	for j in n:
		var p:=start.lerp(end,j/float(n-1))
		b.pipe(p,p+axis*r*.76,r,EDGE,6)

func tally(b,p:Vector3,z:float,h:=.13):
	for i in 3:
		var base:Vector3=p+X*(i-1)*h*.43+Z*z*.004
		b.beam(base,base+X*.036+Y*h*[.93,.85,1.][i],.007,h*.19,CHALK)

func flex(b,way:Array,r:float,c:Color):
	for i in range(1,way.size()):
		var a:Vector3=way[i-1]
		var d:Vector3=way[i]
		var dir:=a.direction_to(d)
		b.pipe(a-dir*r*.23,d+dir*r*.23,r,c,11)
		if i==1 or i==way.size()-1:
			var joint:=a if i==1 else d
			b.pipe(joint-dir*r*.48,joint+dir*r*.48,r*1.29,EDGE,12)

func axles(root:Node3D,b,xs:Array,r:float,span:float,hub:Color,bed:=.43):
	for x:float in xs:
		var centre:=Vector3(x,r,0.)
		b.pipe(centre-Z*span,centre+Z*span,r*.26,DARK,12)
		for s:float in SIDES:
			var side:=Z*s
			var pad:=centre+side*(span-r*.59)
			b.pipe(pad,Vector3(x,bed,pad.z),.053,IRON,10)
			for k in 3:
				var foot:=pad+Y*(r*.28+.018*k)
				b.beam(foot-X*(.28-k*.05),foot+X*(.28-k*.05),.043,.015,EDGE if k==2 else IRON)
			var tire:=preload("res://src/regional/return/fleet/press_fit.gd").new()
			tire.pipe(-side*r*.37,side*r*.38,r*.953,RUBBER,26)
			tire.flange(side*r*.38,side*r*.446,r*.95,RUBBER,26,r*.81)
			tire.flange(side*r*.446,side*r*.452,r*.75,Color("463e38"),22)
			tire.flange(side*r*.452,side*r*.472,r*.614,hub,19)
			tire.flange(side*r*.472,side*r*.476,r*.48,DARK,16)
			tire.flange(side*r*.475,side*r*.54,r*.33,hub,14,r*.27)
			tire.flange(side*r*.54,side*r*.621,r*.178,EDGE,11)
			for j in 23:
				var ray:=X.rotated(Z,TAU*j/23.)
				var p:=ray*r*.96
				tire.beam(p-side*r*.36,p+side*r*.36+ray.cross(Z)*r*.11,r*.11,r*.078,Color("322e2a") if j%3 else Color("403930"))
			for j in 8:
				var p:=X.rotated(Z,TAU*j/8.)*r*.403+side*r*.476
				tire.flange(p,p+side*.015,r*.054,EDGE,6)
			wheels.append([mount(root,tire,"Tread",centre+side*span),r])
			var crown:=centre+Y*(r+.051)+side*span
			panel(b,crown,Vector3(r*1.9,.037,r*1.02),hub.darkened(.14))
			b.beam(crown-X*r*.86,crown-X*r*1.17-Y*r*.94,r*.89,.024,IRON)
			b.beam(crown+X*r*.87,crown+X*r*1.12-Y*r*.49,r*.87,.026,hub)
			b.beam(crown-X*r*.8-side*r*.34,Vector3(x-r*.72,bed,s*(span-r*.59)),.031,.032,DARK)

func frame(b,a:float,d:float,h:float,w:float,paint:Color):
	for s:float in SIDES:
		var side:=Z*s
		var foot:=Y*(h-.09)+side*w*.375
		b.beam(foot+X*a,foot+X*d,.085,.125,DARK)
		var sill:=foot+Y*.033+side*.046
		b.beam(sill+X*a,sill+X*d,.019,.028,EDGE)
	panel(b,Vector3((a+d)*.5,h,0.),Vector3(d-a,.082,w),paint)
	for j in 5:
		var p:=Vector3(lerpf(a,d,(j+.5)/5.),h-.065,0.)
		b.beam(p-Z*w*.49,p+Z*w*.49,.042,.063,IRON)

func windows(b,p:Vector3,w:float,d:float,h:float,c:Color,rake:=.075):
	# The bottom of the glazing is the belt rail.
	Press.screen(b,p+Y*h*.5,Vector3(d,h,w),rake,c)
	panel(b,p+Y*(h+.016)-X*rake*.43,Vector3(d+.073,.034,w+.084),c)
	for s:float in SIDES:
		var cheek:=p+Z*s*(w*.5+.012)
		for x:float in [-.29,.19]:
			b.beam(cheek+X*d*x,cheek+X*d*x+Y*h-X*rake*.4,.021,.029,IRON)
		var eye:=cheek+X*d*.49+Y*h*.5-X*rake*.47
		b.pipe(eye,eye+Z*s*.084,.009,IRON,7)
		panel(b,eye+Z*s*.084,Vector3(.035,.088,.046),EDGE)
		var rail:=p+X*(d*.5+.006)+Z*s*w*.402
		b.pipe(rail,rail-X*rake+Y*h,.023,c,8)
	var crease:=p+X*(d*.5+.006)
	b.beam(crease,crease-X*rake+Y*h,.03,.023,EDGE)
	b.beam(crease-Z*w*.42,crease+Z*w*.42,.024,.022,DARK)

func marker(b,p:Vector3,axis:Vector3,r:=.03):
	b.pipe(p,p+axis*.041,r*1.3,DARK,12)
	b.pipe(p+axis*.041,p+axis*.058,r*1.11,EDGE,12)
	b.pipe(p+axis*.058,p+axis*.061,r,Color("e0bb6d"),12)

func handwheel(b,at:Vector3,normal:Vector3,r:float,c:Color):
	var u:=normal.cross(X if absf(normal.x)<.85 else Y)
	for i in 14:
		var p:=at+u.rotated(normal,i*TAU/14.)*r
		var t:=at+u.rotated(normal,(i+1)*TAU/14.)*r
		b.pipe(p,t,.012,c,7)
		if i%3==0:b.pipe(at,p,.006,IRON,6)
	b.pipe(at-normal*.055,at+normal*.02,.018,IRON,9)

func stack(b,p:Vector3,h:float,d:float,coat:Color):
	b.pipe(p,p+Y*h,.041,IRON,12)
	b.pipe(p+Y*h*.17,p+Y*h*.75,.062,coat,13)
	for i in [.16,.68,.76]:
		b.pipe(p+Y*h*i,p+Y*(h*i+.019),.064,EDGE,12)
	var cap:=p+Y*h
	var end:=cap+Vector3(-.088,.056,.026*d)
	b.pipe(cap,end,.041,DARK,12)
	b.pipe(end,end+cap.direction_to(end)*.01,.036,IRON,12)

# A brief headless trace travels from the live mount's world-space port to
# the actual hinge. The hit cue belongs to the metal attached there.
func tracer(fire:float,t:float,source:Vector3,end:Vector3):
	var label:="Flight%d"%roundi(fire*100.)
	var trace:Node3D=get_node_or_null(label)
	if not trace:
		var stroke:=B.new()
		stroke.pipe(Vector3.ZERO,-Z,.009,Color("f4c47f"),6,.005)
		trace=mount(self,stroke,label)
	var u:float=(t-fire)/.2
	trace.visible=u>=0. and u<1.
	if trace.visible:
		trace.position=source.lerp(end,maxf(0.,u-.26))
		trace.basis=Basis.looking_at((end-source).normalized(),Y).scaled_local(Vector3(1.,1.,source.distance_to(end)*minf(u+.025,.285)))
	sound_once(label,fire,t,"repeater")
