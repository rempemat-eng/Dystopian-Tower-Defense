extends "res://test/dry_road/finals/carrier.gd"
## Union reserve-yard plant. The ground settings, transmissions and receipts
## all occupy the same measured footprint at each stage of the job.
const SNOW:=Color("c5d3cc")
const NAVY:=Color("3f5662")
const KILN:=Color("ac5230")
const LINE:=Color("ce8746")
const TURBINE:=Color("3c7d79")
const TIMBER:=Color("845637")
const DECK:=Color("606561")
const RECLAIM:=Color("b6a073")
const TILE:=Color("c6af83")
const HAND:=Color("9e4027")

# Enamel inspection panel. Stencil numbers are physical strokes.
func plaque(o:Vector3,s:float,id:int,c:Color):
	var w:=Z*s
	box(o,Vector3(.695,.321,.054),c)
	var edge:=o+w*.03
	for x:float in S:
		for y:float in S:nut(edge+X*.302*x+Y*.117*y,w,.017)
	for j in 2:
		var a:=edge+X*.11*(1-j*2)*s
		var n:=0 if j==0 else id
		for k in 7:
			if not (([119,36,93,109,46,107,123,37,127,111][n]>>k)&1):continue
			if k in [1,2,4,5]:
				var b:=a+Y*(.054 if k<3 else -.054)+X*s*(.065 if k in [1,4] else -.065)
				box(b,Vector3(.034,.078,.009),SALT,.0)
			else:
				box(a+Y*(.107-.107*(k/3)),Vector3(.121,.028,.009),SALT,.0)

func control(at:Vector3,w:Vector3,c:Color):
	var panel:=at+Y*.421
	box(panel,Vector3(.614,.838,.424),IRON,.043)
	box(panel+w*.221,Vector3(.565,.756,.047),c)
	box(panel+Y*.446,Vector3(.681,.058,.51),STEEL,.024)
	for i in 4:
		var mid:=panel+w*.257+Y*(.224-.059*i)
		beam(mid-X*.214,mid+X*.214,.027,.046,DECK)
	for i in 3:
		var button:=panel+X*(i-1)*.136-Y*.182+w*.247
		pipe(button,button+w*.039,.053,SOOT,9)
		pipe(button+w*.028,button+w*.063,.04,[SALT,HAND,RECLAIM][i],9)
	hose([panel-X*.299,panel-X*.399-Y*.022,panel-X*.434-Y*.416],.029,BLACK)

func shoes(o:Vector3,width:float):
	box(o+Y*.058,Vector3(width,.116,width),IRON)
	for s:float in S:
		for x:float in S:nut(o+Y*.113+Vector3(width*.34*x,0,width*.34*s),Y,.032)

func meter(o:Vector3,s:float,unit:float):
	var w:=Z*s
	pipe(o-w*.085,o+w*.034,unit,IRON,24)
	pipe(o+w*.028,o+w*.074,unit*.91,COPPER,24)
	pipe(o+w*.065,o+w*.082,unit*.81,CHALK,24)
	for i in 15:
		var d:=Y.rotated(Z,(i-7)*.289)
		var mid:=o+w*.085+d*unit*.696
		beam(mid,mid-d*unit*(.22 if i%3==1 else .115),.012,.014,SOOT if i<11 else HAND)
	beam(o+w*.097,o+w*.097+(X*.376+Y*.531)*unit,.018,.023,HAND)
	nut(o+w*.101,w,.024)

func electric(o:Vector3,s:float):
	# A salvaged motor, fin stack and coupling. The cast end cover can
	# be removed without working under any of the suspended weights.
	var w:=Z*s
	pipe(o-w*.268,o+w*.277,.291,IRON,14)
	for i in 7:
		var d:=o+w*(i*.065-.211)
		pipe(d,d+w*.036,.335,TURBINE,14)
	pipe(o+w*.258,o+w*.337,.312,PETROL,14,.244)
	for i in range(-2,3):
		var end:=o+w*.34+X*.077*i
		beam(end-Y*.109,end+Y*.109,.031,.028,BLACK)
	pipe(o-w*.297,o-w*.387,.095,STEEL)
	for u:float in S:
		box(o+X*.223*u-Y*.279,Vector3(.143,.212,.476),IRON)
		nut(o+X*.248*u-Y*.172,Y)

