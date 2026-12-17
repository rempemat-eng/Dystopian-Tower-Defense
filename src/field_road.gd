extends RefCounted
## Road gang. The tow and hose stay on the working side of their skids.
## The hinged tools are racked, not phantom extra shots or active targets.
const Metal=preload("res://src/quarry_mesh.gd")
const Mount=preload("res://src/field_mount.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const IRON=Color("383838")
const STEEL=Color("837e70")
const ZINC=Color("bdbba8")
const RUBBER=Color("25282a")
const ENAMEL=Color("436560")
const BRASS=Color("b8823e")
const EDGE=Color("e1ce99")
const OXIDE=Color("744838")
const LEAD=Color("c3762f")
const DARK=Color("564438")
const SIDES=[-1.,1.]

static func add(post:Node3D,job:String,stage:int,branch:int):
	if stage<2:return
	var b:=Metal.new()
	match job:
		"comb":_strip(b,stage,branch)
		"winch":_recovery(b,stage,branch)
		"standpipe":_monitor(b,stage,branch)
		"gang":_cutters(b,stage,branch)
		"grit":_gritter(b,stage,branch)
		_:return
	var key:="Road_"+job+str(mini(3,stage))+(str(branch) if stage>=5 else "")
	Mount.part(post,post,b,key)

# Two tie bars key each carrier to the two rails of its original skid.
static func _bed(b,s:float)->Vector3:
	var p:=Vector3(s*.846,.143,0)
	for k:float in SIDES:
		var toe:=p+Z*(.316*k)-Y*.076
		b.beam(toe-X*s*.39,toe+X*s*.092,.094,.088,IRON)
		b.block(toe,Vector3(.16,.13,.135),.017,DARK)
		b.pipe(toe+X*s*.079,toe+X*s*.093,.029,BRASS,6)
	b.block(p,Vector3(.211,.076,.799),.012,STEEL)
	b.block(p+X*s*.106,Vector3(.018,.079,.792),.004,IRON)
	for k:float in SIDES:
		var lug:=p+Z*(.361*k)+Y*.036
		b.pipe(lug,lug+Y*.017,.03,ZINC,6)
	return p+Y*.038

static func _bow(b,p:Vector3,r:float,from:float,to:float,width:float,coat:Color,face:=Z,n:=16):
	var a:=p+X.rotated(face,from)*r
	for i in n:
		var c:=p+X.rotated(face,lerpf(from,to,(i+1.)/n))*r
		b.pipe(a,c,width,coat,8)
		if i<n-1:b.pipe(c-(c-a)*.15,c+(c-a)*.15,width*1.03,coat,8)
		a=c

static func _wheel(b,p:Vector3,r:float,paint:Color):
	_bow(b,p,r,0.,TAU,.026,paint)
	for j in 5:
		var end:=p+X.rotated(Z,j*TAU/5.)*r
		b.beam(p,end,.029,.043,paint.lightened(.12))
		b.pipe(end-Z*.031,end+Z*.031,.018,STEEL)
	b.pipe(p-Z*.058,p+Z*.087,r*.234,IRON,12)
	b.pipe(p+Z*.082,p+Z*.096,r*.167,BRASS,6)

static func _gauge(b,p:Vector3,r:float):
	b.pipe(p-Z*.065,p+Z*.022,r,IRON,16)
	b.pipe(p+Z*.022,p+Z*.036,r*1.025,BRASS,18)
	p+=Z*.037
	b.pipe(p,p+Z*.006,r*.873,EDGE,18)
	for j in 9:
		var a:=X.rotated(Z,j*.423-.12)
		b.beam(p+a*r*.68+Z*.008,p+a*r*.83+Z*.008,.012,.009,OXIDE if j<2 else IRON)
	b.beam(p-X*r*.117+Z*.011,p+(X*.47+Y*.342)*r+Z*.011,.021,.011,IRON)
	b.pipe(p,p+Z*.019,r*.127,IRON,10)

static func _monitor(b,stage:int,branch:int):
	# The gauge pair taps the existing feed under the turning head.
	var base:=_bed(b,1.)
	var tee:=base+Y*.158+Z*.314
	b.pipe(base+Z*.314,tee,.066,IRON,10)
	b.pipe(base+Z*.314,base+Z*.314-X*.324,.055,ENAMEL,10)
	b.pipe(tee-X*.113,tee+X*.077,.077,ENAMEL,14)
	b.pipe(tee-X*.097,tee-X*.056,.103,BRASS,12)
	b.pipe(tee-Z*.136,tee+Z*.136,.053,ENAMEL,12)
	for k:float in SIDES:
		var port:=tee+Z*k*.131
		var head:=port+Y*(.259 if k>0 else .493)
		b.pipe(port,head,.035,BRASS,10)
		b.pipe(port+Y*.089,port+Y*.136,.052,ZINC,6)
		_gauge(b,head,.144 if k>0 else .112)
	if stage<3:return
	# Cranked booster, finned cylinder, coupling and priming pipe.
	var foot:=_bed(b,-1.)
	var shaft:=foot+Y*.269+Z*.164-X*.061
	b.block(shaft-Y*.145,Vector3(.184,.262,.354),.031,ENAMEL)
	b.pipe(shaft-Z*.315,shaft+Z*.156,.111,ENAMEL,16)
	for j in 5:
		var fin:=shaft-Z*(.105+j*.04)
		b.pipe(fin,fin+Z*.023,.127,STEEL,14)
	_wheel(b,shaft+Z*.178-X*.063,.194,LEAD)
	var head:=shaft-Z*.017+Y*.331
	b.pipe(shaft-Z*.017,head,.097,STEEL,12)
	b.pipe(head-Y*.041,head+Y*.053,.122,BRASS,8)
	b.pipe(head,head-X*.106,.043,ENAMEL,8)
	b.pipe(head-X*.106,foot-X*.115-Z*.017,.043,ENAMEL,8)
	b.pipe(shaft,shaft+X*.071,.061,IRON)
	if stage<5:return
	var port:=base-Z*.274
	if branch==0:
		# Standby pressure hose folded between the two service unions.
		# Keep the return bend outside the full sweep of the nozzle.
		var rack:=port+X*.153-Z*.054
		var top:=rack+Y*.899
		var run:=Vector3(.802,0.,-.598).normalized()
		var hinge:=run.cross(Y)
		var r:=.16
		b.pipe(port-Z*.135,port+Z*.135,.06,ENAMEL,12)
		for k:float in SIDES:
			var joint:=port-Z*k*.132
			var fold:=rack+run*r*k+Y*.531
			b.pipe(joint,joint+Y*.149,.074,ENAMEL,12)
			b.pipe(joint+Y*.108,joint+Y*.159,.085,BRASS,12)
			b.pipe(joint+Y*.154,fold,.055,Color("b89557"),12)
			b.pipe(fold,top+run*r*k,.055,Color("b89557"),12)
			b.pipe(fold-Y*.021,fold+Y*.023,.064,IRON,12)
		for j in 14:
			var a:=top+run.rotated(hinge,PI*j/14.)*r
			var c:=top+run.rotated(hinge,PI*(j+1)/14.)*r
			b.pipe(a,c,.055,Color("b89557"),12)
		b.beam(top-Y*.366-run*r,top-Y*.366+run*r,.072,.043,BRASS)
		b.pipe(tee-Z*.123,port+Z*.132+Y*.087,.05,ENAMEL,10)
	else:
		# Backwash return runs in a short steel sleeve below the branching drum.
		port=Vector3(.36,.157,-.845)
		b.beam(port,base-Z*.283,.092,.08,IRON)
		b.pipe(port,port+Z*.46,.054,ENAMEL)
		b.block(port-Y*.079,Vector3(.156,.153,.142),.022,STEEL)
		# A pair of elbows moves the screen away from the twin nozzle.
		var elbow:=port+Y*.35
		var riser:=port+Y*.56+X*.06-Z*.171
		b.pipe(port,elbow,.094,ENAMEL,12)
		b.pipe(elbow,riser,.094,ENAMEL,12)
		b.pipe(riser,riser+Y*.237,.094,ENAMEL,12)
		for collar:Vector3 in [port+Y*.156,riser+Y*.013]:
			b.pipe(collar,collar+Y*.043,.126,BRASS,10)
		port=riser
		b.pipe(port+Y*.207,port+Y*.679,.135,IRON,18,.171)
		for j in 13:
			var ray:=X.rotated(Y,TAU*j/13.)
			b.beam(port+Y*.206+ray*.138,port+Y*.684+ray*.174,.021,.024,ZINC)
		for i in 4:
			var hoop:=port+Y*(.183+i*.162)
			b.pipe(hoop,hoop+Y*.034,.161+i*.012,LEAD if i==3 else STEEL,16)
		b.pipe(port+Y*.697,port+Y*.734,.183,ENAMEL,16,.122)
		b.pipe(port+Y*.732,port+Y*.786,.037,BRASS,6)

static func _strip(b,stage:int,branch:int):
	# Transport cassettes store replacement teeth outboard of the active strip.
	var base:=_bed(b,1.)
	for k:float in SIDES:
		var leg:=base+Z*(.168+k*.149)
		b.beam(leg,leg+Y*.552,.041,.047,IRON)
	for j in 3:
		var shelf:=base+X*.048+Y*(.054+j*.167)+Z*.153
		b.block(shelf,Vector3(.189,.082,.319),.019,LEAD if j!=1 else DARK)
		for i in 4:
			var tip:=shelf+Z*(i-.5*3)*.081
			b.pipe(tip+Y*.035,tip+Y*.154+X*.049,.031,ZINC,7,.004)
			b.pipe(tip+X*.089,tip+X*.103,.019,IRON,6)
	if stage<3:return
	var low:=base+X*.081-Z*.213+Y*.127
	var high:=low-Z*.171+Y*.653
	for k:float in SIDES:
		var rib:=X*k*.073
		b.beam(low-Y*.113+rib,high+rib,.072,.061,STEEL)
		var shift:=Z*(k*.102)
		b.beam(low+shift,high+shift,.044,.045,IRON)
		for i in 9:
			var p:=low.lerp(high,(i+.5)/9.)+shift
			b.pipe(p-X*.032,p+X*.034,.019,BRASS,8)
	for p:Vector3 in [low,high]:
		b.pipe(p-X*.089,p+X*.089,.121,LEAD,12)
		b.pipe(p-X*.119,p+X*.125,.053,IRON,8)
		b.pipe(p+X*.124,p+X*.145,.033,ZINC,6)
	b.beam(base+Z*.034,high-Y*.179,.047,.041,STEEL)
	if stage<5:return
	var fork:=_bed(b,-1.)+Z*.149
	if branch==0:
		for k:float in SIDES:
			var shoe:=fork+Z*k*.141
			b.pipe(shoe,shoe+Y*.666,.056,IRON)
			b.pipe(shoe+Y*.088,shoe+Y*.591,.094,RUBBER,14)
			for d in [.061,.55]:
				b.pipe(shoe+Y*d,shoe+Y*(d+.061),.117,LEAD,14)
		b.block(fork+Y*.649,Vector3(.126,.052,.386),.022,STEEL)
	else:
		var spine:=fork+Y*.437
		b.beam(fork,spine,.121,.146,IRON)
		for k:float in SIDES:
			var dog:=spine+Z*.208*k+Y*.21
			b.beam(spine,dog,.117,.106,OXIDE)
			b.beam(dog,dog-Z*k*.067+Y*.206,.112,.124,ZINC)
			b.pipe(dog-X*.077,dog+X*.067,.047,BRASS,8)
		b.pipe(spine-X*.097,spine+X*.074,.087,STEEL,10)

# Pinned jaw and keeper. The line wraps over the upper pulley,
# leaving a real return run on the other side of the block.
static func _hook(b,p:Vector3,r:float,coat:Color):
	b.pipe(p+Y*.024,p-Y*r*.9,.039,STEEL,10)
	b.pipe(p-Y*r*.4,p-Y*r*.93,.058,coat,10)
	_bow(b,p-X*r-Y*r*.88,r,0.,-PI*1.12,.033,ZINC)
	b.beam(p-X*r*2.-Y*r*.6,p-Y*r*1.22,.018,.02,BRASS)

static func _recovery(b,stage:int,branch:int):
	var carrier:=_bed(b,1.)
	var top:=carrier+Y*.972+Z*.022
	for k:float in SIDES:
		b.beam(carrier+Z*k*.306,top,.064,.062,STEEL)
		b.pipe(top+X*.103+Z*k*.096,top+X*.103+Z*k*.096-Y*.389,.024,RUBBER)
	b.pipe(top-X*.095,top+X*.103,.079,BRASS,12)
	b.pipe(top+X*.073,top+X*.135,.112,IRON,14)
	var pulley:=top+X*.103-Y*.396
	b.pipe(pulley-X*.051,pulley+X*.051,.108,IRON,14)
	for k:float in SIDES:
		var cheek:=pulley+X*k*.066
		b.pipe(cheek-X*.016,cheek+X*.016,.142,LEAD,12)
		b.beam(cheek,cheek-Y*.222,.135,.045,LEAD)
	b.pipe(pulley-X*.107,pulley+X*.107,.041,STEEL,6)
	_hook(b,pulley-Y*.17,.095,STEEL)
	if stage<3:return
	# Ribbed brake drum and handwheel on the dead side of the tow.
	var foot:=_bed(b,-1.)
	var hub:=foot+Y*.31
	b.block(foot+Y*.119,Vector3(.168,.212,.377),.019,IRON)
	b.pipe(hub-Z*.147,hub+Z*.171,.173,OXIDE,18)
	for i in 4:
		var rim:=hub-Z*(.139-i*.065)
		b.pipe(rim,rim+Z*.019,.192,STEEL,16)
	_wheel(b,hub+Z*.185,.236,BRASS)
	b.pipe(hub,hub+X*.196,.067,IRON,8)
	if stage<5:return
	if branch==0:
		var block:=foot+Y*.83-Z*.156
		for k:float in SIDES:
			var rail:=foot+Z*(k*.114-.156)
			b.beam(rail,rail+Y*1.319,.048,.051,STEEL)
		b.block(block+Y*.484,Vector3(.172,.1,.322),.02,IRON)
		for i in 4:
			var weight:=block-Y*.074+Y*.103*i
			b.block(weight,Vector3(.212,.094,.294),.018,LEAD if i==3 else DARK.lightened(i*.07))
			b.block(weight+Z*.15,Vector3(.125,.031,.012),.003,ZINC)
		b.pipe(block+Y*.22,block+Y*.504,.026,IRON)
		b.pipe(block+Y*.523,block+Y*.575,.057,BRASS,8)
	else:
		var upright:=carrier-Z*.329
		var dog:=upright+Y*1.53
		b.pipe(upright,dog,.051,STEEL)
		b.beam(top,dog,.076,.062,IRON)
		b.beam(dog-X*.088,dog+X*.139,.093,.092,LEAD)
		b.pipe(dog+X*.087,dog+X*.087-Y*.413,.018,RUBBER)
		_hook(b,dog+X*.087-Y*.393,.147,LEAD)

static func _cutters(b,stage:int,branch:int):
	# A spring shear with its power ram above the guarded mouth.
	var base:=_bed(b,1.)
	var pivot:=base+Y*.637+Z*.156+X*.113
	b.beam(base,pivot,.137,.101,IRON)
	for k:float in SIDES:
		var ear:=pivot+X*k*.125+Y*.32
		b.beam(pivot-X*k*.082-Y*.218,ear,.085,.053,LEAD)
		b.beam(ear,ear-X*k*.089+Y*.133,.097,.044,ZINC)
		b.pipe(ear,ear-X*k*.101-Y*.028,.031,STEEL)
	b.pipe(pivot-Z*.066,pivot+Z*.081,.119,STEEL,10)
	b.pipe(pivot+Z*.079,pivot+Z*.11,.048,BRASS,8)
	b.pipe(pivot+Y*.29-X*.132,pivot+Y*.29+X*.012,.052,IRON)
	if stage<3:return
	var foot:=_bed(b,-1.)
	var axle:=foot+Y*.728+Z*.144-X*.121
	for k:float in SIDES:b.beam(foot+Z*k*.244,axle,.083,.072,STEEL)
	b.pipe(axle-Z*.23,axle+Z*.103,.061,IRON)
	_wheel(b,axle+Z*.119,.182,LEAD)
	var handle:=axle-X*.139+Z*.153-Y*.11
	b.beam(axle+Z*.169,handle,.045,.042,IRON)
	b.pipe(handle,handle+Z*.104,.035,BRASS)
	b.beam(axle,axle+X*.129+Y*.079,.113,.063,IRON)
	if stage<5:return
	var arm:=base-Z*.311+Y*2.019+X*.051
	b.beam(base-Z*.311,arm,.069,.091,IRON)
	b.beam(arm-Y*.316,arm-X*.12,.082,.064,STEEL)
	b.beam(arm,arm-X*.127,.105,.092,IRON)
	if branch==0:
		var housing:=arm-Y*.33
		b.block(housing,Vector3(.188,.559,.186),.03,OXIDE)
		for j in 4:
			b.block(housing-Y*(j-.5)*.071,Vector3(.21,.038,.213),.008,STEEL)
		b.pipe(housing+Y*.284,housing+Y*.411,.065,BRASS,8)
		var pad:=arm+Y*.115
		b.beam(pad-X*.122,pad+X*.127,.137,.082,LEAD)
		b.beam(pad-X*.107,pad-X*.079+Y*.125,.145,.081,ZINC)
	else:
		b.beam(arm,arm+Z*.613,.091,.066,LEAD)
		for i in 2:
			var grab:=arm+Z*(.199+i*.344)
			b.pipe(grab,grab-Y*.233,.045,STEEL)
			_hook(b,grab+X*.09-Y*.233,.095,LEAD)
			b.beam(grab-Y*.21,grab+X*.108-Y*.21,.053,.081,IRON)

static func _gritter(b,stage:int,branch:int):
	# A second open hopper empties into the liner below the existing tray.
	var bed:=_bed(b,1.)
	var low:=bed+Y*.299+Z*.14
	var hi:=low+Y*.576
	for k:float in SIDES:b.beam(bed+Z*(.162+k*.145),hi+Z*k*.196,.057,.043,IRON)
	b.block(low-Y*.028,Vector3(.141,.148,.183),.012,DARK)
	b.beam(low,low-X*.037-Y*.264,.118,.078,STEEL)
	b.pipe(bed+Z*.14,bed-X*.268+Z*.14,.05,STEEL)
	b.band(b.rim(low,.081,.077,.023,0.),b.rim(hi,.142,.251,.046,0.),LEAD)
	b.band(b.rim(hi,.142,.251,.046,0.),b.rim(hi+Y*.054,.157,.265,.046,0.),STEEL)
	b.cap(b.rim(hi+Y*.036,.15,.257,.038,0.),Color("bb9f74"))
	for i in 13:
		var p:=hi+Y*.04+X*.091*cos(3.7*i)+Z*.202*sin(4.*i)
		b.pipe(p-Y*.02,p+Y*(.018+.003*(i%5)),.034,EDGE.darkened((i%4)*.09),5,.019)
	if stage<3:return
	# Stamped buckets on an endless feed chain.
	var tail:=_bed(b,-1.)
	var start:=tail+Y*.109+Z*.131
	var head:=start+Y*1.176-Z*.093
	for k:float in SIDES:
		var shift:=X*k*.098
		b.beam(start+shift,head+shift,.117,.039,STEEL)
		b.pipe(head+shift,head+shift+X*k*.036,.095,IRON,10)
	b.beam(tail-Z*.311,head-Y*.174,.061,.043,IRON)
	for side:Vector3 in [start,head]:b.pipe(side-X*.121,side+X*.121,.074,LEAD,12)
	for i in 8:
		var cup:=start.lerp(head,(i+.48)/8.)+Z*.038
		b.block(cup,Vector3(.173,.116,.124),.014,BRASS if i%3 else OXIDE)
		b.block(cup+Y*.035,Vector3(.18,.018,.139),.004,ZINC)
	b.beam(head,head+X*.111-Y*.176,.132,.061,IRON)
	if stage<5:return
	var rear:=bed-Z*.283
	if branch==0:
		# The feed auger lifts the salt clear of the hopper lip.
		var spinner:=rear+Y*1.416+X*.159
		var auger:=spinner+Z*.389
		b.pipe(hi,auger+Y*.158,.076,IRON,10)
		b.pipe(auger+Y*.096,auger+Y*.189,.097,BRASS,12)
		b.pipe(rear,spinner,.056,STEEL)
		b.pipe(spinner-Y*.174,spinner-Y*.052,.108,ENAMEL,10)
		b.pipe(spinner,spinner+Y*.041,.203,STEEL,18)
		for i in 5:
			b.beam(spinner+Y*.068,spinner+Y*.068+X.rotated(Y,i*TAU/5.)*.19,.035,.051,LEAD)
		b.pipe(spinner,spinner+Y*.106,.052,IRON,8)
		b.beam(auger+Y*.164,spinner+Z*.07+Y*.125,.103,.048,ZINC)
	else:
		var stove:=rear+Y*.272+X*.05
		b.block(rear+Y*.031,Vector3(.199,.103,.205),.016,IRON)
		b.block(stove,Vector3(.269,.454,.29),.04,OXIDE)
		for i in 4:b.block(stove+X*.136+Y*(i-1.5)*.062,Vector3(.021,.028,.208),.009,IRON)
		b.pipe(stove+Y*.211,stove+Y*1.158,.086,IRON,12)
		for i in [.314,.722,.991]:
			b.pipe(stove+Y*i,stove+Y*(i+.049),.097,BRASS,12)
		b.pipe(stove+Y*1.15,stove+Y*1.207,.147,STEEL,12,.066)
