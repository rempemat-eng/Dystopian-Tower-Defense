extends "res://test/dry_road/stamp.gd"
## Ropewalk back shift. This script also imports its own AO mesh book.
## Required keys are block and pinch. Local +X points towards the road
## or in the direction of travel. Towers rotate about the installation.
const FILE:="res://test/frontier/return/lock_kit.res"
const KEYS:=["pinch","block","block20","block21","block30","block31"]
const UNIT:=.415

static func model(key:String,level:=1,branch:=-1)->Node3D:
	var book:Resource=load(FILE)
	var fleet=load("res://src/trial_fleet.gd")
	var job:=key
	if key=="block" and level>1:job="block%d%d"%[level,branch]
	var frame:=Node3D.new()
	frame.name=job
	frame.set_meta("issued",book)
	var stock=fleet.Bed.new()
	stock.assemble(book.get_meta("kit")[job])
	stock.name="Bed"
	frame.add_child(stock)
	var u:float=1.42/stock.limits.size.x if key=="pinch" else UNIT
	var pivot:float=stock.limits.get_center().x if key=="pinch" else .0
	stock.transform=Transform3D(fleet.FACE.scaled(Vector3.ONE*u),Vector3(pivot,-stock.limits.position.y,0.)*u)
	stock.finish(2,0.,0.)
	return frame

