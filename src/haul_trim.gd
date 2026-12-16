extends RefCounted
## Board salvage marks. Built in road metres, then attached in the donor
## frame so the kit follows pitch, banking, recoil and detachable loads.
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
static func ride(root:Node3D,e:Dictionary,now:float):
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
	var surge:=maxf(smoothstep(.96,6.1,accel),float(root.get_meta("boost",0.))*exp(-dt*5.9))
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
func _watch(p:Vector3,d:float,search:=false):
	var frame:=b
	b=lookout
	bearing=p
	var canvas:=Color("d6bc89") if search else Color("bf9c68")
	b.pipe(p-Y*.094*d,p+Y*.027*d,.184*d,IRON,16)
	b.pipe(p+Y*.019*d,p+Y*.049*d,.198*d,LIP,16)
	b.pipe(p+Y*.047*d,p+Y*.055*d,.168*d,BLACK,16)
	var hinge:=p-X*.166*d+Y*.042*d
	b.pipe(hinge-Z*.123*d,hinge+Z*.123*d,.025*d,OX)
	var lid:=hinge+Vector3(-.081,.139,0)*d
	var n:=Vector3(.865,.502,0)*d
	b.pipe(lid-n*.026,lid+n*.017,.164*d,EDGE,16)
	b.pipe(lid+n*.016,lid+n*.031,.124*d,OX,16)
	var shoulder:=p+Vector3(.017,.249,0)*d
	b.pipe(p+Y*.033*d,shoulder,.085*d,canvas,12,.131*d)
	b.pipe(shoulder,shoulder+Y*.042*d,.133*d,canvas,12,.076*d)
	# Separate the neck, strapped goggles and two shoulders at Play size.
	var head:=shoulder+Vector3(.027,.164,.0)*d
	b.pipe(shoulder+Z*.095*d,shoulder-Z*.095*d,.071*d,canvas,12)
	b.beam(p+Vector3(.081,.081,-.079)*d,shoulder+Z*.102*d,.035*d,.039*d,EDGE)
	b.beam(p+Vector3(-.086,.064,.058)*d,shoulder-Z*.106*d,.035*d,.039*d,EDGE)
	b.pipe(head-Y*.081*d,head+Y*.049*d,.072*d,Color("985837"),12,.09*d)
	b.pipe(head-Y*.09*d,head-Y*.041*d,.096*d,OX,12)
	b.pipe(head+Y*.03*d,head+Y*.09*d,.091*d,Color("835c39"),14,.055*d)
	b.pipe(head+Y*.019*d,head+Y*.04*d,.091*d,OX,14)
	b.pipe(head-Y*.025*d,head+Y*.012*d,.088*d,BLACK,14)
	for s:float in [-1.,1.]:
		var glass:=head+Vector3(.086,-.003,s*.035)*d
		b.pipe(glass,glass+X*.024*d,.024*d,Color("a4b1a2"),10)
		var elbow:=p+Vector3(.085,.132,s*.188)*d
		var hand:=p+Vector3(.225,.226,s*.092)*d
		if not search:hand+=Vector3(-.049,.087,0.)*d
		b.pipe(shoulder+Z*.087*d*s,elbow,.055*d,canvas,9,.041*d)
		b.pipe(elbow,hand,.044*d,OX,9,.031*d)
		b.pipe(hand-X*.021*d,hand+X*.046*d,.039*d,EDGE,9)
		if not search:
			var lens:=hand-Z*.047*s*d
			b.pipe(lens-X*.02*d,lens+X*.086*d,.047*d,BLACK,10)
			b.pipe(lens+X*.082*d,lens+X*.091*d,.042*d,LIP,10)
	if search:
		var lamp:=p+Vector3(.326,.234,.017)*d
		b.beam(p+X*.127*d,lamp-Y*.047*d,.064*d,.072*d,OX)
		b.pipe(lamp-X*.116*d,lamp+X*.016*d,.093*d,IRON,16,.146*d)
		b.pipe(lamp+X*.014*d,lamp+X*.053*d,.151*d,Color("c5883c"),18)
		b.pipe(lamp+X*.051*d,lamp+X*.065*d,.119*d,WHITE,18,.109*d)
		b.pipe(lamp+X*.066*d,lamp+X*.074*d,.081*d,Color("ffedbb"),18)
		for s:float in [-1.,1.]:
			b.pipe(lamp-X*.11*d+Z*.09*s*d,lamp+Z*.15*s*d,.022*d,BLACK)

	b=frame

