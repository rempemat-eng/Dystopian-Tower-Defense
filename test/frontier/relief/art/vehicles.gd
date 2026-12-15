extends "res://test/dry_road/finals/carrier.gd"
## Full-size donor coordinates. The workshop faces -X. The sack cart,
## roller sled and harbour wagon use ordinary Board fittings and drivers.
const FROST:=Color("aebfbe")
const OILSKIN:=Color("b28a4b")
const NAVY:=Color("385361")
const CLAY:=Color("9d482b")
const CORD:=Color("caa675")

func wheelbase(a:float,b:float,h:float):
	chassis(a,b,h,1.776)
	for x:float in [a+.872,b-.86]:
		var axle_line:=Vector3(x,.504,0)
		pipe(axle_line-Z*.891,axle_line+Z*.891,.077,IRON)
		pipe(axle_line-Z*.167,axle_line+Z*.167,.158,SEAM)
		for s:float in S:
			var root:=Vector3(x,.782,s*.584)
			pipe(root-Y*.289,root+Y*.316,.069,SOOT)
			pipe(root+Y*.083,root+Y*.38,.046,STEEL)
			for j in 3:
				var spring:=root+Y*(.049*j-.194)
				var end:=X*(.683-j*.111)
				beam(spring-end,spring+end,.137,.048,STEEL)
			var hub:=axle_line+Z*.888*s
			wheel(hub,.504,.322,s,RED if x>0 else PETROL)
			var last:=hub+Vector3(-.542,.202,0.)
			for j in 12:
				var phi:=(j+1)*.205+.347
				var q:=hub+Vector3(-cos(phi),sin(phi),0.)*.577
				beam(last,q,.297,.039,OXIDE if j in [0,11] else IRON)
				last=q
			for d:float in S:
				var anchor:=hub+Vector3(.241*d,.529,0.)
				pipe(anchor,anchor-Z*s*.309,.031,RAIL)
	var front:=X*a+Y*h
	box(front-X*.105,Vector3(.221,.284,2.043),IRON,.033)
	for s:float in S:
		var end:=front+Z*s*.751
		lamp(end-X*.182,.092)
		for k in 3:
			var o:=end-Z*s*(.221+k*.17)-X*.222
			beam(o-Y*.097-Z*.056,o+Y*.097+Z*.061,.009,.061,SAND)
		nut(front-X*.216+Z*s*.973,-X)
		var tail:=X*b+Z*s*.807+Y*h
		box(tail+X*.068,Vector3(.126,.247,.186),BLACK)
		for y in [-1.,1.]:pipe(tail+X*.127+Y*y*.057,tail+X*.159+Y*y*.057,.046,CLAY if y<0 else FLARE,10)

func _bag(at:Vector3,side:float):
	var first:=p.verts.size()
	var w:=Z*side
	var prev:=PackedVector3Array()
	# Oilcloth suspended by a top seam. Double stitching runs up to
	# four lugs, a crimped valve faces the depot side of the carrier.
	for i in 10:
		var t:=PI*i/9.
		var droop:=sin(t)*.083
		var o:=at-Y*(1.-cos(t))*.512+w*droop
		var ring:=rim(o,.798+droop*2.,.113+droop*2.9,.105)
		if i:p.band(prev,ring,SEA.lightened(.063*sin(i*1.54)) if side<0. else OILSKIN.lightened(.045*sin(i*1.76)))
		else:p.cap(ring,CHALK)
		if i in [3,8]:bead(ring,.015,SOOT)
		prev=ring
	p.cap(prev,SEAM)
	for x:float in [-.68,-.236,.313,.728]:
		var strap:=at+X*x
		hose([strap-w*.043,strap+w*.133-Y*.023,strap+w*.332-Y*.183,strap+w*.431-Y*.455,
			strap+w*.417-Y*.687,strap+w*.269-Y*.918,strap+w*.096-Y*1.015,strap-Y*1.025],.033,SEAM)
		nut(strap+w*.134-Y*.043,w,.034)
	var port:=at+X*.521+w*.366-Y*.781
	pipe(port-w*.125,port+w*.06,.103,STEEL,12)
	pipe(port+w*.053,port+w*.145,.074,IRON,8)
	pipe(port+w*.124,port+w*.152,.056,CLAY,6)
	joint(first,"pouch",at,side)

