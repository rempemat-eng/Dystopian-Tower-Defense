extends "res://test/concepts/road_kit.gd"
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
var screw:Node3D
var bank:Node3D
var snow:Array[Node3D]=[]
var flakes:Array[Node3D]=[]
var track:Array[Node3D]=[]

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
	b.block(Vector3(1.641,.704,0),Vector3(.536,.029,1.166),.024,ICE)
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
	hose(b,[p+Y*.36,p+Y*.498+Z*.066,p+Y*.59+Z*.266,p+Y*.565+Z*.416],.117,MARK)
	b.pipe(p+Y*.587+Z*.278,p+Y*.559+Z*.464,.133,IRON,12,.154)
	b.pipe(p+Y*.559+Z*.464,p+Y*.557+Z*.473,.113,TAR,12)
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
	_tracks(b)
	_cut(b)
	_sledge(b)
	cab(b,Vector3(.511,.512,0),MARK,BONE,false,false)
	b.block(Vector3(-.261,.618,0.),Vector3(.87,.351,.648),.049,WRAP)
	b.block(Vector3(-.28,.798,0.),Vector3(.849,.065,.619),.041,ICE)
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
	bank=mount("Bank",Vector3.ZERO)
	# Overlapping drifts bank up where the chute actually lands. Lower,
	# broader skirts merge the individual loads into one windrow.
	for i in 39:
		b=B.new()
		var x:=-1.54+i*.138+.034*sin(i*8.21)
		var z:=1.398+.081*sin(i*.77)+.062*cos(i*2.923)
		var h:=.165+.039*sin(i*.92)+.046*cos(i*2.86)
		var r:=.347+.063*sin(i*5.67)
		var heel:=b.ring(0.,-.023,0.,r,.27,13,i)
		var mid:=b.ring(.024*sin(i),h*.67,.037,r*.61,.168,13,i)
		var lip:=b.ring(.052*cos(i),h,.082,r*.23,.049,13,i)
		b.band(heel,mid,ICE.darkened(.037*(i%3)))
		b.band(mid,lip,ICE)
		b.cap(lip,ICE.lightened(.061))
		snow.append(assemble(b,"Settled",Vector3(x,0.,z),bank))
	for i in 72:
		b=B.new()
		b.pipe(-X*.016,X*.017,.023,ICE.darkened(.053*(i%3)),7,.008)
		flakes.append(assemble(b,"Spindrift"))
	pose(0.,Vector3.ZERO)

func pose(t:float,_target:Vector3):
	var d:=travel(t)
	for i in track.size():
		var a:=i*4.19637/41.-d
		track[i].position=_shoe(a)+Vector3(-.69,0.,.397*(-1. if i<41 else 1.))
		var tangent:=_shoe(a+.01)-_shoe(a-.01)
		track[i].rotation.z=atan2(tangent.y,tangent.x)
	screw.rotation.z=t*7.17
	bank.position.x=-d
	for lump in snow:
		var depth:=smoothstep(-.109,.274,1.134+d-lump.position.x)
		lump.visible=depth>0.
		lump.scale=Vector3(.59+.41*depth,.001+.999*depth,.4+.6*depth)
	bank.visible=get_meta("action",false)
	for i in flakes.size():
		var k:=fposmod(.393*i+t*1.43,1.)
		var f:=flakes[i]
		f.position=Vector3(1.53-(.389+.289*sin(i*8.))*k,1.244+.64*k-1.837*k*k,.477+(.895+.202*sin(2.81*i))*k)
		f.rotation.z=3.7*k+.847*i
		f.scale=Vector3.ONE*(.25+1.23*absf(sin(i*.766)))*(.06+.94*sin(k*PI))
	tell(t,.21,"grit")
	tell(t,2.37,"scour")
	tell(t,4.38,"grit")
	roll(t,d)
