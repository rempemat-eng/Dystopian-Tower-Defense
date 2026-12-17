extends "res://src/regional/return/fleet/road_kit.gd"
## A chained maintenance tractor and its separate fuel sledge. The helical
## screw takes both outside cuts to the centre, under the discharge chute.
const TITLE:="Clearing train"
const KIND:="vehicle"
const PEER:="boiler"
const RULE:="Banks snow across the outside shoulder. Clear the turnout or hold the other exit."
const STOP:="thaw"
const POST:="none"
const WIDTH:=8.5
const STILL:=3.
const MARK:=Color("b34b20")
const WRAP:=Color("966131")
const ICE:=Color("ccd6d0")
const BLUE:=Color("526771")
var cheeks:Array[Node3D]=[]
var screw:Node3D
var chute:Node3D
var flakes:Array[Node3D]=[]
var track:Array[Node3D]=[]
var runners:Array[MultiMesh]=[]
var powder:Array[MultiMesh]=[]

# Retain all 82 independent shoes and the three shades of blown
# snow. Once the site's climate material is on the mesh, submit
# those five repeated forms together instead of 121 separate draws.
func _batch(piece:MeshInstance3D,count:int)->MultiMesh:
	var group:=MultiMesh.new()
	group.transform_format=MultiMesh.TRANSFORM_3D
	group.mesh=piece.mesh
	group.instance_count=count
	var actor:=MultiMeshInstance3D.new()
	actor.multimesh=group
	actor.name=piece.name
	actor.material_override=piece.material_override
	actor.cast_shadow=piece.cast_shadow
	add_child(actor)
	return group

func batch():
	if runners:return
	for side in 2:runners.append(_batch(track[41*side],41))
	for colour in 3:powder.append(_batch(flakes[colour],13))
	for mesh in track:mesh.free()
	for mesh in flakes:mesh.free()
	track.clear()
	flakes.clear()

func travel(t:float)->float:return (t-3.)*.926

func _shoe(d:float)->Vector3:
	const HALF:=1.495
	const R:=.192
	const CAP:=R*PI
	d=fposmod(d,2.*(HALF+CAP))
	if d<HALF:return Vector3(d,.02,0.)
	d-=HALF
	if d<CAP:return Vector3(HALF,R+.02,0.)-Y.rotated(Z,d/R)*R
	d-=CAP
	if d<HALF:return Vector3(HALF-d,.02+R*2.,0.)
	d-=HALF
	return Y*(R+.02)+Y.rotated(Z,d/R)*R

func _tracks(b:B):
	for i in 6:
		var x:float=-.69+i*.299
		wheel(b,x,.169,.372,MARK if i in [0,5] else BLUE,self,false)
	for s:float in SIDES:
		for i in 41:
			var pad:=B.new()
			pad.block(Vector3.ZERO,Vector3(.096,.03,.242),.006,TAR)
			pad.beam(Vector3(0,-.012,-.117),Vector3(0,-.012,.117),.019,.014,ASH)
			pad.pipe(Vector3(0.,.015,0.),Vector3(0.,.015,s*.14),.016,DIRT,6)
			track.append(assemble(pad,"TrackShoe"))
		var sill:=Vector3(.064,.47,.389*s)
		b.block(sill,Vector3(1.97,.09,.31),.043,MARK)
		for i in 6:
			var corner:=sill+Vector3(i*.306-.736,.035,s*.109)
			var size:=.092+.031*sin(i*2.37)
			if i%3==0:continue
			b.pipe(corner-Y*.01,corner+Y*(.034+.009*sin(i*5.)),size,ICE.darkened(.067*(i%2)),9,size*.49)
			b.pipe(corner+X*.089-Y*.014,corner+X*.106+Y*.022,.066,ICE,8,.021)
	# Half-chain bogie in front of the carriage takes the blower's weight.
	b.block(Vector3(.18,.336,0),Vector3(2.05,.25,.66),.034,IRON)