func bladder():
	wheelbase(-2.385,2.385,1.015)
	booth(Vector3(-1.316,1.309,0.),1.781,1.987,CLAY,ASH)
	# The raised rack carries both sling bars. The gangway between them
	# stays clear for the inlet hose and collapsible canopy braces.
	var pale:=Color("a6885b")
	var c:=Vector3(.99,1.333,0)
	box(c,Vector3(2.698,.101,2.071),RAIL)
	for s:float in S:
		var bar:=c+Z*s*.805+Y*1.331
		for x:float in S:
			var top:=bar+X*x*1.17
			pipe(top-Y*1.341,top+Y*.079,.053,RAIL,9)
			pipe(top-Y*1.328,top-Y*1.184,.083,IRON,8)
			beam(top-Y*.116,top-Y*.522-Z*s*.422,.082,.076,STEEL)
			pipe(top-Z*s*.862,top+Z*s*.134,.051,STEEL)
		pipe(bar-X*1.198,bar+X*1.198,.057,IRON)
		for q:float in [-.68,-.236,.313,.728]:
			hoop(bar+X*q-Y*.044,X,.079,.021,STEEL,9)
		_bag(bar-Y*.109,s)
	# Patchwork sun screen between the two shoulder rails.
	for i in 12:
		var prev:=c+Y*1.389+X*(i*.191-1.145)
		var next:=prev+X*.191
		var high:=Y*(.14+.036*sin(i*.82))
		for s:float in S:
			var edge:=Z*s*.878
			p.quad(prev+edge,prev+high,next+Y*(.14+.036*sin((i+1)*.82)),next+edge,pale if i!=5 else SEAM)
		if i%4==0:
			hose([prev-Z*.846,prev+high,prev+Z*.846],.026,BRIGHT)
	var tail:=c+X*1.249
	stair(tail+X*.213,X,1.29,4)
	pipe(c+X*.784+Y*.126,c+X*.784+Y*1.208,.149,TEAL)
	hose([c+X*.784+Y*1.177,c+X*.624+Y*1.217,c-X*.905+Y*1.212,c-X*.938+Y*.109],.062,SOOT)
	var mask:=c+Y*.258+X*1.356
	box(mask,Vector3(.093,.486,1.828),PETROL,.031)
	for s:float in S:
		nut(mask+X*.043+Z*.824*s,X,.047)
		for j in 3:
			var mid:=mask+X*.053+Z*s*(.434+j*.128)
			beam(mid-Z*.046-Y*.138,mid+Z*.046+Y*.138,.013,.043,CHALK)

func _skid(foot:Vector3):
	for side:float in S:
		var toe:=foot+Z*side*.423
		var last:=toe+X*.557
		for i in 15:
			var t:=(i+1.)/15.
			var next:=toe+X*(.557-t*1.52)+Y*(.341*pow(t,6.))
			beam(last,next,.224,.048,RAIL)
			for s:float in S:
				var d:=Z*s*.094
				pipe(last+d,next+d,.026,ASH,6)
			last=next
		hose([last,last+X*.077+Y*.169,toe-X*.51+Y*.089],.027,CLAY)
		for u:float in S:
			var base:=toe+X*u*.197
			var axle:=toe+Y*.185
			beam(base,axle,.11,.062,IRON)
			var a:=base+Y*.079
			var b:=toe+Vector3(.336*u,.502,-side*.255)
			pipe(a,a.lerp(b,.52),.044,CLAY,9)
			pipe(a.lerp(b,.51),b,.027,STEEL,9)
			nut(base+Z*side*.059,Z*side,.036)
	pipe(foot+Y*.194-Z*.441,foot+Y*.194+Z*.441,.026,STEEL)

