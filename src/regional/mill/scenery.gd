extends "res://src/regional/site.gd"
## The old bleach yard. Dusty greens and ochre ironwork sit against a field
## of bleached fibres. Undersides of the low sheds stay dark even at noon.
const Plant=preload("res://src/regional/west_plant.gd")
const Stock=preload("res://src/regional/mill/stock.gd")
const Rules=preload("res://src/regional/mill/shutters.gd")
const Board=preload("res://src/map.gd")
const B=Stock.B
const Steel=Stock.YARD
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const RUST=Color("87503a")
const LIME=Color("c7b799")
const SLATE=Color("47473f")
const LINEN=Color("d9c9a9")
const TAR=Color("312e2b")
const OX=Color("774333")
const COOL=Color("486b5c")
const ASH=Color("8e8878")
var fittings:={}
var panels:=[]
var levels:=[]
var drums:=[]
var bars:=[]
var coat:=preload("res://src/traffic_paint.gd").new()
var gauge:MeshInstance3D
var last:=0.
var cloth_travel:Array[float]=[]

func light(sun,camera):
	sun.position=Vector3(-10.5,12.2,7.)
	sun.light_color=Color("ffe2bf")
	sun.light_energy=1.16
	camera.environment.ambient_light_color=Color("c5cdc8")
	camera.environment.ambient_light_energy=.41

const STONE=preload("res://src/geology.gd")
const SANDSTONE=[Color("543c32"),Color("875c44"),Color("b88a62"),Color("ceb68d")]

func _bank(b:B):
	# The north freight lane follows the same exposed beds as the Pass.
	# Hold the western end back where the road actually enters the cut.
	var quarry:=STONE.new(4487)
	quarry.escarpment(b,Vector3(31.,-.065,-12.71),Vector3(-32.,-.065,-13.02),2.42,SANDSTONE)
	var dice:=RandomNumberGenerator.new()
	dice.seed=1804
	# Rock pile spill below broken ledges only. The blind side of the
	# west gate and the access along B12's fence remain clear.
	for x in [-19.81,-18.68,-10.65,-4.68,3.8,11.93,15.77]:
		for i in 12:
			var r:=dice.randf_range(.143,.369) if i<4 else dice.randf_range(.065,.142)
			var p:=Vector3(x+dice.randf_range(-.98,.97),-.049,-12.67+dice.randf_range(.01,.5))
			quarry.stone(b,p,r,r*dice.randf_range(.53,.87),r*dice.randf_range(.68,1.31),
				dice.randf_range(-.92,1.09),SANDSTONE[0],SANDSTONE[1],SANDSTONE[2])

func _ravel(b:B,dice:RandomNumberGenerator):
	# Paper fibres have caught in the lee of roll stacks. Offcuts stay
	# around the yard skids, not on the road or the marked crew plots.
	for centre:Vector3 in [Vector3(-16.4,.002,11.5),Vector3(-12.4,.001,4.59),Vector3(-5.41,.001,5.75),
			Vector3(8.7,.002,-4.82),Vector3(.32,.001,6.83)]:
		for i in dice.randi_range(5,11):
			var twist:=dice.randf_range(-1.3,1.5)
			var side:=X.rotated(Y,twist)
			var along:=side.cross(Y)
			var corner:=centre+X*dice.randf_range(-.59,.66)+Z*dice.randf_range(-.093,.138)
			var size:=dice.randf_range(.018,.083)
			var fold:=corner+side*size*.73+Y*.018
			var paper:=LINEN.darkened(dice.randf_range(.09,.49))
			b.quad(corner,fold,fold+along*size*.79,corner+along*size,paper)
			b.triangle(fold,corner+side*size*1.63,fold+along*size*.79,paper.darkened(.24))

func _floor(b:B):
	var broad:=FastNoiseLite.new()
	broad.seed=1967
	broad.frequency=.132
	var dice:=RandomNumberGenerator.new()
	dice.seed=871
	for x in range(-34,34):
		for z in range(-23,23):
			var p:=Vector3(x,-.036,z)
			b.quad(p,p+X,p+X+Z,p+Z,ASH)
			for j in range(-6,0):
				var pos:Vector3=b.verts[j]
				var n:=broad.get_noise_2d(pos.x,pos.z)
				# Pulp fines drift against the cut and the drying yard.
				# Damp outfall silt darkens the strip along the wash beds.
				var edge:=smoothstep(8.6,13.,-pos.z)
				var damp:=smoothstep(10.7,13.,pos.z+.85*n)
				var pale:=clampf(.57+n*.512+pos.x*.004+broad.get_noise_2d(pos.x*6,pos.z*6)*.14-.246*damp-.16*edge,.02,1.)
				b.colors[j]=Color("715344").lerp(Color("b6a687"),pale).lerp(Color("564e42"),damp*.32)
	_bank(b)
	_ravel(b,dice)
	# Continuous bund on the pond's four edges with a scum line in
	# the downwind corners. Each long side is shared by adjacent cells.
	var along:=X*4.2+Z*.227
	var down:=-X*.31+Z*5.34
	for i in 4:
		var p:=Vector3(16.8,-.012,9.08)+along*i
		var cell:=Color("44615b").lightened(.024*i)
		b.quad(p,p+along,p+along+down,p+down,cell)
		for k in 21:
			var q:=p+down*dice.randf_range(.04,.956)+along*dice.randf_range(.048,.788)
			b.line(q+Y*.002,q+Y*.002+X*dice.randf_range(.31,.77),.022,Color("71847a"))
		for k in 9:
			var q:=p+down*dice.randf_range(.772,.962)+X*.092+Y*.01
			b.triangle(q,q+X*dice.randf_range(.18,.67),q+Z*.121,Color("63766a"))
		b.beam(p,p+along,.16,.19,LINEN)
		b.beam(p,p+down,.19,.23,ASH)
		b.beam(p+down,p+along+down,.259,.256,ASH.darkened(.094))
		if i==3:b.beam(p+along,p+along+down,.19,.23,ASH)
	Plant.wash_return(b)