func deck():
	# A demountable timber floor, exposed inspection pins and a low ramp.
	for s:float in S:
		var mid:=Vector3(0,.096,1.116*s)
		beam(mid-X*1.647,mid+X*1.647,.278,.192,RAIL)
		for j in range(-2,3):nut(mid+X*.693*j+Z*.141*s,Z*s,.041)
	for i in 12:
		var pnt:=Vector3(.277*(i-5.5),.252,0)
		var r:=1.365-.013*(i%4)
		box(pnt,Vector3(.269,.124,2.*r),TIMBER.lightened(.045*(i%3)))
		for s:float in S:
			var nail:=pnt+Y*.064+Z*1.102*s
			pipe(nail,nail+Y*.01,.033,STEEL,6)
			if i%3==0:
				var a:=pnt+Z*s*r+Y*.063
				p.triangle(a-X*.029,a+X*.022,a-X*.01-Z*.278*s,BAR)
	for n in 2:
		box(Vector3(1.735+n*.153,.213-.098*n,.082),Vector3(.164,.084,.736),DECK)
	for s:float in S:
		beam(Vector3(1.586,.218,.082+s*.29),Vector3(1.953,.064,.082+s*.29),.072,.134,RAIL)

func yoke(pos:Vector3):
	# One balance beam for each sling. The pivot alone enters the
	# pedestal. Its two hangers travel with the lever.
	for s:float in S:
		var side:=Z*s
		var top:=pos+side*.252
		var foot:=Vector3(top.x,.317,top.z)
		shoes(foot,.373)
		beam(foot+Y*.082,top,.151,.173,TURBINE)
		for u:float in S:
			var end:=foot+X*.511*u
			beam(end,top-Y*.327,.064,.077,RAIL)
			box(end+Y*.044,Vector3(.19,.091,.211),OXIDE)
		pipe(top-side*.061,top+side*.098,.169,STEEL)
		nut(top+side*.094,side,.092)
	var cut:=p.verts.size()
	pipe(pos-Z*.255,pos+Z*.255,.074,IRON)
	beam(pos-X*1.232,pos+X*.899,.156,.191,HAND)
	for s:float in S:
		for j in 12:
			var mid:=pos+Z*.083*s-X*(j*.072+.24)
			beam(mid-Y*.015,mid+Y*(.031 if j%4 else .091),.017,.016,TILE)
	var tail:=pos+X*.694
	for j in 4:
		box(tail-Y*(.082+j*.121),Vector3(.394,.115,.363),IRON if j%2 else STEEL)
	var anchor:=pos-X*1.106
	pipe(anchor-Y*.612,anchor,.039,STEEL,9)
	pipe(anchor-Y*.627,anchor-Y*.368,.093,HAND,8)
	var basket:=anchor-Y*.782
	pipe(basket-Y*.21,basket+Y*.103,.172,TEAL,14,.298)
	pipe(basket+Y*.101,basket+Y*.143,.334,COPPER,16)
	hoop(basket-Y*.205,Y,.183,.025,IRON,13)
	for j in 8:
		var v:=X.rotated(Y,j*TAU/8)
		pipe(basket+v*.18-Y*.203,basket+v*.302+Y*.084,.019,IRON,6)
	pipe(basket-Y*.36,basket-Y*.21,.063,RAIL,8)
	joint(cut,"scale",pos)

