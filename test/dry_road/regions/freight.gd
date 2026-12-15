extends "res://test/dry_road/bowser.gd"
## Same four-axle chassis and pump. A coastal rack takes three exchange
## drums. The boiler run needs one jacketed tank and a shielded return.
const Fit=preload("res://test/dry_road/regions/fittings.gd")
var winter:=false

func build():
	var fit:=Fit.new(p)
	var livery:=Fit.OXBLOOD if winter else Fit.KEEL
	chassis(-4.21,4.21,1.13,2.29)
	for x:float in [-3.12,-1.24,1.53,3.31]:
		axle(x,.848,1.258,.818,STEEL if x<0 else livery)
		if winter and x>0.:
			for s:float in S:fit.chains(Vector3(x,.848,s*1.258),.848,.818)
	cab(Vector3(-3.23,1.328,.774),.765,livery)
	powerpack(Vector3(-3.17,1.371,-.554),.818)
	nose_rail(-4.304,1.08,1.599)
	for s:float in S:
		lamp(Vector3(-4.339,1.345,s*1.165),.169)
		var step:=Vector3(-2.467,.58,s*1.41)
		for i in 3:
			box(step+Y*.286*i,Vector3(.446,.068,.311),IRON)
		for k:float in S:pipe(step+X*.194*k,step+X*.194*k+Y*.87,.031,STEEL)
		var bin:=Vector3(.149,1.067,s*1.344)
		box(bin,Vector3(1.082,.751,.562),livery,.049)
		for j:float in S:box(bin+X*j*.36,Vector3(.068,.78,.589),IRON)
		tally(bin+Z*.284*s,.446,.368,s)
	if winter:_lagged()
	else:_rack(fit)
	fit.finish(winter,{RED:livery,SEA:Fit.BLUE if winter else Fit.OXBLOOD})

func _walkway(h:float):
	var deck:=Vector3(.868,h,0.)
	box(deck,Vector3(5.881,.109,1.056),IRON)
	for s:float in S:
		var rail:=deck+Z*.489*s
		for j in 6:
			var o:=rail+X*(-2.74+1.104*j)
			pipe(o-Y*.22,o+Y*.94,.029,STEEL)
			pipe(o-Y*.199,o+Y*.089,.048,RUST)
		for y:float in [.48,.907]:
			pipe(rail-X*2.75+Y*y,rail+X*2.78+Y*y,.031,STEEL)
	# Operator and access beside the filler pipe.
	hand(deck-X*1.73+Y*.944,false,Fit.BLUE if winter else Fit.OILSKIN)
	valve(deck-X*2.16+Y*.717,.241)
	pipe(deck-X*2.16,deck-X*2.16+Y*.72,.068,RUST)
	ladder(Vector3(4.217,.522,-.392),h-.444)
	box(Vector3(3.971,h,-.318),Vector3(.553,.105,.711),IRON)