# The dray exits the pulper door, reverses beside the stock pallets,
# then meets the inside of the long return just west of the first post.
const DRAY_DRIVE:=[
	Vector2(-22.3,7.112),Vector2(-22.31,9.68),Vector2(-22.26,10.97),
	Vector2(-21.971,12.043),Vector2(-20.93,12.493),Vector2(-19.31,12.549),
	Vector2(-16.82,12.523),Vector2(-15.26,12.222),Vector2(-14.319,11.531),
	Vector2(-13.973,10.51),Vector2(-13.696,8.863)]
const YARD_FEED:=[Vector2(-18.095,-3.2),Vector2(-18.14,.267),Vector2(-18.11,5.51),Vector2(-18.21,9.73)]
const HEAD_DRIVE:=[Vector2(16.71,-1.24),Vector2(18.29,-2.51),Vector2(19.9,-3.328),Vector2(22.5,-3.867),Vector2(23.027,-4.447),Vector2(23.119,-5.41)]

func _pad(b:B,start:Vector3,w:float,h:float,columns:int,rows:int,seed_:int):
	# Pour bays stop at the road shoulder. Cold joints and patch colour
	# show where the bleach yard grew out into the basin.
	var dx:=X*(w/columns)
	var dz:=Z*(h/rows)
	var rng:=RandomNumberGenerator.new()
	rng.seed=seed_
	for i in columns:
		for j in rows:
			var a:=start+dx*i+dz*j-Y*.022
			var tint:=Color("8e8170").darkened(rng.randf_range(.02,.18))
			b.quad(a,a+dx,a+dx+dz,a+dz,tint.darkened(.18))
			var x:=dx-X*.029
			var z:=dz-Z*.022
			b.quad(a+Y*.002,a+x+Y*.002,a+x+z+Y*.002,a+z+Y*.002,tint)
			for n in 4:
				var q:=a+dx*rng.randf_range(.04,.72)+dz*rng.randf_range(.05,.72)+Y*.004
				b.triangle(q,q+dx*.11,q+dz*.039,tint.lightened(.113))
			if rng.randf()<.29:
				var u:=a+dx*rng.randf_range(.11,.59)+Y*.006
				for k in 6:
					var v:=u+dz*rng.randf_range(.032,.112)+dx*rng.randf_range(-.047,.089)
					b.line(u,v,.011,TAR)
					u=v

func _receiving(b:B):
	# Through loadout lane above the pipe culvert. The gate opens into
	# the plant, leaving room behind the tap for the Board's haulers.
	var p:=Vector3(24.69,0,.92)
	for sign_:float in [-1.,1.]:
		var foot:=p+Z*sign_*1.542
		b.block(foot+Y*.093,Vector3(.66,.254,.48),.048,ASH)
		b.beam(foot,foot+Y*2.61,.176,.162,COOL)
		b.beam(foot+Y*1.94,foot+Y*2.57-Z*sign_*.45,.067,.091,DULL)
		for k in 4:
			var bar:=foot+Y*(.32+k*.249)
			b.beam(bar,bar+Y*.121,.187,.173,LINEN)
		var beyond:=foot+X*4.36
		b.fence(foot,beyond,4)
		b.beam(beyond,beyond+Y*2.585,.162,.133,DULL)
		b.beam(foot+Y*2.57,beyond+Y*2.57,.169,.152,COOL)
	b.beam(p-Z*1.7+Y*2.58,p+Z*1.7+Y*2.58,.171,.175,COOL)
	b.roof(p+X*2.2+Y*2.85-Z*1.73,Z*3.52-Y*.193,4.71,[RUST,OX,TAR,COOL,SLATE])
	var at:=p+X*1.458+Z*1.793+Y*2.744
	for side:float in [-1.,1.]:
		var lug:=at+X*.339*side
		b.beam(lug,lug-Y*.167-Z*.252,.038,.037,DULL)
	b.block(at,Vector3(.85,.217,.095),.022,COOL)
	Steel._stamp(b,at+Z*.057,X*.366,Y*.063,"WATER 06")
	# Cast-iron neck between weighbridge and cistern.
	b.pipe(p+Z*1.76,p+Z*1.76+Y*2.495,.097,SLATE)
	b.pipe(p+Z*1.76+Y*2.484,p+Y*2.484,.093,SLATE)
	b.pipe(p+Y*2.495,p+Y*2.331,.117,OX)
	b.supply(p+Z*1.76+Y*.63,Vector3(23.901,.63,4.521),.103,0.,COOL)

