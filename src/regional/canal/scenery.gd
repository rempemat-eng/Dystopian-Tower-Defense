extends "res://src/regional/site.gd"
## Lock 05. A cross-haul of nine metres is bridged by a side-running transfer table.
const Plant=preload("res://src/regional/west_plant.gd")
const Batch=preload("res://src/fieldworks.gd")
const Yard=preload("res://src/yard_steel.gd")
const Geo=preload("res://src/geology.gd")
const Stock=preload("res://src/regional/canal/plant.gd")
const Def=preload("res://src/regional/canal/definition.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const INK=Color("302d2a")
const IRON=Color("574941")
const ASH=Color("928470")
const RUST=Color("90452b")
const GOLD=Color("d29441")
const BONE=Color("e6dab8")
const MAIN=Color("428279")
const TEAL=Color("315656")
const MILK=Color("99cbb6")
const PINE=Color("92613f")
const CLAY=Color("ab7452")
const WHEEL=Vector3(-4.625,.065,.12)
const LANDING:=1.659
const NORTH=Vector3(0.,0.,-5.)
const SOUTH=Vector3(0.,0.,4.21)
# Two narrow-gauge wheelsets take each end of the broad transfer table.
# Wheel centres, the running surfaces and all eight seats share one gauge.
const BOGIE:=2.262
const GAUGE:=.732
const TIE:=1.284
const TREAD:=.154
const TRACK_Y:=-.506
const AXLE:=.744
const STOP:=1.48
const TIES:=29

var table:MeshInstance3D
var head:MeshInstance3D
var level:MeshInstance3D
var lens:MeshInstance3D
var yard:=Node3D.new()
var posts:={}
var fleet:={}
var straps:Array=[]

var _lift:Assembly
var _lift_from:=Vector3.ZERO
var _lift_yaw:=0.
var field:=Geo.new(4785)
var rng:=RandomNumberGenerator.new()
var _wire:MeshInstance3D
var stock:=20
var alarm:=-1.

func _fd_pave(batch,path:Array,layer:float):
	# Only asphalt on the banks. The three moving spans have separate steelwork.
	var lip:=(Def.APPROACH.size()-1)*18
	super._fd_pave(batch,path.slice(0,lip+1),layer)
	super._fd_pave(batch,path.slice(lip+4),layer)

func light(sun,camera):
	sun.position=Vector3(-13.,10.,3.7)
	sun.light_color=Color("fed4a3")
	sun.light_energy=1.23
	camera.environment.ambient_light_energy=.49
	camera.environment.ambient_light_color=Color("bac7c9")

func build_site(map):
	preload("res://src/regional/return/lock_model.gd").prepare()
	rng.seed=702353
	var b:=Batch.new()
	b.fixed_upright=true
	for side:float in [-1.,1.]:
		_ground(b,side)
		_bank(b,side)
	_works(b)
	_flight_port(b,true)
	_flight_port(b,false)
	_terrace(b,map)
	_locks(b)
	_cistern(b)
	_laying_floor(b)
	_yard_stock(b,preload("res://src/regional/workyards.gd").canal)
	fixed_surface.add_child(b.finish("Ropewalk"))
	add_child(yard)
	yard.hide()
	_roller=Rigs._shadow_mesh()
	yard.add_child(_roller)
	var strand:=Batch.new()
	strand.pipe(Vector3.ZERO,X,.019,BONE,6)
	_wire=strand.finish("Cable")
	yard.add_child(_wire)
	_lift=_mount("rear")
	_lift.hide()

func _ground(b:Batch,side:float):
	var row:Array=[]
	for i in 80:
		var next:Array=[]
		for k in 64:
			var p:=Vector3((3.1+k*.488)*side,-.035,-17.71+i*.45)
			var a:=field._grain(p,.094)
			var c:=field._grain(p,.525)
			var t:=Color("875c42").lerp(Color("c69769"),clampf(.495+.65*a+.403*c,.061,.91))
			# Wind heaps pale fines against the exposed sandstone beds.
			# Damp at the sill belongs to the lock, never the open cut.
			var rim:=smoothstep(8.9,12.82,absf(p.z)+1.77*a)
			t=t.lerp(Color("8f5d44"),.31*rim).lerp(Color("605349"),.37*(1.-smoothstep(3.63,5.43,absf(p.x)+c*.49)))
			p.y+=c*.046
			t=t.darkened(.18*(1.-smoothstep(.2,1.52,absf(p.x)-3.05)))
			next.append([p,t])
			if i and k:
				for h in [[row[k-1],row[k],next[k]],[row[k-1],next[k],next[k-1]]]:
					if side<0:h.reverse()
					var first:=b.colors.size()
					b.triangle(h[0][0],h[1][0],h[2][0],t)
					b.colors[first]=h[0][1]
					b.colors[first+1]=h[1][1]
					b.colors[first+2]=h[2][1]
		row=next
	var tones:=[Color("633d30"),Color("8a5435"),Color("be865b"),Color("9d724f")]
	for end:float in [-1.,1.]:
		var l:=Vector3(3.86*side,-.064,12.19*end)
		var r:=Vector3(28.26*side,-.056,12.59*end)
		if end*side>0:field.escarpment(b,l,r,.815,tones)
		else:field.escarpment(b,r,l,.883,tones)
	for z:float in [-9.53,-5.6,-1.48,2.57,6.61,10.17]:
		if side<0 and z>4. and z<9.:continue
		for i in 6:
			var rim:=Vector3(side*rng.randf_range(26.321,29.),-.185,z+rng.randf_range(-1.8,1.91))
			if side<0. and absf(rim.z-6.84)<4.12:rim.x=minf(rim.x,-32.62)
			if side>0. and absf(rim.z+8.05)<3.26:rim.x=maxf(rim.x,28.877)
			field.stone(b,rim,rng.randf_range(.56,1.56),1.02,1.28,.57,tones[0],tones[1],tones[2])
	# A dark channel below the lip, dry mud deposits and rusted gauge rails.
	b.block(Vector3(side*1.596,-1.397,0.),Vector3(3.199,1.11,36.),.008,Color("5d4637"))
	for j in 95:
		var d:=rng.randf_range(.026,.165)
		var rock:=Vector3(side*rng.randf_range(.11,2.947),-.858,rng.randf_range(-13.,13.))
		var turn:=rng.randf()
		if rock.z>NORTH.z-2. and rock.z<SOUTH.z+2.:
			if absf(rock.x)<.29+d or absf(rock.x)>BOGIE-TIE*.5-d:continue
		field.stone(b,rock,d,d*.6,.073,turn,IRON,ASH,CLAY)
	_track(b,side)
	_sill(b,side)

# The mitre gates held brackish water before the dry years. White
# efflorescence follows the old waterline and drifts of mud settle in the
# bed outside the bumper stops. Nothing rises into the trolley sweep.
static func _sill(b:Batch,side:float):
	var dye:=RandomNumberGenerator.new()
	dye.seed=594+int(side)
	for segment in range(-16,16):
		var pole:=Vector3(side*3.099,-.419,segment*.854)
		var bleed:=dye.randf_range(.016,.084)
		b.quad(pole,pole+Z*.826,pole+Z*.826-Y*bleed,pole-Y*.034,Color("a79776"))
		for j in 3:
			var seam:=pole+Z*dye.randf_range(.048,.731)-X*side*.006
			b.triangle(seam,seam+Z*.064,seam-Y*dye.randf_range(.126,.41),Color("68513e"))
	for end:float in [-1.,1.]:
		var y:=-.837
		var outer:=Vector3(side*.021,y,end*9.113)
		for i in 21:
			var a:=outer+Z*i*.27*end
			var e:=outer+Z*(i+1)*.27*end
			var width:=X*side*3.064
			b.quad(a,e,e+width,a+width,Color("4f493c").lerp(Color("635141"),i/21.))
			for j in 3:
				var crest:=a+width*dye.randf_range(.02,.79)+Y*.003+Z*end*dye.randf_range(.018,.226)
				var tip:=crest+X*side*dye.randf_range(.121,.549)
				b.triangle(crest,tip,crest+Z*.058,Color("7c684f"))
	for i in 51:
		var q:=Vector3(side*dye.randf_range(.379,1.04),-.834,dye.randf_range(-6.69,5.94))
		b.line(q,q+X*side*dye.randf_range(.076,.41),.046,Color("6e503b"))
	# Cast chain inspection covers in the dry section behind each stop.
	for q:Vector3 in [NORTH-Z*2.227,SOUTH+Z*2.191]:
		var base:=q+X*side*BOGIE-Y*.815
		b.block(base,Vector3(1.034,.119,.569),.076,CAST)
		for i in 8:
			var slat:=base+Y*.067+X*(i-3.5)*.112
			b.beam(slat-Z*.228,slat+Z*.228,.059,.037,IRON if i%3 else ASH)

static func _track(b:Batch,side:float):
	var centre:=X*BOGIE*side
	var first:=centre+NORTH-Z*STOP
	var last:=centre+SOUTH+Z*STOP
	# Both runners are clipped to a common timber, not separately
	# cantilevered off the outside of the pit. Bury its foot into the bed.
	for i in TIES:
		var tie:=first.lerp(last,float(i)/(TIES-1))+Y*(TRACK_Y-.274)
		b.beam(tie-X*TIE*.5,tie+X*TIE*.5,.162,.154,PINE.darkened(.05*((i*7)%5)))
		for hand:float in [-1.,1.]:
			var plate:=tie+X*(hand*GAUGE*.5)+Y*.09
			b.block(plate,Vector3(.228,.032,.141),.012,INK)
			for k:float in [-1.,1.]:
				var clip:=plate+X*.087*k
				b.pipe(clip,clip+Y*.061,.024,RUST,6)
	for hand:float in [-1.,1.]:
		var shift:=X*(hand*GAUGE*.5)+Y*TRACK_Y
		var a:=first+shift-Z*.08
		var end:=last+shift+Z*.08
		# Rail foot, dark web and polished head catch different light.
		b.beam(a-Y*.156,end-Y*.156,.139,.028,RUST)
		b.beam(a-Y*.09,end-Y*.09,.065,.114,IRON)
		b.beam(a-Y*.021,end-Y*.021,.113,.042,ASH)
	for end in [first,last]:
		var bumper:Vector3=end+Y*(TRACK_Y+.128)
		b.beam(bumper-X*.491,bumper+X*.491,.194,.256,IRON)
		b.beam(bumper-X*.47+Y*.136,bumper+X*.47+Y*.136,.184,.023,RUST)
		for hand:float in [-1.,1.]:
			var ear:=bumper+X*(hand*GAUGE*.5)
			b.block(ear,Vector3(.127,.272,.211),.012,GOLD)
	# The centre is the return chain. It terminates at the two cable pits
	# inside the mitre gates, with room for an end stop at either end.
	var axis:=X*side*.129+Y*(TRACK_Y-.186)
	var drive:=NORTH+axis-Z*STOP
	var idle:=SOUTH+axis+Z*STOP
	b.beam(drive,idle,.076,.081,INK)
	for j in 26:
		var link:=drive.lerp(idle,(j+.23)/26.)+Y*.049
		b.pipe(link,link+Z*.211,.047,PINE,6)
	for end in [drive,idle]:
		var shoe:Vector3=end-Y*.021
		b.block(shoe,Vector3(.253,.296,.382),.027,CAST)
		b.pipe(shoe-X*.113,shoe+X*.114,.193,TAR,12)


static func _bogie(tray:Batch,side:float):
	for hand:float in [-1.,1.]:
		var axle:=Vector3(side*BOGIE,TRACK_Y+TREAD*cos(PI/16.),AXLE*hand)
		tray.pipe(axle-X*.491,axle+X*.491,.066,CAST,10)
		for k:float in [-1.,1.]:
			var wheel:=axle+X*(k*GAUGE*.5)
			# Eight treads share the railhead, with inward-facing lips.
			tray.pipe(wheel-X*.073,wheel+X*.073,TREAD,IRON,16)
			tray.pipe(wheel-X*.102*k,wheel-X*.073*k,TREAD+.023,INK,16)
			var journal:=axle+X*.197*k
			tray.block(journal+Y*.083,Vector3(.106,.298,.191),.014,CAST)
	var beam:=X*side*BOGIE-Y*.188
	tray.beam(beam-Z*1.081,beam+Z*1.081,.46,.073,IRON)

func _bank(b:Batch,side:float):
	for j in 36:
		var q:=Vector3(side*3.331,-.551,j*.858-15.)
		var lift:=rng.randf_range(-.005,.004)
		b.block(q,Vector3(.457,1.071,.855),.016,Color("74695a").darkened(rng.randf_range(.01,.17)))
		b.block(q+Y*(.516+lift),Vector3(.422,.087,.848),.014,ASH if j%3 else IRON)
		var dock:=absf(q.z-(-5. if side<0 else 4.21))<2.12
		if dock:continue
		if j%4==2:
			var post:=q+Y*.607
			b.block(post,Vector3(.352,.239,.432),.052,IRON)
			b.pipe(post,post+Y*.32,.089,INK,10)
			b.pipe(post+Y*.277,post+Y*.371,.143,RUST,10)
		if j%2:
			for k in 3:
				var p:=q+Y*.574+Z*(k-1)*.206
				b.line(p-X*.154+Z*.087,p+X*.154-Z*.087,.071,GOLD)
	for z:float in [-8.751,8.634]:
		var shoe:=Vector3(side*3.239,.185,z)
		b.block(shoe,Vector3(.653,.989,1.04),.089,IRON)
		b.block(shoe+Y*.496,Vector3(.711,.104,1.09),.061,ASH)
		b.pipe(shoe+Y*.481,shoe+Y*1.127,.147,INK,10)
		b.pipe(shoe+Y*1.106,shoe+Y*1.392,.138,GOLD,10)
		b.pipe(shoe+Y*1.387,shoe+Y*1.438,.176,INK,10)

func _locks(b:Batch):
	for d:float in [-1.,1.]:
		var toe:=Z*(8.74*d)-Y*.485
		for s:float in [-1.,1.]:
			var hinge:=toe+X*s*3.036
			var nose:=toe-Z*d*.692+X*.034*s
			var tint:=TEAL if d<0 else Color("654437")
			for k in 18:
				var q:=hinge.lerp(nose,(k+.5)/18.)
				b.beam(q-Y*.297,q+Y*(1.301+rng.randf_range(-.044,.021)),.173,.158,tint.darkened(rng.randf_range(.0,.22)))
			for h:float in [.027,.584,1.196]:
				b.beam(hinge+Y*h+Z*.101,nose+Y*h+Z*.101,.113,.097,IRON)
			b.beam(hinge+Z*.167,nose+Y*1.21+Z*.167,.112,.108,CLAY)
			b.beam(hinge+Y*1.296,nose+Y*1.296,.356,.122,ASH)
			for j in 5:
				var q:=hinge.lerp(nose,j*.221)+Y*1.32
				b.beam(q,q+Y*.421,.034,.034,CAST)
			b.beam(hinge+Y*1.728,nose+Y*1.728,.047,.048,BONE)
	var tray:=Batch.new()
	tray.block(-Y*.112,Vector3(6.111,.128,2.41),.043,INK)
	for side:float in [-1.,1.]:
		_bogie(tray,side)
		var lip:=Z*(side*1.162)
		tray.beam(lip-X*3.039-Y*.08,lip+X*3.039-Y*.08,.131,.211,GOLD)
		for j in 15:
			var q:=lip+X*(j*.396-2.789)+Y*.047
			tray.line(q-X*.11-Z*.084,q+X*.039+Z*.081,.116,INK)
		for j in 5:
			var q:=lip+X*(j*1.426-2.85)
			tray.beam(q-Y*.146,q+Y*.291,.039,.068,IRON)
		tray.beam(lip-X*2.88+Y*.292,lip+X*2.88+Y*.292,.047,.052,BONE)
	for i in 26:
		var q:=X*(i-12.5)*.236-Y*.046
		tray.block(q,Vector3(.231,.131,2.21),.021,ASH if i%3 else IRON)
		for side:float in [-1.,1.]:
			var at:=q+Z*side*.367+Y*.073
			tray.line(at-X*.116,at+X*.117,.192,CAST)
	table=tray.finish("CrossingTrolley")
	add_child(table)
	# Land loads on the approach side of the capstan. Pulling past the
	# far side took the incoming cart straight through the rotating drum.
	var pad:=WHEEL-Z*1.954-Y*.088
	b.block(pad,Vector3(1.873,.104,2.273),.079,CAST)
	for side:float in [-1.,1.]:
		var sill:=pad+X*.795*side+Y*.055
		b.line(sill-Z*1.003,sill+Z*1.003,.064,GOLD)
	b.block(WHEEL,Vector3(1.543,.291,1.623),.127,IRON)
	# Only the hub seats on the bearing. The fixed feed elbow goes
	# under the rotating cheeks and spokes, through the quay wall.
	b.pipe(WHEEL+Y*.141,WHEEL+Y*.337,.604,TEAL,16)
	b.pipe(WHEEL+Y*.331,WHEEL+Y*.365,.186,CAST,16)
	var drum:=Batch.new()
	Stock.drum(drum,Vector3.ZERO,.569,Y,.364,GOLD)
	# Keepers on the face of the working drum. The light inspection
	# stripe turns with the hub, giving a reading of actual payout.
	for j in 6:
		var ray:=X.rotated(Y,j*PI/3.)
		var bearing:=ray*.407+Y*.416
		drum.pipe(bearing,bearing+Y*.041,.033,IRON,6)
		drum.pipe(bearing+Y*.039,bearing+Y*.054,.021,ASH,6)
		if not j:
			drum.beam(ray*.173+Y*.458,ray*.359+Y*.458,.051,.012,BONE)
	drum.pipe(Y*.452,Y*.485,.078,IRON,8)
	drum.pipe(Y*.48,Y*.514,.046,ASH,6)
	head=drum.finish("Capstan")
	add_child(head)
	head.position=WHEEL+Y*.815
	var value:=WHEEL+Y*.245
	b.pipe(value+X*.559,value+X*1.411,.059,TAR)
	b.pipe(value+X*1.389,value+X*1.389-Y*.943,.074,IRON)
	for pos:Vector3 in [NORTH-X*4.117,SOUTH+X*4.117]:
		b.block(pos-Y*.032,Vector3(1.714,.081,2.53),.067,CAST)
		for s:float in [-1.,1.]:
			for j in 3:
				var q:=pos+X*(j-1)*.327+Z*.864*s+Y*.047
				b.line(q-Z*.217-X*.126,q+Z*.216+X*.104,.086,BONE)

const CAST=Color("47433f")
const TAR=Color("373633")
# The Board winches launches across the western portal. At the tank
# the Union's old mail landing doubles as a receipt point for stolen
# warrants. Both decks clear a chain tractor and the dredger underneath.
func _flight_port(b:Batch,launch:bool):
	var bed:Rect2=Tackle.LAUNCH if launch else Tackle.RECOVERY
	var z:=bed.get_center().y
	var base:=Vector3(bed.position.x,Tackle.DECK,z)
	var end:=base+X*bed.size.x
	var posts:=Tackle.posts(bed)
	var skin:=RUST if launch else TEAL
	for i in posts.size():
		var p:Vector2=posts[i]
		var leg:=Vector3(p.x,-.032,p.y)
		var upper:=Vector3(leg.x,Tackle.DECK-.180,leg.z)
		var across:float=-1. if p.y>z else 1.
		b.block(leg,Vector3(.462,.348,.43),.053,CAST)
		b.block(leg+Y*.206,Vector3(.331,.143,.319),.042,IRON)
		b.beam(leg+Y*.26,upper,.166,.139,skin)
		b.beam(upper-Y*.59,upper+Z*across*.429,.095,.073,IRON)
		b.beam(upper-Y*.82,upper+X*(.69 if i<2 else -.69),.087,.071,CAST)
		b.block(upper,Vector3(.254,.276,.238),.037,IRON)
		for j in 3:
			b.beam(leg+Y*(.378+j*.243),leg+Y*(.486+j*.243),.17,.142,GOLD)
		if across>0.:
			b.beam(upper,upper+Z*bed.size.y,.207,.185,IRON)
	# Riveted girders across each portal carry the worn plank deck.
	for hand:float in [-1.,1.]:
		var sill:=Z*hand*bed.size.y*.5-Y*.178
		b.beam(base+sill,end+sill,.152,.175,skin)
		var spar:=Z*hand*.534-Y*.101
		b.beam(base+spar,end+spar,.107,.116,IRON)
	var n:=roundi(bed.size.x/.218)
	for i in n:
		var q:=base.lerp(end,(i+.5)/n)-Y*.042
		b.beam(q-Z*.72,q+Z*.72,bed.size.x/n-.008,.084,PINE.darkened(.07*((i+1)%3)) if launch else ASH.darkened(.067*(i%3)))
		if i%2:continue
		for hand:float in [-1.,1.]:
			var bolt:=q+Z*.53*hand
			b.pipe(bolt,bolt+Y*.048,.026,CAST,6)
	# Two narrow runners and a pair of white
	# departure chevrons. The catch deck has a staggered yellow threshold.
	for hand:float in [-1.,1.]:
		var rail:=Z*.632*hand+Y*.018
		b.beam(base+rail,end+rail,.054,.047,IRON)
		if launch:
			for i in 2:
				var point:=end-X*(.549+i*.612)+Y*.009
				b.line(point,point-X*.243+Z*.392*hand,.105,BONE)
		else:
			for i in 4:
				var point:=base+X*(.202+i*.236)+Z*.068*hand+Y*.009
				b.line(point,point+Z*.36*hand,.081,GOLD)
	# Ladder runs up the outer side. A short walkway connects it to
	# the boards below wing level. The windsock stays beyond
	# the sail's swept envelope on the south side of the launch.
	var access:=base+X*.63+Z*(bed.size.y*.5) if launch else end-X*.63-Z*(bed.size.y*.5)
	var reach:=1. if launch else -1.
	for hand:float in [-1.,1.]:
		var ladder:=access+Z*.146*reach+X*.221*hand
		b.pipe(ladder-Y*(Tackle.DECK+.05),ladder,.033,ASH,7)
		b.beam(ladder-Y*.111,ladder-Y*.111-Z*.235*reach,.058,.062,CAST)
	for j in 10:
		var rung:=access+Z*.146*reach-Y*(j*.258+.153)
		b.pipe(rung-X*.232,rung+X*.232,.021,IRON,6)
	# Seat both ends of each tread on stringers between the outside
	# beam and the nearer longitudinal rail under the deck.
	for hand:float in [-1.,1.]:
		var sill:=access+X*hand*.225-Y*.128
		b.beam(sill,sill-Z*reach*(bed.size.y*.5-.528),.063,.089,IRON)
	for i in 6:
		var step:=access-Z*reach*(.187+i*.225)-Y*.047
		b.beam(step-X*.308,step+X*.308,.213,.082,ASH)
	if launch:
		var pole:=end-X*.39+Z*bed.size.y*.5
		b.pipe(pole-Y*.264,pole+Y*1.151,.034,CAST,7)
		for j in 4:
			var tip:=pole+Y*1.014+X*(.187*j)-Y*(.021*j+.008*j*j)
			b.pipe(tip,tip+X*.192-Y*(.029+.016*j),.137-.017*j,BONE if j%2 else RUST,9,.12-.017*j)

func _works(b:Batch):
	var west:=Def.SITES[0][1] as Vector2
	var reel:=Vector3(west.x,.019,west.y)
	b.block(reel,Vector3(6.925,.257,2.35),.114,IRON)
	for i in 3:
		var centre:=reel+X*(i-1)*1.881+Y*.92
		Stock.drum(b,centre,.716,Z,.654,TEAL if i%2 else RUST)
		for d:float in [-1.,1.]:
			var foot:=centre+Z*.816*d
			b.block(foot-Y*.822,Vector3(1.573,.112,.183),.032,INK)
			for s:float in [-1.,1.]:
				b.beam(foot-Y*.826+X*.635*s,foot+Y*.072,.082,.088,ASH)
			b.pipe(foot-Z*.12,foot+Z*.128,.114,TAR,10)
	b.bay(Vector3(-13.959,-.044,9.452),[ASH,TEAL,IRON,IRON,ASH,RUST])
	b.park(Vector3(-17.123,-.023,9.235),.183,1)
	# Timber skids need a bearing on the graded side of the yard.
	b.block(Vector3(8.182,-.056,-4.403),Vector3(3.95,.23,2.127),.063,ASH)
	b.bay(Vector3(8.182,.067,-4.403),[CLAY,RUST,IRON,ASH,TEAL,TEAL,IRON,RUST])
	var mill:=Vector3(11.556,.008,-4.967)
	b.block(mill,Vector3(2.361,.24,2.783),.203,ASH)
	for side:float in [-1.,1.]:
		var beam:=mill+X*.707*side
		for hand:float in [-1.,1.]:
			var wharf:=beam+Z*.771*hand
			b.beam(wharf,wharf+Y*3.029,.126,.127,IRON)
			for i in 3:
				var q:=wharf+Y*(i*.879+.268)
				b.beam(q,q+Y*.861-Z*1.539*hand,.061,.071,ASH)
		b.beam(beam+Y*2.911-Z*.916,beam+Y*2.911+Z*.89,.155,.126,TAR)
	var gantry:=mill+Y*3.086
	b.block(gantry,Vector3(2.211,.183,2.167),.046,IRON)
	b.roof(gantry+Y*.982-Z*1.118,Z*2.222-Y*.27,2.473,[RUST,ASH,IRON,CLAY,RUST,CLAY,TEAL])
	for side:float in [-1.,1.]:
		for z:float in [-.826,.826]:
			var stem:=gantry+X*side*.848+Z*z
			b.beam(stem,stem+Y*(.84-z*.128),.068,.07,TAR)
	Stock.drum(b,mill+Y*1.627,.64,Z,.587,GOLD)
	b.pipe(mill+Y*1.627-Z*.866,mill+Y*1.627+Z*.864,.111,IRON)
	b.beam(mill+Y*1.627+Z*.769-X*.731,mill+Y*1.627+Z*.769+X*.756,.092,.117,TAR)
	# Rivet the small lock number to the sill. The old board hung
	# above and in front of the deck with no connection to the uprights.
	var panel:=gantry+Y*.032+Z*1.13
	Yard._panel(b,panel,X*.427,Y*.106,.057,TEAL)
	Yard._stamp(b,panel+Z*.006,X*.339,Y*.061,"LOCK 05")
	for side:float in [-1.,1.]:
		var pin:=panel+X*.378*side
		b.pipe(pin-Z*.09,pin+Z*.008,.014,ASH,6)
	# Access up the outer face of the winding house, with the rung
	# line entirely outside the roof lip and outside the turning drum.
	_access(b,mill)
	b.block(Vector3(16.758,-.076,9.457),Vector3(4.78,.177,1.63),.072,CAST)
	for row in 2:
		var start:=Vector3(14.89,.067,9.08+row*.754)
		for i in 5:
			var q:=start+X*.934*i
			b.block(q+Y*.314,Vector3(.894,.739,.677),.062,PINE.darkened(.031*((i+2*row)%5)))
			# Secured lids, dark gaps at the tongue and two packing straps.
			for k in 5:
				var lip:=q+X*(k-2)*.167+Y*.692
				b.beam(lip-Z*.311,lip+Z*.311,.158,.031,Color("936343").darkened(.046*((k+3*i+row)%4)))
			for side:float in [-1.,1.]:
				var strap:=q+X*.264*side
				b.beam(strap+Y*.713-Z*.362,strap+Y*.713+Z*.362,.044,.022,CAST)
				for face:float in [-1.,1.]:
					var leg:=strap+Z*.362*face
					b.beam(leg-Y*.073,leg+Y*.718,.044,.023,CAST)
			if i%3==row:
				var stencil:=q+Y*.732
				b.line(stencil-Z*.167,stencil+Z*.167,.362,TEAL)
				Yard._stamp(b,stencil+Y*.006,X*.125,-Z*.098,"05")
			for d:float in [-1.,1.]:
				b.beam(q-X*.292+Z*d*.352,q+X*.292+Y*.615+Z*d*.352,.038,.061,INK)
	for i in Tackle.FENCES.size():
		var rail:Array=Tackle.FENCES[i]
		b.fence(Vector3(rail[0].x,-.051,rail[0].y),Vector3(rail[1].x,-.051,rail[1].y),5-i)
	_pump_feed(b)
	# Concrete landing between the pan and the end of the service road.
	b.block(Vector3(-22.417,-.073,-4.061),Vector3(1.603,.203,1.072),.075,ASH)
	for j in 2:
		var q:=Vector3(-24.613+2.196*j,0.,-5.592)
		_tank(b,q,1.54+j*.37,IRON if j else RUST)

const ASCENT:=1.408
static func _access(b:Batch,mill:Vector3):
	var at:=mill+X*ASCENT
	var tangent:=(Z+X*.54).normalized()
	for side:float in [-1.,1.]:
		var rail:=at+tangent*.208*side
		b.block(rail+Y*.024,Vector3(.18,.172,.136),.028,IRON)
		b.pipe(rail+Y*.067,rail+Y*3.534,.028,TEAL)
		for h:float in [.981,2.764]:
			var pin:=rail+Y*h
			b.beam(pin,mill+X*.707+Z*side*.771+Y*h,.049,.046,CAST)
		b.beam(rail+Y*3.085,rail+Y*3.085-X*.433,.076,.067,CAST)
	for j in 15:
		var step:=at+Y*(.227+j*.206)
		b.pipe(step-tangent*.21,step+tangent*.21,.021,ASH,7)
	for sign_:float in [-1.,1.]:
		var sill:=mill+Z*.771*sign_
		# Both bearings are carried by the transverse girt.
		if sign_<0:
			b.beam(sill-X*.737+Y*1.627,sill+X*.737+Y*1.627,.092,.117,TAR)
		b.pipe(sill+Y*1.627-Z*.064,sill+Y*1.627+Z*.064,.168,IRON,12)
		var nut:=sill+Y*1.627+Z*.107*sign_
		b.pipe(nut,nut+Z*.042*sign_,.085,RUST,6)
	# Drop the power lead from the fixed bearing, away from the
	# swept drum and the exposed stock. A sleeve rises through the sill.
	var sleeve:=mill+Z*.811-X*.416
	b.pipe(sleeve+Y*.089,sleeve+Y*.27,.093,TEAL,9)
	b.pipe(sleeve+Y*.235,sleeve+Y*1.564,.049,TEAL,9)
	b.block(sleeve+Y*1.541,Vector3(.211,.144,.164),.017,CAST)
	b.pipe(sleeve+Y*1.503,sleeve+Y*1.443,.063,RUST,9)

func _pump_feed(b:Batch):
	# Incoming buried feed rises by the northern pan. Both conductors land
	# on insulated lugs at the cut-out and at the old pump room starter.
	var poles:=[]
	for p in Tackle.FEED:poles.append(Vector3(p.x,-.051,p.y))
	# The feeder turns north. A crossarm parallel to that run
	# sends the inner drop through its neighbour on the first pole.
	var arm:=(X+Z).normalized()
	var taps:=b.feed(poles,arm)
	for end in 2:
		var p:Vector2=Tackle.PANEL if not end else Tackle.STORE
		var o:=Vector3(p.x,.0,p.y)
		var q:=o+Y*.776
		b.block(o,Vector3(1.002,.251,.847),.067,ASH)
		b.block(q,Vector3(.732,1.336,.538),.051,TEAL if not end else IRON)
		b.block(q+Y*.663,Vector3(.827,.074,.653),.026,RUST)
		b.block(q+Z*.273+Y*.126,Vector3(.596,.812,.052),.012,CAST)
		b.pipe(q+X*.184+Z*.306,q+X*.184+Z*.363,.063,GOLD,8)
		for j in 3:
			var vent:=q+Z*.315+Y*(.129*j+.16)
			b.beam(vent-X*.209,vent+X*.209,.046,.041,ASH)
		for j in 2:
			var lug:=q+Y*.715+Z*(j-.5)*.329
			b.pipe(lug,lug+Y*.188,.057,MILK,8)
			b.pipe(lug+Y*.12,lug+Y*.18,.076,IRON,8)
			b.lead(taps[0 if end==0 else -1]+arm*Batch.PIN_SPACING*j,lug+Y*.168,.105,.018)
		if end:
			var rise:=o-X*.415
			b.pipe(rise-Y*.114,rise+Y*.509,.072,INK,8)
			b.pipe(rise+Y*.508,rise+Y*.51+X*.207,.068,ASH,8)
		else:
			b.pipe(o+Y*.318-Z*.241,Vector3(-24.613,.337,-4.671),.087,TEAL)
			b.pipe(Vector3(-24.65,.333,-4.435),Vector3(-24.637,.335,-4.502),.114,CAST)

func _tank(b:Batch,o:Vector3,h:float,c:Color):
	Yard._turn(b,o,Y,[[-.081,1.014],[.21,1.011],[.281,.962],[h,.954],[h+.113,.998],[h+.276,.481],[h+.291,.321]],[IRON,ASH,c,IRON,c,TAR],24)
	for j in 16:
		var off:=X.rotated(Y,TAU*j/16.)*.961
		b.beam(o+off+Y*.322,o+off+Y*h,.019,.029,c.darkened(.3))
		if j%4==1:
			var foot:=o+off+Y*h
			b.triangle(foot,foot+Z*.138,foot+Z*.028-Y*.521,RUST)
	for rise:float in [.44,h*.674,h-.101]:
		b.pipe(o+Y*rise,o+Y*(rise+.063),.988,IRON,24)
	var crown:=o+Y*(h+.301)
	b.pipe(crown,crown+Y*.149,.291,CAST,16)
	b.pipe(crown+Y*.141,crown+Y*.164,.33,ASH,16)
	Plant.cap(b,o,.961,h+.465,.33,"05" if o.x>0. else ("03" if o.x< -23. else "04"),c)
	for i in 10:
		var ray:=X.rotated(Y,(i+.2)*TAU/10.)
		b.beam(o+ray*.99+Y*(h+.119),o+ray*.47+Y*(h+.276),.023,.021,c.darkened(.31))
	if o.x>0.:
		# Tangent ladder. Both shoes stand on the plinth and every cleat
		# lands radially on its own hoop, well clear of the signal feed.
		var out:=(Z+X*.237).normalized()
		var side:=out.cross(Y)
		var rise:=o+out*sqrt(pow(1.144,2)-pow(.189,2))
		for hand:float in [-1.,1.]:
			var heel:=rise+side*.189*hand
			b.block(heel+Y*.165,Vector3(.128,.074,.114),.012,CAST)
			b.pipe(heel+Y*.166,heel+Y*(h+.18),.025,ASH)
			for y:float in [.44,h*.674,h-.101]:
				var arm:=(heel-o).normalized()
				var pin:=heel+Y*(y+.031)
				b.pipe(pin-arm*.183,pin-arm*.142,.047,CAST)
				b.pipe(pin-arm*.155,pin,.021,IRON)
		for i in 10:
			var rung:=rise+Y*(.334+i*.235)
			b.pipe(rung-side*.194,rung+side*.194,.019,IRON)

func _cistern(b:Batch):
	var q:=Vector3(23.077,0.,-4.34)
	b.block(q,Vector3(3.619,.29,2.892),.264,IRON)
	_tank(b,q,2.472,TEAL)
	# The inlet enters at the wall. The saddle bears on the plinth.
	b.pipe(q+Y*.412-X*.923,q+Y*.416-X*1.604,.122,MAIN)
	b.pipe(q+Y*.412-X*1.044,q+Y*.412-X*1.139,.165,CAST,12)
	b.block(q-X*1.334+Y*.215,Vector3(.158,.204,.295),.023,IRON)
	b.pipe(q+Y*.392-X*1.589,q+Y*1.935-X*1.589,.132,TEAL)
	b.pipe(q+Y*1.918-X*1.589,q+Y*1.918-X*.874,.114,RUST)
	# Buried branch to the weigh lane, with a visible intake socket.
	b.pipe(q+Y*.423-X*1.589,q-Y*.106-X*1.589,.113,TEAL)
	b.pipe(q+Y*.225-X*1.589,q+Y*.124-X*1.589,.169,CAST,12)
	# Keep the tank face clear of the pressure case and the east ladder.
	var base:=q+X*1.226+Z*.718+Y*.145
	level=Plant.meter(b,base,q+Z*.47+X*.814+Y*.387,MILK)
	add_child(level)
	var lamp:=base+Y*Plant.TOP
	Plant.Kit.cage(b,lamp)
	lens=Plant.Kit.light().finish("Draw")
	add_child(lens)
	lens.position=lamp
	# The receiving stripe checks the centre of a consist. Leave a full
	# forebody's worth of hard standing ahead of the measuring point.
	for i in 6:
		var slab:=Vector3(24.171+i*.482,-.049,-8.05)
		b.block(slab,Vector3(.477,.14,2.541),.014,CAST if i%4 else IRON)
		for s:float in [-1.,1.]:
			var rail:=slab+Y*.074+Z*s*.476
			b.line(rail-X*.237,rail+X*.236,.144,TAR)
			b.block(slab+Z*s*1.283+Y*.048,Vector3(.471,.213,.164),.016,ASH)
	for i in 5:
		var stripe:=Vector3(24.03,.049,-9.042+.423*i)
		b.line(stripe,stripe+Z*.216,.189,BONE)

# Keep stone and grass extents out of the occupied footprints, and
# keep the worn service tracks between the kerbs and their doors.
const RUNS:=[
	[Vector3(-14.9,.003,8.04),Vector3(-17.51,.004,4.818)],
	[Vector3(-10.729,.002,3.124),Vector3(-13.44,.001,-4.336)],
	[Vector3(7.23,.003,-2.772),Vector3(6.658,.001,3.614)],
	[Vector3(16.354,.003,8.546),Vector3(15.92,.004,4.839)],
	[Vector3(-22.417,.001,-3.521),Vector3(-23.951,.003,6.218)]]

static func _reserved(q:Vector2)->bool:
	for site in Def.SITES:
		var edge:Vector2=(q-site[1]).abs()-site[2]
		if edge.x<.61 and edge.y<.61:return true
	for run in RUNS:
		var a:=Vector2(run[0].x,run[0].z)
		var end:=Vector2(run[1].x,run[1].z)
		if q.distance_to(Geometry2D.get_closest_point_to_segment(q,a,end))<.87:return true
	for fence in Tackle.FENCES:
		if q.distance_to(Geometry2D.get_closest_point_to_segment(q,fence[0],fence[1]))<.42:return true
	for foot in Tackle.FEED:
		if q.distance_to(foot)<.52:return true
	return q.distance_to(Tackle.STORE)<1.02 or q.distance_to(Tackle.PANEL)<1.02

func _terrace(b:Batch,map):
	for i in 1060:
		var p:=Vector3(rng.randf_range(-27.,27.),-.039,rng.randf_range(-11.7,11.7))
		if absf(p.x)<3.774:continue
		if p.x>24. and absf(p.z+8.05)<1.85:p.x+=4.
		var q:=Vector2(p.x,p.z)
		if map.distance_to_road(q)<1.576 or _reserved(q):continue
		if Tackle.LAUNCH.grow(.35).has_point(q) or Tackle.RECOVERY.grow(.35).has_point(q):continue
		var r:=rng.randf_range(.038,.207)
		field.stone(b,p,r,r*.767,r*.393,.4,IRON,ASH,Color("c88f61"))
		if i%6==2:
			for k in 6:
				var d:=X.rotated(Y,k*1.47)
				var tip:=p+d*rng.randf_range(.128,.296)+Y*rng.randf_range(.144,.422)
				b.triangle(p-d*.059,p+d*.065,tip,Color("79683a"))
	for i in RUNS.size():
		var start:Vector3=RUNS[i][0]
		var end:Vector3=RUNS[i][1]
		var a:=Vector2(start.x,start.z)
		var e:=Vector2(end.x,end.z)
		# Brake early at the loaded bay. The old straight ruler lines
		# extended to the kerbs with identical tread width and spacing.
		var bend:=a.direction_to(e).orthogonal()*(.124 if i%2 else -.164)
		var path:=[a,a.lerp(e,.262)+bend,a.lerp(e,.654)+bend*.37,e]
		Plant.drive(b,path,571+147*i,Color("986c4a"),.003,.61)
	# A short turn-in to the service van branches from the shed drive.
	Plant.drive(b,[Vector2(-17.123,9.235),Vector2(-16.565,8.953),Vector2(-16.126,8.27),
			Vector2(-16.016,7.46),Vector2(-16.118,6.67)],211,Color("956646"),.001,.632)
	# Blown-in earth at the heel of the cliff face. The pieces stay
	# entirely below the line where crews can work on the bank.
	var grit:=RandomNumberGenerator.new()
	grit.seed=1562
	for ridge:Vector2 in [Vector2(-16.,-11.248),Vector2(-6.27,11.19),
			Vector2(6.7,-11.303),Vector2(22.62,11.381)]:
		for i in 23:
			var p:=Vector3(ridge.x+grit.randf_range(-1.65,1.195),-.052,ridge.y+grit.randf_range(-.424,.448))
			var r:=grit.randf_range(.064,.221)
			field.stone(b,p,r,r*.627,r*grit.randf_range(.495,1.201),grit.randf(),IRON,CLAY,ASH)

func _link(a:Vector3,end:Vector3,width:=1.)->void:
	if a.distance_to(end)<.023:return
	if _used==straps.size():
		var strand:=_wire.duplicate()
		straps.append(strand)
		add_child(strand)
	var cross:Vector3=a.direction_to(end).cross(Y).normalized()
	var rise:=cross.cross(a.direction_to(end))
	straps[_used].transform=Transform3D(Basis(end-a,rise*width,cross*width),a)
	straps[_used].show()
	_used+=1

var _used:=0

# The lock's rolling stock uses the same AO mesh packing, joint representation
# and native wear shader as Main 06. Only the transfer and cable poses differ.
const Workshop=preload("res://src/trial_fleet.gd")
const Props=preload("res://src/regional/canal/sockets.gd")
const Tackle=preload("res://src/regional/canal/rules.gd")
const Rigs=preload("res://src/rigs.gd")
const PARTS=preload("res://src/regional/canal/ropewalk.res")
const SPANS:={"tractor":1.818,"lead":1.387,"rear":1.47,"dredger":3.656}
const TRESTLE:=.424
var _quality:=2
var _session:=-1
var loose:={}
var _roller:MeshInstance3D

class Assembly extends Node3D:
	var key:String
	var unit:float
	var bed:=Workshop.Bed.new()
	var last_hp:=-1.
	var impact:=-10.
	var spin:=-INF

	func _init(job:String,shade:MeshInstance3D):
		key=job
		bed.assemble(PARTS.get_meta("lock")[job])
		add_child(bed)
		var on_shore:=key.begins_with("gang")
		unit=TRESTLE if on_shore else SPANS[key]/bed.limits.size.x
		var scale_at:=Workshop.FACE.scaled(Vector3.ONE*unit)
		var centre:=bed.limits.get_center()
		bed.transform=Transform3D(scale_at,Vector3.ZERO if on_shore else Vector3(centre.x,-bed.limits.position.y,0.)*unit)
		if not on_shore:
			bed.pin(job)
			Workshop.Trim.fit(bed.paint,key,bed.transform)
			bed.enamel.set_shader_parameter("char_level",.94)
		bed.contact=shade.duplicate() as MeshInstance3D
		add_child(bed.contact)
		bed.mark(bed.transform,.017 if on_shore else .006,true)

	func socket(at:Vector3)->Vector3:
		return transform*bed.transform*at

	func motion(e:Dictionary,at:float,time:float,tier:int):
		if last_hp>=0 and e.hp<last_hp:impact=time
		last_hp=e.hp
		var flash:=1.-smoothstep(.014,.105,time-impact)
		bed.finish(tier,flash,clampf(1.-float(e.hp)/float(e.max_hp),0.,1.))
		bed.loose_plate(e.distance)
		var drive:=e.get("clutched",false) as bool
		var taking:=e.has("claim")
		var progress:=1.-clampf(float(e.warning)*.4,0.,1.) if taking else 0.
		# A broadside transfer moves the deck, not the tyres. Keep
		# unchanged axle poses out of both the colour and shadow updates.
		var rolling:=at!=spin
		spin=at
		for j in bed.joints:
			match j.kind:
				"roller","wheel":
					if rolling:j.swing(Basis(Z,fposmod(at/(unit*j.radius),TAU)))
				"pulley":j.swing(Basis(Z,(-progress*4.6 if taking else at*(.64 if drive else .041))/j.radius))
				"eye":
					j.visible=not taking
					j.swing(Basis(Z,.066*sin(at*2.731)))
				"plate":j.swing(Basis(j.axis,1.241 if e.armor>=4*(1+j.radius) else .017))

	func winch(t:Dictionary,tier:int):
		bed.finish(tier,0.,0.)
		var age:float=maxf(0.,1./t.rate-t.cooldown)
		var wound:float=0. if not t.shots else t.shots-1+smoothstep(0.,.61,age)
		# The operator turns towards a fresh pull and looks up again.
		# Only a sheave has a radius. A head pivots on the collar.
		var glance:=0. if not t.shots else smoothstep(.0,.21,age)*(1.-smoothstep(.31,.67,age))
		for j in bed.joints:
			match j.kind:
				"pulley":j.swing(Basis(j.axis,wound*4.491/j.radius))
				"look":j.swing(Basis(j.axis,.157*glance)*Basis(Z,.071*glance))

func set_quality(tier:int):
	_quality=tier

func _mount(key:String)->Assembly:
	var model:=Assembly.new(key,_roller)
	add_child(model)
	return model

# The table moves broadside. Sample the axles in station space, extrapolating
# both ends of the deck along its rails, never along the transverse chain.
static func _point(m,station:float,offset:float)->Vector2:
	var route=m.traffic
	var d:=station+offset
	if station>=route.near and station<=route.far:
		return Vector2(offset,route.NORTH.y+station-route.near)
	if station<route.near and d>route.near:return Vector2(d-route.near,route.NORTH.y)
	if station>route.far and d<route.far:return Vector2(d-route.far,route.SOUTH.y)
	var i:=clampi(m.distances.bsearch(d)-1,0,m.road.size()-2)
	var axis:Vector2=m.road[i].direction_to(m.road[i+1])
	return m.road[i]+axis*(d-m.distances[i])

static func chassis(m,station:float,offset:float,length:float)->Transform3D:
	var f:=_point(m,station,offset+length*.332)
	var r:=_point(m,station,offset-length*.332)
	var at:=(f+r)*.5
	return Transform3D(Basis(Y,-r.angle_to_point(f)),Vector3(at.x,.033,at.y))

func _train(g,e:Dictionary,time:float):
	var dredge:bool=e.type=="boss"
	if not fleet.has(e.id):
		var train:=[]
		for key in (["dredger"] if dredge else ["tractor","lead","rear"]):
			train.append(_mount(key))
		fleet[e.id]=train
	var pair:Array=fleet[e.id]
	var tr=g.map.traffic
	var travel:float=e.distance-clampf(e.distance-tr.near,0.,tr.far-tr.near)
	for j in pair.size():
		var body:Assembly=pair[j]
		body.visible=(dredge or j<=e.carts)
		if not body.visible:continue
		var delta:=0.
		if not dredge:
			delta=e.length*.5-(Tackle.CAB*.5 if j==0 else Tackle.CAB+Tackle.SPAN*(j-.5))
		var pose:=chassis(g.map,e.distance,delta,SPANS[body.key])
		if body.transform!=pose:body.transform=pose
		body.motion(e,travel+delta,time,_quality)
		if j:
			var other:Assembly=pair[j-1]
			var pin:=other.socket(Vector3(2.552,.97,.0) if j==1 else Vector3(1.94,1.014,.0))
			for s:float in [-1.,1.]:
				_link(body.socket(Vector3(-1.724,1.037,s*.561)),pin,1.24)
		elif dredge and e.has("claim"):
			var load:Dictionary=g._wreck(e.claim)
			if load:
				var tip:=body.socket(Props.HAWSE-X*.342)
				var view:=wreck_view(load)
				var anchor:=Vector3(view.x,.354+view.get("height",0.),view.z)
				var bend:Vector3=tip.lerp(anchor,.51)-Y*.281*e.warning
				_link(tip,bend,1.54)
				_link(bend,anchor,1.54)

func _cart(w:Dictionary,time:float):
	if not loose.has(w.id):
		loose[w.id]=_mount("rear" if w.get("tail",false) else "lead")
		loose[w.id].set_meta("landed",time)
	var body:Assembly=loose[w.id]
	var fall:=smoothstep(.0,.48,time-float(body.get_meta("landed")))
	var drop:=sin(PI*fall)
	var side:float=-1. if w.get("tail",false) else 1.
	var slide:=Vector2.from_angle(w.angle).orthogonal()*side*.69*fall
	body.position=Vector3(w.x+slide.x,.039+.094*drop,w.z+slide.y)
	body.rotation=Vector3(.19*side*drop,-w.angle+.154*side*fall,.106*drop)
	body.bed.finish(_quality,0.,.38)

# The cart slides sideways after the cut. Use its visible body, not
# the road station reserved for collisions, to draw and pick the receipt.
func wreck_view(w:Dictionary)->Dictionary:
	if not w.get("cart",false) or not loose.has(w.id):return w
	var body:Assembly=loose[w.id]
	return {"x":body.position.x,"z":body.position.z,"height":body.position.y,"angle":-body.rotation.y}

func post_model(_job:String)->Node3D:
	var post:=Assembly.new("gang1",_roller)
	post.bed.contact.hide()
	return post

func post_yaw(map,foot:Vector2)->float:
	var close:=Vector2.INF
	for i in range(0,map.traffic.opening,2):
		var v:=Geometry2D.get_closest_point_to_segment(foot,map.road[i],map.road[i+2])
		if foot.distance_squared_to(v)<foot.distance_squared_to(close):close=v
	return -foot.angle_to_point(close)

static func haul_position(start:Vector3,pull:float)->Vector3:
	# Keep the load out on the towpath before swinging in across the
	# landing. A straight chord cut the corner through the cutting post.
	var goal:=WHEEL-Z*LANDING
	var bend:=Vector3(goal.x,start.y,NORTH.z)
	var at:=start.bezier_interpolate(bend,bend,goal,pull)
	at.y+=sin(PI*pull)*.682
	return at

func sync_local(g,time:float)->void:
	_clear_stock(g.towers)
	var tr=g.map.traffic
	table.position=NORTH.lerp(SOUTH,tr.fraction)
	# One full winding over the actual .86 s recovery. The old
	# half sine stopped part-way and snapped back on release.
	var wind:float=smoothstep(.0,.86,g.rules.tow.age) if g.rules.tow else 0.
	head.rotation.y=tr.fraction*11.+TAU*wind
	level.scale.y=maxf(.002,float(g.water)/g.starting_water())
	level.visible=g.water>0
	if _session!=g.get_instance_id():
		_session=g.get_instance_id()
		_lift.set_meta("load_id",-1)
		alarm=-1.
		stock=g.water
		for train in fleet.values():
			for shell in train:shell.free()
		fleet.clear()
		for group in [loose,posts]:
			for part in group.values():part.free()
			group.clear()
	if raided(g,stock):alarm=time
	stock=g.water
	lens.visible=g.water==0 or time-alarm<.59
	_used=0
	var keep:={}
	for t in g.towers:
		if t.type!="gang":continue
		var key:="gang1" if t.level==1 else "gang%d%d"%[t.level,t.branch]
		if posts.has(t.id) and posts[t.id].key!=key:
			posts[t.id].free()
			posts.erase(t.id)
		if not posts.has(t.id):
			var post:=_mount(key)
			post.position=Vector3(t.x,0.,t.z)
			post.rotation.y=post_yaw(g.map,Vector2(t.x,t.z))
			posts[t.id]=post
		posts[t.id].winch(t,_quality)
		preload("res://src/shift_hands.gd").attend(posts[t.id],t.type,t.level,t.branch,t,time)
		keep[t.id]=true
	for id in posts.keys():
		if not keep.has(id):
			posts[id].free()
			posts.erase(id)
	keep.clear()
	for w in g.wrecks:
		if not w.get("cart",false):continue
		_cart(w,time)
		keep[w.id]=true
	# Carry the last visible pose into the haul animation before retiring
	# the loose body. The traffic solver continues to use its lane station.
	var haul:Dictionary=g.rules.tow
	if haul and haul.cart and _lift.get_meta("load_id",-1)!=haul.id:
		_lift.set_meta("load_id",haul.id)
		var cart:Assembly=loose.get(haul.id)
		_lift_from=cart.position if cart else Vector3(haul.at.x,.051,haul.at.y)
		_lift_yaw=cart.rotation.y if cart else 0.
	for id in loose.keys():
		if not keep.has(id):
			loose[id].free()
			loose.erase(id)
	keep.clear()
	for e in g.enemies:
		if e.type!="chain" and e.get("machine","")!="dredger":continue
		_train(g,e,time)
		preload("res://src/haul_trim.gd").ride(fleet[e.id][0],e,time,g.map.id)
		for cab in fleet[e.id]:
			if not cab.has_meta("finish_district"):preload("res://src/district_finish.gd").dress(cab,e.type,g.map.id)
		keep[e.id]=true
	for id in fleet.keys():
		if not keep.has(id):
			for shell in fleet[id]:shell.free()
			fleet.erase(id)
	for stroke in g.rules.ropes:
		if not posts.has(stroke.post) or not loose.has(stroke.load):continue
		var p:Vector3=posts[stroke.post].socket(Props.HEAD)
		var q:Vector3=loose[stroke.load].position+Y*.236
		var mid:Vector3=p.lerp(q,.5)-Y*(.06+.23*stroke.age)
		_link(p,mid,1.09)
		_link(mid,q,1.09)
	_lift.visible=not haul.is_empty() and haul.cart
	if haul:
		var pull:=smoothstep(0.,.842,haul.age)
		var start:=_lift_from if haul.cart else Vector3(haul.at.x,.051,haul.at.y)
		var pos:=haul_position(start,pull)
		_lift.position=pos
		_lift.rotation=Vector3(.121*sin(PI*pull),lerp_angle(_lift_yaw,.46,pull),-.294*sin(PI*pull))
		_lift.bed.contact.hide()
		_lift.bed.finish(_quality,0.,.38)
		_link(pos+Y*.464,WHEEL+Y*.782,1.32)
	for i in range(_used,straps.size()):straps[i].hide()

# Hemp spools wait outside the winding shop. Two low tracks of
# worn-in pitch lead to the payoff cradle without crossing the east road.
func _laying_floor(b:Batch):
	var oak:=Color("956b43")
	var foot:=Vector3(10.485,-.039,-1.48)
	b.block(foot,Vector3(4.37,.136,1.839),.061,Color("654634"))
	for j in 24:
		var p:=foot+Vector3(-2.04+.177*j,.063,0)
		b.block(p,Vector3(.168,.038,1.79-.03*cos(3.1*j)),.006,oak.darkened(.12+.087*sin(j*.715)))
	for i in 3:
		var p:=foot+Vector3(-1.396+1.361*i,.61,.018+sin(3.7*i)*.087)
		for side:float in [-1.,1.]:
			var pin:=p+X*.439*side
			for toe:float in [-1.,1.]:
				b.beam(pin,pin-Y*.535+Z*toe*.441,.066,.075,IRON)
			b.pipe(pin-X*.049,pin+X*.051,.084,IRON,10)
			b.pipe(p+X*.323*side,p+X*.382*side,.475,oak,18)
			b.pipe(p+X*.374*side,p+X*.391*side,.293,IRON,14)
		b.pipe(p-X*.476,p+X*.476,.05,IRON,9)
		for j in 14:
			var start:=p+X*(.045*j-.316)
			b.pipe(start,start+X*.042,.394-.105*i,Color("5c4936") if i!=1 else Color("ba9460"),16)
	for z:float in [-.166,.19]:
		var p:=Vector3(8.23,-.007,-1.67+z)
		b.line(p,p-X*1.814,.119,Color("684836"))
