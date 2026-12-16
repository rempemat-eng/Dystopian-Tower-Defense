extends RefCounted
## Short production runs off the drives. All the stock sits on skids or
## in bunded trays. Leave the front of the sheds open for collection.
const B=preload("res://src/fieldworks.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const OAK=Color("826044")
const IRON=Color("3d4141")
const ZINC=Color("85877c")
const RUST=Color("924e31")
const TAR=Color("29252a")
const SIDES=[-1.,1.]

static func skid(b:B,p:Vector3,w:float,d:float):
	for s:float in SIDES:
		var rail:=p+X*w*.37*s+Y*.036
		b.beam(rail-Z*d*.5,rail+Z*d*.5,.13,.139,IRON)
	var n:=ceili(d/.224)
	for i in n:
		var a:=p+Z*d*((i+.5)/n-.5)+Y*.138
		b.beam(a-X*w*.5,a+X*(w*.5+.022*sin(i*2.3)),d/n-.014,.07,OAK.lightened(.035+.064*cos(4.*i)))
		for s:float in SIDES:
			var pin:=a+X*w*.37*s
			b.pipe(pin+Y*.034,pin+Y*.042,.019,IRON,6)

static func vent(b:B,p:Vector3,w:float):
	# Raised louvred monitor over the hot work bench.
	b.block(p-Y*.093,Vector3(w,.42,.673),.037,IRON)
	for j in 4:
		var vane:=p+Y*(j*.07-.083)+Z*.361
		b.beam(vane-X*w*.46,vane+X*w*.46,.092,.026,ZINC)
	for s:float in SIDES:
		b.block(p+X*w*.48*s,Vector3(.076,.4,.753),.02,RUST)
		var top:=p+Y*.254
		b.quad(top-X*(w*.5+.091),top+X*(w*.5+.091),top+X*(w*.5+.091)+Z*.477*s-Y*.123,top-X*(w*.5+.091)+Z*.477*s-Y*.123,ZINC)
		b.beam(top-X*(w*.5+.098)+Z*.476*s-Y*.122,top+X*(w*.5+.098)+Z*.476*s-Y*.122,.048,.058,IRON)

static func basin(b:B,p:Vector3,r:float,coat:Color,fill:Color):
	b.pipe(p,p+Y*.781,r,coat,24,r*.972)
	for h in [.084,.642,.764]:
		b.pipe(p+Y*h,p+Y*(h+.041),r*(1.02-h*.03),IRON,24)
	b.pipe(p+Y*.801,p+Y*.81,r*.91,fill,24)
	for i in 11:
		var c:=p+X.rotated(Y,i*.571)*r*.955
		b.beam(c+Y*.12,c+Y*.642,.057,.064,coat.darkened(.19))
	for s:float in SIDES:
		var grip:=p+X*r*s+Y*.605
		b.beam(grip-Z*.107,grip+Z*.107,.123,.078,ZINC)
	b.beam(p+Vector3(-.12,.803,.146),p+Vector3(.45,1.092,-.34),.055,.059,OAK)

# A slung cloth skip on a braked bogie. The low handle and flexible
# load leave the drying blinds visible from the south side of the yard.
static func cloth_skip(b:B,p:Vector3,tint:Color):
	for s:float in SIDES:
		var axle:=p+X*(.567*s)+Y*.155
		b.pipe(axle-Z*.516,axle+Z*.516,.037,IRON,8)
		for side:float in SIDES:
			var h:=axle+Z*.445*side
			b.pipe(h-Z*.061,h+Z*.061,.153,TAR,14)
			b.pipe(h-Z*.071,h+Z*.071,.094,ZINC,12)
			b.pipe(h-Z*.081,h+Z*.081,.047,RUST,8)
		var rail:=p+Z*.334*s+Y*.231
		b.beam(rail-X*.804,rail+X*.809,.109,.118,IRON)
		var tip:=rail+Y*.623-X*.961
		b.pipe(rail-X*.698,tip,.035,ZINC)
		if s>0.:b.pipe(tip,tip-Z*.668,.042,OAK)
		var bar:=p+Z*.444*s+Y*.641
		for x in [-.716,.703]:
			b.beam(bar+X*x-Y*.361,bar+X*x+Y*.023,.065,.063,IRON)
		b.beam(bar-X*.778,bar+X*.774,.063,.062,ZINC)
	for i in 8:
		var a:=p+X*(i*.198-.694)+Y*.317
		b.beam(a-Z*.437,a+Z*.437,.189,.068,OAK)
	for j in 4:
		var roll:=p+X*(j*.363-.551)+Y*.519
		var color:Color=[tint,Color("b99e7a"),tint.darkened(.24),Color("4e565b")][j]
		b.pipe(roll-Z*.399,roll+Z*.401,.171,color,15)
		b.pipe(roll+Z*.399,roll+Z*.417,.106,color.lightened(.23),14)
		b.pipe(roll+Z*.417,roll+Z*.42,.041,TAR,9)
	# Folded sample spilling over the near rail, kept above the axle.
	for i in 6:
		var a:=p+Vector3(-.343+.102*i,.712+.032*sin(2.1*i),-.292)
		var hem:=a+Z*.793
		var edge:=hem-Y*(.293+.035*sin(i))
		b.quad(a,a+X*.106,hem+X*.106,hem,tint.lightened(.061*i))
		b.quad(hem,hem+X*.106,edge+X*.106,edge,tint.lightened(.04*i))
		b.beam(edge,edge+X*.108,.013,.023,Color("bea785"))

static func spill(b:B,p:Vector3,stain:Color):
	for j in 3:
		var r:float=[.91,.213,.121][j]
		var q:=p+X*j*.714+Z*(.19*sin(j))
		var ring:=PackedVector3Array()
		for k in 23:
			var a:=k*TAU/23.
			var growth:=r*(1.+.16*sin(3*a+j)+.11*sin(7*a)+.058*cos(9*a))
			ring.append(q+(X*cos(a)+Z*.423*sin(a))*growth)
		b.cap(ring,stain)
		for i in [2,3,4,11,16]:
			b.line(ring[i],ring[i+1],.033,stain.lightened(.182))

static func mill(b:B,store:=Callable()):
	spill(b,Vector3(-13.79,-.017,.478),Color("634443"))
	spill(b,Vector3(.23,-.017,-.815),Color("504854"))
	vent(b,Vector3(-7.184,1.598,5.61),1.65)
	if store.is_valid():b=store.call()
	var dye:=Vector3(11.89,-.021,2.87)
	skid(b,dye,3.55,1.841)
	for j in 3:
		basin(b,dye+Vector3(-1.11+j*1.112,.187,.099*cos(j*4.)),.522 if j!=2 else .421,[RUST,Color("646252"),Color("4d5658")][j],[Color("622938"),Color("333643"),Color("664929")][j])
	# Steam header returns through the back of each vat.
	var a:=dye+Vector3(-1.54,1.12,-.719)
	b.pipe(a-Y*1.128,a,.068,IRON)
	b.pipe(a,a+X*2.66,.065,Color("71604b"))
	for j in 3:
		var q:=a+X*(.43+1.11*j)
		b.pipe(q,q-Y*.55,.044,IRON)
		b.pipe(q-Y*.55,q-Y*.55+Z*.423,.045,IRON)
		b.pipe(q-Y*.112,q+Y*.047,.075,ZINC)
	# Test lengths drying on paired rails in the crook of the switchback.
	if store.is_valid():b=store.call()
	var p:=Vector3(10.973,-.02,-3.74)
	skid(b,p,2.582,1.412)
	for s:float in SIDES:
		var top:=p+X*s*1.161+Y*1.383
		for end:float in SIDES:
			b.beam(top,top+Z*.551*end-Y*1.22,.092,.082,OAK)
	b.pipe(p-X*1.274+Y*1.385,p+X*1.274+Y*1.385,.046,IRON)
	for j in 4:
		var top:=p+X*(j*.548-1.077)+Y*1.453
		var col:Color=[Color("593039"),Color("424b62"),Color("9b6742"),Color("794534")][j]
		for k in 7:
			var l:=top+X*.072*k
			var u:=l+X*.072
			var a0:=l-Y*(.84+.083*cos(j*4.)+.033*sin(3.42*k))+Z*(.21+.06*sin(k*2.4))
			var a1:=u-Y*(.84+.083*cos(j*4.)+.033*sin(3.42*(k+1)))+Z*(.21+.06*sin((k+1)*2.4))
			b.quad(l-Z*.066,u-Z*.066,u+Z*.069,l+Z*.069,col.lightened(.15))
			b.quad(l+Z*.069,u+Z*.069,a1,a0,col.lightened(.067*cos(2.4*k)))
			b.beam(a0,a1,.023,.047,Color("b19874"))
			b.quad(u-Z*.066,l-Z*.066,l-Y*.483-Z*.15,u-Y*.483-Z*.15,col.darkened(.21))

	# The west apron takes empty rollers. Cut lengths await the dye shop
	# between the two return blinds. No stock on the operating side.
	if store.is_valid():b=store.call()
	cloth_skip(b,Vector3(-14.19,-.033,-.487),Color("854439"))
	if store.is_valid():b=store.call()
	cloth_skip(b,Vector3(1.42,-.033,-.243),Color("3f4965"))
	if store.is_valid():b=store.call()
	var tray:=Vector3(-3.462,-.031,-.34)
	skid(b,tray,1.64,1.05)
	for j in 6:
		var core:=tray+Z*((j%3)-1)*.298+Y*(.312+.278*floorf(j/3.))
		b.pipe(core-X*.741,core+X*.713,.144,OAK.lightened(.128*(j%3)),11)
		b.pipe(core-X*.821,core+X*.785,.049,IRON,9)
	for x in [-.51,.479]:
		var tie:Vector3=tray+X*x+Y*.744
		b.beam(tie-Z*.47,tie+Z*.47,.08,.044,IRON)
		for side:float in SIDES:b.beam(tie+Z*.47*side,tie+Z*.5*side-Y*.644,.061,.071,IRON)

	# Pressed offcuts in transit. Leave both surveyed crew sites open.
	if store.is_valid():b=store.call()
	var pack:=Vector3(-8.16,-.031,-.382)
	skid(b,pack,1.122,.862)
	for j in 5:
		var end:=pack+Vector3(.028*sin(j*3.6),.239+j*.126,.021*cos(j*5.))
		var dye_tone:=Color("783934") if j<3 else Color("a37a51")
		b.block(end,Vector3(1.034,.13,.775),.068,dye_tone.lightened(.047*(j%3)),.024*sin(j*3.))
		b.beam(end-X*.406+Z*.389,end+X*.414+Z*.389,.02,.029,dye_tone.darkened(.29))
	for side:float in SIDES:
		var strap:=pack+X*.304*side+Y*.817
		b.beam(strap-Z*.409,strap+Z*.409,.063,.023,TAR)
		for t:float in SIDES:b.beam(strap+Z*.409*t,strap+Z*.419*t-Y*.698,.061,.026,TAR)

	# A short winding stand for taking dyed felt off the next cart.
	if store.is_valid():b=store.call()
	var spindle:=Vector3(4.335,.904,-.34)
	for side:float in SIDES:
		var end:=spindle+X*.632*side
		var sole:=end-Y*.875
		b.beam(sole-Z*.521,sole+Z*.521,.132,.118,IRON)
		for t:float in SIDES:b.beam(sole+Z*.45*t,end,.084,.108,OAK)
		b.block(end,Vector3(.161,.202,.25),.04,IRON)
	b.pipe(spindle-X*.775,spindle+X*.839,.064,ZINC,10)
	b.pipe(spindle-X*.538,spindle+X*.538,.298,Color("495265"),18)
	for side:float in SIDES:
		var rim:=spindle+X*.522*side
		b.pipe(rim,rim+X*.032*side,.326,RUST,18)
	var crank:=spindle+X*.813
	var tip:=crank+Vector3(0,-.151,.228)
	b.beam(crank,tip,.051,.054,IRON)
	b.pipe(tip,tip+X*.178,.047,OAK,8)
	var hem:=spindle+Z*.302
	b.quad(hem-X*.493,hem+X*.493,hem+Vector3(.493,-.594,.11),hem+Vector3(-.493,-.594,.11),Color("525c70"))
	b.beam(hem+Vector3(-.496,-.59,.11),hem+Vector3(.496,-.59,.11),.033,.052,Color("b99971"))

static func canal(b:B,store:=Callable()):
	vent(b,Vector3(8.452,1.631,-4.42),1.34)
	if store.is_valid():b=store.call()
	var p:=Vector3(5.031,-.038,-2.53)
	skid(b,p,1.693,2.63)
	for s:float in SIDES:
		basin(b,p+Z*.613*s+Y*.178,.538,Color("615448"),TAR)
	# Hemp is tensioned between the iron jaws before the rope is laid up.
	if store.is_valid():b=store.call()
	var bed:=Vector3(11.634,-.023,7.028)
	skid(b,bed,4.081,1.244)
	for s:float in SIDES:
		var foot:=bed+X*1.772*s
		for end:float in SIDES:
			b.beam(foot+Y*1.089,foot+Y*.157+Z*.502*end,.097,.121,RUST)
		b.pipe(foot+Y*.946-X*.138,foot+Y*.946+X*.138,.316,IRON,16)
		b.pipe(foot+Y*.946-X*.16,foot+Y*.946+X*.16,.199,ZINC,12)
		b.pipe(foot+Y*.946,foot+Y*.946+X*.248*s,.08,TAR,10)
	for j in 5:
		var end:=bed+Y*(.946+.132*sin(j*1.257))+Z*(.132*cos(j*1.257))
		var mid:=end-Y*(.188+.06*sin(j*2.))
		for s:float in SIDES:
			b.pipe(mid,end+X*1.64*s,.042,Color("b38a58").darkened(.11*(j%3)))
	# Pair of hemp hanks waiting to go on the winding drums.
	if store.is_valid():b=store.call()
	var stock:=Vector3(14.59,-.029,-1.126)
	skid(b,stock,2.513,1.356)
	for n in 2:
		for i in 6-n*2:
			var center:=stock+Vector3(-.61+1.26*n,.228+i*.097,0)
			for k in 14:
				b.pipe(center+X.rotated(Y,k*TAU/14)*.463,center+X.rotated(Y,(k+1)*TAU/14)*.463,.06,Color("997649").darkened(.07*(i%2)),7)
		for s:float in SIDES:
			var tie:=stock+X*(-.61+1.26*n)+Z*.46*s
			b.beam(tie+Y*.171,tie+Y*(.772-.194*n),.079,.144,IRON)

static func dock(b:B,store:=Callable()):
	vent(b,Vector3(5.707,3.26,-8.646),2.04)
	# Keel blocks and replacement pipe spools await the derrick. Keep the
	# bollards, railway, safety stripe and both approach roads clear.
	if store.is_valid():b=store.call()
	var p:=Vector3(11.382,-.026,5.055)
	skid(b,p,3.467,1.376)
	for row in 3:
		var c:=p+Y*(.471 if row!=1 else .885)+Z*(row-1)*.281
		for s:float in SIDES:
			var end:=c+X*(1.413+.066*row)*s
			b.pipe(c,end,.21,[Color("6f736d"),Color("985337"),Color("446062")][row],16)
			b.pipe(end-X*s*.062,end,.272,IRON,18)
			b.pipe(end,end+X*s*.014,.152,TAR,14)
	for s:float in SIDES:
		var o:=p+X*1.169*s
		for face:float in SIDES:
			b.beam(o+Z*.566*face+Y*.17,o+Z*.566*face+Y*.667,.102,.102,RUST)
			b.beam(o+Z*.55*face+Y*.657,o+Y*1.117,.086,.047,TAR)
	# Patch plates on a sloping trestle, outside the sweep of the lift.
	if store.is_valid():b=store.call()
	p=Vector3(.091,-.019,-.58)
	skid(b,p,1.198,1.381)
	for s:float in SIDES:
		for face:float in SIDES:
			b.beam(p+X*.407*s+Y*.94,p+X*.407*s+Y*.171+Z*.392*face,.064,.065,IRON)
	for i in 5:
		var c:=p+Z*(.063*i+.041)+Y*.954
		b.beam(c+Z*.366-Y*.744,c,1.122-.033*i,.055,[RUST,IRON,ZINC,IRON,Color("576c68")][i])
	if store.is_valid():b=store.call()
	for j in 3:
		var base:=Vector3(4.522+.619*j,-.02,-2.13+.113*sin(j))
		b.block(base+Y*.066,Vector3(.565,.164,.883),.036,IRON)
		for k in 3+j%2:
			var layer:=base+Y*(.197+.142*k)
			b.beam(layer-Z*.379,layer+Z*.379,.437,.141,OAK.darkened(.087*((k+j)%3)))
		b.block(base+Y*(.591+.142*(j%2)),Vector3(.417,.064,.699),.021,ZINC)

static func thaw(b:B,store:=Callable()):
	# Maintenance sledge between the ponds. Frost on the spare lagging,
	# paired runner marks behind it. Keep the clear snow at the two plots.
	if store.is_valid():b=store.call()
	var p:=Vector3(-5.526,-.065,-3.347)
	var rim:=Color("c9d0ce")
	for s:float in SIDES:
		var shoe:=p+Z*.392*s
		b.beam(shoe-X*1.199,shoe+X*.993,.105,.101,IRON)
		b.beam(shoe+X*.96,shoe+X*1.273+Y*.247,.105,.077,IRON)
		b.beam(shoe+X*1.272+Y*.247,shoe+X*1.097+Y*.32,.069,.056,IRON)
		for end:float in [-.881,.825]:
			var lug:=shoe+X*end
			b.beam(lug,lug+Y*.22,.098,.144,RUST)
		for i in 11:
			var mark:=shoe-X*(1.221+.244*i)-Z*.003*i*i+Y*.041
			b.line(mark,mark-X*.232-Z*(.006*i),.063,Color("919a9a"))
	for i in 10:
		var plank:=p+X*(i-4.5)*.212+Y*.236
		b.beam(plank-Z*.531,plank+Z*.531,.201,.071,OAK)
	for j in 3:
		var roll:=p+Z*(j-1)*.233+Y*(.493 if j!=1 else .872)
		b.pipe(roll-X*.893,roll+X*.89,.218,[RUST,Color("b5a283"),IRON][j],18)
		b.beam(roll-X*.835+Y*.209,roll+X*.881+Y*.209,.154,.044,rim)
	for s:float in SIDES:
		var strap:=p+X*s*.651
		for side:float in SIDES:
			b.beam(strap+Z*side*.502+Y*.226,strap+Z*side*.49+Y*.681,.079,.046,TAR)
			b.beam(strap+Z*side*.49+Y*.681,strap+Y*1.161,.079,.046,TAR)