func _vessel(b:B,p:Vector3,r:float,h:float,paint:Color):
	b.pipe(p-Y*.04,p+Y*.135,r*1.06,SLATE,24)
	b.pipe(p+Y*.12,p+Y*h,r,paint,28)
	for f:float in [.14,.53,.94]:
		b.pipe(p+Y*h*f,p+Y*(h*f+.096),r+.023,OX,26)
	b.pipe(p+Y*h,p+Y*(h+.41),r+.028,paint.lightened(.12),29,r*.26)
	b.pipe(p+Y*(h+.39),p+Y*(h+.48),r*.28,TAR,18)
	for i in 10:
		var d:=(r*X).rotated(Y,i*TAU/10)
		b.beam(p+d,p+d+Y*h,.041,.058,paint.darkened(.22))
	# The ladder stands off the bottom ring with clips into two hoops.
	# Both sides have the same clearance from the shell. Anchor the
	# ladder on every strap rather than leaving its centre unsupported.
	var top:=p+Z*sqrt(pow(r+.175,2)-pow(.191,2))
	for side:float in [-1.,1.]:
		var stanchion:=top+X*.191*side
		b.pipe(stanchion-Y*.046,stanchion+Y*(h+.217),.025,SLATE)
		b.block(stanchion+Y*.021,Vector3(.118,.108,.129),.011,OX)
		for f:float in [.14,.53,.94]:
			var lug:=stanchion+Y*(h*f+.047)
			var arm:=(stanchion-p).normalized()
			var cleat:=lug-arm*.156
			b.pipe(cleat-arm*.029,cleat+arm*.023,.052,OX,9)
			b.pipe(cleat,lug,.021,SLATE,7)
	for j in range(1,int(h/.236)+1):
		var rung:=top+Y*.236*j
		b.pipe(rung-.2*X,rung+.2*X,.021,ASH)
	Plant.cap(b,p,r,h+.48,r*.28,"06" if paint==RUST else ("04" if paint==COOL else "02"),paint)
	for i in 12:
		var ray:=X.rotated(Y,i*TAU/12.)
		b.beam(p+Y*(h+.019)+ray*(r+.012),p+Y*(h+.418)+ray*r*.27,.022,.031,paint.darkened(.35 if i%4 else .19))

func _sawtooth(b:B,p:Vector3,r:Vector2,number:String):
	var w:=r.x
	var z:=r.y
	var west:=p.x<0.
	var wall:=2.68 if west else 2.43
	var lift:=1.13 if west else .86
	var count:=3 if west else 2
	var pitch:=z*2./count
	b.block(p+Y*.113,Vector3(w*2.,.334,z*2.),.09,ASH)
	b.block(p+Y*(.14+.5*wall),Vector3(w*1.962,wall-.28,z*1.95),.066,OX if west else DULL)
	# Roll-formed sheets return to the sill behind each glass wall.
	# Alternate dark and weather-struck panes and vented fanlights so
	# the near and far shops keep their depth against the sand.
	var stock:=[Color("5d5c53"),Color("776656"),Color("6d685c"),Color("834f39"),Color("68706d"),Color("546359")]
	if not west:stock.reverse()
	for j in count:
		var sill:=p+Y*(wall-.022)+Z*(z-j*pitch)
		var ridge:=sill+Y*lift
		var panes:=12
		var width:=2.*w/panes
		b.roof(ridge,-Y*lift-Z*(pitch+.056),2.*w+.089,stock)
		b.beam(sill-X*w,sill+X*w,.113,.138,TAR)
		for i in panes:
			var a:=sill+X*(width*i-w)
			var colour:=Color("34403f") if (i+j*7)%7 else Color("4b5249")
			b.quad(a,a+Y*lift,a+Y*lift+X*width,a+X*width,colour)
			var low:=a+Y*(.41*lift)+Z*.025
			b.beam(a+Z*.022,a+Y*lift+Z*.022,.055,.061,ASH)
			b.beam(low,low+X*width,.034,.037,DULL)
			if (3*i+j*7)%8<2:
				var upper:=a+Y*(lift-.07)+Z*.054
				var left:=low+Z*.233+Y*.1
				b.quad(upper,left,left+X*width,upper+X*width,Color("586966"))
				b.beam(left,left+X*width,.051,.041,ASH)
				for tip in [0.,1.]:b.beam(left+X*width*tip,upper+X*width*tip,.041,.041,DULL)
			elif (3*i+5*j)%11==4:
				b.beam(a+Y*.121+Z*.099,a+Y*(lift-.054)+Z*.099+X*width,.173,.041,Color("897359"))
		for side:float in [-1.,1.]:
			var tip:=X*w*side
			b.triangle(ridge+tip,sill+tip,sill+tip-Z*pitch,ASH)
			b.beam(sill+tip,ridge+tip,.077,.066,ASH)
	var gate:=p+Z*z
	# Reinforced jambs and working clearance. The apron has no tank,
	# supports or cross member between the tyre guides.
	for side:float in [-1.,1.]:
		var pier:=gate+X*side*1.26
		b.beam(pier,pier+Y*wall,.151,.244,SLATE)
		b.beam(pier+Y*.066,pier+Y*.699,.178,.255,ASH)
		for i in 2:
			var foot:=gate+X*side*(w-.094-i*.924)
			b.beam(foot,foot+Y*wall,.111,.134,ASH)
			b.beam(foot+Y*(wall-.46),foot+Y*(wall-.043)-X*.33*side,.066,.087,DULL)
		for i in 2:
			var pane:=gate+X*side*(1.784+.985*i)+Y*1.61
			b.block(pane,Vector3(.79,1.02,.101),.041,TAR)
			for k:float in [-1.,1.]:
				var inner:=pane+X*.187*k+Z*.067
				b.block(inner,Vector3(.33,.934,.038),.019,Color("415352"))
			b.beam(pane-X*.44+Y*.038+Z*.091,pane+X*.44+Y*.038+Z*.091,.041,.044,DULL)
		var side_mark:=pier+Z*.277+Y*.017
		for i in 4:
			var mark:=side_mark+Z*(.107+.326*i)
			b.line(mark-X*.129*side,mark+X*.047*side+Z*.076,.09,LIME)
	b.block(gate+Y*1.068,Vector3(2.346,2.12,.139),.027,TAR)
	for i in 11:
		# The raised gap is darker than the faded ribs on the sliding door.
		var a:=gate+Y*(.365+.165*i)+Z*.086
		b.beam(a-X*1.145,a+X*1.145,.066,.155,COOL.darkened((i%3)*.035))
		b.beam(a-X*1.145+Y*.062,a+X*1.145+Y*.062,.083,.018,Color("6f8372"))
	var hood:=gate+Y*(wall-.122)
	b.block(hood,Vector3(2.817,.256,.26),.018,TAR)
	Steel._stamp(b,hood+Z*.146,X*(.307 if west else .21),Y*.066,number)
	for side:float in [-1.,1.]:
		var rod:=hood+X*side*1.37
		b.pipe(rod,rod+Z*.342,.029,DULL,6)
		b.pipe(rod+Z*.342-Y*.086,rod+Z*.342+Y*.033,.123,OX,12,.045)
		b.pipe(rod+Z*.342-Y*.127,rod+Z*.342-Y*.084,.061,LINEN)
	var rising:=p-X*w*(.722 if west else -.593)+Z*(z-1.6*pitch)
	var flue:=rising+Y*(4.97 if west else 4.27)
	b.pipe(rising+Y*(wall-.53),flue,.305,OX,17,.245)
	for f:float in [.69,.81,.92]:
		var at:=rising.lerp(flue,f)
		b.pipe(at,at+Y*.062,.314,TAR,17)
	b.pipe(flue-Y*.083,flue+Y*.041,.293,ASH,17)
	b.pipe(flue+Y*.032,flue+Y*.052,.229,Color("231e1b"),17)
	var vent:=p+X*(w*.42 if west else -w*.56)+Z*(z-.55*pitch)+Y*(wall+.713*lift)
	# Deep curb into the return, all five louvers clear of the slope.
	b.block(vent-Y*.014,Vector3(1.053,.961,.736),.038,DULL)
	for k in 5:
		var slat:=vent+Y*(.061+.076*k)+Z*.381
		b.beam(slat-X*.447,slat+X*.447,.115,.035,ASH)
	b.block(vent+Y*.507,Vector3(1.18,.096,.88),.042,OX)
	# Two battens seal the leaky vent curb. Fasteners penetrate the
	# existing cap. Keep the fix low enough to clear the sawtooth lights.
	for s:float in [-1.,1.]:
		var foot:=vent+X*.39*s+Y*.562
		b.beam(foot-Z*.397,foot+Z*.397,.068,.026,ASH if s<0 else SLATE)
		for depth:float in [-.319,.319]:
			b.pipe(foot+Z*depth,foot+Z*depth+Y*.039,.027,TAR,6)