func _cut(b:B):
	b.block(Vector3(1.105,.39,0),Vector3(.22,.297,.643),.038,MARK)
	b.block(Vector3(1.372,.359,0),Vector3(.109,.658,1.237),.048,WRAP)
	b.block(Vector3(1.649,.656,0),Vector3(.58,.097,1.24),.03,MARK)
	b.block(Vector3(1.641,.704,0),Vector3(.536,.029,1.166),.024,ICE.darkened(.34))
	for s:float in SIDES:
		var pivot:=Vector3(.835,.454,.468*s)
		var edge:=Vector3(1.359,.189,.546*s)
		b.beam(pivot,edge,.071,.108,IRON)
		b.pipe(pivot,pivot.lerp(edge,.5)+Y*.195,.046,BLUE,13)
		b.pipe(pivot.lerp(edge,.5)+Y*.195,edge+Y*.442,.029,TIN,13)
		b.block(Vector3(1.595,.361,.578*s),Vector3(.462,.545,.082),.025,WRAP)
		b.beam(Vector3(1.477,.066,.577*s),Vector3(2.027,.052,.641*s),.113,.056,IRON)
		b.beam(Vector3(1.799,.543,.612*s),Vector3(1.95,.077,.644*s),.06,.067,ASH)
		lamp(b,Vector3(1.929,.621,s*.484),X,.057)
		# Two sacrificial cheeks shield the mouth. They bolt outside the
		# guide shoes and clear the rotor tube and its split axle.
		var cheek:=B.new()
		var web:=Vector3(1.535,.385,s*.65)
		cheek.block(web,Vector3(.248,.45,.04),.016,BLUE)
		cheek.beam(web-X*.112+Y*.201,web+X*.108+Y*.201,.056,.078,ICE)
		cheek.beam(web-X*.092-Y*.179,web-X*.026+Y*.18,.049,.068,OX)
		for j in 4:
			var nut:=web+Vector3(-.09,.18-j*.125,.019*s)
			cheek.pipe(nut,nut+Z*.03*s,.018,ASH,6)
		# Narrow top return folds onto the plate protecting the chute.
		var bent:=Vector3(1.62,.697,.65*s)
		cheek.block(bent-Y*.059,Vector3(.439,.212,.04),.01,BLUE)
		cheek.block(bent+Y*.04-Z*s*.127,Vector3(.432,.028,.284),.008,BLUE)
		cheek.beam(bent+Y*.058-X*.18-Z*.05*s,bent+Y*.058+X*.188-Z*.12*s,.021,.046,ICE)
		cheeks.append(assemble(cheek,"PloughPlate"))
	var rotor:=B.new()
	rotor.pipe(-Z*.633,Z*.633,.088,IRON,18)
	for s:float in SIDES:
		var last:=Y*.238
		var root:=Y*.073
		for i in range(1,46):
			var frac:=i/45.
			var u:=Y.rotated(Z,TAU*1.53*frac)
			var c:=Z*s*.514*frac
			var inner:=c+u*.072
			var outer:=c+u*.238
			rotor.quad(last,outer,inner,root,DIRT if s<0 else OX)
			rotor.pipe(last,outer,.015,TIN,6)
			last=outer
			root=inner
		var c:=Z*s*.632
		rotor.pipe(c,c+Z*s*.023,.109,TAR,14)
		rotor.pipe(c+Z*s*.023,c+Z*s*.055,.076,ASH,12)
		rotor.pipe(c+Z*s*.051,c+Z*s*.069,.042,OX,8)
	screw=assemble(rotor,"Auger",Vector3(1.789,.327,0.))
	var p:=Vector3(1.529,.688,.014)
	b.pipe(p,p+Y*.389,.126,MARK,14)
	for dy:float in [.034,.301]:b.pipe(p+Y*dy,p+Y*(dy+.042),.149,TAR,16)
	var head_piece:=B.new()
	hose(head_piece,[Y*.36,Y*.498+Z*.066,Y*.59+Z*.266,Y*.565+Z*.416],.117,MARK)
	head_piece.pipe(Y*.587+Z*.278,Y*.559+Z*.464,.133,IRON,12,.154)
	head_piece.pipe(Y*.559+Z*.464,Y*.557+Z*.473,.113,TAR,12)
	chute=assemble(head_piece,"Chute",p)
	b.pipe(p-X*.134,p+Y*.416-X*.112,.018,ASH)

func _sledge(b:B):
	b.block(Vector3(-1.586,.188,0),Vector3(1.054,.121,.709),.043,DIRT)
	b.pipe(Vector3(-2.04,.497,0),Vector3(-1.146,.497,0),.262,BLUE,19)
	for s:float in SIDES:
		b.beam(Vector3(-2.137,.032,s*.256),Vector3(-1.123,.032,s*.256),.088,.052,TAR)
		b.beam(Vector3(-1.123,.032,s*.256),Vector3(-.99,.155,s*.256),.079,.041,ASH)
		for x:float in [-1.867,-1.323]:
			b.beam(Vector3(x,.027,s*.256),Vector3(x,.188,s*.256),.063,.062,OX)
			b.pipe(Vector3(x,.5,0),Vector3(x+.047,.5,0),.27,TAR,20)
		b.beam(Vector3(-1.091,.2,s*.213),Vector3(-.773,.298,s*.06),.035,.04,IRON)
		tally(b,Vector3(-1.58,.497,s*.273),s,1.19)
	# Sled cradle, anti-sway checks and wire guard around the filler.
	for x:float in [-1.848,-1.298]:
		for s:float in SIDES:
			var toe:=Vector3(x,.235,.303*s)
			b.beam(toe,toe+Y*.146-Z*.116*s,.075,.059,IRON)
			b.pipe(toe,toe+Y*.058,.022,TIN,7)
	for s:float in SIDES:
		hose(b,[Vector3(-1.941,.224,s*.30),Vector3(-1.941,.504,s*.312),Vector3(-1.19,.504,s*.312),Vector3(-1.19,.226,s*.30)],.017,ASH)
		b.beam(Vector3(-1.699,.755,s*.078),Vector3(-1.699,.875,s*.078),.014,.02,IRON)
	b.pipe(Vector3(-1.634,.724,0),Vector3(-1.634,.816,0),.132,OX,15)
	b.pipe(Vector3(-1.634,.82,0),Vector3(-1.634,.856,0),.145,ICE,16)
	hose(b,[Vector3(-1.483,.602,.211),Vector3(-1.12,.49,.217),Vector3(-.854,.634,.209),Vector3(-.433,.661,.275)],.031,TAR)

