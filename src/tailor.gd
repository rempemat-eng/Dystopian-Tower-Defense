extends RefCounted
## Common figure block, 0.60 scene units from sole to crown. The local X
## axis is the gaze direction. Section centres follow the skull and spine.
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const LEATHER:=Color("503526")
const EDGE:=Color("936844")
const INK:=Color("242326")
const TIN:=Color("989583")

static func section(b,centre:Vector3,a:Vector3,h:Vector3,profile:Array,paint:Color,steps:=12):
	var side:=a.cross(h)
	var previous:=PackedVector3Array()
	for row in profile:
		var ring:=PackedVector3Array()
		for j in steps:
			var angle:float=(j+.5)*TAU/steps
			ring.append(centre+h*row[0]+a*(row[3]+row[1]*cos(angle))+side*(row[2]*sin(angle)))
		if previous.is_empty():b.cap(ring,paint)
		else:b.band(previous,ring,paint)
		previous=ring
	previous.reverse()
	b.cap(previous,paint)

static func face(b,p:Vector3,x:Vector3,y:Vector3,cloth:Color,style:String,dye:int,board:=false):
	var z:=x.cross(y).normalized()*x.length()
	var skin:Color=[Color("aa694e"),Color("d19166"),Color("7c4b35"),Color("ba7650")][dye%4]
	var u:=x.length()
	var visor:=style=="visor"
	section(b,p,x,y,[[-.053,.019,.019,.016],[-.041,.035,.029,.009],[-.017,.041,.035,.003],[.005,.043,.037,0.],[.029,.041,.037,-.003],[.044,.027,.027,-.004]],skin)
	# A lower lip, angular nose, ears and heavy brow remain distinct in an
	# unlit silhouette. Leather and smoked glass sit on the cheekbones.
	if not visor:
		b.pipe(p+x*.039+y*.009,p+x*.055-y*.022,.006*u,skin.lightened(.06),7,.009*u)
		b.pipe(p+x*.044-y*.032-z*.013,p+x*.044-y*.032+z*.012,.003*u,LEATHER)
		for s in [-1.,1.]:
			var cheek:Vector3=p+x*.035+s*z*.019
			b.pipe(cheek+y*.013-z*.015,cheek+y*.015+z*.015,.006*u,LEATHER)
			b.pipe(p-z*s*.032-y*.009,p-z*s*.041-y*.008,.011*u,skin,9)
			b.pipe(cheek,cheek+x*.012,.018*u,INK,10)
			b.pipe(cheek+x*.012,cheek+x*.014,.014*u,Color("63817d") if not board else Color("9d7144"),10)
			b.pipe(cheek+x*.014+y*.007,cheek+x*.014+y*.007+z*.008,.0024*u,Color("eadbb7"),6)
			b.pipe(cheek-z*.014*s,p-z*s*.039,.006*u,LEATHER,8)
			b.pipe(cheek-y*.024,p+x*.031+s*z*.011-y*.045,.007*u,Color("63453b"),7)
	if board:
		section(b,p,x,y,[[-.064,.032,.026,.021],[-.044,.046,.042,.014],[-.019,.048,.042,.007]],LEATHER)
		for d in [-1.,1.]:
			var vent:Vector3=p+x*.052+z*d*.023-y*.039
			b.pipe(vent-x*.013,vent+x*.008,.016*u,TIN,9)
			b.pipe(vent+x*.008,vent+x*.01,.011*u,INK,9)
			b.beam(p+y*.028+z*d*.04,p+x*.027+y*.033+z*d*.027,.006*u,.008*u,Color("d9c8a0"))
	if visor:
		b.pipe(p-z*.049,p+z*.049,.014*u,TIN,9)
		b.beam(p+x*.052-y*.053,p+x*.069+y*.048,.017*u,.1*u,INK)
		b.pipe(p+x*.065+y*.002-z*.037,p+x*.065+y*.002+z*.037,.012*u,Color("698481"),9)
	if style=="hood":
		section(b,p-x*.021,x,y,[[-.061,.038,.049,0.],[.017,.042,.048,0.],[.047,.044,.04,.013],[.064,.028,.021,.009]],cloth)
		b.pipe(p-y*.059,p-y*.045,.052*u,LEATHER,11)
	var rim:float={"brim":.076,"visor":.055,"cap":.047,"hood":.058,"tin":.058,"rain":.074,"wrap":.046}.get(style,.056)
	section(b,p,x,y,[[.019,rim,rim*.92,.001],[.026,rim,rim*.95,.001],[.03,.049,.044,0.],[.045,.043,.04,-.003],[.058,.027,.025,-.004],[.061,.014,.014,-.004]],cloth,14)
	if style in ["brim","cap"]:
		b.beam(p+x*.061+y*.022+z*.034,p+x*.061+y*.022-z*.034,.049*u,.008*u,cloth.darkened(.27))
	if style in ["tin","visor"]:
		b.pipe(p+y*.037-x*.043,p+y*.057+x*.024,.006*u,TIN,7)
	if style=="wrap":
		b.beam(p-x*.031+y*.026,p-x*.074-y*.019,.014*u,.018*u,cloth.darkened(.13))
	if style=="rain":
		b.beam(p-x*.052+y*.023,p-x*.064-y*.008,.026*u,.094*u,cloth)
	if style=="ear":
		for side in [-1.,1.]:
			b.pipe(p+z*side*.033,p+z*side*.055,.023*u,INK,10)
			b.pipe(p+z*side*.055,p+z*side*.06,.019*u,cloth,10)

