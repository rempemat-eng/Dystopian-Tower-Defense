extends Node3D
## The slip has to be kept deep enough for the loaded ferries. A spud
## barge dredges the lee of the north quay into a moored spoil lighter.
## Work stays over the water. This is not a player tool.
const Batch=preload("res://src/fieldworks.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const TAR=Color("25292a")
const SCALE=Color("695746")
const OX=Color("88442e")
const OCHRE=Color("a87537")
const OLD=Color("514338")
const ZINC=Color("98907c")
const IRON=Color("555353")
const BOW=Color("3d5452")
const TOP=Color("93856b")
const GLAZE=Color("253336")
const BRIGHT=Color("c7bc99")
const SIDES=[-1.,1.]
const AXIS=Vector3(-10.68,-.06,.08)
const HEAD=Vector3(3.11,2.38,0)
const PERIOD=18.6
var house:MeshInstance3D
var hook:MeshInstance3D
var cheeks:Array[MeshInstance3D]=[]
var falls:Array[MeshInstance3D]=[]
var capstan:MeshInstance3D
var scow:MeshInstance3D
var spoil:MeshInstance3D
var tipping:MeshInstance3D

static func _part(b:Batch,parent:Node3D,p:Vector3,tag:String)->MeshInstance3D:
	var n:=b.finish(tag)
	n.position=p
	parent.add_child(n)
	return n

static func _pontoon(b:Batch,o:Vector3,hx:float,hz:float,c:Color):
	var size:=Vector3(hx*2.,.462,hz*2.)
	b.block(o-Y*.598,size,.167,OX.darkened(.21))
	b.block(o-Y*.281,Vector3(size.x+.036,.407,size.z+.017),.171,c)
	b.block(o-Y*.047,Vector3(size.x+.081,.091,size.z+.076),.19,TOP)
	for s:float in SIDES:
		var at:=o+Z*s*hz
		b.beam(at-X*(hx-.165),at+X*(hx-.165),.066,.09,IRON)
		b.beam(at-X*(hx-.159)-Y*.31,at+X*(hx-.159)-Y*.31,.056,.047,ZINC)
		for i in 4:
			var p:=at+X*((i/3.-.5)*hx*1.41)
			b.beam(p-Y*.562,p+Y*.062,.061,.072,OX)
			b.pipe(p,p+Y*.15,.039,IRON)
			b.pipe(p+Y*.129,p+Y*.164,.061,TAR)
		for i in 3:
			var p:=at+X*(hx*(i-1)*.54)+Z*s*.067-Y*.203
			for k in 13:
				b.pipe(p+Y.rotated(Z,TAU*k/13.)*.142,p+Y.rotated(Z,TAU*(k+1)/13.)*.142,.036,TAR,7)
			b.pipe(p+Y*.141,p+Y*.214-Z*s*.113,.014,SCALE)
	for i in int(hx*5.6):
		var plank:=o+X*(-hx+.294+i*.303)
		b.beam(plank-Z*(hz-.042),plank+Z*(hz-.042),.291,.029,SCALE.lightened(.041*(i%3)))

func _init():
	var deck:=Batch.new()
	var at:=AXIS-X*1.53
	_pontoon(deck,at,2.689,1.29,BOW)
	# Deckhouse and service walk. The two piles keep the crane planted,
	# independently of the lighter's small roll as the grab unloads.
	var aft:=at-X*1.627
	deck.block(aft+Y*.399,Vector3(1.371,.783,1.553),.075,OX)
	deck.block(aft+Y*.899,Vector3(1.352,.314,1.52),.08,GLAZE)
	deck.block(aft+Y*1.079,Vector3(1.572,.101,1.76),.06,ZINC)
	deck.block(aft+Y*1.152,Vector3(.631,.059,.502),.031,IRON)
	for s:float in SIDES:
		for i in 4:
			var p:=aft+Z*s*.766+X*(.399*i-.599)
			deck.beam(p+Y*.73,p+Y*1.05,.036,.036,BRIGHT)
		var sill:=aft+Z*s*.774
		deck.beam(sill-X*.647+Y*.782,sill+X*.65+Y*.782,.083,.073,SCALE)
		var post:=AXIS-X*1.786+Z*s*1.095
		deck.pipe(post-Y*.79,post+Y*1.254,.083,IRON,13)
		deck.pipe(post+Y*1.19,post+Y*1.26,.097,ZINC,12)
		deck.block(post+Y*.13,Vector3(.312,.215,.304),.027,BOW)
		deck.beam(post-X*.454,post+Y*.482,.059,.063,OX)
		deck.beam(post+X*.429,post+Y*.482,.059,.063,OX)
		var vent:=aft+X*.38+Z*.45*s
		deck.pipe(vent+Y*1.08,vent+Y*1.34,.085,BOW)
		deck.pipe(vent+Y*1.33,vent+Y*1.41,.121,IRON,14,.084)
	deck.block(aft+Z*.784+Y*.395,Vector3(.372,.691,.04),.026,BOW)
	deck.beam(aft+Z*.833-X*.11+Y*.379,aft+Z*.833-X*.023+Y*.379,.068,.021,ZINC)
	deck.pipe(AXIS,AXIS+Y*.184,.621,TAR,24)
	deck.pipe(AXIS+Y*.127,AXIS+Y*.251,.702,SCALE,24)
	_part(deck,self,Vector3.ZERO,"DredgingBarge")
	_lighter()
	_jib()
	_grab()
	work(0.)

func _lighter():
	var b:=Batch.new()
	_pontoon(b,Vector3.ZERO,1.333,.852,IRON)
	b.block(Y*.024,Vector3(2.23,.071,1.318),.03,TAR)
	for s:float in SIDES:
		b.beam(X*1.113*s-Z*.696+Y*.145,X*1.113*s+Z*.696+Y*.145,.091,.279,BOW)
		b.beam(-X*1.127+Z*.661*s+Y*.145,X*1.127+Z*.661*s+Y*.145,.086,.279,OX)
		for i in 4:
			var c:=X*(i*.65-.976)+Z*s*.709
			b.beam(c,c+Y*.296,.051,.059,ZINC)
	var rng:=RandomNumberGenerator.new()
	rng.seed=12786
	for i in 42:
		var x:=rng.randf_range(-.91,.91)
		var p:=Vector3(x,.061,rng.randf_range(-.495,.495))
		var h:=rng.randf_range(.16,.365)
		b.pipe(p,p+Y*h-X*.062,.212,SCALE.darkened(rng.randf_range(.09,.47)),7,.085)
	scow=_part(b,self,Vector3(-7.827,-.166,-1.297),"SpoilLighter")
	# The lighter is tied off against the quay by short wire springs.
	var wire:=Batch.new()
	for s:float in SIDES:
		var end:=Vector3(-7.827+s*1.066,0.,-1.297-.852)
		var pier:=Vector3(-7.827+1.4*s,-.051,-3.79+.479*s)
		wire.pipe(pier-Y*.794,pier+Y*.159,.081,SCALE)
		wire.pipe(pier+Y*.123,pier+Y*.185,.099,TAR)
		wire.lead(pier+Y*.094,end-Y*.062,.116,.021)
	_part(wire,self,Vector3.ZERO,"LighterWarps")

func _jib():
	var b:=Batch.new()
	b.block(Vector3(-.117,.33,0),Vector3(1.734,.189,1.147),.086,IRON)
	b.block(Vector3(-.611,.623,0),Vector3(.755,.497,1.005),.108,BOW)
	for n in 7:
		var l:=Vector3(-.844+n*.077,.654,.508)
		b.beam(l,l+Y*.141,.025,.04,TAR)
	b.block(Vector3(-.957,.525,0),Vector3(.279,.514,1.232),.062,OX)
	b.block(Vector3(.082,.77,.351),Vector3(.585,.777,.426),.022,OCHRE)
	b.block(Vector3(.115,1.14,.351),Vector3(.648,.343,.413),.016,GLAZE)
	b.block(Vector3(.109,1.325,.351),Vector3(.759,.052,.531),.022,ZINC)
	for i in 3:
		var edge:=Vector3(.295*i-.178,.959,.563)
		b.beam(edge,edge+Y*.369,.028,.027,SCALE)
	for side:float in SIDES:
		var high:=Vector3(-.233,2.228,.196*side)
		var h:=HEAD+Z*.163*side
		b.beam(high,Vector3(-.861,.833,.235*side),.071,.061,IRON)
		b.beam(high,Vector3(.446,.394,.116*side),.053,.068,OX)
		b.pipe(high,h,.018,TAR)
		var toe:=Vector3(.431,.503,.125*side)
		var cap:=h+Y*.096
		var heel:=toe+Vector3(.339,.015,0.)
		b.beam(toe,cap,.071,.096,OX)
		b.beam(heel,h-Y*.065,.07,.081,OCHRE)
		b.beam(heel,toe,.085,.081,IRON)
		for n in 12:
			var a:=heel.lerp(h-Y*.065,float(n)/12.)
			var c:=toe.lerp(cap,(n+.5)/12.)
			b.beam(a,c,.036,.039,ZINC)
			b.beam(c,heel.lerp(h-Y*.065,(n+1.)/12.),.036,.039,SCALE)
			if n%3==1:b.beam(c,c-Z*.279*side,.031,.038,IRON)
	b.pipe(HEAD-Z*.187,HEAD+Z*.187,.128,TAR,16)
	b.pipe(Vector3(-.233,2.228,-.23),Vector3(-.233,2.228,.23),.079,SCALE)
	b.pipe(Vector3(.393,.694,0.),HEAD+Y*.097,.022,TAR)
	house=_part(b,self,AXIS,"Turntable")
	b=Batch.new()
	for i in 13:
		var p:=Z*(.018*i-.108)
		b.pipe(p,p+Z*.018,.137,TOP if i%2 else SCALE,15)
	for s:float in SIDES:b.pipe(Z*s*.123,Z*s*.162,.173,IRON,16)
	capstan=_part(b,house,Vector3(.393,.694,0.),"WindingDrum")
	for s:float in SIDES:
		var wire:=Batch.new()
		wire.pipe(Vector3.ZERO,-Y,.017,TAR,7)
		falls.append(_part(wire,house,HEAD+Z*.065*s,"Fall"))

func _grab():
	var b:=Batch.new()
	b.pipe(-Z*.171,Z*.171,.114,OX,15)
	b.beam(-Y*.212,Vector3.ZERO,.097,.102,ZINC)
	b.pipe(-Y*.138-Z*.082,-Y*.138+Z*.082,.054,IRON)
	hook=_part(b,house,HEAD-Y,"Clamshell")
	for s:float in SIDES:
		b=Batch.new()
		var elbow:=Vector3(.233*s,-.314,0.)
		var lip:=Vector3(.203*s,-.583,0.)
		b.beam(elbow,Vector3(0.,-.138,0.),.058,.073,IRON)
		b.beam(elbow,lip,.481,.079,OX)
		b.beam(lip,-Y*.586,.473,.077,SCALE)
		for i in 4:
			var pick:=-Y*.587+Z*(.137*i-.206)
			b.beam(pick,pick+Y*.038+X*.112*s,.044,.09,ZINC)
		for i in b.verts.size():b.verts[i].y+=.138
		cheeks.append(_part(b,hook,-Y*.138,"Jaw"))
	b=Batch.new()
	b.block(-Y*.449,Vector3(.289,.198,.375),.057,OLD)
	spoil=_part(b,hook,Vector3.ZERO,"Silt")
	b=Batch.new()
	for j in 8:
		var tip:=Vector3(.156*sin(5.4*j),.021*(j%3),.166*cos(7.34*j))
		b.pipe(tip,tip+Y*.146,.065,OLD,6,.027)
	tipping=_part(b,house,HEAD,"Discharge")

func work(time:float):
	var p:=fposmod(time,PERIOD)/PERIOD
	var carry:=smoothstep(.245,.493,p)-smoothstep(.679,.962,p)
	var haul:=smoothstep(.105,.261,p)-smoothstep(.48,.542,p)+smoothstep(.618,.714,p)-smoothstep(.878,1.,p)
	var stroke:=clampf(haul,0.,1.)
	var shut:=smoothstep(.015,.111,p)-smoothstep(.539,.62,p)
	house.rotation.y=lerpf(-.465,.456,carry)
	# The grab rises clear before slewing. The brake takes a shorter
	# drop above the hold. Both falls remain attached through the lift.
	var height:=lerpf(HEAD.y+.252,HEAD.y-.97,carry)
	var rope:=lerpf(height,.551,stroke)
	hook.position=HEAD-Y*rope
	for wire in falls:wire.scale.y=rope
	capstan.rotation.z=rope/.138
	for i in 2:cheeks[i].rotation.z=SIDES[i]*(1.-shut)*.576
	spoil.visible=shut>.853 and p<.561
	tipping.visible=p>=.561 and p<.615
	var drop:=clampf((p-.561)/.054,0.,1.)
	tipping.position=hook.position-Y*(.581+.214*drop*drop)
	scow.position.y=-.166+.012*sin(time*1.181)
	scow.rotation.x=.012*sin(time*.961+.37)
