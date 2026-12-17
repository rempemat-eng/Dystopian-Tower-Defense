extends RefCounted
## The first light hits the high ferric beds. On the floor, the old bore
## run still follows the grey silt left by the spring before it was piped.
const B=preload("res://src/fieldworks.gd")
const Geology=preload("res://src/geology.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const CLAY:=[Color("432b29"),Color("834636"),Color("a5593c"),Color("d39058")]
const SAND:=[Color("4b3935"),Color("794336"),Color("9a6245"),Color("c38152")]
const DRY:=Color("b47450")
const DARK:=Color("5a4137")
const SILT:=Color("887163")
const RUST:=Color("814934")
const STEM:=Color("625341")
const LEAF:=Color("8a8455")
const TARN:=Vector3(20.76,0,-11.)
var rng:=RandomNumberGenerator.new()
var noise:=FastNoiseLite.new()
var geo:=Geology.new(6143)
func _init():
	rng.seed=11205
	noise.seed=2151
	noise.frequency=.26

func soil(b:B,map):
	var prev:=[]
	for z in 86:
		var row:=[]
		for x in 132:
			var q:=Vector3((x-64)*.53+rng.randf_range(-.11,.12),-.002,(z-43)*.478+rng.randf_range(-.09,.09))
			var n:=noise.get_noise_2d(q.x*.72,q.z*1.43)
			var wash:=noise.get_noise_2d(q.x*.29+8.,q.z*.47)
			var vein:=noise.get_noise_2d(q.x*.41+1.,(q.z*.74-q.x*.29+n)*1.67)
			var silt:=1.-smoothstep(.16,7.,absf(q.z+1.-q.x*.068+2.5*wash))
			var high:=smoothstep(4.,11.,absf(q.z)+2.*wash+.4*n)
			var colour:=RUST.lerp(DRY,clampf(.63+.72*n+.35*vein,0.,1.))
			colour=colour.lerp(SILT,.63*silt).lerp(DARK,.26-.22*wash)
			colour=colour.lerp(Color("ce7c4d"),high*(.37+.24*vein))
			colour=colour.lerp(Color("594a41"),(1.-smoothstep(.7,1.36,Vector2((q.x-TARN.x)/5.4,(q.z-TARN.z)/2.85).length()))*.6)
			# The roof catches the sun before the yard. Bake contact and
			# the eastward penumbra into the dirt rather than painting the
			# road or re-baking a new texture at every zoom.
			var site:=Vector2(q.x,q.z)
			for block in map.SCENERY:
				var delta:Vector2=site-block[1]
				if absf(delta.x)>block[2].x+3. or absf(delta.y)>block[2].y+2.:continue
				var gap:float=(delta.abs()-block[2]).max(Vector2.ZERO).length()
				var east:float=((delta-Vector2(.91,.37)).abs()-block[2]).max(Vector2.ZERO).length()
				colour=colour.darkened(.24*(1.-smoothstep(0.,.66,gap))+.144*(1.-smoothstep(.0,1.36,east)))
			row.append([q,colour])
			if x and z:
				var corners:=[prev[x-1],prev[x],row[x],row[x-1]]
				b.quad(corners[0][0],corners[1][0],q,corners[3][0],colour)
				var k:=b.colors.size()-6
				for idx in [0,1,2,2,3,0]:
					b.colors[k]=corners[idx][1]
					k+=1
		prev=row
	# Fine streamers of sandstone grit below the road, picked out by
	# the same wind that scours the western shelves.
	for i in 1350:
		var a:=Vector3(rng.randf_range(-27.,27.),.001,rng.randf_range(-13.,13.))
		var axis:=X.rotated(Y,rng.randf_range(-.18,.46))
		var w:=rng.randf_range(.01,.053)
		var tint:=SILT.lerp(DRY,rng.randf()).darkened(rng.randf_range(.08,.33))
		b.triangle(a-axis*w,a+Z*w,a+axis*w*rng.randf_range(1.3,7.),tint)

func _ledge(b:B,from:Vector3,to:Vector3,count:int,high:float):
	var step:=(to-from)/count
	var side:=step.normalized().cross(Y)
	for i in count:
		var p:=from+step*(i+.41+rng.randf_range(-.27,.21))+side*rng.randf_range(-.34,.21)
		var w:=step.length()*rng.randf_range(.61,1.09)
		var h:=high*(.29+.45*sin(PI*(i+.5)/count)+rng.randf_range(-.21,.19))
		var d:=rng.randf_range(.82,1.26)
		var a:=-atan2(step.z,step.x)+rng.randf_range(-.13,.12)
		geo.stone(b,p,w,d,h,a,CLAY[0],CLAY[1],CLAY[2])
		var brow:=p+Y*h*.52+side*.096
		if h>.55:geo.stone(b,brow,w*.96,d*.83,h*.43,a+.053,CLAY[1],CLAY[2],CLAY[3])
		for flank:float in [-1.,1.]:
			var root:=p+side*.817*flank
			geo.stone(b,root,w*.889,.61,h*.346,a-.27,CLAY[0],CLAY[1],CLAY[2],true)
			for n in rng.randi_range(3,8):
				var pebble:=root+side*rng.randf_range(.432,.944)*flank+step*rng.randf_range(-.41,.394)+Y*.027
				var mass:=rng.randf_range(.041,.176)
				geo.stone(b,pebble,mass*1.452,mass,mass*1.08,a,CLAY[1],CLAY[2],CLAY[2])
		for k in rng.randi_range(4,9):
			var q:=p+side*rng.randf_range(.62,1.15)+step*rng.randf_range(-.42,.34)
			var r:=rng.randf_range(.061,.39)
			geo.stone(b,q,r,r*.85,r*rng.randf_range(.63,1.32),a,CLAY[0],CLAY[1],CLAY[2],true)
		if i%2:_yucca(b,p+side*1.1-step*.2,.39+rng.randf()*.38)

func _yucca(b:B,p:Vector3,size_:float):
	for j in 14:
		var axis:=X.rotated(Y,(j+.21*rng.randf())*.448)
		var length:=size_*rng.randf_range(.18,.47)
		var tip:=p+axis*length+Y*size_*rng.randf_range(.22,.71)
		var vein:=p.lerp(tip,.43)+Y*.028
		var rib:=axis.cross(Y)*size_*.056
		var hue:=STEM.lerp(LEAF,rng.randf())
		b.triangle(p,vein-rib,tip,hue)
		b.triangle(p,tip,vein+rib,hue.lightened(.091))

func shelves(b:B):
	# Leave the actual cart tracks open at all three cuts.
	geo.escarpment(b,Vector3(-4.95,-.067,-12.12),Vector3(-34.,-.067,-12.45),2.08,CLAY)
	geo.escarpment(b,Vector3(14.,-.067,-12.34),Vector3(.89,-.067,-12.33),1.21,SAND)
	geo.escarpment(b,Vector3(-33.,-.076,12.52),Vector3(31.,-.076,12.4),1.28,CLAY)
	_ledge(b,Vector3(-28.,-.04,-8.23),Vector3(-13.93,-.04,-8.48),7,2.37)
	_ledge(b,Vector3(-19.09,-.04,1.91),Vector3(-27.95,-.04,2.29),5,1.46)
	_ledge(b,Vector3(16.91,-.04,9.86),Vector3(26.34,-.04,7.83),6,1.63)

func source(b:B):
	# A low, irregular scum line against slumped stone. Leave a clear
	# intake in the south lip and benches for trapped driftwood east.
	var last:=[]
	for j in 85:
		var i:=j%84
		var a:=TAU*i/84.
		var axis:=X*(cos(a)*5.13)+Z*(sin(a)*2.37)
		var scale_:=.98+.08*sin(7.*a)+.043*cos(11.*a)+.036*cos(31.*a+.71)
		var bank:=[TARN+axis*(.65+.046*sin(a*7.)+.085*cos(a*4.))+Y*.012,TARN+axis*scale_*.932+Y*.012,TARN+axis*scale_+Y*.02,TARN+axis*scale_*1.087+Y*.006]
		if last:
			b.triangle(TARN+Y*.012,last[0],bank[0],Color("3c5655"))
			for k in 3:
				b.quad(last[k],bank[k],bank[k+1],last[k+1],[Color("4c6561"),Color("5b6660"),Color("604a42")][k])
		last=bank
		if j<84 and (bank[-1].x<18.17 or bank[-1].x>20.4):
			var r:=rng.randf_range(.085,.35)
			geo.stone(b,bank[-1]-Y*.056,r*1.5,r,r*.74,a,SAND[0],SAND[1],SAND[2],true)
			if j%4==0:_yucca(b,bank[-1],.48)