func decant(level:int,branch:int):
	deck()
	var twin:=level==3 and branch==0
	for z in [-.606,.606] if twin else [.0]:
		yoke(Vector3(.042,2.56,z))
	var basin:=Vector3(-1.114,.661,0)
	var across:=1.068 if twin else .614
	box(basin-Y*.165,Vector3(.982,.337,across*2),PETROL)
	box(basin,Vector3(.914,.059,across*1.87),SOOT)
	for i in 8:
		var stick:=basin+X*(.112*(i-3.5))+Y*.051
		beam(stick-Z*across,stick+Z*across,.071,.059,STEEL)
	for s:float in S:
		var lip:=basin+Z*across*s
		beam(lip-X*.531,lip+X*.526,.082,.17,IRON)
		plaque(Vector3(.097,.294,s*1.383),s,6,PETROL)
	var out:=Vector3(1.215,.596,-.674)
	if branch!=0:
		control(Vector3(1.206,.315,.838),Z,TEAL)
		pipe(out-Y*.412,out+Y*.494,.286,TEAL,16)
		pipe(out+Y*.398,out+Y*.529,.261,STEEL,16,.107)
		hose([basin-Y*.327,basin-Y*.411,out-Y*.354,out],.079,IRON)
		meter(out+X*.104+Y*.193-Z*.303,-1.,.179)
	if branch==0:
		var drum:=Vector3(1.063,.702,-.063)
		electric(drum+Z*.916,1.)
		pipe(drum-Z*.923,drum+Z*.618,.094,STEEL)
		box(drum-Z*.856-Y*.114,Vector3(.379,.546,.228),TURBINE)
		meter(drum-Z*1.031,-1.,.184)
		for s:float in S:
			var mid:=drum+Z*s*.343
			pipe(mid-Z*.183,mid+Z*.183,.275,OXIDE,18)
			for i in 7:
				var edge:=mid+Z*(i-3)*.047
				pipe(edge,edge+Z*.033,.291,RECLAIM,18)
			var swivel:=Vector3(.042,2.56,.606*s if twin else 0.)
			var eye:=swivel+Z*s*.249
			hoop(eye,Z,.145,.037,SEAM,14)
			hose([mid+Y*.289,mid+Y*.648,eye+X*.13-Y*.086],.029,STEEL)
	elif branch==1:
		# Two salvaged skins hung on a drying rack. The second outlet
		# faces outward so a crew can reach the cross-feed elbow.
		for s:float in S:
			var bar:=Vector3(-.02,1.544,1.147*s)
			pipe(bar-X*.773,bar+X*.699,.038,STEEL)
			for u:float in S:
				var pt:=bar+X*.647*u
				pipe(pt-Y*1.24,pt+Y*.084,.036,RAIL)
			for j in 10:
				var a:=bar+X*(j*.118-.602)-Y*.071
				var b:=a+X*.118
				p.quad(a,a-Y*(.627+.089*sin(j)),b-Y*(.627+.089*sin(j+1)),b,TILE if j%4 else RECLAIM)
				if j%3==0:hoop(a,X,.065,.015,IRON,10)
		if level==3:
			pipe(out+Y*.491,out+Y*1.716,.098,TURBINE)
			pipe(out+Y*1.558,out+Y*1.76,.134,IRON,12)
			pipe(out+Y*1.64-Z*.582,out+Y*1.64,.091,TURBINE)
			for j in 4:
				var a:=out+Y*1.64-Z*(.427+.035*j)
				pipe(a,a-Z*.021,.123,RECLAIM)
			meter(out+Y*1.211-Z*.126,-1.,.267)
			meter(out+Y*1.211+Z*.126,1.,.267)