const DULL=Color("524e40")
# Centres follow the strap diameter. The upper straps sit within
# the unbanded span below so the load bears in both cradles.
const PITCH:=.586
const SEAT:=.121+.288*cos(PI/14)
const RISE:=sqrt(pow(.281+.286,2)-pow(PITCH*.5,2))
func _rolls(b:B,p:Vector3,stack:=0):
	b.block(p,Vector3(2.73,.241,1.53),.04,TAR)
	for i in 9:
		var edge:=p+X*(i-4)*.291+Z*.767
		b.block(edge+Y*.033,Vector3(.278,.139,.039),.011,OX if i%4 else DULL)
	for side:float in [-1.,1.]:
		var edge:=p+Z*.799+X*.496*side
		b.block(edge+Y*.024,Vector3(.293,.083,.055),.009,SLATE)
	for i in 4:
		var a:=p+X*(i-1.5)*PITCH+Y*SEAT
		var cloth:Color=Color("846349") if p.x< -5 else Color("6b787e") if p.x>3 else LINEN
		if p.x>-5. and p.x<0.:cloth=[Color("743d37"),Color("73443c"),Color("4d4e60"),Color("474760")][i]
		b.pipe(a-Z*.576,a+Z*.576,.281,cloth.darkened(.071*(i%3)),18)
		b.pipe(a+Z*.56,a+Z*.59,.106,OX,10)
		b.pipe(a+Z*.586,a+Z*.593,.073,TAR,10)
		# Registration stripe on only the stock cut for the next run.
		if i==stack:
			b.line(a+Z*.168+Y*.282,a+Z*.299+Y*.282,.067,OX)

		for sign_:float in [-1.,1.]:
			b.pipe(a+Z*.34*sign_,a+Z*.34*sign_+Z*.05,.288,SLATE,14)
	for j in [-1,1]:
		var chock:Vector3=p+X*j*1.204+Y*.183
		b.beam(chock-Z*.746,chock+Z*.746,.131,.16,OX)
	for j in stack:
		var roll:=p+X*(j-1)*PITCH+Y*(SEAT+RISE)
		b.pipe(roll-Z*.53,roll+Z*.621,.281,(Color("c59469") if p.x< -5 else Color("82766c")).darkened(.11*(j%2)),18)
		b.pipe(roll+Z*.613,roll+Z*.638,.098,SLATE,10)
		b.pipe(roll+Z*.635,roll+Z*.641,.065,TAR,10)
		for sign_:float in [-1.,1.]:
			b.pipe(roll+Z*.218*sign_,roll+Z*.218*sign_+Z*.04,.286,COOL,14)

