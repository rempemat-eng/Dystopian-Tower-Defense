extends RefCounted
## Sheet-only conversions. Dimensions are donor metres until the contact
## batch is built. Keep the originals issued to officers and priority loads.
const Issued=preload("res://test/board/arrivals.gd")
const ENTRIES=Issued.ENTRIES
const KEPT:={"trike":2,"sedan":0,"van":2,"bus":2,"train":2}
const NOTES:={
	"trike":["A handcart cage keeps return cans under a patched sun hood.","One boiler drum rides crosswise. A hand pump and hose replace the tailboard.","The gatehouse gets a closed tank with matching saddles."],
	"sedan":["The chief clerk keeps both horns, four doors and the original roof.","The marshal lost the bonnet. Bridge rail protects the radiator and a spare hangs off the boot.","The survey crew grafted a van roof over the rear seat to carry its folded levelling gear."],
	"van":["The tyre gang cut out a whole side. A fitter travels beside the spare wheels.","Long repair sleeves sit in two cradles above a cut-down van body.","The motor pool still has a lockable shop and a factory cable drum."],
	"bus":["A cut-open coach gets fenced benches and a patched canvas shade.","A stepped rock canopy shields riders in the old quarry coach.","Night crews keep the doors, roof vents and the rear bike rack."],
	"train":["Two upright yard tanks share a trailer with a strapped ladder and a filling hose.","A heat screen and one long salvaged kiln drum replace the return tank.","The priority draw travels with sealed hose lockers and matching rails."]
}

static func fit(key:String,variant:int,model:Node3D):
	if variant==KEPT[key]:
		Issued.fit(key,variant,model)
		return
	var kit:=Conversion.new()
	kit.mark=variant
	var unit:=Issued.Shop.UNIT
	match key:
		"trike":
			kit.courier()
			unit=.333
		"sedan":
			kit.inspector()
			unit=.291
		"van":kit.service()
		"bus":kit.coach()
		"train":kit.drawbar()
		_:return
	for child in model.get_children():
		if child is Node3D:child.hide()
	for i in kit.p.verts.size():
		kit.p.verts[i]*=unit
		kit.p.colors[i]=kit.p.colors[i].srgb_to_linear()
	var skin:=kit.p.mesh(true)
	skin.name="Study"
	model.add_child(skin)