func _tooth(o:Vector3,half:float):
	pipe(o-Z*(half+.187),o+Z*(half+.187),.086,STEEL,12)
	for s:float in S:
		var mount:=o+Z*s*(half+.132)
		pipe(mount-Z*.052,mount+Z*.052,.136,IRON)
		beam(mount,Vector3(mount.x,.239,mount.z),.117,.129,STEEL)
		nut(mount+Z*s*.105,Z*s,.043)
	var cut:=p.verts.size()
	# A pair of opposed flights pushes dry salt out from the centre.
	for side:float in S:
		var last:=o+X*.189
		for i in 28:
			var d:=X.rotated(Z,(i+1)*.5236)
			var next:=o+Z*side*((i+1)*half/28.)+d*.189
			beam(last,next,.088,.059,HAND if i%6 else LINE)
			if i%3==0:beam(next,next-d*.141,.088,.028,STEEL)
			last=next
		pipe(last-X*.034,last+X*.038,.043,STEEL,8)
	joint(cut,"auger",o)

func _oven(o:Vector3,hot:bool):
	var h:=1.894 if hot else 1.305
	pipe(o,o+Y*h,.419,NAVY,22)
	pipe(o+Y*h,o+Y*(h+.143),.416,STEEL,22,.251)
	pipe(o+Y*(h+.142),o+Y*(h+.206),.247,IRON,18)
	for f:float in [.091,.611,.928]:
		var ring:=o+Y*(h*f)
		pipe(ring,ring+Y*.056,.443,SEAM,18)
		for i in 6:
			var direction:=X.rotated(Y,TAU*i/6.)
			nut(ring+Y*.029+direction*.439,direction,.024)
	var vent:=o+Y*(h+.188)
	pipe(vent,vent+Y*.612,.136,OXIDE,16)
	pipe(vent+Y*.503,vent+Y*.598,.171,IRON,16)
	pipe(vent+Y*.597,vent+Y*.653,.224,ASH,16,.172)
	for j in 12:
		var a:=o+Y*(.259+j*.069)
		pipe(a,a+Y*.051,.441,COPPER if hot else ASH,18)
	meter(o+Y*(h-.263)-Z*.452,-1.,.213)
	var bend:=o+Y*(h*.646)-X*.354
	var drop:=bend-X*.459
	hose([bend,drop,drop-Y*.264,drop-Y*.322-X*.206],.078,RECLAIM)
	for j in 7:
		var wrap:=bend-X*(.083+j*.057)
		pipe(wrap,wrap-X*.036,.096,SOOT if j in [0,6] else TILE,9)