const DROP:=.98
# Wind from the base. The open blind leaves clear sky between its
# uprights, so a working stand on the far side stays in view.
const REEL:=.052
const HEAD:=REEL+DROP
const GATHER:=.106
const TAKEOFF:=.10
const HEM_DEPTH:=.166

# Work a single broad length of linen between a pair of steel guides.
# Uneven hems, shaded folds and a pair of bearing plates give each drop
# a distinct start and end. The roller and top bar retain their size.
func _linen(cloth:B,a:Vector3,w:float,dye:Color,index:int):
	var seed_:float=index*3.7631
	var points:=19
	var colour:=dye.darkened(.054+.055*sin(seed_))
	var last_root:=a
	var last_mid:=a+Y*DROP*.63
	var last_end:=a+Y*DROP+Z*(HEM_DEPTH-TAKEOFF)
	for j in range(1,points+1):
		var f:=float(j)/points
		var tint:=colour.darkened(.043+.071*sin(2.84*j+seed_))
		if j==1 or j==points:tint=tint.darkened(.146)
		var dip:=.5+.5*sin(seed_*.7+j*3.59)
		var root:=a+X*(w*f)
		var mid:=root+Y*DROP*.63+Z*(.017+.018*dip)
		var edge:=root+Y*DROP+Z*(HEM_DEPTH-TAKEOFF)
		cloth.quad(last_root,last_mid,mid,root,tint)
		cloth.quad(last_mid,last_end,edge,mid,tint.darkened(.092+.05*dip))
		if dip>.774:
			cloth.triangle(mid+Z*.003,edge+Z*.003,edge-X*.054+Z*.003,tint.darkened(.169))
		last_root=root
		last_mid=mid
		last_end=edge
	var seam:=a+Y*DROP*.798+Z*.047
	cloth.beam(seam,seam+X*w,.011,.036,colour.darkened(.249))
	for v:float in [.13,.872]:
		var mark:=a+X*(w*v)+Y*.113+Z*.029
		cloth.beam(mark,mark+Y*.31,.049,.013,colour.darkened(.24))

func masks_site(foot:Vector2)->bool:
	# Survey against the maximum rise of the take-up hem, including a
	# transfer that starts while a crew is still being positioned.
	for i in drums.size():
		var at:Vector3=drums[i].position
		var span:Vector3=Rules.WINDOWS[i]
		if foot.x<span.x-1.6 or foot.x>span.y+.83 or foot.y>=at.z:continue
		if foot.y+.92>=Board.projected_foot(at+Y*(DROP+.13)).y:return true
	return false

func _drying(b:B,w:Vector3,index:int):
	var length:=w.y-w.x
	var line:=Vector3(w.x,0,w.z+(1.55 if index==2 else -1.55))
	var bays:=ceili(length/2.85)
	var step:=length/bays
	var trim:=OX if index==2 else COOL
	var wall:=B.new()
	var spool:=B.new()
	var hem:=B.new()
	# Recess the take-up drum in an iron trench. Two replaceable
	# wear strips run either side of the slot and stop at each shoe.
	b.block(line+X*length*.5-Y*.065,Vector3(length,.149,.296),.011,TAR)
	for k:float in [-1.,1.]:
		var edge:=line+Z*.142*k+Y*.026
		b.beam(edge,edge+X*length,.039,.049,SLATE)
	for i in bays+1:
		var foot:=line+X*i*step
		b.block(foot+Y*.093,Vector3(.228,.234,.236),.032,SLATE)
		b.beam(foot,foot+Y*(HEAD+.128),.094,.109,DULL)
		# A sliding carriage on the inside of each upright pulls the
		# top hem away from the shaft. Nothing spans an open bay.
		var mount:=foot+Y*REEL
		var guide:=foot+Z*HEM_DEPTH
		b.beam(guide+Y*.076,guide+Y*(HEAD+.069),.042,.055,SLATE)
		b.beam(foot+Y*(HEAD+.064),guide+Y*(HEAD+.064),.074,.047,trim)
		b.beam(foot+Y*.086,guide+Y*.086,.073,.035,trim)
		b.block(mount,Vector3(.12,.29,.238),.037,trim)
		b.pipe(mount+Z*.117,mount+Z*.138,.049,ASH,9)
		for hand:float in [-1.,1.]:
			if (i==0 and hand<0.) or (i==bays and hand>0.):continue
			var stay:=foot+X*.069*hand
			b.beam(stay+Y*.19,stay+Y*1.065,.024,.094,ASH)
			b.beam(mount+X*.046*hand,mount+X*.133*hand,.083,.061,TAR)
		if i==bays:continue
		var pivot:=X*(i*step+.122)
		var width:=step-.244
		var muslin:=LINEN.lerp(ASH,.11*(i*3%4))
		_linen(wall,pivot+X*.025,width-.05,muslin,i+index*8)
		spool.pipe(pivot,pivot+X*width,.098,muslin.darkened(.098),12)
		for s:float in [0.,1.]:
			var hub:=pivot+X*(s*width)
			spool.pipe(hub-X*.021,hub+X*.021,.119,trim,12)
		# A length of exposed seam travels round the drum as it turns.
		spool.beam(pivot+Y*.095,pivot+Y*.095+X*width,.034,.011,muslin.darkened(.42))
		hem.beam(pivot,pivot+X*width,.068,.074,trim)
		for slide:Vector3 in [pivot-X*.122,pivot+X*(width+.122)]:
			hem.beam(slide,slide+X*(.14 if slide.x<pivot.x else -.14),.059,.055,trim)
		for x:float in [.096,.884]:
			var lug:=pivot+X*(width*x)
			hem.block(lug,Vector3(.088,.111,.084),.009,ASH)
			hem.pipe(lug+Z*.044,lug+Z*.069,.022,SLATE,6)
	# Driver sits on the end shoe. The former striped semaphore
	# projected over the court lane from here. A travelling enamel block
	# inside the vertical housing indicates how much cloth is paid out.
	var drive:=line+Y*REEL
	var base:=line-X*.344
	var cap:=base+Y*(HEAD+.26)
	b.block(base+Y*.086,Vector3(.684,.217,.227),.034,ASH)
	b.block(base+Y*.718,Vector3(.537,1.128,.134),.025,SLATE)
	b.beam(cap-X*.339,cap+X*.338,.204,.149,trim)
	b.block(base+Y*.59+Z*.073,Vector3(.366,.836,.055),.021,TAR)
	for sign_:float in [-1.,1.]:
		var rail:=base+X*sign_*.214+Z*.096
		b.beam(rail+Y*.184,rail+Y*1.083,.049,.052,trim)
	b.pipe(drive-X*.223,drive,.076,SLATE)
	var plate:=base+Y*(HEAD+.245)+Z*.13
	for side:float in [-1.,1.]:
		var pin:=plate+X*side*.252
		b.pipe(pin-Z*.108,pin+Z*.036,.013,ASH,6)
	b.block(plate,Vector3(.572,.187,.06),.018,TAR)
	Steel._stamp(b,plate+Z*.045,X*.221,Y*.051,["SORT","TURN","COURT"][index])
	var dial:=B.new()
	dial.block(Vector3.ZERO,Vector3(.324,.203,.067),.022,Color("d4a759"))
	dial.beam(Z*.039-X*.11,Z*.039+X*.11,.014,.049,DULL)
	levels.append(Stock.paint(dial,"Guide",self,base+Z*.133))
	drums.append(Stock.paint(spool,"Roller",self,drive))
	cloth_travel.append(1.)
	panels.append(Stock.paint(wall,"Cloth",self,drive+Z*TAKEOFF))
	bars.append(Stock.paint(hem,"Hem",self,drive+Z*HEM_DEPTH))