static func jacket(b,cloth:Color,accent:Color,width:float):
	var side:=Z*width
	section(b,Vector3.ZERO,X,Y,[[.0,.056,.064*width,0.],[.029,.062,.072*width,0.],[.057,.052,.066*width,0.],[.086,.061,.079*width,.003],[.108,.058,.075*width,-.001],[.151,.066,.099*width,.002],[.174,.052,.092*width,.0],[.193,.046,.052*width,.004]],cloth)
	section(b,Vector3.ZERO,X,Y,[[.029,.064,.078*width,0.],[.053,.063,.075*width,.0]],LEATHER)
	b.block(Vector3(.063,.041,0),Vector3(.013,.021,.032),.004,TIN)
	for s in [-1.,1.]:
		var bag:Vector3=side*s*.08+Vector3(.008,.043,0)
		b.block(bag,Vector3(.052,.05,.024),.009,LEATHER)
		b.block(bag+Y*.014+Z*.008*s,Vector3(.052,.018,.019),.004,EDGE)
		var pocket:Vector3=side*s*.036+Vector3(.059,.122,0)
		b.block(pocket,Vector3(.021,.052,.046),.005,cloth.darkened(.14))
		b.block(pocket+Y*.019+X*.006,Vector3(.024,.015,.048),.002,accent)
		b.pipe(pocket+X*.014+Y*.016,pocket+X*.018+Y*.016,.004,TIN,6)
		var seam:Vector3=Y*.158+side*s*.065
		section(b,seam,Y,Z*s,[[.0,.037,.047,0.],[.015,.042,.041,.0],[.029,.038,.034,-.003],[.045,.029,.028,-.01]],cloth,12)
		b.pipe(Y*.155+side*s*.088,Y*.161+side*s*.106,.036,accent,10,.032)
		b.beam(-X*.043+Y*.059+side*s*.043,-X*.057+Y*.164+side*s*.032,.012,.019,LEATHER)
		for i in 2:
			b.pipe(X*.058+Y*(.066+i*.013),X*.043+side*s*.056+Y*(.083+i*.013),.005,cloth.lightened(.062),6)
	b.pipe(Y*.157,Y*.245+X*.031,.037,Color("955737"),10,.028)
	b.pipe(Y*.165,Y*.196,.055,cloth.darkened(.25),12,.043)
	b.pipe(Y*.183,Y*.207+X*.013,.051,accent.darkened(.33),10,.042)

static func glove(b,sign_z:float):
	# Four separate bent leather fingers. Recess the palm so the negative
	# spaces run past the knuckles, with the thumb opposing the index.
	section(b,Vector3.ZERO,Y,X,[[-.023,.013,.011,-.003],[-.015,.014,.016,-.004],[-.002,.011,.017,-.005],[.006,.008,.014,-.006]],LEATHER,10)
	for i in 4:
		var z:=sign_z*(.015-i*.01)
		var start:=Vector3(-.006,.002,z*.87)
		var arch:=Vector3(.007,.012-[.001,0.,.0009,.003][i],z)
		var tip:=Vector3(.022-.0014*absf(i-1.),.004,z*1.01)
		var curl:=tip+Vector3(-.002,-.012+.001*i,-.001*sign_z)
		var end:=curl+Vector3(-.009,-.004,.0)
		b.pipe(start,arch,.0044,LEATHER,9,.0041)
		b.pipe(arch,tip,.0041,Color("be8954"),9,.00365)
		b.pipe(tip,curl,.00372,Color("845337"),9,.00353)
		b.pipe(curl,end,.00355,Color("94623c"),9,.00319)
		b.pipe(arch.lerp(tip,.19),arch.lerp(tip,.29),.00423,EDGE,8)
	var heel:=Vector3(-.012,-.009,.012*sign_z)
	var knuckle:=Vector3(.0002,-.013,.025*sign_z)
	var end:=Vector3(.014,-.018,.013*sign_z)
	b.pipe(heel,knuckle,.0064,LEATHER,10,.0053)
	b.pipe(knuckle,end,.00541,Color("ba8454"),10,.00447)
	b.pipe(end,end-Z*.01*sign_z,.00451,Color("835234"),9,.00379)