# Recovered mine conveyor teeth, pipe bumpers and bolted corner returns.
# Ends fold back at the corners so the tyres can still occupy one lane.
func _rake(edge:Vector3,w:float,high:float,overhang:float,c:Color):
	for s:float in [-1.,1.]:
		var side:=Vector3(-overhang,0,w*s)
		var heel:=Vector3(-high*.49,high,0.)
		b.beam(edge,edge+side,.046,.049,LIP)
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
	b.block(at,Vector3(.318,.046,.163),.016,EDGE)
	for s:float in [-1.,1.]:
		var foot:=at+X*s*.103
		var rail:=foot+Vector3(.052,.427,-.034)
		b.beam(foot,foot-Z*.222,.038,.044,IRON)
		b.pipe(foot-Z*.071,rail,.018,OX)
		b.pipe(rail,rail-Z*.174,.021,IRON)
		b.block(foot+Y*.048,Vector3(.108,.064,.078),.012,BLACK)
		var knee:=foot+Vector3(.036,.177,.003)
		b.pipe(foot+Y*.057,knee,.039,IRON,9)
		b.pipe(knee,at+Vector3(.006,.241-.019*s,.006),.043,EDGE,10)
		var elbow:=at+Vector3(.009+s*.13,.334,.051)
		b.pipe(at+Vector3(.021+s*.079,.411,0.),elbow,.039,jacket)
		b.pipe(elbow,rail,.029,IRON)
		b.pipe(rail-Y*.031,rail+Y*.021,.032,LIP)
	b.pipe(at+Y*.224,at+Vector3(.054,.439,-.017),.078,jacket,11,.114)
	b.pipe(at+Y*.251,at+Y*.281,.094,BLACK,12)
	var head:=at+Vector3(.081,.479,-.027)
	b.pipe(head-Y*.051,head+Y*.058,.074,BLACK,11)
	b.pipe(head-Y*.047,head-Y*.017,.084,scarf,11)
	b.pipe(head+Y*.029,head+Y*.099,.094,OX,11,.056)
	b.block(head+Vector3(.061,.016,.027),Vector3(.053,.035,.117),.008,Color("b2b395"))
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
			_outrider(Vector3(-.056,.223,.399),Color("a66e32"),enamel)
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
			_visor(.982,.954,.372,.306,true)
			for s:float in [-1.,1.]:
				_cheek(Vector3(.371,.569,s*.478),.912,.333,OX if s<0 else enamel,s)
				var top:=Vector3(.727,.957,s*.418)
				b.beam(top,Vector3(1.104,.421,s*.471),.081,.079,IRON)
				b.beam(top,Vector3(-.146,.793,s*.411),.052,.048,LIP)
			_fall(Vector3(-.126,.826,.523),Vector3(.604,.862,.523),.398)
		"pinch":
			# Narrow split prow lets the cable crew race the transfer stop.
			_outrider(Vector3(-.094,.241,.344),enamel,clay)
			_rake(Vector3(.755,.114,0),.289,.222,.292,flax)
			_stack(-.291,-.182,.257,.619,.047)
			_visor(.312,.698,.187,.189,true)
			_cheek(Vector3(-.081,.322,.296),.516,.243,clay)
			_fall(Vector3(-.359,.447,.337),Vector3(.129,.478,.337),.222)
		"dray":
			# Cranked side bows support a scalloped, hand-patched wagon cover.
			for i in range(3):
				var left:=Vector3(-.747+i*.392,.502,.39)
				var ridge:=left+Vector3(-.029,.568,-.389)
				for s:float in [-1.,1.]:
					var knee:=ridge+Vector3(0,-.177,.388*s)
					b.pipe(knee,ridge,.026,IRON)
					b.pipe(knee,Vector3(left.x,left.y,.39*s),.03,OX)
			_cheek(Vector3(-.395,.539,.399),.779,.265,Color("856340"))
			_fall(Vector3(-.701,.759,.438),Vector3(-.011,.691,.432),.202)
			_rim(Vector3(-.635,.692,.406),.195,.063)
		"carrier":
			# A pair of uncoilers sits high in the open forks.
			for i in 2:
				var hub:=Vector3(-.787+i*.412,1.318-i*.118,.047)
				b.pipe(hub-Z*.533,hub+Z*.539,.193,flax if i else Color("95735a"),20)
				for j in [-.399,-.138,.226,.434]:
					var pin:Vector3=hub+Z*j
					b.pipe(pin,pin+Z*.037,.201,OX if j>0. else EDGE,18)
				for s:float in [-1.,1.]:
					var lug:=hub+Z*s*.543
					b.pipe(lug-Z*.043,lug+Z*.047,.063,IRON,10)
					b.pipe(lug-Z*.068,lug+Z*.066,.035,LIP,10)
					b.beam(lug,lug-Y*.579,.049,.061,OX)
			_cheek(Vector3(.662,.411,.537),.781,.398,enamel)
			_fall(Vector3(.406,.697,.567),Vector3(.812,.682,.57),.199)
		"press":
			_rake(Vector3(1.28,.111,0),.518,.332,.181,clay)
			for s:float in [-1.,1.]:
				var head:=Vector3(-.947,1.46,s*.568)
				var end:=Vector3(.276,1.392,s*.568)
				b.beam(head,end,.078,.128,OX)
				b.beam(head,end-Y*.669,.071,.073,LIP)
				b.beam(head-Y*.683,end,.079,.084,IRON)
				b.beam(head,head-Y*.763,.122,.112,IRON)
				b.pipe(head-Z*.062,head+Z*.063,.089,flax)
			_cheek(Vector3(.599,.511,.511),.632,.294,clay)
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
			_fall(Vector3(-.937,1.406,-.655),Vector3(.28,1.363,-.659),.392)
			_stack(.309,-.514,.64,1.091,.06)
		"flush":
			# Tied steam hoses on a low ice apron. Keep the red service
			# square and glass separate from the road-coloured jacket.
			_rake(Vector3(.909,.103,0),.44,.235,.232,enamel)
			_cheek(Vector3(.484,.369,.444),.492,.319,clay)
			_rim(Vector3(-.622,.733,.473),.214,.076)
			_fall(Vector3(-.721,.478,.497),Vector3(.203,.489,.489),.142)
			for i in 3:
				var top:=Vector3(-.676+i*.186,1.256-i*.041,-.275)
				b.pipe(top-Y*.511,top,.059,OX)
				b.pipe(top,top+Z*.561,.063,flax)
				b.pipe(top+Z*.561,top+Z*.554-Y*.544,.057,IRON)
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
		"shop":
			_cheek(Vector3(.998,.593,.634),.972,.419,clay)
			_rim(Vector3(-.599,.83,.66),.285,.082)
			_fall(Vector3(-1.429,1.299,.679),Vector3(.185,1.225,.646),.414)