func _yard_details(b:B,map):
	# A second patch of pouring bays under the east stacks and tyre
	# marks leading off the west gate give both paper stores access.
	_pad(b,Vector3(6.33,0.,-7.3),4.16,2.81,3,2,77)
	_pad(b,Vector3(-21.43,0.,9.51),6.52,1.83,4,2,184)
	Plant.drive(b,DRAY_DRIVE,379,Color("837360"),-.008,.867)
	Plant.drive(b,YARD_FEED,956,Color("917962"),-.009,.68)
	Plant.drive(b,HEAD_DRIVE,671,Color("786a5b"),-.006,.744)
	# Recessed castings on the buried return between the screens,
	# pulper and pond header. No above-ground pipe across the truck apron.
	for at:Vector3 in [Vector3(-25.43,0.,11.33),Vector3(-25.46,0.,12.761),
			Vector3(-15.72,0.,13.781),Vector3(12.31,0.,12.46)]:
		b.block(at-Y*.028,Vector3(.586,.089,.536),.048,ASH)
		b.pipe(at+Y*.016,at+Y*.025,.213,TAR,13)
		for j in 4:
			var cap:=at+Y*.028+Z*(j-1.5)*.083
			b.line(cap-X*.144,cap+X*.144,.039,DULL)
	# A newer narrow cut through the yard follows the buried run.
	# Its shoulders darken towards the intake. The dray drive crosses
	# the cut above the buried tube at the pallet bay.
	for line in [[Vector3(-25.43,-.018,11.33),Vector3(-25.46,-.018,12.761)],
			[Vector3(-25.46,-.018,12.761),Vector3(-15.72,-.018,13.781)],
			[Vector3(-15.72,-.018,13.781),Vector3(-10.553,-.018,12.687)],
			[Vector3(12.31,-.018,12.46),Vector3(9.833,-.018,12.627)],
			[Vector3(12.31,-.018,12.46),Vector3(13.11,-.018,10.84)]]:
		var run:Vector3=line[0].direction_to(line[1])
		var off:=run.cross(Y)*.136
		b.line(line[0],line[1],.338,Color("756456"))
		for i in 19:
			var foot:Vector3=line[0].lerp(line[1],i/19.)
			var toe:Vector3=line[0].lerp(line[1],(i+.888)/19.)
			b.line(foot+Y*.002+off,toe+Y*.002+off,.043,ASH)
	# Collar at the wash tank. Drop outside the shell and leave the
	# ladder on the operator side clear all the way down to the pad.
	var return_pipe:=Vector3(-25.813,.53,10.705)
	b.pipe(return_pipe,Vector3(-25.586,.53,10.415),.081,COOL,10)
	b.pipe(return_pipe+Y*.039,return_pipe-Y*.603,.082,COOL,10)
	b.pipe(return_pipe-Y*.371,return_pipe-Y*.264,.104,OX,11)
	b.pipe(return_pipe-Y*.562,return_pipe-Y*.487,.129,DULL,12)
	for i in map.SPILL_SITES:
		# Slotted flushing drains are flush with the asphalt. The
		# twin enamel tabs say where a Spillway order lasts longer.
		var p:Vector2=map.road[i]
		var axis:Vector2=map.road[i-1].direction_to(map.road[i+1])
		var along:=Vector3(axis.x,0,axis.y)
		var n:=along.cross(Y)
		var at:=Vector3(p.x,.044,p.y)
		b.line(at-n*.82,at+n*.82,.422,TAR)
		for j in 13:
			var grate:=at+n*(j*.127-.756)+Y*.004
			b.line(grate-along*.19,grate+along*.19,.072,ASH.darkened(.22 if j%4 else .31))
		for side:float in [-1.,1.]:
			var edge:=at+n*.896*side
			b.line(edge-along*.29,edge+along*.29,.143,Color("639b8e"))
			for s:float in [-1.,1.]:
				var lip:=at+along*.221*s
				b.line(lip+n*.177*side,lip+n*.773*side,.047,LINEN)
	# The receiving spout is behind the approach line. Bed the last
	# six metres of the collection lane in load-bearing iron slats.
	for i in 21:
		var slat:=Vector3(24.46+i*.231,.028,.925)
		b.beam(slat-Z*1.217,slat+Z*1.217,.224,.058,SLATE if i%4 else DULL)
		for side:float in [-1.,1.]:
			var shoulder:=slat+Z*.956*side+Y*.031
			b.line(shoulder-X*.105,shoulder+X*.105,.077,LIME)
	# A walkway and low hand rail break up the settling cells.
	for i in 7:
		var foot:=Vector3(16.78+1.459*i,-.013,9.073+.079*i)
		b.block(foot+Y*.061,Vector3(.249,.164,.247),.038,ASH)
		b.pipe(foot,foot+Y*.504,.037,COOL)
		if i<6:
			for h:float in [.244,.499]:
				b.pipe(foot+Y*h,foot+Y*h+Vector3(1.459,0,.079),.027,COOL if h<.3 else RUST)
	# A low loading apron gives stack trucks access across the flat
	# return without a pole or structure encroaching on the running lane.
	for at in [Vector3(8.47,.007,-4.36),Vector3(-18.25,.007,9.61),Vector3(-11.98,.007,4.55)]:
		for j in 6:
			var a:Vector3=at+X*(j*.412-1.12)
			b.line(a,a+X*.164+Z*.191,.099,Color("b6a584"))

