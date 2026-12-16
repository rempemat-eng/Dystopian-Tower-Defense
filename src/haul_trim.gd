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

static func fit(body:Node3D,job:String,seat:=Transform3D.IDENTITY):
	if not tools.has(job):
		var shop=new()
		shop._work(job)
		if shop.b.verts.is_empty():return
		var master:=shop.b.finish("BoardIron") as MeshInstance3D
		var template:=[master.mesh,master.material_override]
		if shop.vents.size()>0:
			var ribbon:=B.new()
			for p in shop.vents:
				ribbon.quad(p-Z*.045,p+Z*.045,p+Z*.069+Y*.168-X*.075,p-Z*.069+Y*.168-X*.075,Color.WHITE)
			var draft:=ribbon.mesh()
			var heat:=ShaderMaterial.new()
			heat.shader=ASH
			template.append_array([draft.mesh,heat])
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
	if parts.size()>2:
		var draft:=MeshInstance3D.new()
		draft.name="StackHeat"
		draft.mesh=parts[2]
		draft.material_override=parts[3]
		draft.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		iron.add_child(draft)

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
		b.beam(pad-X*.22,pad+lift*.56,.046,.052,IRON)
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
			var corner:=end-X*.13-Z*s*.04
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

# A masked lookout in a riveted cupola. Forearms meet the rail. The
# paired eye-slits and three strokes echo the driver's screen below.
func _watch(p:Vector3,d:float):
	b.pipe(p-Y*.11*d,p+Y*.02*d,.175*d,BLACK,12)
	b.pipe(p,p+Y*.219*d-X*.024*d,.104*d,Color("493a2d"),9,.137*d)
	var face:=p+Vector3(.011,.31,0.)*d
	b.pipe(face-Y*.079*d,face+Y*.073*d,.076*d,BLACK,10,.098*d)
	b.pipe(face+Y*.034*d,face+Y*.093*d,.103*d,EDGE,10,.06*d)
	b.block(face+X*.074*d,Vector3(.04,.038,.146)*d,.008,Color("b07339"))
	b.pipe(face-Y*.081*d,face-Y*.035*d,.102*d,OX,9)
	for side in [-1.,1.]:
		var arm:=Vector3(.022,.192,side*.11)*d
		var hand:=Vector3(.198,.195,side*.09)*d
		b.pipe(p+arm,p+hand,.033*d,IRON,8)
		b.pipe(p+hand-X*.014,p+hand+X*.033,.037*d,BLACK,8)
		b.pipe(p+Z*.155*d*side,p+hand,.014*d,EDGE)
		b.pipe(p+hand,p+hand-Z*.09*d*side,.018*d,BLACK)
		var edge:=p+Vector3(.175,0,side*.142)*d
		_bits(edge,Vector3(-.211,0,side*.035)*d,Vector3(0,.128,0)*d,OX)
		_bits(edge,-Z*.142*side*d,Vector3(.026,.164,0)*d,IRON)
	b.beam(p+Vector3(.195,.175,0)*d,p+Vector3(.39,.185,0)*d,.055*d,.071*d,BLACK)

func _work(key:String):
	match key:
		"bike":
			_sill(-.13,.215,.41,.203,.126,BLACK)
			_stack(-.398,-.138,.32,.362,.025)
			_visor(.185,.417,.084,.104,false)
		"buggy":
			_cage(-.245,.31,.263,.413,.405)
			_intake(Vector3(.42,.435,0.),.86)
			_nose(.724,.322,.133,.126,.101,BLACK,false)
			_sill(.004,.312,.531,.354,.134,OX)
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
			_watch(Vector3(.573,1.063,-.02),.88)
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
			_sill(-.048,.215,.624,.291,.108,IRON)
			_intake(Vector3(.378,.38,0),.728)
			_cage(-.337,.269,.239,.412,.194)
			_stack(-.439,-.253,.24,.348,.032)
		"rake":
			_stack(-.742,.365,.571,.741,.052)
			_watch(Vector3(.544,.993,0.),.886)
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
			_watch(Vector3(.284,1.124,-.013),.801)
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
		"dray","service","press","carrier":
			var heavy:=key in ["press","carrier"]
			var roof:=1.086 if key=="carrier" else .936 if heavy else .838
			_visor(1.02 if heavy else .73,roof,.348 if heavy else .315,.247,true)
			_nose(1.237 if heavy else .91,.445 if heavy else .378,.164,.268 if heavy else .183,.109,IRON if key!="service" else OX,heavy)
			_stack(.319 if heavy else .134,-.429 if heavy else -.356,.415,roof-.232)
			_sill(-.255,.424,.91 if heavy else .69,.448 if heavy else .399,.172,OX if key=="carrier" else BLACK)
			if key=="press":_watch(Vector3(.799,.965,0),.879)
			if key=="service":_cage(.258,.728,.286,.322,.181)
			if key=="dray":_cage(.24,.711,.299,.376,.226)
			if key=="carrier":_intake(Vector3(.689,1.158,.04),.778)
		"sling":
			_visor(.973,1.072,.383,.274,true)
			_sill(-.152,.433,1.047,.487,.199,IRON)
			_stack(.248,.404,.537,.769)
		"train":
			_nose(3.274,.431,.14,.314,.147,IRON)
			_watch(Vector3(2.418,1.326,.04),.862)
			_stack(1.774,.411,.588,1.029,.052)
			_stack(1.774,-.407,.592,.937,.049)
			_sill(2.314,.468,.832,.444,.182,OX)
		"shop":
			_nose(1.693,.631,.173,.38,.27,BLACK)
			_watch(Vector3(1.043,1.486,0),1.02)
			_stack(-.361,.519,.707,1.444,.074)
			_sill(.23,.564,1.602,.602,.26,OX)
		"flush":
			_visor(.864,.934,.324,.243,true)
			_sill(-.111,.433,.88,.409,.154,IRON)
			_nose(.878,.407,.118,.183,.158,EDGE)
		"sled":
			_sill(-.243,.181,.556,.147,.084,OX)
			_visor(.142,.351,.098,.124,false)
		"boiler":
			_nose(1.221,.55,.076,.38,.337,IRON)
			_visor(1.182,1.09,.327,.272,true)
			_stack(.295,-.465,.541,.972,.056)
			_cage(.568,.897,.352,.423,.392)
			_sill(-.127,.479,1.197,.554,.211,BLACK)
	# Keep roofs asymmetric. An observer rides on the cab, and job-specific
	# tools stay out on the working side of the tray.
	match key:
		"dray":
			_watch(Vector3(.507,.865,.046),.8)
			_bales(Vector3(-.487,.972,0),.745)
		"service":
			_watch(Vector3(.533,.868,-.053),.83)
			_hose(Vector3(-.472,.701,.435),.212)
			_boom(Vector3(-.134,.949,-.232),.95)
		"carrier":
			_watch(Vector3(.724,1.149,-.156),.827)
			_bales(Vector3(-.796,1.171,.065),.98)
			_hose(Vector3(-.12,.7,.51),.179)
		"press":
			_hose(Vector3(-.551,.684,.61),.262)
			_boom(Vector3(-.354,1.226,.405),.826)
		"shop":
			_visor(1.56,1.246,.516,.321,true)
			_hose(Vector3(.278,.953,.617),.318)
			_boom(Vector3(-.976,1.628,-.466),.728)
		"flush":
			_watch(Vector3(.578,.97,.079),.781)
			_stack(-.101,-.389,.51,.844)
			_hose(Vector3(-.241,.61,.411),.231)
		"boiler":
			_watch(Vector3(.868,1.182,.061),.89)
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
