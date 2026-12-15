extends "res://test/dry_road/local/roadster.gd"
## Exchange salvage rig. A roller carriage on a long pickup frame.
## Twin skids pass inside the outer bogies and lower to the ballast.
func build():
	patrol(true)
	axle(2.119,.498,.963,.341,CORK,.64)
	axle(3.273,.498,.963,.341,INLET,.64)
	var pivot:=Vector3(1.159,1.276,0)
	var start:=p.verts.size()
	for side:float in S:
		var d:=Z*side
		var origin:=pivot+d*.352
		beam(origin,origin+X*3.866,.382,.117,IRON)
		for x:float in [.07,.553,1.468,2.566,3.471,3.781]:
			var low:=origin+X*x+Y*.061
			beam(low-Z*.185,low+Z*.185,.071,.021,CORK)
		for j in 18:
			var at:=origin+X*(.122+.215*j)+Y*.074
			beam(at-Z*.163,at+Z*.163,.039,.046,STEEL)
		var toe:=origin+X*3.854
		beam(toe-X*.312+Y*.084,toe+X*.195-Y*.257,.385,.047,TEAL)
		for sign:float in S:
			var rail:=origin+d*.176*sign+Y*.055
			beam(rail,rail+X*3.713,.048,.083,INLET)
		beam(origin-X*.022,origin+Y*.327+X*.021,.378,.089,TEAL)
		for k in 3:
			var station:=origin+X*(.821+k*1.175)
			beam(station,station-d*.352,.046,.062,ANVIL)
	joint(start,"ramp",pivot)
	pipe(pivot-Z*.926,pivot+Z*.926,.084,IRON,18)
	# The driver carries a chain winch hard against the back of the cab.
	var spool:=Vector3(.784,1.578,0)
	pipe(spool-Z*.407,spool+Z*.407,.164,TAR,20)
	for j in 21:
		var station:=spool+Z*((j-10)*.034)
		pipe(station-Z*.011,station+Z*.011,.172,STEEL if j%3 else ANVIL,18)
	for side:float in S:
		var d:=Z*side
		pipe(spool+d*.383,spool+d*.424,.202,BRICK,20)
		pipe(spool+d*.417,spool+d*.483,.099,ANVIL,14)
		beam(spool+d*.468,spool+d*.468-Y*.581,.086,.106,BROWN)
		var skirt:=Vector3(.698,1.257,side*.865)
		beam(skirt,skirt+X*3.972,.454,.101,INLET)
		for j in 9:
			var cap:=skirt+X*(.254+j*.43)+Y*.069
			beam(cap-Z*.191,cap+Z*.191,.389,.034,ANVIL if j%3 else ASH)
			for z:float in [-.161,.166]:rivet(cap+Z*z+Y*.017,Y)
		for k in 5:
			var stop:=skirt+X*(.05+.928*k)
			beam(stop,stop-Y*.409-d*.244,.07,.087,IRON)
			var wall:=stop+d*.236
			grip(wall-X*.008,wall+X*.128,d,.057,GOLD)
			beam(wall-X*.013,wall+X*.462,.038,.087,BRICK)
		var locker:=Vector3(1.062,.777,.971*side)
		box(locker,Vector3(.794,.524,.384),INLET,.037)
		box(locker+d*.207,Vector3(.72,.433,.031),FIN)
		grip(locker+d*.227+Y*.113-X*.089,locker+d*.227+Y*.113+X*.089,d,.033)
		var support:=Vector3(.811,1.169,side*.812)
		pipe(support,support+Y*1.307,.041,STEEL)
		pipe(support+Y*.483,support+X*.521,.047,ANVIL)
		box(support+Y*1.315,Vector3(.204,.089,.22),IRON)
		pipe(support+Y*1.36,support+Y*1.5,.096,SUN,12,.073)
		for j in 5:
			var at:=support+Y*(.499+j*.174)
			pipe(at,at-d*.818,.021,ANVIL)
		var toe:=skirt+X*3.877
		beam(toe,toe-Y*.391,.344,.087,TEAL)
		for j in 3:
			var stripe:=toe+X*.048-Y*(.061+.114*j)
			sheet(stripe-d*.159,stripe+d*.158+Y*.039,stripe+d*.158-Y*.023,stripe-d*.159-Y*.066,X,TAPE)
	for y:float in [1.717,2.442]:
		var at:=Vector3(.814,y,0.)
		beam(at-Z*.822,at+Z*.822,.073,.091,ANVIL)
	beam(Vector3(.809,2.319,0),Vector3(.809,1.661,0),.057,.043,STEEL)