func _work(key:String):
	_ironwork(key)
	match key:
		"bike":
			_sill(-.052,.205,.219,.203,.107,BLACK)
			_stack(-.398,.037,.408,.274,.025)
			_visor(.185,.417,.084,.104,false)
		"buggy":
			_cage(-.177,.31,.228,.309,.405)
			_intake(Vector3(.42,.435,0.),.86)
			_nose(.771,.322,.133,.126,.092,BLACK,false)
			_sill(.005,.312,.411,.354,.134,OX)
		"bowser","hauler":
			_visor(.823,.72,.288,.209,true)
			_sill(-.162,.491,1.243,.402,.195,IRON)
			_stack(.311,.353,.585,.764)
			_nose(.995,.364,.206,.237,.095,IRON)
		"picker","scrapper":
			_visor(.363,.594,.14,.126,true)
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
			_visor(.147,.594,.224,.147,true)
		"tipper":
			_visor(1.033,.957,.344,.253,true)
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
			_visor(.805,.912,.292,.234,true)
			_nose(1.298,.48,.095,.223,.12,OX)
		"flatbed":
			_visor(.703,.627,.28,.184,true)
			_stack(.2,.313,.301,.527)
			_sill(.388,.293,.434,.34,.15,OX)
			_nose(1.073,.309,.164,.145,.098,IRON,false)
		"chief":
			_nose(.898,.302,.139,.104,.129,BLACK,false)
			_sill(-.067,.203,.634,.341,.072,BLACK)
		"jack":
			_nose(1.291,.439,.151,.242,.23,IRON)
			_sill(.025,.419,1.49,.451,.173,BLACK)
			_visor(-.35,.935,.274,.26,true)
			_stack(-.473,-.316,.551,.636,.044)
		"tender":
			_nose(.912,.369,.289,.239,.274,OX)
			_cage(-.298,.491,.273,.475,.412)
		"raft":
			_visor(.836,.754,.369,.228,true)
			_stack(-.591,-.368,.552,.543)
		"tug":
			_nose(1.284,.41,.281,.336,.284,IRON)
			_sill(0.,.529,1.432,.446,.192,OX)
			_stack(-.621,-.372,.636,.772,.055)
			_watch(Vector3(.284,1.124,-.013),.91,true)
		"tractor":
			_nose(.907,.432,.209,.244,.093,BLACK)
			_visor(.628,.971,.346,.313,true)
			_stack(-.428,.387,.47,.871,.057)
		"lead","rear":
			_sill(0.,.495,1.083,.358,.127,OX if key=="lead" else IRON)
		"pinch":
			_cage(-.214,.31,.183,.349,.495)
			_sill(-.183,.325,.634,.304,.126,IRON)
		"bladder":
			_visor(.751,.94,.334,.282,true)
			_nose(.763,.326,.164,.19,.074,OX,false)
		"dredger":
			_sill(-.29,.573,1.744,.552,.204,IRON)
			_stack(-1.231,.47,.966,1.023,.062)
			# The dredger needs a clear arc under the travelling hook.
			_cage(-.875,1.024,.424,.674,.604)
			_nose(1.235,.548,.197,.257,.206,IRON)
		"dray","press","carrier":
			var heavy:=key in ["press","carrier"]
			var roof:=1.086 if key=="carrier" else .936 if heavy else .838
			if key=="press":_visor(1.196,1.141,.417,.257,true)
			_nose(1.237 if heavy else .91,.445 if heavy else .378,.164,.268 if heavy else .183,.109,IRON,heavy)
			_stack(.319 if heavy else .134,-.429 if heavy else -.356,.415,roof-.232)
			_sill(-.255,.424,.91 if heavy else .69,.448 if heavy else .399,.172,OX if key=="carrier" else BLACK)
			if key=="press":_watch(Vector3(.736,1.181,0),.998,true)
			if key=="dray":_cage(.217,.504,.302,.39,.321)
			if key=="carrier":_intake(Vector3(.939,.826,0.),.777)
		"sling":
			_visor(.973,1.072,.383,.274,true)
			_sill(-.152,.433,1.047,.487,.199,IRON)
			_stack(.248,.404,.537,.769)
		"train":
			_nose(3.274,.431,.14,.314,.147,IRON)
			_watch(Vector3(2.418,1.39,.04),.92,true)
			_stack(1.774,.411,.588,1.029,.052)
			_stack(1.774,-.407,.592,.937,.049)
			_sill(2.314,.468,.832,.444,.182,OX)
		"shop":
			_nose(1.693,.631,.173,.38,.27,BLACK)
			_watch(Vector3(1.043,1.515,0),1.02,true)
			_stack(-.361,.519,.707,1.444,.074)
			_sill(.23,.564,1.602,.602,.26,OX)
		"flush":
			_visor(.827,.552,.274,.146,false)
			_sill(-.111,.433,.88,.409,.154,IRON)
			_nose(.878,.407,.118,.183,.158,EDGE)
		"sled":
			_sill(-.243,.181,.556,.147,.084,OX)
			_visor(.142,.351,.098,.124,false)
		"boiler":
			_nose(1.221,.55,.076,.38,.337,IRON)
			_visor(1.182,1.09,.327,.272,true)
			_stack(.295,-.465,.541,.972,.056)
			_cage(.451,.897,.352,.297,.382)
			_sill(-.127,.479,1.197,.554,.211,BLACK)
	# Keep roofs asymmetric. An observer rides on the cab, and job-specific
	# tools stay out on the working side of the tray.
	match key:
		"dray":
			_sill(.351,.411,.379,.365,.143,IRON)
			_bales(Vector3(-.487,.985,0),.743)
			_stack(-.618,-.354,.337,.904,.042)
		"carrier":
			_watch(Vector3(.454,1.214,-.133),.827)
			_bales(Vector3(-.109,.896,-.025),.66)
			_hose(Vector3(-.12,.7,.51),.179)
		"press":
			_hose(Vector3(.441,.789,-.437),.156)
			_boom(Vector3(-.354,1.344,-.405),.826)
		"shop":
			_visor(1.56,1.246,.516,.321,true)
			_hose(Vector3(.278,.953,.617),.318)
			_boom(Vector3(-.976,1.628,-.466),.728)
		"flush":
			_watch(Vector3(.301,1.224,.0),.807)
			_stack(-.101,-.389,.51,.844)
			_hose(Vector3(-.241,.61,.411),.231)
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