func grit(level:int,branch:int):
	var fast:=branch==0
	var pair:=fast and level==3
	# Running skids. Chain the rear corners to ice eyes in the sleepers.
	for s:float in S:
		var strip:=Z*1.097*s+Y*.092
		beam(strip-X*1.633,strip+X*1.482,.259,.183,RAIL)
		beam(strip-X*1.632,strip-X*1.935+Y*.223,.246,.156,NAVY)
		var eye:=strip+X*1.586+Z*.215*s
		pipe(eye-Y*.087,eye+Y*.325,.069,HAND)
		hoop(eye+Y*.277,X,.102,.018,STEEL,9)
		var start:=strip+X*.714+Y*.353
		for k in 12:
			var c:=start.lerp(eye+Y*.282,k/11.)-Y*.092*sin(PI*k/11.)
			hoop(c,Y if k%2 else Z,.058,.014,IRON,9)
	box(Y*.237,Vector3(3.17,.124,2.511),NAVY,.036)
	for n in range(-3,4):
		var at:=Vector3(.392*n,.311,0)
		beam(at-Z*1.229,at+Z*1.229,.056,.026,STEEL)
	# Hopper, raked front, exposed sand still showing between snow lips.
	var floor_at:=Vector3(-.623,1.187,0)
	var top:=Vector3(-.378,2.016,0)
	var bottom:=rim(floor_at,.371,.861,.053,3)
	var lip:=rim(top,.858,1.056,.077,3)
	p.band(bottom,lip,LINE)
	bead(lip,.057,IRON)
	var heap:=rim(top-Y*.049,.801,1.011,.063,3)
	var cone:=top+Y*.104-X*.172+Z*.071
	for i in heap.size():
		p.triangle(heap[i-1],heap[i],cone,SAND.lightened((i%3)*.043))
	for j in 63:
		var a:=j*2.39996
		var u:=sqrt(j/63.)
		var at:=top+Vector3(.68*u*cos(a),.112-.146*u,.94*u*sin(a))
		pipe(at-Y*.056,at+Y*.016,.052+.008*(j%4),[SAND,TILE,ASH][j%3],5,.029)
	for s:float in S:
		var w:=Z*s
		for side:float in S:
			var foot:=Vector3(-.423+side*.664,.302,1.091*s)
			shoes(foot,.271)
			beam(foot+Y*.093,foot+Y*1.696,.094,.081,NAVY)
			beam(foot+Y*.914,top+w*1.038+X*side*.679,.06,.071,RAIL)
		beam(top+w*1.031-X*.768,top+w*1.031+X*.723,.094,.083,SNOW)
		plaque(Vector3(-.41,1.708,1.047*s),s,4,NAVY)
		beam(Vector3(-.539,1.123,.94*s),Vector3(-1.561,.423,.94*s),.086,.222,KILN)
	# Patent screw replaced by two short screws on the fast branch.
	beam(Vector3(-.447,1.114,0),Vector3(-1.429,.442,0),1.858,.152,IRON)
	if pair:
		for s:float in S:
			_tooth(Vector3(-1.556,1.069,s*.636),.376)
			var toe:=Vector3(-1.643,.391,s*.839)
			beam(Vector3(-1.306,.575,s*.557),toe,.582,.081,LINE)
			for side:float in S:
				beam(toe+Z*.261*side,Vector3(-1.265,.714,s*.554+.261*side),.054,.134,IRON)
	else:_tooth(Vector3(-1.556,1.069,0),.849)
	_oven(Vector3(1.06,.319,-.539),branch==1 and level==3)
	if fast:
		var motor:=Vector3(1.061,.698,.631)
		electric(motor,1.)
		var belt:=motor+Z*.483
		for i in 2:
			var at:=belt-X*(2.617*i)+Y*(.371*i)
			pipe(at-Z*(.192 if i==0 else .121),at+Z*.116,.067,STEEL)
			pipe(at+Z*.058,at+Z*.148,.245 if i==0 else .136,IRON,14)
			nut(at+Z*.145,Z,.067)
		for side:float in S:
			beam(belt+Z*.12+Y*.244*side,belt-X*2.617+Z*.12+Y*(.371+.136*side),.064,.039,BLACK)
		var mask:=Vector3(-.144,.953,1.362)
		box(mask,Vector3(1.419,.373,.071),NAVY)
		for n in 7:
			var x:=mask+X*(n-3)*.186+Z*.038
			beam(x-Y*.126-X*.066,x+Y*.126+X*.066,.013,.069,LINE)
	elif branch==1:
		var pan:=Vector3(1.018,.434,.677)
		box(pan,Vector3(.839,.188,.912),OXIDE)
		for s:float in S:
			beam(pan+Z*.371*s,pan+Y*1.223+Z*.371*s,.077,.092,RAIL)
		for n in 5:
			var toe:=pan+Z*(n-2)*.135-X*.132+Y*.105
			var tip:=toe+Y*(1.167+.067*(n%3))+X*.317
			beam(toe,tip,.091,.094,BRIGHT if n%2 else STEEL)
			beam(tip,tip+Y*.203-X*.116,.107,.051,ASH)
		beam(pan+Y*.74-Z*.424,pan+Y*.74+Z*.424,.086,.092,HAND)
		if level==3:
			var a:=Vector3(1.072,1.708,-.217)
			hose([a,a+Z*.497,a+Z*.497+Y*.744,top+Y*.426+X*.777,top+X*.714],.094,COPPER)
			for j in 6:
				var b:=a+Z*.493+Y*(.105+j*.094)
				pipe(b,b+Y*.048,.124,TILE)
	else:control(Vector3(.981,.321,.716),Z,KILN)