func _rack(fit):
	# Each drum has a separate narrow flange, strap, filler and low drain.
	for z:float in S:
		beam(Vector3(-2.12,1.921,.899*z),Vector3(3.97,1.921,.899*z),.194,.198,IRON)
		for x:float in [-1.893,.07,2.024,3.91]:
			var u:=Vector3(x,1.921,z*.899)
			beam(u,u-Y*.595-Z*.245*z,.132,.141,STEEL)
			beam(u,u+Z*.408*z,.152,.132,RUST)
	for j in 3:
		var c:=Vector3(-1.042+1.963*j,2.935,0.)
		var coat:Color=[Fit.OXBLOOD,Color("9b5938"),Color("703525")][j]
		pipe(c-Z*1.274,c+Z*1.274,.914,coat,40)
		for s:float in S:
			var d:=Z*s
			var end:=c+d*1.275
			pipe(end-d*.043,end+d*.024,.947,STEEL,40)
			pipe(end+d*.024,end+d*.061,.876,coat,40,.828)
			pipe(end+d*.061,end+d*.072,.783,coat.darkened(.081),40)
			tally(end+d*.078,.804,.63,s)
			# Lugs on the upper half are lifting points. Tie rods fasten
			# the straps to the lower rack at the opposite tangent.
			for x:float in S:
				var lug:=end+Vector3(.613*x,.552,0.)
				pipe(lug,lug+d*.131,.071,STEEL)
				var shoe:=c+d*.899+X*.924*x
				beam(shoe,shoe-Y*1.014,.099,.05,IRON)
				box(shoe-Y*.632,Vector3(.089,.155,.131),STEEL)
			pipe(c+d*.856,c+d*.954,.94,IRON,40)
			pipe(c+d*.881,c+d*.931,.951,STEEL,40)
			var outlet:=end-Y*.55
			pipe(outlet,outlet+d*.202,.136,IRON,14)
			pipe(outlet+d*.148,outlet+d*.214,.157,Fit.OILSKIN,14)
			pipe(outlet+d*.178,outlet+d*.178-Y*.481,.061,STEEL)
		pipe(c+Y*.912,c+Y*1.063,.342,IRON,24)
		pipe(c+Y*1.021,c+Y*1.089,.369,STEEL,24)
	for s:float in S:
		var line:=Vector3(-1.193,1.904,1.451*s)
		pipe(line,line+X*4.351,.077,STEEL)
		for j in 3:
			var o:=line+X*(.151+1.963*j)
			pipe(o-X*.091,o+X*.091,.107,Fit.OILSKIN)
		hose([line,line-X*.684,line-X*.849-Z*.24*s,Vector3(-2.347,1.89,-.451)],.077,Fit.TAR)
		var q:=Vector3(.149,1.188,1.677*s)
		fit.fender(q-X*.417,q+X*.416,.087,q-X*.49-Z*.11*s,q+X*.49-Z*.11*s)
	_walkway(4.048)
	# Live end of the bonding manifold drops to the rear quick coupling.
	return_line(Vector3(4.058,2.637,.472),.95)
	hose([Vector3(3.15,1.904,1.451),Vector3(3.822,1.907,1.451),Vector3(3.823,2.632,1.11),Vector3(3.823,2.632,.473)],.071,IRON)
	# Salt-proof breather elbow above the spray from the fore axle.
	hose([Vector3(-3.43,2.421,-.543),Vector3(-3.279,3.10,-.814),
		Vector3(-3.279,3.752,-.814),Vector3(-3.052,3.792,-.814)],.117,Fit.TAR)
	pipe(Vector3(-3.107,3.792,-.814),Vector3(-2.972,3.792,-.814),.147,IRON)

func _lagged():
	var c:=Vector3(.915,2.955,0.)
	vessel(c,6.086,1.329,Fit.DUCK,4)
	for i in 4:
		var at:=c+X*((i-1.5)*1.305)
		# Canvas is tucked under each steel band. One panel was patched.
		var shell:=Fit.BLUE if i==2 else Color("758c94")
		pipe(at-X*.571,at+X*.571,1.348,shell,48)
		for q:float in S:
			pipe(at+X*q*.557,at+X*q*.584,1.354,Fit.DUCK,48)
			var seam:=at+Z*1.226*q+Y*.567
			pipe(seam-X*.572,seam+X*.572,.029,IRON,9)
			for n in 5:
				var stud:=seam+X*(n-2)*.228
				pipe(stud,stud+Z*.049*q,.024,BRIGHT,6)
	tally(c-X*.652+Z*1.363,.774,.598)
	for s:float in S:
		var line:=Vector3(-1.675,2.154,s*1.195)
		pipe(line,line+X*5.24,.118,Fit.DUCK,16)
		for i in 24:
			var o:=line+X*(i+.5)*5.24/24.
			pipe(o-X*.022,o+X*.022,.123,STEEL if i%4 else IRON)
		hose([line,line-X*.317,line-X*.426-Z*.42*s,Vector3(-2.31,1.965,-.52)],.089,Fit.OXBLOOD)
	_walkway(4.598)
	reel(Vector3(3.116,2.802,1.447),.526)
	return_line(Vector3(4.058,2.637,.472),.95)
	var radiator:=Vector3(-4.053,2.011,-.547)
	for j in 6:
		var blade:=radiator+Y*(j-2.5)*.152
		beam(blade-Z*.529,blade+Z*.529,.079,.115,Fit.BLUE)
	for s:float in S:beam(radiator+Z*.498*s-Y*.473,radiator+Z*.498*s+Y*.473,.079,.107,STEEL)
