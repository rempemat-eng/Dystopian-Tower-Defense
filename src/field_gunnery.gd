extends RefCounted
## Visible, functional fittings, measured from the carrier's local origin.
## Fixed ground pieces have their own feet and a bearer to the old frame.
## The field pan moves with the weapon, including its own loading stroke.
const M=preload("res://src/field_mount.gd")
const B=preload("res://src/quarry_mesh.gd")
const Stock=preload("res://src/regional/line/refit_shapes.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const BOTH:=[-1.,1.]
const GUN:=Color("373a37")
const MOUTH:=Color("211e19")
const GREEN:=Color("52625a")
const TRIM:=Color("833c29")
const OX:=Color("874e2d")
const HAMMER:=Color("817e71")
const BRASS:=Color("b78943")
const DUST:=Color("c1aa88")
const CHALK:=Color("d5c9aa")
const HIDE:=Color("937753")

static func add(post:Node3D,job:String,stage:int,branch:int):
	var b:=B.new()
	var q:=stage>=5 and branch==0
	var e:=stage>=5 and branch==1
	match job:
		"repeater":_ratchet(b,stage,q,e)
		"nest":_nest(post,b,stage,q,e)
		"pitch":_pitch(b,stage,q,e)
		"sight":_sight(post,b,stage,q,e)
		"mortar":_pit(b,stage,q,e)
		"flak":_flak(b,stage,q,e)
		"rack":_bottles(b,stage,q,e)
	M.part(post,post,b,"Service")

static func _tie(b,foot:Vector3,r:=.142,inset:=0.):
	var inward:=Vector3(-foot.x,0,-foot.z).normalized()
	var at:=Vector3(foot.x,.061,foot.z)+inward*inset
	b.beam(at,at+inward*.42,.095,.068,HIDE)
	b.block(at,Vector3(r,.12,r),.013,HAMMER)
	b.block(at+Y*.052,Vector3(r+.012,.027,r+.012),.011,GUN)
	for s:float in BOTH:
		var bolt:=at+Vector3(s*.042,.061,s*.042)
		b.pipe(bolt,bolt+Y*.017,.012,BRASS,6)
	b.beam(at,foot,.065,.074,GUN)

static func _bin(b,at:Vector3,colour:Color):
	b.block(at,Vector3(.236,.197,.349),.02,colour)
	b.block(at+Y*.094,Vector3(.261,.035,.371),.005,colour.lightened(.09))
	for d:float in BOTH:
		var strap:=at+Z*d*.103
		b.block(strap,Vector3(.251,.223,.028),.004,GUN)
		b.block(strap+X*.126+Y*.033,Vector3(.027,.051,.039),.004,BRASS)
	b.block(at+Z*.176,Vector3(.112,.041,.011),.003,DUST)

static func _drum(b,hub:Vector3,r:float,paint:Color):
	b.pipe(hub-X*.079,hub+X*.083,r*.938,paint,24)
	for d:float in BOTH:
		var end:=hub+X*.082*d
		b.pipe(end,end+X*.014*d,r,GUN,24)
		b.pipe(end+X*.014*d,end+X*.021*d,r*.869,paint,24)
		for i in 5:
			var v:=Z.rotated(X,.61+i*TAU/5.)
			b.beam(end+X*.02*d,end+X*.02*d+v*r*.792,.031,.018,HAMMER)
	b.pipe(hub-.141*X,hub+.14*X,r*.207,BRASS,8)

static func _belt(b,p:Vector3,n:int,axis:Vector3):
	for j in n:
		var pin:=p+axis*(j*.038)
		b.pipe(pin-X*.045,pin+X*.042,.016,BRASS,8)
		b.pipe(pin+X*.042,pin+X*.074,.013,OX,8,.006)
		b.pipe(pin-X*.021,pin-X*.002,.019,GUN,8)
	if n==1:return
	var end:=p+axis*((n-1)*.038)
	b.beam(p-X*.009,end-X*.009,.017,.022,GUN)

static func _ratchet(b,n:int,q:bool,e:bool):
	var hub:=Vector3(.847,.47,.022)
	_tie(b,hub-X*.115)
	_drum(b,hub,.287,GREEN)
	_belt(b,hub+Y*.304-Z*.201,11,Z)
	b.block(hub+Y*.277,Vector3(.171,.051,.454),.009,TRIM)
	if n>=3:
		for s:float in BOTH:
			# Face plates leave a central channel clear for the automatic gun.
			var heel:=Vector3(.362,.353,.763*s)
			_tie(b,heel)
			var lip:=heel+Y*.584+X*.072+Z*.052*s
			b.beam(heel,lip,.485,.062,GREEN)
			b.beam(lip,lip+Y*.072,.484,.068,HAMMER)
			b.beam(heel+Y*.133,heel+Y*.215,.486,.086,TRIM)
			for d:float in BOTH:
				var p:=lip-Y*.092+X*.184*d
				b.pipe(p-Z*.083,p+Z*.083,.022,BRASS,8)
	if q:
		for d:float in BOTH:
			var p:=Vector3(-.851,.797,.265*d)
			_tie(b,p+X*.106)
			_drum(b,p,.215,OX)
			b.beam(p+Y*.193,p+Y*.513-Z*.061*d,.162,.069,GUN)
			_belt(b,p+Y*.203+Z*.023*d,9,(Y-Z*.19*d).normalized())
	elif e:
		var tip:=Vector3(-.893,1.57,0)
		_tie(b,tip)
		b.pipe(tip-Y*.92,tip,.054,HAMMER)
		b.pipe(tip-Z*.549,tip+Z*.549,.069,GREEN,14)
		for d:float in BOTH:
			var p:=tip+Z*.431*d
			b.beam(tip-Y*.297,p,.042,.051,GUN)
			b.pipe(p-X*.103,p+.146*X,.093,HIDE,12)
			b.pipe(p+X*.145,p+X*.179,.097,BRASS,12)
			b.pipe(p+X*.179,p+X*.181,.076,MOUTH,12)

static func _nest(post,b,n:int,q:bool,e:bool):
	if n<=3:
		post.set_meta("issue_feeds",post.feeds.duplicate())
		for i in post.tools.size():
			var feed:MeshInstance3D=post.feeds[i]
			feed.hide()
			var pan:=B.new()
			pan.pipe(Y*.0413-X*.051,Y*.068-X*.051,.008,GUN)
			pan.beam(Y*.055-X*.049,Y*.055+X*.014,.026,.026,GUN)
			pan.pipe(Y*.061,Y*.123,.086,GREEN,20)
			pan.pipe(Y*.11,Y*.123,.091,DUST,20)
			pan.pipe(Y*.122,Y*.131,.082,HAMMER,20)
			for j in 7:
				var spoke:=X.rotated(Y,TAU*j/7.)
				pan.beam(Y*.132+spoke*.012,Y*.132+spoke*.077,.009,.007,GUN)
			pan.pipe(Y*.128,Y*.141,.021,BRASS,12)
			var part:=M.part(post,post.tools[i],pan,"Pan")
			part.position=feed.position+X*.014
			post.feeds[i]=part
	# Drum changer outside the gallery. Operators keep an uninterrupted
	# sweep and the left-hand ladder still meets the gap in the parapet.
	var well:=Vector3(.956,.399,0.)
	for d:float in BOTH:
		_tie(b,well+Z*.235*d,.142,.019)
	b.block(well,Vector3(.216,.071,.689),.017,GUN)
	for j in 3:
		var core:=well+Y*.035+Z*(j-1)*.222
		for i in 3:
			var foot:=core+Y*.062*i
			b.pipe(foot,foot+Y*.053,.099,GREEN,18)
			b.pipe(foot+Y*.053,foot+Y*.063,.10,BRASS if i==2 else HAMMER,18)
		b.pipe(core+Y*.19,core+Y*.209,.029,GUN,12)
	if n>=3:
		for d:float in BOTH:
			if d<0 and post.helper:continue
			var line:=Vector3(.035,.662,.92*d)
			# Keep the shelf clear of the shield but rake its legs back
			# to the crib. Neither the shoe nor the bolts sit outside it.
			for s:float in BOTH:_tie(b,line+X*.526*s,.101,.114)
			b.block(line,Vector3(1.326,.072,.164),.015,HIDE)
			for j in 4:
				var center:=line+X*(j-.5*3.)*.319+Y*.112
				var v:=X.rotated(Y,.026*sin(j*3.25))
				b.pipe(center-v*.153,center+v*.153,.079,[Color("635441"),Color("766444"),Color("5d503e")][j%3],11,.071)
				b.pipe(center+v*.143,center+v*.166,.044,HIDE,9,.022)
				b.beam(center-v*.131+Z*.073*d,center+v*.129+Z*.073*d,.01,.013,Color("816c50"))
	if q:_belt_tray(b,well)
	if e:_shutters(b,well)

static func _belt_tray(b,well:Vector3):
	# Cantilever the supply roll from the two magazine-shelf bearers.
	# The linked belt runs around the outboard roller and doubles back
	# across the pans. Its whole path sits below the firing line.
	var spindle:=well+X*.208+Z*.202+Y*.059
	var guide:=spindle-Z*.612+Y*.13
	for end:Vector3 in [spindle,guide]:
		var anchor:=well+Z*(end.z*.71)
		b.beam(anchor,end-X*.133,.058,.057,GUN)
		b.beam(anchor-Y*.192,end-X*.133,.052,.048,HAMMER)
		b.pipe(end-X*.15,end+X*.092,.038,GUN,12)
	_drum(b,spindle,.218,OX)
	b.pipe(guide-X*.09,guide+X*.092,.124,GUN,16)
	b.pipe(guide+X*.091,guide+X*.11,.088,HAMMER,12)
	b.pipe(guide+X*.109,guide+X*.131,.041,BRASS,8)
	var start:=spindle+Y*.275
	b.block(start-Z*.306-Y*.045,Vector3(.16,.05,.614),.011,GREEN)
	_belt(b,start,17,-Z)
	for i in range(1,7):
		var a:=i*PI/12.
		var radial:=Y*cos(a)-Z*sin(a)
		var link:=guide+radial*.145
		_belt(b,link,1,-Y)
	# Roll the belt onto the inner return tray, then feed it back to
	# the loading station on the near corner of the parapet.
	var turn:=guide-Z*.145
	var inner:=turn-X*.208
	b.pipe(turn-X*.25,turn+X*.074,.046,HAMMER,10)
	b.beam(well-Z*.298,inner,.05,.046,GUN)
	b.block(well+Y*.28-Z*.089,Vector3(.172,.043,.915),.008,GREEN)
	for i in 6:
		var a:=i*PI/12.
		_belt(b,inner+Y*(.133*sin(a))+Z*(.133-.133*cos(a)),1,Z)
	_belt(b,well+Y*.322-Z*.419,22,Z)
	b.pipe(well+Y*.27+Z*.38-X*.083,well+Y*.27+Z*.38+X*.083,.051,GUN,10)
	b.beam(well+Z*.306,well+Y*.27+Z*.38,.054,.046,HAMMER)
	_belt(b,well+Y*.30+Z*.45,9,-Y)

static func _shutters(b,well:Vector3):
	# Folded armour shields the pans on three sides. The slides pivot
	# on the shelf ends, leaving the feed accessible from the deck.
	for d:float in BOTH:
		var rim:=well+Z*.473*d
		b.beam(rim-Y*.178,rim+Y*.396,.193,.063,HAMMER)
		b.beam(rim-Y*.047,rim+Y*.026,.196,.071,TRIM)
		b.beam(rim-Y*.144,rim-Z*.237*d,.051,.056,GUN)
		var pin:=rim+X*.113
		b.pipe(pin-Y*.183,pin+Y*.381,.043,GUN,12)
		for h:float in [-.178,.244]:
			b.pipe(pin+Y*h,pin+Y*(h+.092),.054,OX,10)
		var side:=pin+X*.049-Z*.241*d
		# Overlapping louvres with a deep rolled edge. Stagger the
		# leaves so the centre join closes against a solid backing.
		b.block(side+Y*.097,Vector3(.057,.544,.449),.006,GREEN)
		for i in 3:
			var lo:=side-Y*.163+Y*.172*i
			var hi:=lo+Y*.175+X*.048
			b.beam(lo,hi,.049,.446,HAMMER if i==2 else GREEN)
			b.beam(hi,hi+Y*.034,.056,.448,DUST if i==2 else GUN)
			for k:float in BOTH:
				var lug:=hi+Z*.157*k-Y*.046
				b.pipe(lug,lug+X*.044,.018,BRASS,8)
		b.block(side+Y*.367-X*.075,Vector3(.286,.056,.445),.016,HAMMER)
		b.block(side+Y*.327-X*.016,Vector3(.243,.038,.44),.009,TRIM)
		b.pipe(side-Z*.204*d-Y*.176,side-Z*.204*d+Y*.39,.027,GUN,8)
		for k in 3:
			var slit:=rim+Z*.033*d+Y*(.185+.057*k)
			b.block(slit,Vector3(.131,.021,.013),.004,GUN)

static func _pitch(b,n:int,q:bool,e:bool):
	# A service bowser with a capped sight gauge feeds the burner.
	var at:=Vector3(.885,.131,.059)
	_tie(b,at,.213)
	Stock.flask(b,at,.522,.144,OX)
	b.pipe(at+X*.149+Y*.106,at+X*.149+Y*.48,.024,GUN)
	b.pipe(at+X*.163+Y*.166,at+X*.163+Y*.397,.016,CHALK)
	for d:float in BOTH:
		var a:=at+Y*(.289+.189*d)
		b.pipe(a,a+X*.178,.027,HAMMER)
	b.pipe(at+Y*.616,at+Y*.616-Z*.214,.036,GUN)
	b.pipe(at+Y*.616-Z*.207,at-Z*.207,.033,GUN)
	b.beam(at-Z*.212,at-X*.422-Z*.209,.106,.072,OX)
	if n>=3:
		var hub:=Vector3(-.881,.46,.107)
		_tie(b,hub+X*.109)
		_drum(b,hub,.292,GUN)
		for k in 6:
			var start:=hub+X*(k*.024-.07)
			b.pipe(start,start+X*.02,.272,OX.lightened(k*.032),18)
		b.pipe(hub-Z*.254,hub-Z*.194-Y*.342,.028,GUN)
	if q or e:
		var ends:=Vector3(.104,.142,-.921)
		for d:float in BOTH:
			var leg:=ends+X*.239*d
			_tie(b,leg,.099)
			b.pipe(leg,leg+Y*((.50 if n==6 else .934) if q else .65),.044,HAMMER)
		if q:
			# The twin burners of the final rig slew over the manifold.
			# Recess its pressure vessel below their return stroke.
			var reach:=.50 if n==6 else 1.
			b.pipe(ends+Y*.044,ends+Y*1.041*reach,.142,GUN,12)
			for j in 8:
				var foot:=ends+Y*(.479+j*.073)*reach
				b.pipe(foot,foot+Y*.043*reach,.186,BRASS,20)
			b.pipe(ends+Y*.975*reach-X*.268,ends+Y*.975*reach+X*.268,.055,TRIM)
			b.pipe(ends+Y*1.03*reach,ends+Y*1.173*reach,.097,HAMMER,12)
		else:
			for i in 3:
				var nozzle:=ends+X*(i-1)*.225
				b.pipe(nozzle,nozzle+Y*.733,.082,BRASS,12)
				b.pipe(nozzle+Y*.676,nozzle+Y*.789,.102,GREEN,12)
				b.pipe(nozzle+Y*.787,nozzle+Y*.808,.064,CHALK,12)
			b.pipe(ends+Y*.42-X*.422,ends+Y*.42+X*.422,.063,HAMMER)
			b.pipe(ends+Y*.419+X*.418,ends+X*.31+Z*.09,.038,GUN)
			b.beam(ends+X*.31+Z*.09,at-Z*.21,.055,.055,GUN)

static func _sight(post:Node3D,b,n:int,q:bool,e:bool):
	# A folding spotting glass at the corner of the apron. A single
	# outboard lens lets the rifle remain the longest line on the post.
	var foot:=Vector3(.826,.109,.016)
	var axis:=Vector3(.81,.0,-.586).normalized()
	_tie(b,foot)
	var tip:=foot+Y*.082
	for s:float in BOTH:
		var pad:=foot+Z*.211*s
		_tie(b,pad,.089)
		b.beam(pad,tip,.035,.031,GUN)
	b.pipe(foot,tip,.032,BRASS)
	b.pipe(tip-axis*.167,tip+axis*.129,.038,GREEN,16,.062)
	b.pipe(tip-axis*.203,tip-axis*.131,.036,MOUTH,12)
	b.pipe(tip+axis*.077,tip+axis*.163,.066,HAMMER,16)
	b.pipe(tip+axis*.13,tip+axis*.151,.07,GUN,16)
	b.pipe(tip+axis*.163,tip+axis*.169,.055,MOUTH,16)
	b.pipe(tip+axis*.169,tip+axis*.171,.039,GREEN,16)
	if n>=3:
		# The skirt wraps two rear corners. Leave the approach open.
		for sign_:float in BOTH:
			var back:=Vector3(-.437,.207,sign_*.868)
			var end:=back+Vector3(.504,-.012,-.075*sign_)
			_tie(b,back,.084)
			_tie(b,end,.084)
			b.pipe(back,end,.019,GUN)
			for i in 5:
				var tip_:Vector3=back.lerp(end,.1+i*.2)
				var edge:=tip_-Y*(.116+.019*sin(i*8.))-Z*sign_*(.027+.015*i)
				b.beam(tip_,edge,.107,.023,[HIDE,Color("827459"),GREEN,DUST][i%4])
	if not q and not e:return
	# Both tall fittings belong on the traversing litter. A fixed vane
	# or guard on the west edge would stand in the rifle's firing arc.
	var mobile:=B.new()
	var rise:=1. if n==6 else .83
	if q:
		# Clamp a short wind sock to the rear post of the moving hide.
		var heel:=Vector3(-.467,.585*rise-.142,.398)
		var leg:=heel-X*.069
		var top:=leg+Y*.312
		for h in [.068,.116]:
			mobile.beam(heel-X*.0122-Y*h,leg-Y*h,.017,.018,HAMMER)
		mobile.pipe(leg-Y*.121,leg,.026,GUN,10)
		mobile.pipe(leg,top,.017,HAMMER,10)
		mobile.pipe(top-Y*.022,top+Y*.029,.026,BRASS,10)
		for i in 6:
			var a:=top+Vector3(-.047*i,-.068-.003*i*i,.051*i)
			var c:=top+Vector3(-.047*(i+1),-.068-.003*(i+1)*(i+1),.051*(i+1))
			mobile.pipe(a,c,.074-i*.007,DUST if i!=1 else TRIM,12,.067-i*.007)
	else:
		# Folded scrap cheeks clamp to either side of the low rear
		# skid. A battered nose runs down to each side of the elbow.
		for sign_:float in BOTH:
			var rail:=Vector3(-.276,-.123,.077+sign_*.31)
			var pad:=rail+Z*sign_*.081
			for d:float in BOTH:
				var pin:=rail+X*.122*d
				mobile.pipe(pin+Z*sign_*.0237,pin+Z*sign_*.09,.012,BRASS,8)
			for j in 3:
				var start:=pad+X*(j-1)*.127
				var upper:=start+Vector3(-.012,.151*rise-.039*j,0.)
				mobile.beam(start,upper,.137,.026,GREEN if j!=1 else Color("665b4a"))
				mobile.beam(upper,upper+Y*.019,.137,.035,HAMMER)
				mobile.pipe(start+Y*.033+Z*.015*sign_,start+Y*.033+Z*.021*sign_,.008,BRASS,7)
	M.part(post,post.get_node("Head"),mobile,"Hide")

static func _pit(b,n:int,q:bool,e:bool):
	var shelf:=Vector3(.903,.317,-.018)
	for d:float in BOTH:
		var p:=shelf+Z*.305*d
		_tie(b,p,.132)
		b.block(p+Y*.068,Vector3(.181,.179,.031),.004,GUN)
	b.block(shelf,Vector3(.182,.064,.717),.009,HIDE)
	for i in 5:
		var p:=shelf+Z*.119*(i-2)+Y*.032
		b.pipe(p,p+Y*.245,.051,GREEN,12)
		b.pipe(p+Y*.211,p+Y*.235,.053,DUST,12)
		b.pipe(p+Y*.244,p+Y*.326,.051,HAMMER,12,.018)
		b.pipe(p+Y*.324,p+Y*.341,.018,BRASS)
	for d:float in BOTH:
		var line:=shelf+Y*.145+X*.069*d
		b.beam(line-Z*.328,line+Z*.328,.034,.074,OX)
	if n>=3:
		for d:float in BOTH:
			for i in 3:
				var axis:=Z.rotated(Y,d*(.14+i*.222))
				var toe:=-axis*.884+Y*.241
				_tie(b,toe,.115)
				var cap:=toe+Y*(.558-.091*i)-axis*.041
				b.beam(toe,cap,.227,.055,HAMMER if i!=1 else GREEN)
				b.beam(cap-Y*.133,cap-Y*.086,.222,.063,DUST)
				b.beam(cap,cap+Y*.039,.232,.07,GUN)
	if q:
		# Short loading tackle on the magazine side of the pit.
		var upper:=Vector3(.856,1.561,-.317)
		b.beam(shelf-Z*.305,upper,.069,.068,GUN)
		b.beam(upper,upper+Z*.633,.113,.072,TRIM)
		b.beam(upper-Y*.364,upper+Z*.375,.046,.044,HAMMER)
		var end:=upper+Z*.53
		b.pipe(end-X*.059,end+X*.059,.091,BRASS,14)
		b.pipe(end,end-Y*.421,.016,GUN)
		b.pipe(end-Y*.424,end-Y*.493,.04,HIDE,10,.093)
		b.pipe(end-Y*.493,end-Y*.522,.095,GUN,10)
	elif e:
		var crown:=Vector3(-.948,1.218,0.)
		_tie(b,crown)
		for d:float in BOTH:
			var ear:=crown+Z*.175*d
			b.beam(crown-Y*.177,ear,.063,.066,HAMMER)
			b.pipe(ear-Y*.068,ear+Y*.106,.074,OX,16,.154)
			b.pipe(ear+Y*.102,ear+Y*.131,.159,BRASS,16)
			b.pipe(ear+Y*.131,ear+Y*.136,.123,MOUTH,16)

static func _flak(b,n:int,q:bool,e:bool):
	for d:float in BOTH:
		var c:=Vector3(.838,.281,d*.236)
		_tie(b,c)
		_bin(b,c,GREEN)
		for j in 5:
			var p:=c+Z*(.053*j-.103)+Y*.102
			b.pipe(p,p+Y*.338,.026,BRASS,10)
			b.pipe(p+Y*.316,p+Y*.44,.028,GUN,10,.009)
		for s:float in BOTH:
			var lip:=c+Y*.25+X*.061*s
			b.beam(lip-Z*.142,lip+Z*.142,.077,.093,HAMMER)
			b.beam(lip-Y*.15,lip,.038,.058,TRIM)
	if n>=3:
		var p:=Vector3(-.865,.611,.025)
		for d:float in BOTH:
			var side:=p+Z*.337*d
			_tie(b,side)
			b.pipe(side-X*.139,side+X*.162,.087,HIDE,12)
			b.pipe(side+X*.126,side+X*.17,.105,HAMMER,12)
			b.pipe(side+X*.17,side+X*.172,.073,MOUTH,12)
		b.pipe(p-Z*.48,p+Z*.48,.072,GREEN,16)
		b.pipe(p-Z*.16,p+Z*.16,.112,GUN,12)
	if q:
		# Paired loaded clips on an inclined hand-fed return rail.
		var heel:=-Z*.882+Y*.32
		for d:float in BOTH:_tie(b,heel+X*.317*d,.113)
		b.beam(heel-X*.339,heel+X*.339,.148,.079,GUN)
		for i in 2:
			var toe:=heel+X*(.324*i-.203)
			var head:=toe-X*.239+Y*.762
			b.beam(toe,head,.14,.16,OX)
			for k in 6:
				var bar:=toe.lerp(head,.169+k*.15)
				b.pipe(bar-Z*.155,bar+Z*.155,.043,BRASS,10)
				b.pipe(bar+Z*.151,bar+Z*.202,.042,GUN,10,.016)
	elif e:
		var centre:=Vector3(-.095,1.227,-.929)
		_tie(b,centre)
		b.pipe(centre-Z*.072,centre+Z*.084,.296,GREEN,24)
		b.pipe(centre+Z*.082,centre+Z*.098,.266,DUST,24)
		for i in 12:
			var ray:=X.rotated(Z,i*.379-.56)
			b.beam(centre+Z*.1+ray*.184,centre+Z*.101+ray*.244,.018,.012,GUN)
		b.pipe(centre+Z*.091,centre+Z*.138,.036,BRASS,8)
		b.beam(centre+Z*.123,centre+Z*.123+X*.134+Y*.16,.027,.021,TRIM)

static func _bottles(b,n:int,q:bool,e:bool):
	for sign_:float in BOTH:
		var rail:=Vector3(.873,.208,sign_*.313)
		_tie(b,rail,.138)
		b.beam(rail,rail+Y*.218,.065,.072,HIDE)
	var stock:=Vector3(.873,.212,0)
	b.block(stock,Vector3(.214,.077,.731),.008,HIDE)
	for i in 4:
		var p:=stock+Y*.028+Z*(i-1.5)*.153
		b.pipe(p,p+Y*.279,.071,GREEN,12)
		b.pipe(p+Y*.277,p+Y*.327,.071,GREEN,12,.031)
		b.pipe(p+Y*.312,p+Y*.399,.027,Color("587b66"),12)
		b.pipe(p+Y*.383,p+Y*.403,.037,HIDE)
		b.pipe(p+Y*.401,p+Y*.432+Z*.016,.01,DUST)
	for d:float in BOTH:
		var edge:=stock+X*d*.091+Y*.167
		b.beam(edge-Z*.347,edge+Z*.347,.043,.092,TRIM)
	if n>=3:
		for s:float in BOTH:
			var flank:=Vector3(-.886,.237,s*.261)
			_tie(b,flank)
			b.beam(flank,flank+Y*.387,.103,.46,HIDE)
			for j in 5:
				var slat:=flank+Y*(.06+j*.076)
				b.beam(slat-Z*.229,slat+Z*.229,.124,.066,GREEN if j%3 else HAMMER)
			b.beam(flank+Y*.405,flank+Y*.434,.148,.445,DUST)
	if q:
		for i in 4:
			# The extra-long Q3 cradle traverses the whole forward quarter.
			var spindle:=Vector3(.794-.176*i,.341+i*.208,-.812)
			if n==6:spindle.z-=.274
			b.pipe(spindle-Z*.117,spindle+Z*.111,.111,OX,12)
			b.pipe(spindle+Z*.11,spindle+Z*.155,.098,HAMMER,12)
			b.pipe(spindle+Z*.154,spindle+Z*.171,.031,BRASS,8)
			if i>0:b.beam(spindle,spindle+X*.176-Y*.208,.163,.079,GUN)
		_tie(b,Vector3(.419,.419 if n==6 else .765,-.812))
		var rail_z:=-1.086 if n==6 else -.812
		b.beam(Vector3(.794,.341,rail_z),Vector3(.897,.224,-.299),.079,.053,TRIM)
		if n==6:b.beam(Vector3(.419,.419,-.812),Vector3(.419,.765,rail_z),.06,.076,HAMMER)
	elif e:
		for d:float in BOTH:
			var mast:=Vector3(d*.35,.347,-.891)
			_tie(b,mast,.101)
			b.beam(mast,mast+Y*.634,.057,.059,GUN)
		for i in 6:
			var plank:=Vector3(.0,.551+i*.136,-.876)
			b.beam(plank-X*.603,plank+X*.603,.082,.134,HAMMER if i!=3 else TRIM)