func bollard(o:Vector3,small:bool,side:float):
	var r:=.456 if small else .563
	var a:=o+Y*.296
	pipe(o,a-Y*.039,r+.102,NAVY,24,r-.068)
	pipe(a-Y*.054,a+Y*.013,.113,STEEL,12)
	for j in 8:
		var d:=X.rotated(Y,j*TAU/8.)
		nut(o+d*(r+.016)+Y*.118,Y,.043)
	# Machined head, replaceable brake shoes and haul pins. The winding
	# stays on the drum axis, so the outgoing line never orbits its eye.
	var first:=p.verts.size()
	pipe(a-Y*.031,a+Y*.148,r+.082,IRON,24)
	pipe(a+Y*.146,a+Y*1.113,r-.146,RAIL,24)
	pipe(a+Y*1.109,a+Y*1.257,r+.064,KILN,24,r+.1)
	pipe(a+Y*1.247,a+Y*1.309,r+.1,OXIDE,24,r+.034)
	pipe(a+Y*1.306,a+Y*1.335,r*.726,TEAL,24)
	pipe(a+Y*1.335,a+Y*1.428,.183,DECK,12,.145)
	for j in 6:
		var d:=X.rotated(Y,TAU*j/6.)
		nut(a+Y*1.341+d*r*.547,Y,.029)
		if j%2:
			beam(a+Y*1.328+d*r*.749,a+Y*1.328+d*r*.951,.126,.024,TILE)
	joint(first,"drum",a)
	for j in 9:
		hoop(a+Y*(.218+j*.101),Y,r-.077,.053,LINE if j%4 else COPPER,23)
	var lead:=a+Y*.735+Z*(r-.081)*side
	var outlet:=lead-X*1.067
	pipe(lead,outlet,.054,LINE,9)
	for s:float in S:
		var post:=outlet+Z*.183*s
		pipe(post-Y,.001*Y+post+Y*.266,.061,STEEL,10)
		pipe(post-Y*.168,post+Y*.169,.119,TURBINE,12)
		pipe(post+Y*.243,post+Y*.314,.106,DECK,10)
	beam(outlet-Y*.177-Z*.216,outlet-Y*.177+Z*.216,.111,.067,IRON)
	beam(outlet+Y*.166-Z*.208,outlet+Y*.166+Z*.208,.111,.063,RAIL)
	var toe:=outlet-Y*1.037
	box(toe+Y*.069,Vector3(.361,.143,.678),PETROL)
	hose([outlet,outlet-X*.144,outlet-X*.221-Y*.197,outlet-X*.221-Y*.646],.051,LINE)
	hoop(outlet-X*.221-Y*.711,Z,.107,.042,IRON,14)