func _init(_branch:int=-1):
	var b:=B.new()
	b.fixed_upright=true
	_tracks(b)
	_cut(b)
	_sledge(b)
	cab(b,Vector3(.511,.512,0),MARK,Color("8d7961"),false,false)
	b.block(Vector3(-.261,.618,0.),Vector3(.87,.351,.648),.049,WRAP)
	b.block(Vector3(-.28,.798,0.),Vector3(.849,.065,.619),.041,ICE.darkened(.31))
	# Frost collects on the seams. The louvres stay dark over the warm block.
	for j in 6:
		var fin:=Vector3(-.565+.109*j,.834,-.063)
		b.block(fin,Vector3(.044,.02,.356),.006,IRON)
		b.block(fin+X*.019+Y*.008,Vector3(.01,.012,.318),.004,TIN)
	exhaust(b,Vector3(-.473,.743,.203),.55)
	# Both rods are braced back into the snowplough chassis.
	for s:float in SIDES:
		hose(b,[Vector3(.217,.465,s*.37),Vector3(.467,.545,s*.431),Vector3(.864,.478,s*.411),Vector3(1.219,.496,s*.252),Vector3(1.413,.388,s*.19)],.017,TAR)
		for i in 8:
			var p:=Vector3(1.46+.273*(i%2),.139+(i/2)*.108,s*.62)
			b.pipe(p-Z*.01*s,p+Z*.013*s,.011,ASH,6)
	b.pipe(Vector3(.68,1.019,0),Vector3(.68,1.364,0),.016,IRON,8)
	lamp(b,Vector3(.681,1.361,0),X,.074)
	for s:float in SIDES:
		for i in 8:
			var a:=Vector3(-.591+i*.048,.568,.329*s)
			b.beam(a,a+Y*.155+X*.027,.019,.022,IRON)
		b.pipe(Vector3(-.671,.784,s*.306),Vector3(-.671,.916,s*.306),.019,ASH)
		b.pipe(Vector3(-.671,.916,s*.306),Vector3(.137,.916,s*.306),.019,ASH)
		b.pipe(Vector3(.137,.916,s*.306),Vector3(.137,.784,s*.306),.019,ASH)
	assemble(b,"WinterTrain")
	Enamel.dress(self,"boiler","thaw")
	for i in 39:
		b=B.new()
		b.pipe(-X*.016,X*.017,.023,ICE.darkened(.053*(i%3)),7,.008)
		flakes.append(assemble(b,"Spindrift"))
	run({"age":0.,"distance":0.,"banking":0.},null)

func run(e:Dictionary,_map):
	var t:float=e.age
	for j in 2:cheeks[j].visible=e.get("armor",2)>j
	var d:float=e.distance
	for i in 82:
		var a:=i*4.19637/41.-d
		var station:=_shoe(a)+Vector3(-.69,0.,.397*(-1. if i<41 else 1.))
		var tangent:=_shoe(a+.01)-_shoe(a-.01)
		var bearing:=atan2(tangent.y,tangent.x)
		var form:=Transform3D(Basis(Z,bearing),station)
		if runners:runners[i/41].set_instance_transform(i%41,form)
		else:track[i].transform=form
	screw.rotation.z=t*7.17
	var charge:float=e.get("banking",0.)
	chute.rotation.y=PI-.89*(1.-smoothstep(.0,.19,charge))
	var submitted:=[0,0,0]
	for i in 39:
		var k:=fposmod(.393*i+t*1.43,1.)
		var visible_flake:=charge>=.19 and k<minf(1.,charge*1.65)
		if not powder:flakes[i].visible=visible_flake
		if not visible_flake:continue
		var tip:=Vector3(1.53-(.389+.289*sin(i*8.))*k,1.244+.64*k-1.837*k*k,-.459-(1.096+.192*sin(2.81*i))*k)
		var gains:=Vector3.ONE*(.25+1.23*absf(sin(i*.766)))*(.06+.94*sin(k*PI))
		var form:=Transform3D(Basis(Z,3.7*k+.847*i).scaled(gains),tip)
		if not powder:flakes[i].transform=form
		else:
			powder[i%3].set_instance_transform(submitted[i%3],form)
			submitted[i%3]+=1
	for colour in powder.size():powder[colour].visible_instance_count=submitted[colour]
	roll(t,d)