func sled():
	# A pair of leaf skis and the chain track from a snow blower.
	_skid(Vector3(-1.28,.039,0))
	box(Vector3(.447,.682,0),Vector3(2.089,.137,.825),NAVY,.056)
	for i in 5:
		var axis:=Vector3(-.386+.413*i,.288,0)
		pipe(axis-Z*.26,axis+Z*.26,.178,TYRE,19)
		for side:float in S:
			var hub:=axis+Z*side*.258
			var first:=p.verts.size()
			pipe(hub,hub+Z*side*.043,.183,IRON,18)
			pipe(hub+Z*side*.044,hub+Z*side*.061,.129,CLAY if i in [0,4] else NAVY,18)
			for j in 5:
				var d:=X.rotated(Z,j*TAU/5.)
				nut(hub+Z*side*.065+d*.093,Z*side,.015)
			joint(first,"wheel",hub,.227)
		pipe(axis,axis+Y*.385,.06,IRON)
	var guide:=PackedVector3Array()
	# Same number of grouser shoes across the flat runs and both brows.
	for s:float in S:
		var end:=Vector3(.435+.826*s,.285,0.)
		for i in 10:
			var phi:=(i/10.-.5)*PI
			guide.append(end+Vector3(.237*cos(phi)*s,.237*sin(phi)*s,0.))
		for i in 20:
			guide.append(end+Y*.237*s-X*(1.652*i/20.)*s)
	for j in guide.size():
		var a:=guide[j-1]
		var b:=guide[j]
		beam(a,b,.523,.058,SOOT)
		pipe(a-Z*.359,a+Z*.359,.033,STEEL if j%3 else FROST,6)
	var pan:=Vector3(-.856,.674,0)
	box(pan,Vector3(1.437,.345,.824),CLAY,.112)
	var knee:=pan+Y*.239
	var cover:=rim(knee,.696,.405,.17)
	var ridge:=rim(knee+Y*.326+X*.161,.453,.277,.127)
	p.band(cover,ridge,NAVY)
	p.cap(ridge,FROST)
	beam(knee+Y*.332-X*.26,knee+Y*.332+X*.611,.14,.013,CLAY)
	for s:float in S:
		var w:=Z*s
		lamp(pan-X*.694+Y*.072+w*.247,.099)
		tally(pan+w*.419,.437,.246,s)
		var deflector:=knee+X*.427+w*.31
		pipe(deflector,deflector+Y*.62+X*.173,.019,IRON)
		p.quad(deflector,deflector+Y*.617+X*.173,knee+X*.133+Y*.597,knee+X*.024,GLASS)
	var saddle:=Vector3(.319,.882,0.)
	box(saddle,Vector3(1.019,.277,.477),SOOT,.127)
	var hands:=[]
	var feet:=[]
	for s:float in S:
		var w:=Z*s
		var handle:=Vector3(-.187,1.419,.354*s)
		hands.append(handle)
		pipe(Vector3(-.379,1.12,0),handle,.023,IRON)
		pipe(handle-w*.079,handle+w*.115,.032,TYRE)
		var step:=Vector3(-.043,.587,.427*s)
		feet.append(step+Y*.082)
		box(step,Vector3(.629,.054,.194),STEEL)
		for k in 6:box(step+X*(k-2.5)*.098+Y*.028,Vector3(.023,.027,.173),SOOT)
	Operator.fit(self,saddle+Y*.16,"rider",CLAY,1.,hands,feet)
	# Reserve oil sits upright, clamped away from the hot track shoe.
	var cargo:=Vector3(1.081,1.029,0)
	box(cargo,Vector3(.424,.557,.624),OILSKIN,.053)
	box(cargo+Y*.318,Vector3(.343,.077,.094),IRON)
	pipe(cargo+Y*.246-Z*.202,cargo+Y*.341-Z*.202,.083,CLAY,9)
	for s:float in S:
		var a:=cargo+Z*.211*s
		hose([a-X*.252-Y*.267,a-X*.237+Y*.303,a+X*.241+Y*.303,a+X*.251-Y*.266],.021,SOOT)
	var pivot:=Vector3(1.545,.685,0.)
	pipe(pivot-Z*.351,pivot+Z*.351,.062,IRON)
	for s:float in S:beam(pivot+Z*s*.167,pivot+Z*s*.167-X*.131,.101,.089,STEEL)
	var start:=p.verts.size()
	for s:float in S:
		var arm:=pivot+Z*.272*s
		beam(arm,arm+X*.564-Y*.246,.084,.057,CLAY)
	var spade:=pivot+X*.557-Y*.246
	beam(spade-Z*.367,spade+Z*.367,.121,.087,STEEL)
	joint(start,"grip",pivot)