func capstan(level:int,branch:int):
	var pair:=branch==0 and level==3
	# Four concrete piles carry a cross-braced landing and a recessed
	# grating. Patrol crews approach the controls from the inshore edge.
	for s:float in S:
		for j:float in S:
			var o:=X*1.259*j+Z*1.069*s
			pipe(o,o+Y*.57,.238,ASH,12)
			pipe(o+Y*.11,o+Y*.191,.252,OXIDE,12)
			pipe(o+Y*.403,o+Y*.578,.264,RAIL,12)
			beam(o+Y*.117,o+Y*.559-X*.729*j,.119,.083,STEEL)
		var girder:=Y*.517+Z*1.085*s
		beam(girder-X*1.606,girder+X*1.576,.174,.237,PETROL)
		beam(girder-X*1.606+Y*.093,girder+X*1.576+Y*.093,.247,.044,IRON)
	for i in 5:
		var board:=Vector3(0,.676,(i-2)*.526)
		box(board,Vector3(3.27,.103,.521),DECK if i%2 else RAIL)
		for s:float in S:
			nut(board+X*1.489*s+Y*.056,Y,.028)
	for s:float in S:
		var mid:=Vector3(0,.542,s*1.325)
		box(mid,Vector3(3.247,.294,.078),NAVY)
		for post:float in S:
			var leg:=mid+X*post*1.197
			beam(leg-Z*.314*s,leg,.134,.149,STEEL)
			pipe(leg-Z*.131*s,leg+Z*.169*s,.298,SOOT,16)
			pipe(leg+Z*.163*s,leg+Z*.194*s,.139,STEEL,10)
		plaque(mid+Z*.056*s,s,2,KILN)
	stair(Vector3(1.893,.016,0),X,.714,3)
	var axle:=Y*.731-X*.186
	if pair:
		for s:float in S:bollard(axle+Z*.619*s,true,s)
	else:bollard(axle,false,-1. if branch!=1 else 1.)
	var motor:=Vector3(.994,1.107,-.608)
	electric(motor,-1.)
	hose([motor+Z*.326,motor+Z*.524-X*.041-Y*.249,axle+Y*.113+X*.312],.081,IRON)
	if branch!=1:
		control(Vector3(1.041,.728,.724),Z,TURBINE)
		meter(Vector3(1.025,1.824,.743),1.,.241)
		pipe(Vector3(1.025,1.479,.741),Vector3(1.025,1.827,.741),.067,STEEL)
		if branch==0:
			var top:=motor+Y*.381
			pipe(top,top+Y*.383,.218,RAIL,16)
			pipe(top+Y*.228,top+Y*.402,.152,IRON,14)
			for j in 5:
				var at:=top+Y*(.312+j*.089)
				pipe(at,at+Y*.089,.321,KILN if j%2 else STEEL,18)
			pipe(top+Y*.744,top+Y*.79,.235,TILE,14)
	else:
		# Side cradle for a deflated sleeve, strapped down. At the second
		# fitting the same carriage carries an inboard drum-lifting sling.
		var store:=Vector3(-1.106,.866,-.908)
		for s:float in S:
			var pin:=store+X*.351*s
			beam(pin-Y*.102-Z*.328,pin+Z*.313+Y*.073,.12,.104,IRON)
			hose([pin-Z*.328-Y*.079,pin-Z*.323+Y*.352,pin-Z*.178+Y*.401,
				pin+Z*.191+Y*.429,pin+Z*.318+Y*.351,pin+Z*.318-Y*.107],.031,STEEL)
		pipe(store+Y*.091-X*.469,store+Y*.091+X*.462,.273,LINE,16)
		pipe(store+Y*.091-X*.487,store+Y*.091-X*.461,.188,OXIDE,14)
		pipe(store+Y*.091-X*.498,store+Y*.091-X*.484,.096,IRON)
		var post:=Vector3(1.076,.729,.849)
		shoes(post,.594)
		var top:=post+Y*(2.267 if level==3 else .872)
		pipe(post+Y*.071,top,.111,NAVY,11)
		pipe(top-Y*.142,top+Y*.036,.154,LINE,11)
		if level==3:
			var tip:=top-X*1.947
			beam(top,tip,.134,.181,TEAL)
			beam(top-Y*.732,top-X*.807,.129,.141,RAIL)
			pipe(tip-Z*.107,tip+Z*.128,.188,KILN,16)
			pipe(tip-Z*.144,tip+Z*.167,.057,IRON)
			var sling:=tip-Y*1.177
			pipe(tip,sling,.026,IRON)
			var cut:=p.verts.size()
			pipe(sling-Y*.042,sling+Y*.362,.069,OXIDE,12)
			for s:float in S:
				var grab:=sling+X*s*.342-Y*.307
				beam(sling,grab,.094,.075,LINE)
				beam(grab,grab-Y*.358,.094,.075,LINE)
				beam(grab-Y*.358,grab-Y*.352-X*s*.121,.091,.064,IRON)
				nut(grab+Z*.041,Z,.044)
			joint(cut,"hook",sling)
		else:hoop(top+Y*.132,Z,.136,.037,STEEL,14)