func build_site(map):
	var b:=B.new()
	b.fixed_upright=true
	_floor(b)
	_pad(b,Vector3(-25.4,0.,-7.31),7.9,2.41,6,2,61)
	_pad(b,Vector3(-27.,0.,-2.),8.35,13.74,7,7,92)
	_pad(b,Vector3(-13.56,0.,3.79),15.87,3.43,8,2,42)
	_pad(b,Vector3(19.21,0.,-10.26),10.33,20.81,6,13,891)
	_pad(b,Vector3(-14.05,0.,-7.48),19.92,2.79,14,2,361)
	_receiving(b)
	_dye_cart(b)
	_yard_details(b,map)
	for row in map.SCENERY:
		var p:=Vector3(row[1].x,0,row[1].y)
		match row[0]:
			"pulp","mill":_sawtooth(b,p,row[2],"B 12" if row[0]=="mill" else "RAG 06")
			"wash":
				_vessel(b,p,1.27,2.38,RUST)
				# The wash line enters the pulper through its service wall.
				b.supply(p-Z*1.21+Y*.66,Vector3(p.x,.66,6.96),.102,0.,ASH)
				# Move the take-off around the shell. The entire handwheel
				# clears the curved wall and stays out of the pulper apron.
				var outward:=(X+Z*.759).normalized()
				var hand:=p+Y*1.85+outward*1.571
				b.pipe(p+Y*1.85+outward*1.22,hand+outward*.045,.097,SLATE)
				b.pipe(hand,hand+Y*.175,.041,DULL)
				b.pipe(hand+Y*.171,hand+Y*.207,.13,OX,13)
			"press","stacks":_rolls(b,p,3 if p.x<-5. else (1 if p.x<0. else 0))
			"water":
				_vessel(b,p,1.64,2.36,COOL)
				b.supply(p+Y*.68-X*3.09,p+Y*.68-X*1.608,.113,0.,COOL)
				b.pipe(p+Y*.68-X*3.09,p-X*3.09,.128,COOL)
				var plinth:=p-Z*.743-X*2.31
				gauge=Plant.meter(b,plinth,p-Z*1.052-X*1.217+Y*.242,Stock.MAIN.lightened(.4))
				add_child(gauge)
			"service":b.bay(p,[RUST,OX,ASH,SLATE,RUST] if p.x< -12. else [COOL,SLATE,DULL,RUST])
			"paper":
				_rolls(b,p-X*1.42,2)
				_rolls(b,p+X*1.45)
	for i in 3:_drying(b,Rules.WINDOWS[i],i)
	_vessel(b,Vector3(13.86,0,10.27),1.12,1.84,ASH)
	b.fence(Vector3(19.,0.,-11.44),Vector3(28.,0.,-11.67),5)
	b.fence(Vector3(19.,0.,-11.44),Vector3(18.47,0.,-12.72),1)
	b.supply(Vector3(14.926,.71,10.27),Vector3(17.4,.71,10.27),.123,0.,COOL)
	b.pipe(Vector3(17.4,.71,10.27),Vector3(17.4,-.03,10.27),.124,COOL)
	_yard_stock(b,preload("res://src/regional/workyards.gd").mill)
	fixed_surface.add_child(b.finish("BleachCourt"))