func raft():
	wheelbase(-2.791,2.714,1.02)
	booth(Vector3(-1.748,1.307,0),1.882,1.918,NAVY,FLARE)
	var c:=Vector3(.957,1.438,0)
	box(c,Vector3(3.31,.27,1.987),IRON)
	var keel:=rim(c+Y*.118,1.606,.943,.133)
	var ribs:=rim(c+Y*1.226,1.521,.886,.129)
	var eaves:=rim(c+Y*1.386,1.471,.814,.196)
	p.band(keel,ribs,PETROL)
	p.band(ribs,eaves,RAIL)
	p.cap(eaves,TEAL)
	bead(ribs,.044,SAND)
	for s:float in S:
		var w:=Z*s
		var float_at:=Vector3(.067,1.349,1.336*s)
		pipe(float_at-X*2.101,float_at+X*2.1,.301,NAVY,18)
		pipe(float_at-X*2.826,float_at-X*2.1,.071,FLARE,18,.301)
		pipe(float_at+X*2.1,float_at+X*2.468,.301,FLARE,18,.171)
		for x:float in [-1.396,.654,1.835]:
			var seat:=float_at+X*x
			pipe(seat-X*.084,seat+X*.084,.326,STEEL,18)
			beam(seat+Y*.326,seat-w*.582+Y*.224,.112,.074,IRON)
			nut(seat+Y*.332,Y)
		for i in 7:
			var stay:=c+w*.941+X*(i-3)*.459
			beam(stay+Y*.122,stay+Y*1.235-w*.05,.043,.052,RAIL)
			nut(stay+Y*.227+w*.028,w)
		box(c+w*.942+Y*.698,Vector3(1.117,.438,.08),NAVY)
		tally(c+w*.986+Y*.698,.753,.346,s)
		# The lift raises two scrap guards around the protected load.
		var hinge:=c+Y*1.456+w*.942
		pipe(hinge-X*1.446,hinge+X*1.446,.069,IRON,12)
		for x:float in S:
			pipe(hinge+X*1.341*x,hinge+X*1.341*x-Y*.361,.077,IRON)
		var start:=p.verts.size()
		var sheet:=hinge+Y*.14-w*.344
		box(sheet,Vector3(2.659,.109,.694),CLAY,.035)
		for i in 5:
			var seam:=sheet+X*(i-2)*.52
			beam(seam-w*.292+Y*.061,seam+w*.292+Y*.061,.059,.077,STEEL)
		for x:float in S:
			var arm:=hinge+X*x*1.057
			beam(arm,arm+Y*.146-w*.213,.086,.069,RAIL)
			pipe(arm-X*.082,arm+X*.072,.093,SIGNAL)
		joint(start,"cover",hinge,s)
	var snorkel:=c+X*1.397
	pipe(snorkel,snorkel+Y*1.766,.073,IRON)
	pipe(snorkel+Y*1.571,snorkel+Y*1.806,.139,SAND,12,.163)
	pipe(snorkel+Y*1.799,snorkel+Y*1.872,.193,IRON,12,.116)
	for i in 3:
		var step:=c+X*1.591+Y*(i*.296+.174)
		beam(step-Z*.329,step+Z*.329,.12,.052,STEEL)