class Yard extends "res://test/dry_road/finals/carrier.gd":
	const VERDIGRIS:=Color("33736e")
	const HEMP:=Color("b79160")
	const WOOD:=Color("8b5838")
	const FOLD:=Color("77613b")
	const DOOR:=Color("983f27")
	const SHELL:=Color("ada68f")
	const WHITE:=Color("decda1")
	const OIL:=Color("312a26")

	func slip(o:Vector3,w:float,c:Color):
		# The replaceable rubber timbers stand proud of a dry enamel rail.
		box(o,Vector3(.218,.798,w),IRON,.049)
		box(o-X*.093,Vector3(.107,.642,w-.027),SHELL,.031)
		for j in floori(w/.33):
			var cut:=o-X*.154+Z*((j-.5*(floori(w/.33)-1))*.313)
			p.quad(cut-Y*.316-Z*.127,cut+Y*.316+Z*.05,cut+Y*.316+Z*.194,cut-Y*.316+Z*.021,c)
		for h:float in S:
			var cheek:=o+Z*(w*.5-.072)*h
			pipe(cheek+Y*.309,cheek+Y*.523,.046,BAR,9)
			for k:float in S:nut(cheek-X*.147+Y*.233*k,-X,.032)
			box(cheek+Y*.522,Vector3(.167,.131,.181),DOOR)
		for y:float in S:
			var a:=o+Y*.384*y-X*.073
			beam(a-Z*w*.49,a+Z*w*.49,.119,.066,WOOD)

	func arrestor(x:float,width:float,colour:Color):
		var crown:=Vector3(x,1.121,0.)
		var first:=p.verts.size()
		slip(crown,width,colour)
		for s:float in S:
			var w:=Z*s
			var front:=crown-Y*.677+w*.646
			var back:=front+X*.468
			box(front+X*.233,Vector3(.731,.149,.312),IRON)
			beam(front,front+Y*1.019,.155,.16,WOOD)
			beam(back,front+Y*.879,.117,.125,STEEL)
			nut(front+w*.102+Y*.194,w,.064)
			for shoe:Vector3 in [front-X*.047,back]:
				pipe(shoe-Y*.073-w*.17,shoe-Y*.073+w*.168,.114,SOOT,16)
				pipe(shoe-Y*.073+w*.113,shoe-Y*.073+w*.188,.121,STEEL,16)
				nut(shoe-Y*.073+w*.194,w,.053)
			pipe(crown+X*.173+w*.711,crown-X*.123+w*.711,.167,IRON,16)
			pipe(crown-X*.126+w*.711,crown-X*.196+w*.711,.144,OIL,16)
		joint(first,"sled",crown)

	func drum(o:Vector3):
		var start:=p.verts.size()
		for i in 11:
			var pt:=o+Z*(i-5)*.072
			pipe(pt-Z*.035,pt+Z*.035,.29,WOOD if i%3 else HEMP,18)
		for s:float in S:
			var side:=o+Z*.429*s
			pipe(side-Z*.041,side+Z*.04,.394,VERDIGRIS,24)
			pipe(side,side+Z*.059*s,.326,TAR,20)
			for i in 6:
				var end:=side+X.rotated(Z,TAU*i/6.)*.336
				beam(side+Z*.077*s,end+Z*.077*s,.067,.071,GOLD)
			pipe(side,side+Z*.633*s,.084,STEEL,10)
		var hub:=o-Z*1.094
		pipe(hub-Z*.032,hub+Z*.03,.507,IRON,32)
		pipe(hub-Z*.049,hub-Z*.031,.41,WOOD,32)
		hoop(hub-Z*.061,Z,.454,.039,STEEL,32)
		for j in 20:
			var v:=X.rotated(Z,TAU*j/20.)
			var t:=v.cross(Z)
			var root:=hub+v*.492
			beam(root-t*.036,root+v*.083+t*.013,.076,.085,STEEL if j%5 else SIGNAL)
			if not j%4:
				beam(hub-Z*.063,hub+v*.452-Z*.063,.051,.066,RUST)
				nut(hub+v*.322-Z*.107,-Z)
		pipe(hub-Z*.16,hub+Z*.106,.151,SIGNAL,14)
		nut(hub-Z*.163,-Z,.082)
		joint(start,"spool",o,.29)
		# The stop dog pivots from the outside cheek.
		beam(hub+X*.384+Y*.381,hub+X*.589-Y*.377,.09,.12,RUST)
		nut(hub+X*.554-Z*.06-Y*.247,-Z,.059)

	const TAR:=Color("242522")
	func gauge(pivot:Vector3,large:bool):
		var r:=.53 if large else .296
		pipe(pivot+Z*.104,pivot-Z*.026,r,IRON,36)
		pipe(pivot-Z*.006,pivot-Z*.063,r*.954,SAND,36)
		pipe(pivot-Z*.065,pivot-Z*.073,r*.863,WHITE,36)
		hoop(pivot-Z*.059,Z,r*.903,.027,COPPER,24)
		for j in 21:
			var v:=Y.rotated(Z,-2.358+j*.236)
			var a:=pivot+v*.782*r-Z*.083
			beam(a,a-v*r*(.081 if j%5 else .213),.016,.025,INK if j<16 else DOOR)
		var start:=p.verts.size()
		beam(pivot+X*r*.154-Z*.104,pivot-X*r*.539+Y*r*.408-Z*.104,.022,.031,DOOR)
		nut(pivot-Z*.119,-Z,.043)
		joint(start,"needle",pivot)

	func block(level:int,branch:int):
		var pair:=branch==0 and level==3
		for j in 8:
			var tie:=Vector3(-1.623+.459*j,.083,0.)
			var width:=1.032 if j<4 else 1.356
			beam(tie-Z*width,tie+Z*width,.315,.166,WOOD if j%3 else CUT)
			for s:float in S:
				var lug:=tie+Y*.091+Z*s*.797
				box(lug,Vector3(.171,.046,.154),IRON,.01)
				nut(lug+Y*.021,Y,.036)
		for s:float in S:
			var foot:=Vector3(.0,.189,.646*s)
			for strip in [[.18,.059,.0,OXIDE],[.084,.084,.056,IRON],[.129,.03,.099,STEEL]]:
				var edge:Vector3=foot+Y*strip[2]
				beam(edge-X*1.817,edge+X*1.85,strip[0],strip[1],strip[3])
			var guard:=foot+Z*.193*s+X*.447
			for x:float in S:
				var brace:=guard+X*.47*x
				beam(brace,guard+Y*.824,.129,.138,VERDIGRIS)
				nut(brace+Z*.072*s,Z*s,.053)
			box(guard+Y*.805,Vector3(.295,.315,.175),RAIL)
			box(guard-X*1.072,Vector3(.142,.461,.321),INDIGO)
		arrestor(-1.583 if pair else -1.147,2.27,SIGNAL if branch!=1 else VERDIGRIS)
		if pair:arrestor(-.691,1.993,DOOR)
		drum(Vector3(.449,.984,.0))
		pipe(Vector3(.411,.712,.0),Vector3(-1.033,.516,.0),.047,HEMP)
		# A reclaimed signal weight falls in its own vertical runner. The
		# upper pulley and return cable join it to the horizontal rope.
		var post:=Vector3(.318,.0,.987)
		for x:float in S:
			var start:=post+X*.226*x
			beam(start+Y*.167,start+Y*2.458,.071,.085,STEEL)
			beam(start+Y*1.898,start+X*.505*x+Y*.211,.058,.069,IRON)
		var high:=post+Y*2.305
		pipe(high-Z*.135,high+Z*.136,.193,DOOR,16)
		pipe(high-Z*.161,high+Z*.162,.078,STEEL,10)
		pipe(high+Y*.13,Vector3(.424,1.247,.317),.039,HEMP)
		pipe(high-X*.154,post-X*.154+Y*.758,.039,HEMP)
		var first:=p.verts.size()
		for k in 4:
			box(post+Y*(.543+k*.155),Vector3(.372,.144,.357),IRON if k else SIGNAL)
		joint(first,"weight",post)
		# Operator, cabling and a service step from the stem of the cut.
		for i in 6:
			box(Vector3(1.358,.306,(i-2.5)*.366),Vector3(1.144,.116,.35),WOOD if i%2 else CUT)
		var hands:=[]
		for s:float in S:
			var grip:=Vector3(.917,1.344,s*.279)
			hands.append(grip)
			pipe(grip,grip+X*.064-Y*.953,.036,STEEL)
			pipe(grip-Z*.071,grip+Z*.067,.043,TAR)
		Operator.fit(self,Vector3(1.54,1.194,0.),"rigger",PETROL,.978,hands)
		box(Vector3(1.439,.153,-1.214),Vector3(.834,.185,.327),IRON)
		if level>1 and branch==0:
			var q:=Vector3(.327,1.489,-1.293)
			box(q,Vector3(.723,.309,.237),DOOR)
			beam(q+X*.417,q+X*.275-Y*.94,.063,.07,STEEL)
			for j in 4:nut(q+X*(j-1.5)*.139-Z*.122,-Z,.038)
		if level>1 and branch==1:
			var q:=Vector3(.53,1.962,-1.114)
			beam(q-Y*1.611,q+Y*.262,.112,.121,STEEL)
			gauge(q-Z*.169,level==3)
		if level==3 and branch==1:
			for s:float in S:
				for k:float in S:
					var q:=Vector3(1.204+.616*k,.366,s*.926)
					beam(q,q+Y*(2.204-.114*k),.085,.083,WOOD)
					beam(q+Y*1.424,q+Y*2.089-X*.411*k,.076,.062,STEEL)
				box(Vector3(1.155,.829,s*.942),Vector3(1.418,.917,.051),VERDIGRIS)
				for j in 5:
					var seam:=Vector3(.683+.239*j,.875,s*.972)
					beam(seam-Y*.465,seam+Y*.41,.033,.042,PETROL)
				beam(Vector3(.594,1.332,.96*s),Vector3(1.822,1.336,.96*s),.134,.072,CUT)
			for j in 9:
				var strip:=Vector3(.295,2.732,(j-4)*.268)
				beam(strip,strip+X*1.806-Y*.364,.273,.065,INDIGO if j%4 else TIN)
				beam(strip+Y*.039,strip+X*1.806-Y*.328,.04,.04,STEEL)

	const INDIGO:=Color("34474b")
	const CUT:=Color("ba8960")
	const TIN:=Color("74857e")

	func bladder(o:Vector3,w:Vector3,paint:Color):
		# Deflated canvas has a waist between each pair of lashings. A
		# brass filler, a stitched welt and four buckles break the fold.
		var prev:=PackedVector3Array()
		var welt:=Vector3.ZERO
		for j in 19:
			var length:=(j-9)*.057
			var dent:=.964-.087*cos(j*.676)
			var u:=o+X*length+Y*(.068*cos(j*.678)-.023*length)
			var radius:=dent*(.31 if j>0 and j<18 else .183)
			var now:=PackedVector3Array()
			for k in 16:
				var angle:=k*PI*.125
				now.append(u+Y*sin(angle)*radius*.714+w*cos(angle)*radius)
			if prev:
				p.band(prev,now,FOLD if j in [3,4,14,15] else paint)
				pipe(welt,now[15],.017,WHITE,6)
			if j==0 or j==18:p.cap(now,CUT)
			prev=now
			welt=now[15]
		for x:float in S:
			var tie:=o+X*.318*x
			pipe(tie-Y*.216+w*.234,tie+Y*.173+w*.286,.026,WOOD,7)
			beam(tie+Y*.169+w*.282,tie+Y*.217-w*.224,.052,.029,WOOD)
			beam(tie-Y*.217-w*.21,tie+Y*.225-w*.211,.053,.031,WOOD)
			box(tie+w*.277,Vector3(.087,.107,.056),STEEL)
			nut(tie+w*.306,w,.025)
		var cap:=o+X*.49
		pipe(cap,cap+X*.129,.114,INDIGO)
		pipe(cap+X*.117,cap+X*.16,.102,SIGNAL,8)

	func pinch():
		# Two donor forks and rear wheels. A single geared cross-shaft
		# and a bicycle track rod replace the second engine and driver.
		const WRAP:=Color("879988")
		var neck:=Vector3(-.658,1.077,.0)
		var saddle:=Vector3(.164,.862,.0)
		var grips:=[]
		var boots:=[]
		for z:float in S:
			var w:=Z*z
			var fork:=Vector3(-1.187,.375,z*.381)
			var aft:=Vector3(.97,.469,z*.454)
			wheel(fork,.375,.162,z,STEEL,false)
			wheel(aft,.469,.25,z,RUST,false)
			pipe(aft-w*.453,aft,.071,IRON,12)
			pipe(fork-w*.38,fork,.043,STEEL,8)
			var knuckle:=neck+w*.361
			var board:=Vector3(-.316,.263,.324*z)
			for k:float in S:
				var a:=fork+w*.132*k
				var m:=knuckle+w*.101*k
				pipe(a,a.lerp(m,.446),.038,STEEL,10)
				pipe(a.lerp(m,.446),m,.027,BRIGHT,8)
				for step:float in [.05,.408,.77,.938]:
					pipe(a.lerp(m,step),a.lerp(m,step+.052),.05,VERDIGRIS,9)
				nut(a,w,.044)
			pipe(knuckle,board,.047,DOOR)
			pipe(board,aft,.058,IRON)
			pipe(board,saddle+w*.149,.042,STEEL)
			pipe(aft,saddle+w*.149,.048,WOOD)
			pipe(aft,Vector3(.88,1.066,z*.352),.039,INDIGO)
			var peg:=board-X*.068
			boots.append(peg+Y*.063)
			beam(peg-w*.16,peg+w*.162,.081,.059,TAR)
			var start:=neck+w*.354
			var bar:=Vector3(-.457,1.184,.359*z)
			grips.append(bar)
			pipe(start,bar,.021,STEEL,7)
			pipe(bar-w*.077,bar+w*.129,.031,TAR,9)
			hose([bar-w*.081,start-X*.08,start-Y*.414,board-Y*.022,board+X*.293],.013,INK)
			var pan:=Vector3(.923,1.017,.407*z)
			box(pan,Vector3(1.133,.089,.664),IRON)
			for post:float in S:
				beam(pan+X*.432*post,aft,.057,.091,RUST)
			bladder(pan+Y*.214,w,WRAP if z<0 else Color("ba8952"))
			var stripe:=pan+w*.319
			box(stripe,Vector3(.702,.216,.037),INDIGO)
			tally(stripe+w*.021,.349,.141,z)
			lamp(Vector3(-.91,.94,z*.335),.081)
			var upper:=Vector3(-.876,.862,z*.329)
			beam(upper-X*.116,knuckle,.119,.113,OXIDE)
			beam(upper-X*.172,upper-X*.115-Y*.14,.114,.063,IRON)
		pipe(neck-Z*.473,neck+Z*.473,.041,STEEL)
		pipe(Vector3(-.985,.584,-.543),Vector3(-.985,.584,.543),.022,STEEL)
		var motor:=Vector3(-.169,.384,.0)
		for j in 8:
			var point:=motor+Y*.037*j
			pipe(point-Z*.168,point+Z*.168,.164 if j%2 else .18,IRON if j%2 else STEEL,12)
		pipe(motor+Z*.183,motor-Z*.183,.124,DOOR,13)
		box(saddle-Y*.083,Vector3(.512,.125,.38),OIL,.061)
		beam(saddle-Y*.117,neck-Y*.114,.247,.23,DOOR)
		var high:=Vector3(1.421,1.453,.0)
		for z:float in S:
			pipe(high,Vector3(1.342,1.046,z*.306),.032,STEEL,8)
		hoop(high,X,.082,.024,OXIDE,13)
		Operator.fit(self,saddle+Y*.066,"rider",DOOR,1.,grips,boots)