func _update_body(key:int,style:String,level:int,branch:int)->Node3D:
	var body:Node3D=fittings.get(key)
	if body and (body.get_meta("level")!=level or body.get_meta("style")!=style or body.get_meta("branch")!=branch):
		body.free()
		body=null
	if not body:
		body=Stock.station(level,branch) if style=="bell" else Stock.convoy(style,key)
		body.set_meta("level",level)
		body.set_meta("style",style)
		body.set_meta("branch",branch)
		fittings[key]=body
		add_child(body)
		coat.surface(body)
	body.set_meta("seen",true)
	return body

func post_model(_job:String)->Node3D:
	return Stock.station(1,-1)

func sync_local(g,time:float):
	_clear_stock(g.towers)
	var delta:=maxf(0.,time-last)
	last=time
	gauge.scale.y=maxf(.001,float(g.water)/g.starting_water())
	for i in panels.size():
		var clear:bool=g.rules.open==int(i==2)
		var dest:float=GATHER if clear else 1.
		# One travel coordinate drives cloth, hem, weight and spindle.
		# Ease into both limits without a discontinuity on reversal.
		cloth_travel[i]=move_toward(cloth_travel[i],dest,3.8*delta) if time>0. else dest
		var paid:=lerpf(GATHER,1.,smoothstep(GATHER,1.,cloth_travel[i]))
		panels[i].scale.y=paid
		bars[i].position.y=REEL+paid*DROP
		levels[i].position.y=.3+.6*(1.-paid)/(1.-GATHER)
		drums[i].rotation.x=-paid*DROP/.098
	for body in fittings.values():body.set_meta("seen",false)
	for t in g.towers:
		if t.type!="bell":continue
		var rig:=_update_body(-t.id,t.type,t.level,t.branch)
		preload("res://src/shift_hands.gd").attend(rig,t.type,t.level,t.branch,t,time)
		rig.position=Vector3(t.x,.02,t.z)
		var hit:float=t.get("sounded",0.)
		rig.get_node("Bell").rotation.z=.75*sin((.43-hit)*14.)*minf(1.,hit*4.)
	for e in g.enemies:
		if e.type not in ["dray","service","press"]:continue
		var rig:=_update_body(e.id,e.type,0,0)
		preload("res://src/haul_trim.gd").ride(rig,e,time,g.map.id)
		rig.rotation.y=-e.angle
		rig.position=Vector3(e.x,e.height+.004*sin(e.distance*5.31),e.z)
		for item in rig.get_children():
			if item.has_meta("wheel"):item.rotation.z=-e.distance/item.get_meta("wheel")
		match e.type:
			"service":
				preload("res://src/regional/mill/patch.gd").drift(rig,g,e,time)
			"press":
				for i in 4:
					var pad:=rig.get_node("Felt%d"%i)
					pad.position.y=move_toward(pad.position.y,1.238-i*.18 if i<e.armor else 1.391,delta*4.3)
					pad.visible=pad.position.y<1.368
				for key in ["Front","Rear"]:rig.get_node(key).rotation.z=e.distance*.97
			"dray":
				rig.get_node("Canvas").rotation.z=-.09 if g.rules.closed(e) else -.71
				rig.get_node("Wrap").visible=e.get("wrapped",false)
	for key in fittings.keys():
		if not fittings[key].get_meta("seen"):
			fittings[key].queue_free()
			fittings.erase(key)

func _dye_cart(b:B):
	# Push cart on the loading slab. Two loose dye drums are banded
	# together at axle height. The next empty is tied down at the other end.
	for pos:Vector3 in [Vector3(6.76,.0,5.22), Vector3(-19.321,0,-.91)]:
		var bed:=pos+Y*.331
		for i in 7:
			b.block(bed+X*.21*(i-3),Vector3(.199,.074,.841),.013,Color("956746"))
		for s:float in [-1.,1.]:
			var axle:=pos+X*.511*s+Y*.17
			b.pipe(axle-Z*.49,axle+Z*.49,.041,ASH,10)
			for face:float in [-1.,1.]:
				var w:=axle+Z*.392*face
				b.pipe(w-Z*.065,w+Z*.065,.175,TAR,16)
				b.pipe(w-Z*.069,w+Z*.069,.089,RUST,12)
				b.beam(w-Y*.025,w+Y*.229,.072,.061,SLATE)
			b.beam(bed+X*.629+Z*.376*s,bed+Vector3(.838,.544,.376*s),.054,.054,SLATE)
			var drum:=bed+X*s*.315
			b.pipe(drum,drum+Y*.701,.269,RUST if s>0 else Color("404b62"),18)
			for height:float in [.138,.581,.697]:
				b.pipe(drum+Y*height,drum+Y*(height+.034),.278,ASH,18)
			b.pipe(drum+Y*.734+Z*.13,drum+Y*.763+Z*.13,.046,SLATE)
			b.beam(bed+Z*.275*s+Y*.333-X*.613,bed+Z*.275*s+Y*.333+X*.621,.036,.041,SLATE)
			b.beam(bed+X*.61*s-Z*.293+Y*.333,bed+X*.61*s+Z*.293+Y*.333,.036,.041,SLATE)
		b.beam(bed+Vector3(.838,.544,-.376),bed+Vector3(.838,.544,.376),.059,.059,ASH)