class Conversion extends "res://test/board/arrivals.gd":
	const RED:=Color("9e4230")
	const CHALK:=Color("bda985")
	const BLACK:=Color("27201f")

	func line(points:Array,r:float,c:Color):
		for i in range(1,points.size()):
			_rod(points[i-1],points[i],r,c,7)

	func stack(foot:Vector3,h:float,r:=.087):
		var top:=foot+Y*h
		var exit:=top-X*r*2.3+Y*r*1.8
		line([foot,top,exit],r,TAR)
		Body.collar(p,foot+Y*h*.12,h*.53,r*1.28,IRON)
		for i in [.15,.59,.87]:
			Body.collar(p,foot+Y*h*i,.054,r*1.37,TIN)
		var normal:=top.direction_to(exit)
		Shop.disk(p,exit,normal,r,TIN)
		Shop.disk(p,exit+normal*.009,normal,r*.79,BLACK)

	func tally(c:Vector3,m:float):
		for i in 4:_strip(c+X*m*(i-1.5)*.47,X*m*.071,Y*m*(.67+i*.064)+X*m*.094,BONE)
		_strip(c+Z*.007,X*.97*m+Y*.456*m,Y*.092*m,BONE)

	func strap(c:Vector3,w:float,h:float,ink:Color):
		_strip(c+Y*h,Z*w,X*.054,ink)
		for s:float in [-1.,1.]:
			_strip(c+Y*h*.5+Z*w*s,Y*h*.5,X*.053,ink)
			_box(c.x,c.y+.133,c.z+w*s,.163,.094,.055,TIN)

	func spare(at:Vector3,r:float,hub:Color):
		# A threaded spindle, with a nut and a folded keeper.
		Body.wheel(p,at,1.,r,0.,r*.59,hub)
		_rod(at-Z*.044,at+Z*r*.72,r*.092,TIN,7)
		_strip(at+Z*r*.705,X*r*.49+Y*r*.18,Y*r*.05,OCHRE)

	func bars(c:Vector3,half:float,height:float,colour:Color):
		# Fasten folded rail to two different lengths of bent channel.
		for s:float in [-1.,1.]:
			var end:=c+Z*s*half*.68
			_rod(end-X*.432,end+X*.091,.107,IRON)
			_rod(end-Y*.102,end+Y*height,.066,colour)
			_rod(end-X*.293,end+Y*height*.721,.062,RUST)
		var beam:=Z*half+Y*.047
		_rod(c-beam,c+beam,.144,colour)
		_rod(c+Y*height-beam*.814,c+Y*height+beam*.814,.061,TIN)
		for i in 4:
			_strip(c+X*.113+Z*half*(.05+i*.134)+Y*.018,Y*.077-Z*.044,Z*.034,CHALK)

	func engine(c:Vector3):
		# The bonnet and the near wing are gone, leaving the cooling fan,
		# rocker covers and one return hose visible over the chassis rails.
		Body.press(p,c,Vector3(.856,.372,.682),IRON,.047)
		for s:float in [-1.,1.]:
			var row:=c+Z*s*.252+Y*.219
			Body.press(p,row,Vector3(.775,.191,.241),OXIDE if s<0 else TIN,.032)
			for i in 4:
				var stub:=row+X*(.164*i-.241)+Z*s*.098
				line([stub,stub+Z*s*.113,stub+Z*s*.113-Y*.246],.041,RUST)
			_rod(row-Z*s*.197+Y*.084,row-Z*s*.207+Y*.202,.074,TAR,7)
		Body.collar(p,c+Y*.268,.117,.212,GLASS,12)
		Body.collar(p,c+Y*.38,.044,.227,CHALK,12)
		var fan:=c+X*.473
		Steel._shaft(p,fan-X*.041,fan+X*.031,.271,TAR,-1,10)
		for i in 6:
			var spoke:=Y.rotated(X,TAU*i/6.)
			_strip(fan+X*.04+spoke*.131,spoke*.093,spoke.cross(X)*.034,TIN)
		line([c-X*.23+Y*.258+Z*.384,c-X*.368+Y*.314+Z*.487,c-X*.419-Y*.174+Z*.505,c+X*.032-Y*.16+Z*.403],.036,TAR)

	func visor(center:Vector3,axis:Vector3,up:Vector3,colour:Color):
		# Leave a horizontal sight line under the deep rain lip.
		_strip(center,axis,up,GLASS)
		var normal:=up.cross(axis).normalized()
		if normal.x<-.05:normal=-normal
		var face:=center+normal*.019
		_strip(face-up*.416,axis,up*.576,colour)
		_strip(face+up*.85,axis,up*.15,IRON)
		for side:float in [-1.,1.]:
			_strip(face+axis*side*.835+up*.425,axis*.165,up*.27,colour)
			Shop.disk(p,face+axis*side*.884+normal*.013,normal,.034,TIN,5)
		Shop.wear(p,face-up*.464+axis*.156+normal*.012,axis*.58,up*.21,RUST)

	func courier():
		# Keep the original rider, forks and drive. Stretch the
		# service cart to carry cans or take the extra wash drum.
		_trike()
		var edge:=Vector3(-.863,.737,0)
		var basket:=Vector3(-.863,.737,0)
		if mark==0:
			var tray:=basket-X*.22
			_box(-1.062,.692,0,1.385,.088,1.27,PRIMER)
			for s:float in [-1.,1.]:
				_rod(Vector3(-1.721,.662,.53*s),Vector3(-.87,.346,.33*s),.053,IRON)
			for i in 3:
				var can:=Vector3(-1.49,.748,.363*(i-1))
				Body.press(p,can+Y*.292,Vector3(.4,.573,.342),[RUST,OCHRE,PINE][i],.057)
				_rod(can-X*.092+Y*.624,can+X*.091+Y*.624,.059,IRON)
			_rack(tray,1.224,1.243,.621)
			strap(Vector3(-1.551,.729,0),.636,.697,LEATHER)
			strap(Vector3(-.814,.729,0),.635,.588,TAR)
			# Three warped bows are sewn into a strip of patched shade cloth.
			for j in 3:
				var foot:=Vector3(-1.691+.574*j,.802,0)
				var ridge:=foot+Y*(1.262-.062*(j%2))
				for s:float in [-1.,1.]:
					var shoulder:=ridge+Z*.65*s-Y*.174
					line([foot+Z*s*.622,shoulder,ridge],.034,TIN)
					if j:
						var prev:=edge+Z*.65*s-Y*.174
						p.quad(edge,prev,shoulder,ridge,CHALK if j==1 else PRIMER)
						p.quad(prev,prev-Y*.155,shoulder-Y*.211,shoulder,BLUE if j==1 else OCHRE)
				edge=ridge
			var lamp:=Vector3(.913,1.006,0)
			_strip(lamp-Z*.019+Y*.251,Z*.298,Y*.244-X*.078,BLUE)
			_strip(lamp+X*.008+Y*.377,Z*.221,Y*.053-X*.012,GLASS)
			_spare(Vector3(-1.71,1.092,0),-X,.271)
		else:
			# An extra drum on a back rack. The loop is the gravity outlet.
			_box(-1.473,.68,.013,.684,.117,.881,OXIDE)
			for s:float in [-1.,1.]:
				_rod(Vector3(-1.72,.635,s*.393),Vector3(-.996,.369,s*.338),.051,TIN)
			var c:=Vector3(-1.483,1.098,0)
			Steel._shaft(p,c-Z*.566,c+Z*.568,.353,TIN,-1,14)
			for s:float in [-1.,1.]:
				var pin:=c+Z*s*.339
				_rod(pin-Z*.038,pin+Z*.038,.369,RUST,12)
				_rod(pin-X*.344-Y*.343,pin-X*.34,.052,IRON)
				_rod(pin+X*.345-Y*.343,pin+X*.347,.051,IRON)
			Shop.disk(p,c+Z*.573,Z,.284,RED,12)
			Body.collar(p,c+Y*.321,.084,.133,LEATHER)
			Body.rim(p,c+Z*.658,Z,.206,.064,TAR)
			line([c+Y*.044+Z*.56,c+Y*.224+Z*.659,c+Y*.216+X*.299+Z*.666,c+X*.456+Z*.543],.031,TAR)
			stack(Vector3(-.441,.75,-.398),1.12,.06)
			_rod(Vector3(-.43,.723,-.416),Vector3(-.73,.441,-.288),.07,IRON)
			_box(.996,.821,.008,.092,.206,.593,CHALK)
			_box(-.858,1.081,.516,.423,.211,.112,PRIMER)
			tally(Vector3(-.856,1.079,.581),.091)

	func inspector():
		var gate:=mark==1
		var body:=Color("456060") if gate else Color("794433")
		_box(-.058,.39,0,4.481,.211,1.38,TAR)
		var nose:=1.073 if gate else 2.217
		_shell([[-2.26,nose,.417,.823,.159],[-2.359,nose+.048,.67,.913,.124],
			[-2.248,nose,.956,.864,.184],[-2.174,nose-.063,1.048,.806,.148]],
			[IRON,body,body])
		_wheels(-1.446,.416,1.003,OXIDE if gate else TIN,BLUE)
		_wheels(1.502,.353,.956,TIN,IRON)
		# Glass tapers to the passenger cell. The survey car keeps a longer
		# rear roof in place of the boot lid and rear windscreen.
		var end:=-1.163 if gate else -2.034
		_shell([[end-.209,1.074,1.01,.817,.083],[end,.575,1.573,.706,.083],
			[end+.085,.453,1.678,.671,.128]],[GLASS,OCHRE if gate else TIN])
		visor(Vector3(.866,1.291,0),Z*.677,Y*.275-X*.226,body if gate else PRIMER)
		for s:float in [-1.,1.]:
			var out:=Z*s
			var side:=Vector3(.231,.804,s*.927)
			_strip(side,-X*s*.524,Y*.243,OXIDE if gate else BLUE)
			_strip(side-X*.351+out*.009+Y*.122,X*.081,Y*.021,CHALK)
			_strip(side-Y*.207+out*.019,X*.49,Y*.023,BONE)
			_rod(Vector3(-.31,.991,s*.808),Vector3(-.362,1.664,s*.708),.076,IRON)
			_rod(Vector3(.969,.992,s*.763),Vector3(.54,1.593,s*.698),.068,TIN)
			_rod(Vector3(end-.153,1.,s*.793),Vector3(end+.033,1.628,s*.692),.083,body)
			_mesh(Vector3(-.802,1.313,.787*s),X*.374,Y*.228-out*.047,4)
			_mirror(Vector3(.703,1.04,.793*s),s,.214)
			_box(-2.317,.736,.651*s,.089,.145,.252,RED)
			_rod(Vector3(-1.03,.468,s*.966),Vector3(.968,.468,s*.966),.07,TIN)
		Ticket.ticket(p,Vector3(.277,.826,.938),-X*.187,Y*.102,7+mark)
		_box(-2.309,.502,0,.211,.149,1.747,TIN)
		if gate:
			# A rolling barrier. The cast radiator sits behind a wedge of
			# weighbridge rail. The marshal's beacons sit on the roof posts.
			for s:float in [-1.,1.]:
				_rod(Vector3(.997,.635,.574*s),Vector3(2.341,.548,.547*s),.132,IRON)
				_rod(Vector3(1.052,1.01,.703*s),Vector3(2.221,.66,.664*s),.047,TIN)
			_rod(Vector3(1.503,.352,-.852),Vector3(1.503,.352,.852),.107,IRON)
			engine(Vector3(1.485,.904,0))
			_box(2.068,.734,0,.161,.547,.912,TAR)
			for i in 6:_strip(Vector3(2.155,.542+i*.074,0),Z*.398,Y*.015,TIN)
			_box(1.578,.856,-.706,1.021,.166,.434,BLUE)
			_box(2.127,.79,-.698,.176,.216,.271,LENS)
			bars(Vector3(2.401,.468,0),1.05,.488,OXIDE)
			_rack(Vector3(-1.789,1.052,0),.894,1.432,.203)
			spare(Vector3(-1.777,1.213,.622),.417,OXIDE)
			_bottle(Vector3(-1.783,1.062,-.294),.278,.67,BLUE)
			_box(-.22,1.73,0,.341,.111,1.357,IRON)
			for side:float in [-1.,1.]:_beacon(Vector3(-.218,1.78,.504*side))
			stack(Vector3(.956,.538,-.822),1.312,.064)
		else:
			_strip(Vector3(1.546,1.058,0),X*.51,Z*.703,CHALK)
			for j in 4:_strip(Vector3(1.3+.113*j,1.074,.414),X*.029,Z*.217,IRON)
			_lights(2.268,.746,.427,.31)
			_bumper(2.328,.458,.878,PINE)
			for s:float in [-1.,1.]:
				_strip(Vector3(-1.573,1.309,.801*s),X*.463,Y*.297-Z*.052*s,PINE)
				_box(-1.692,1.647,.607*s,.863,.087,.11,TIN)
			tally(Vector3(-1.67,1.304,.818),.188)
			_rack(Vector3(-.793,1.677,0),2.373,1.298,.328)
			_spare(Vector3(-1.439,1.759,-.204),Y,.402)
			for j in 3:
				var a:=Vector3(-2.457,2.104+.117*(j%2),.328+.116*j)
				var b:=a+X*3.773-Y*.064
				_rod(a,b,.072,[OCHRE,TIN,RED][j],7)
				for x in [0.,.47,.91]:_rod(a.lerp(b,x),a.lerp(b,x+.054),.079,CHALK)
			for x in [-1.865,.341]:
				line([Vector3(x,1.785,.215),Vector3(x,2.253,.234),Vector3(x,2.253,.657),Vector3(x,1.842,.657)],.057,TAR)
			_box(-.469,1.865,-.113,.775,.305,.757,PRIMER)
			_beacon(Vector3(-.295,2.026,-.21))
			_rod(Vector3(-2.222,.875,-.582),Vector3(-2.482,2.624,-.487),.023,TAR)

	# A driver's compartment can survive losing the rest of the body.
	# Retain the A-pillars and two doors, build the service gang's own bed.
	func service():
		var shop:=mark==0
		var shell:=BLUE if shop else OXIDE
		_box(-.044,.438,0,5.257,.244,1.658,TAR)
		_box(-1.147,.807,0,3.722,.22,2.098,IRON)
		_shell([[.528,2.664,.544,.92,.152],[.518,2.793,.819,1.048,.104],[.522,2.626,1.378,.973,.146]],
			[TIN,shell])
		_shell([[.516,2.222,1.366,.992,.114],[.557,1.678,2.232,.911,.116],
			[.624,1.663,2.408,.856,.176]],[GLASS,CHALK])
		_cab_face(2.222,1.337,.789,.878,.531,shell)
		visor(Vector3(2.008,1.717,0),Z*.793,Y*.412-X*.248,RUST if shop else BLUE)
		_lights(2.792,.991,.5,.327)
		bars(Vector3(2.887,.613,0),1.06,.602,TIN if shop else IRON)
		_wheels(1.959,.43,1.13,TIN,IRON,.27)
		_wheels(-1.91,.485 if shop else .432,1.124,RUST,shell,.31)
		for s:float in [-1.,1.]:
			var side:=Z*s
			_strip(Vector3(1.141,1.068,1.051*s),X*.54,Y*.328,OXIDE if shop else PINE)
			_rod(Vector3(.671,1.336,.995*s),Vector3(.735,2.308,.929*s),.085,CHALK)
			_rod(Vector3(1.893,1.382,.953*s),Vector3(1.567,2.235,.904*s),.058,shell)
			_strip(Vector3(1.132,1.746,.983*s),X*.39,Y*.227-side*.019,SKY)
			_box(.792,1.312,1.087*s,.212,.054,.071,TIN)
			_box(.661,.45,1.042*s,.893,.102,.31,TIN)
			_box(-2.987,.774,.856*s,.121,.173,.279,RED)
			_rod(Vector3(-2.944,.739,.716*s),Vector3(-2.017,.432,.668*s),.099,RUST)
		Ticket.ticket(p,Vector3(1.117,1.106,1.065),-X*.232,Y*.149,3+mark)
		_box(.504,1.634,0,.167,1.571,1.951,IRON)
		if shop:
			# Cut off the slider and one sidewall. A chained wheel stand
			# sits behind the work step, under half the old sheet roof.
			_box(-1.297,1.708,-.961,3.466,1.594,.128,BLUE)
			_box(-2.975,1.625,0,.16,1.464,1.875,CHALK)
			for x in [-2.937,-1.668,.377]:
				_rod(Vector3(x,.89,.982),Vector3(x,2.573,.964),.074,RUST)
			for i in 3:
				var at:=Vector3(-2.681+i*.395,2.555,0)
				_strip(at,X*.201,Z*1.068,[TIN,CHALK,PRIMER][i])
			_rod(Vector3(-2.984,2.521,.964),Vector3(.446,2.533,.964),.068,IRON)
			_rod(Vector3(.334,1.798,.961),Vector3(-.512,2.497,.965),.041,TIN)
			for j in 3:
				_spare(Vector3(-2.313,.925+.208*j,.143),Y,.493)
			spare(Vector3(-2.275,1.974,.466),.499,OCHRE)
			strap(Vector3(-2.27,.903,.123),.76,1.611,TAR)
			_bottle(Vector3(-.94,.911,-.373),.373,.99,RED)
			engine(Vector3(-.119,1.123,.398))
			_box(-.684,.61,1.112,1.571,.109,.447,TIN)
			_box(-1.878,2.654,-.048,1.741,.208,1.61,PRIMER)
			_spare(Vector3(-2.034,2.768,0),Y,.533)
			_spare(Vector3(-2.034,2.969,0),Y,.487)
			strap(Vector3(-2.016,2.544,0),.827,.645,OCHRE)
			_beacon(Vector3(.995,2.403,.523))
			fitter(Vector3(-1.076,.953,.723),OCHRE)
		else:
			_box(-1.168,1.314,0,3.554,.841,1.888,IRON)
			for i in 3:
				var face:=Vector3(-2.315+1.113*i,1.388,1.056)
				_strip(face,X*.546,Y*.448,[OXIDE,CHALK,BLUE][i])
				_strip(face+Y*.275+Z*.023,X*.143,Y*.042,TAR)
			_box(-1.222,1.871,0,3.551,.237,1.992,TIN)
			for x in [-2.414,1.085]:
				for s:float in [-1.,1.]:
					var post:=Vector3(x,2.643,s*.918)
					_rod(post-Y*(.822 if x<0 else .443),post,.069,IRON)
				_rod(Vector3(x,2.548,-1.021),Vector3(x,2.548,1.021),.092,TAR)
			for i in 3:
				var start:=Vector3(-3.536+.162*i,2.888,.56*(i-1))
				var end:Vector3=start+X*[6.644,6.214,6.546][i]
				var paint:Color=[PINE,TIN,OXIDE][i]
				_rod(start,end,.257,paint,12)
				for tip in [end,start]:
					_rod(tip-X*.138,tip+X*.008,.292,IRON,12)
					Shop.disk(p,tip+X*.009,X,.286,TIN,12)
					Shop.disk(p,tip+X*.016,X,.209,TAR,12)
			for x in [-2.414,1.085]:strap(Vector3(x,2.478,0),.913,.682,OCHRE)
			_ladder(Vector3(-1.261,2.046,.384),3.179)
			Body.rim(p,Vector3(-1.256,1.593,1.217),Z,.381,.136,TAR)
			_rod(Vector3(-1.268,1.945,1.194),Vector3(-1.275,1.885,.932),.071,IRON)
			stack(Vector3(.301,1.374,-1.027),1.914)
			_beacon(Vector3(.027,1.982,.741))

	func fitter(hip:Vector3,coat:Color):
		# A fitter sits on a bench with work boots on the boarding step.
		Body.collar(p,hip,.426,.178,coat,8,.23)
		Body.collar(p,hip+Y*.376,.092,.225,BONE,8)
		Body.collar(p,hip+Y*.455,.13,.204,coat,8,.126)
		Body.collar(p,hip+Y*.567,.247,.145,LEATHER,8)
		Body.collar(p,hip+Y*.767,.147,.187,OCHRE,8,.116)
		for s:float in [-1.,1.]:
			var knee:=hip+X*.142*s+Z*.343
			var boot:=knee-Y*.313+Z*.054
			_rod(hip+X*s*.093,knee,.124,IRON)
			_rod(knee,boot,.093,GLASS)
			_box(boot.x,boot.y,boot.z+.067,.183,.128,.253,TAR)
			var elbow:=hip+X*.288*s+Y*.203+Z*.038
			_rod(hip+X*s*.14+Y*.452,elbow,.099,coat)
			_rod(elbow,knee+Y*.118,.072,LEATHER)

	func coach():
		var day:=mark==0
		var paint:=RED if day else OCHRE
		_box(-.077,.464,0,7.108,.28,1.922,TAR)
		_shell([[-3.625,3.603,.544,1.023,.154],[-3.637,3.713,.836,1.139,.145],
			[-3.589,3.634,1.212,1.138,.181]], [IRON,paint])
		_wheels(-2.158,.534 if day else .498,1.214,CHALK,IRON,.31)
		_wheels(2.049,.453,1.191,RUST,BLUE,.288)
		_shell([[1.673,3.61,1.208,1.126,.104],[1.692,3.621,1.598,1.124,.14],
			[1.698,3.429,2.478,1.08,.159],[1.752,3.302,2.656,1.,.149]],
			[paint,GLASS,CHALK])
		_cab_face(3.629,1.625,.938,.831,.196,paint)
		visor(Vector3(3.575,2.026,0),Z*.999,Y*.397-X*.071,IRON if day else PINE)
		_lights(3.708,.951,.553,.341)
		bars(Vector3(3.811,.638,0),1.131,.577,OXIDE)
		_box(3.467,2.579,0,.19,.208,1.426,GLASS)
		for i in 3:_strip(Vector3(3.571,2.574,(i-1)*.278),Z*.079+Y*.025,Y*.063,AMBER)
		for s:float in [-1.,1.]:
			var door:=Vector3(2.977,1.489,s*1.171)
			_strip(door,X*.411,Y*.939,BLUE if day else RED)
			for half in [-1.,1.]:
				_strip(door+X*.175*half+Z*.021*s,X*.147,Y*.826,GLASS)
			_box(3.021,.466,1.148*s,.861,.134,.338,TIN)
			_box(-3.606,.807,.877*s,.157,.263,.14,RED)
			for j in 3:
				var skirt:=Vector3(-.986+j*.837,.908,1.156*s)
				_strip(skirt,X*.398,Y*.241,[paint,PRIMER,CHALK][j])
				_strip(skirt+Y*.138+Z*.006*s,X*.087,Y*.026,IRON)
			var start:=Vector3(-3.51,.669,s*.66)
			_rod(start,Vector3(-4.044,.708,s*.667),.093,IRON)
		_carrier()
		Ticket.ticket(p,Vector3(1.168,.952,1.176),-X*.209,Y*.132,5+mark)
		if day:
			# Captive twins of the old luggage rails now carry a tarp.
			# The aisle stays open behind the bulkhead.
			_box(1.674,1.87,0,.096,1.44,2.17,IRON)
			for s:float in [-1.,1.]:
				_box(-.929,1.317,.668*s,5.154,.257,.546,LEATHER)
				_box(-.902,1.564,.454*s,5.084,.632,.098,PRIMER)
				for i in 4:
					var x:float=-3.439+i*1.657
					var post:=Vector3(x,1.158,1.122*s)
					_rod(post,post+Y*(1.295 if i==0 else 1.569),.061,IRON)
				for h:float in [1.55,1.782]:
					_rod(Vector3(-3.469,h,1.141*s),Vector3(1.69,h,1.141*s),.051,TIN)
				_box(-1.,.926,1.237*s,1.938,.078,.327,IRON)
			for j in 3:
				var rib:=Vector3(-1.789+j*1.657,2.683-(.087 if j==1 else 0.),0)
				line([rib-Z*1.159,rib+Y*.322,rib+Z*1.159],.053,TIN)
				if j<2:
					var next:=rib+X*1.657+Y*(-.087 if j==0 else .087)
					for s:float in [-1.,1.]:
						var edge:=Z*1.168*s
						p.quad(rib+edge,rib+Y*.328,next+Y*.328,next+edge,PRIMER if j else CHALK)
						p.quad(rib+edge,rib+edge-Y*.236,next+edge-Y*.186,next+edge,PINE)
			for i in 4:fitter(Vector3(.989-.804*i,1.476,.688),[BLUE,OXIDE,OCHRE,PINE][i])
			_spare(Vector3(-2.707,1.954,.033),Y,.508)
			strap(Vector3(-2.707,1.777,0),1.157,.392,TAR)
			_bottle(Vector3(-2.391,1.452,.763),.25,.672,RED)
			stack(Vector3(-3.457,1.217,-.864),1.433,.118)
		else:
			_shell([[-3.587,1.741,1.198,1.129,.133],[-3.571,1.763,1.596,1.123,.138],
				[-3.401,1.754,2.417,1.091,.154],[-3.353,1.803,2.65,.957,.214]],[BLUE,GLASS,paint])
			for s:float in [-1.,1.]:
				for i in 6:
					var pane:=Vector3(-3.067+i*.863,2.043,1.152*s)
					_strip(pane,X*.395,Y*.363,SKY if i%2 else GLASS)
					if i in [0,3]:
						_strip(pane+Z*s*.017,X*.399,Y*.348,PRIMER if i==3 else RED)
					else:_mesh(pane+Z*s*.019,X*.397,Y*.347,4)
				_box(-.862,1.543,1.221*s,5.169,.145,.14,IRON)
				# Roof screen overlaps are carried by the old window posts.
				for j in 4:
					var lower:=Vector3(-3.322+1.695*j,1.516,1.21*s)
					line([lower,lower+Y*1.173,lower+Y*1.512-Z*s*.209],.077,RUST)
			for j in 3:
				var r:=Vector3(-2.555+j*1.82,2.958+.131*(j%2),0)
				Body.press(p,r,Vector3(1.998,.112,2.487),[PRIMER,TIN,BLUE][j],.042)
				for k in 6:_strip(r+Y*.062+X*(k-2.5)*.326,X*.034,Z*1.19,IRON)
			_box(.261,2.772,0,5.451,.277,1.088,IRON)
			_ladder(Vector3(-.153,3.2,-.46),5.538)
			spare(Vector3(-2.963,1.712,1.232),.481,RUST)
			tally(Vector3(-.438,2.04,1.183),.274)
			stack(Vector3(-3.556,1.148,.608),2.23,.115)
			_beacon(Vector3(2.991,2.659,.633))

	func drawbar():
		# The two draw eyes straddle the pin. Nothing extends from one
		# tank to the other across the articulation.
		var town:=mark==0
		var coat:=RED if town else PINE
		_box(2.798,.814,0,5.048,.34,1.866,IRON)
		_box(-3.185,.824,0,4.187,.346,1.862,RUST)
		_box(-3.176,1.074,0,4.267,.203,2.318,IRON)
		_box(1.673,1.063,0,2.831,.223,2.215,TAR)
		for x:float in [-4.392,-2.071,.909,2.052,4.517]:
			_wheels(x,.481 if x>0 or town else .545,1.246,TIN if x>0 else OCHRE,coat if x>0 else IRON,.342)
		for s:float in [-1.,1.]:
			var a:=Vector3(-1.524,.759,.68*s)
			var b:=Vector3(.618,.759,.63*s)
			var eye:=Vector3(-.249,.774,0)
			line([a,eye,b],.113,TIN)
			line([a,a.lerp(b,.3)-Y*.289,a.lerp(b,.526)-Y*.376,b],.039,TAR)
			_box(-5.317,.991,.849*s,.092,.165,.428,RED)
		Body.collar(p,Vector3(-.249,.575,0),.382,.146,OXIDE,7)
		var front:=4.342 if town else 5.267
		_shell([[3.079,front,.816,1.036,.129],[3.06,front+.053,1.924,1.151,.168],
			[3.153,front-.128,2.866,1.072,.196],[3.181,front-.208,3.073,.998,.159]], [coat,GLASS,CHALK if town else PRIMER])
		visor(Vector3(front+.014,2.414,0),Z*.989,Y*.471-X*.079,TIN if town else OXIDE)
		for s:float in [-1.,1.]:
			_rod(Vector3(3.165,1.856,1.081*s),Vector3(3.245,3.013,1.038*s),.082,TIN)
			_box(3.761,1.529,1.176*s,1.055,.752,.112,PINE if town else OCHRE)
			_box(3.607,.581,1.133*s,.793,.152,.415,TIN)
			_mirror(Vector3(front-.247,1.933,1.093*s),s,.226)
			_mesh(Vector3(3.731,2.411,1.155*s),X*.507,Y*.368-Z*.026*s,5)
		Ticket.ticket(p,Vector3(3.741,1.472,1.244),-X*.223,Y*.164,7+mark)
		_lights(5.348,1.274,.551,.39)
		bars(Vector3(5.419,.791,0),1.224,.673,TIN if town else RUST)
		if town:
			engine(Vector3(4.823,1.378,0))
			_box(5.252,1.231,0,.166,.692,1.91,IRON)
			stack(Vector3(3.161,1.028,1.074),2.693,.132)
			_tank(1.513,2.38,.804,TIN,BLUE)
			for i in 2:
				var x:float=-4.218+2.032*i
				var body:=Vector3(x,1.176,0)
				var h:=2.277 if i==0 else 1.796
				_bottle(body,.912,h,BLUE if i else CHALK)
				Body.collar(p,body+Y*h,.147,.257,TIN,9)
				Body.collar(p,body+Y*h*.458,.14,.939,RED,14)
				strap(body,.991,h+.047,IRON)
				_rod(body+X*.733+Z*.682,body+X*.733+Z*.682+Y*h,.073,RUST)
			_rack(Vector3(-3.164,1.175,0),4.162,2.176,.739)
			Body.rim(p,Vector3(-3.19,2.129,1.147),Z,.444,.162,TAR)
			line([Vector3(-4.513,2.29,.824),Vector3(-4.233,2.12,1.067),Vector3(-3.157,2.586,1.143),Vector3(-2.544,2.399,1.14),Vector3(-2.503,1.877,.821)],.074,TAR)
			for x:float in [-4.317,-3.891]:
				_rod(Vector3(x,.998,1.076),Vector3(x,3.612,1.039),.042,IRON)
			for j in 7:_rod(Vector3(-4.337,1.378+j*.343,1.063),Vector3(-3.866,1.378+j*.343,1.063),.039,TIN)
		else:
			stack(Vector3(2.926,1.149,-.879),2.638,.119)
			_tank(1.454,2.412,.653,RUST,TIN)
			_tank(-3.164,4.152,1.001,OXIDE,PRIMER)
			_rack(Vector3(4.059,3.045,0),1.634,1.673,.306)
			_spare(Vector3(4.125,3.112,0),Y,.518)
			strap(Vector3(4.102,3.042,0),.876,.315,OCHRE)
			for x:float in [-4.657,-3.229,-1.722]:
				for s:float in [-1.,1.]:
					var a:=Vector3(x,1.149,1.151*s)
					line([a,a+Y*1.504,a+Y*2.472-Z*s*.276],.086,RUST)
			for j in 3:
				var a:=Vector3(-4.439+1.288*j,2.905,1.224)
				_strip(a,X*.665,Y*.776-Z*.196,[TIN,PRIMER,BLUE][j])
				for k in 4:_strip(a+X*(k-1.5)*.316+Z*.026,X*.041,Y*.771-Z*.195,IRON)
			_rod(Vector3(-4.993,2.013,1.173),Vector3(-1.275,2.013,1.173),.145,TAR,9)
			for x:float in [-4.51,-3.083,-1.584]:
				_rod(Vector3(x-.086,2.013,1.173),Vector3(x+.086,2.013,1.173),.162,TIN,9)
			_beacon(Vector3(3.086,3.112,.666))