func _initialize():
	var args:=OS.get_cmdline_user_args()
	if args.size()!=2 or args[0] not in ["cast","pack"]:
		push_error("Expected cast or pack, then a workspace directory")
		quit(1)
		return
	var parcels:={}
	for key in KEYS:
		var model:=Yard.new()
		match key:
			"pinch":model.pinch()
			"block":model.block(1,-1)
			_:model.block(int(key[5]),int(key[6]))
		var count:int=model.p.verts.size()
		var file:=args[1].path_join(key)
		if args[0]=="cast":
			var raw:=FileAccess.open(file+".raw",FileAccess.WRITE)
			for field in [model.p.verts,model.p.normals,model.p.colors]:raw.store_buffer(field.to_byte_array())
			raw.close()
			print(key," • ",count/3," triangles")
		else:
			var data:=_read(file+".stock")
			if not data or data[Mesh.ARRAY_VERTEX]!=model.p.verts or data[Mesh.ARRAY_NORMAL]!=model.p.normals:
				push_error(key+" is stale")
				quit(1)
				return
			var section:=_section(data,0,count,model)
			if not section:
				push_error(key+" has an invalid joint")
				quit(1)
				return
			var extent:Vector3=section.bounds.size
			extent*=1.42/extent.x if key=="pinch" else UNIT
			if extent.z>(.95 if key=="pinch" else 1.86) or extent.x>1.86:
				push_error("Out of gauge "+key)
				quit(1)
				return
			parcels[key]=section
			print(key," ",extent)
	if parcels:
		var book:=Resource.new()
		book.set_meta("kit",parcels)
		if ResourceSaver.save(book,FILE,ResourceSaver.FLAG_COMPRESS)!=OK:
			push_error("Cannot save "+FILE)
			quit(1)
			return
	quit(0)
