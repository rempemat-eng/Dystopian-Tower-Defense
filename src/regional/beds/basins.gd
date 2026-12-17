extends RefCounted
## An old river bend carries the dirty wash to the south reed drain.
## The road and north intake sit above the flooded part of the floodplain.
const B=preload("res://src/fieldworks.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const CLAY:=Color("776743")
const MOSS:=Color("626638")
const REED:=Color("aa8b43")
const LEAF:=Color("6d773c")
const SILL:=Color("625f50")
var seedling:=RandomNumberGenerator.new()

# Straight banks at the bridge cheeks, eroded edges upstream and below.
static func channel(z:float)->Vector2:
	var upstream:=smoothstep(1.55,13.,-z)
	var mouth:=smoothstep(1.55,12.,z)
	var bend:=15.83-3.72*upstream+mouth*(-1.87+1.33*sin(.47*z+.67))
	var width:=1.34+upstream*(.19+.12*sin(z*1.31))+mouth*(.38+.16*cos(z*.72))
	return Vector2(bend-width,bend+width)

func reed(b:B,p:Vector3,tall:float):
	var green:=MOSS.lerp(LEAF,seedling.randf())
	for i in 8:
		var root:=p+X*seedling.randf_range(-.11,.11)+Z*seedling.randf_range(-.093,.093)
		var axis:=X.rotated(Y,seedling.randf_range(.0,TAU))
		var up:=tall*seedling.randf_range(.45,1.09)
		var lean:=axis*up*.35
		var tip:=root+lean+Y*up
		var fold:=root+lean*.25+Y*up*.65
		var edge:=axis.cross(Y)*.021
		var hue:=green.lerp(REED,seedling.randf()*.73)
		b.quad(root-edge,root+edge,fold+edge*.78,fold-edge*.78,hue.darkened(.29))
		b.triangle(fold-edge*.78,fold+edge*.78,tip,hue)
		if i==1 and up>.42:
			b.pipe(root,tip,.012,REED,5)
			b.pipe(tip,tip+Y*.111+lean*.18,.023,Color("553823"),6,.019)

func draw(b:B,w:B):
	seedling.seed=502312
	var mud:=FastNoiseLite.new()
	mud.seed=736
	mud.frequency=.17
	# Shared vertices and soil tints keep the silt variations independent
	# of the camera and leave soft moss close to the waterline.
	var old:=[]
	for j in 93:
		var row:=[]
		var z:=(j-46)*.416
		var lip:=channel(z)
		for side in 2:
			var prior:=[]
			var line:=[]
			var dir:float=[-1.,1.][side]
			var columns:int=[94,42][side]
			if j:prior=old[side]
			for i in columns:
				var x:=lip[side]+dir*(i*.61+seedling.randf_range(-.105,.105) if i else 0.)
				var zz:=z+(seedling.randf_range(-.076,.076) if i else 0.)
				var layer:=mud.get_noise_2d(x,zz*1.18)
				var grain:=mud.get_noise_2d(x*2.68,zz*5.28)
				var v:=Vector3(x,-.058,zz)
				var paint:=Color("96835f").lerp(Color("556334"),clampf(.63+.78*layer+.27*grain,0.,1.))
				if absf(zz)>10.6:
					var bank:=smoothstep(10.6,14.2,absf(zz)-.72*layer)
					v.y+=bank*(.88+layer*.88+.18*grain)
					paint=paint.lerp(Color("475b40"),bank*.57)
				if i<3:
					paint=paint.darkened(.32-.11*i)
					v.y=-.049 if i else -.107
				line.append([v,paint])
				if i and j:
					var near:Array=prior[i] if side else line[i-1]
					var far:Array=line[i-1] if side else prior[i]
					b.quad(prior[i-1][0],near[0],v,far[0],paint)
					b.colors[-6]=prior[i-1][1]
					b.colors[-5]=near[1]
					b.colors[-2]=far[1]
					b.colors[-1]=prior[i-1][1]
					if v.y<.015 and absf(zz)>11.0 and seedling.randf()<.092:reed(b,v,.39+layer*.18)
			row.append(line)
			if j:
				var a:Vector3=prior[0][0]
				var c:Vector3=line[0][0]
				b.quad(a,c,c-Y*.34,a-Y*.34,CLAY.darkened(.37))
				if absf(z)>1.84:
					var base:=a+X*dir*.093
					if seedling.randf()<.69:reed(b,base,.49+seedling.randf()*.42)
					if seedling.randf()<.6:
						b.block(a-Y*.07,Vector3(.24,.153,.318),.071,SILL.lightened(seedling.randf()*.21),seedling.randf())
		if j:
			w.quad(old[0][0][0]-Y*.083,old[1][0][0]-Y*.083,row[1][0][0]-Y*.083,row[0][0][0]-Y*.083,Color.WHITE)
		old=row
	# A broken patch of flood meadow at the old inlet.
	for patch:Vector3 in [Vector3(-21.,0.,-3.99),Vector3(-22.,0.,5.05),Vector3(6.94,0.,10.82),Vector3(23.35,0.,-10.32)]:
		for i in 87:
			var theta:=seedling.randf_range(0.,TAU)
			var v:=patch+X*2.815*cos(theta)+Z*.77*sin(theta)
			v+=X*seedling.randf_range(-.5,.5)+Z*seedling.randf_range(-.52,.52)
			if v.x< -16. and ((v.z>0. and (v.x> -20.44 or v.z<4.278))):continue
			v.y=-.072
			_damp_tuft(b,v)

func _damp_tuft(b:B,base:Vector3):
	var dx:=Vector3(seedling.randf_range(.17,.41),0.,0.)
	var dz:=Vector3(.014,0.,seedling.randf_range(.11,.31))
	var p:=base+Y*seedling.randf_range(.019,.043)
	var tone:=CLAY.lerp(Color("364b37"),seedling.randf())
	var edge:=p+dx
	for j in range(1,8):
		var theta:=j*TAU/7.
		var to:=p+(dx*cos(theta)+dz*sin(theta))*(1.+.2*sin(j*4.+p.x))
		b.triangle(p,edge,to,tone)
		edge=to
	if seedling.randf()<.51:reed(b,base,.27+seedling.randf()*.51)
