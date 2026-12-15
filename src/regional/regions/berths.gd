extends "res://src/fieldworks.gd"
## A pair of mooring piles through a pre-drilled berth at the dock.
## The winter crews draw heat at a lagged stand and chain it into the ice.
## Stations measured with all five refits fitted to the same post.
const SLATE:=Color("3f505a")
const FLAX:=Color("dfd1a9")
const COPPER:=Color("aa5836")
const SIGNAL:=Color("d29846")
const SNOW:=Color("c1cace")
const PLATES:={
	"repeater":Vector2(.65,.619),"sight":Vector2(-.664,.612),
	"pitch":Vector2(-.66,.624),"watch":Vector2(.657,.616),
	"scale":Vector2(.064,.668),"mortar":Vector2(-.691,.676)}
const RETURNS:={
	"repeater":Vector2(-.32,.692),"winch":Vector2(-.528,.682),
	"mortar":Vector2(-.714,.705),"sight":Vector2(-.69,.687),
	"comb":Vector2(.285,.665),"condenser":Vector2(-.927,.31)}
const SIDES:=[-1.,1.]
static var _stocks:={}
var fine:=true

static func hardware(climate:String,key:String,tier:int)->ArrayMesh:
	var label:=climate+key+str(int(tier>0))
	if not _stocks.has(label):
		var kit=new()
		kit.fine=tier>0
		if climate=="coast":kit._berth(key)
		else:kit._return_station(key)
		var piece:MeshInstance3D=kit.finish("Frost stand")
		_stocks[label]=piece.mesh
		piece.free()
	return _stocks[label]

func _berth(key:String):
	var p:Vector2=PLATES[key]
	var front:=Vector3(p.x,0,p.y)
	var rear:=-front
	if key=="pitch":rear=Vector3(-.668,0,-.647)
	if key=="scale":rear=Vector3(-.033,0,-.653)
	var r:=.084 if key!="mortar" else .064
	for corner:Vector3 in [front,rear]:
		var high:=.296 if corner==front else .218
		var crown:=corner+Y*high
		var seat:=corner.direction_to(Vector3.ZERO)
		# The pair of driven piles go through the concrete. Low tie plates
		# run inwards beneath the original shoe, never across the ladder.
		pipe(corner-Y*.109,crown,r,TIMBER,13,r*.922)
		var collar:=corner+Y*.065
		pipe(corner+Y*.011,collar,r*1.22,CAST,14)
		pipe(collar,collar+Y*.031,r*1.077,RUST,14)
		beam(corner+Y*.038,corner+seat*.297+Y*.024,r*1.18,.031,ZINC)
		pipe(crown-Y*.09,crown-Y*.042,r*1.025,FLAX,12)
		pipe(crown-Y*.041,crown+Y*.012,r*1.091,PATINA,14)
		pipe(crown+Y*.011,crown+Y*.02,r*.82,PINE,13)
		if fine:
			for i in 6:
				var d:=X.rotated(Y,i*PI/3.)
				var stud:=corner+d*r*.999+Y*.054
				pipe(stud,stud+Y*.019,.0078,BRASS,6)
	# A short double horn on the inshore pile takes the storm lashing.
	var head:=front+Y*.159
	pipe(head-X*.151,head+X*.151,.024,ZINC,9)
	for side:float in SIDES:
		var horn:=head+X*.15*side
		pipe(horn-X*.015*side,horn+X*.017*side,.033,SIGNAL,10)
	if not fine:return
	for i in 3:
		var previous:=head+Y*(.038+i*.014)+X*(r+.01)
		for j in range(1,17):
			var v:=j*TAU/16.
			var q:=head+Y*(.038+i*.014+sin(v)*.006)+X.rotated(Y,v)*(r+.01)
			pipe(previous,q,.008,PINE.lightened(.068*(i+1)),5)
			previous=q

func _return_station(key:String):
	var p:Vector2=RETURNS[key]
	var sole:=Vector3(p.x,0.,p.y)
	var compact:=key=="mortar" or key=="condenser"
	var width:=.087 if compact else .118
	var depth:=.403 if key in ["mortar","comb"] else .484
	# The shoulder of this small vertical heater is stuffed with felt
	# and kept dry under a folded lid. The two pipes meet the buried
	# circuit. The opening on the near side is a cleanout.
	pipe(sole-Y*.112,sole+Y*.081,width*1.042,CAST,14)
	pipe(sole+Y*.078,sole+Y*depth,width*.836,SLATE,16)
	var start:=sole+Y*.125
	var crown:=sole+Y*depth
	var wrap:=depth-.172
	for j in 5:
		var a:=start+Y*wrap*(j/5.)
		pipe(a,a+Y*(wrap/5.-.002),width,FLAX.darkened(.077*(j%2)),16)
	for y:float in [.114,depth-.067]:
		pipe(sole+Y*y,sole+Y*(y+.034),width*1.046,COPPER,16)
	pipe(crown-Y*.028,crown+Y*.019,width*.97,SLATE,16,width*.752)
	pipe(crown+Y*.019,crown+Y*.028,width*.746,SNOW,16,width*.606)
	pipe(crown+Y*.023,crown+Y*.073,width*.258,CAST,10)
	pipe(crown+Y*.068,crown+Y*.088,width*.424,COPPER,11)
	var port:=sole+Y*(.149+wrap*.493)
	pipe(port+Z*(width*.91),port+Z*(width+.027),width*.385,CAST,11)
	pipe(port+Z*(width+.026),port+Z*(width+.036),width*.287,RUST,11)
	for side:float in SIDES:
		var side_axis:=X*side
		var elbow:=sole+Y*(depth-.084)+side_axis*(width+.033)
		pipe(elbow-side_axis*.056,elbow+side_axis*.014,.018,COPPER,9)
		pipe(elbow,elbow-Y*(depth+.036),.017,ZINC,9)
		for h:float in [depth-.119,.086]:
			var q:=Vector3(elbow.x,h,elbow.z)
			pipe(q-Y*.018,q+Y*.011,.023,RUST,8)
		if fine:
			for j in 5:
				var q:=elbow-Y*(.064+j*.039)
				pipe(q,q-Y*.033,.022,LINEN,8)
	# A short check chain clips to two eyes. Each link sits at a right
	# angle to the previous link. The catenary clears the curved jacket.
	var reach:=width+.025
	var prev:=sole+Y*.221-X*reach
	for j in range(1,14):
		var u:=PI*j/13.
		var q:=sole+Y*(.221-.091*sin(u))+reach*(Z*sin(u)-X*cos(u))
		if fine:_link(prev,q,j%2==0)
		else:pipe(prev,q,.009,CAST,5)
		prev=q

func _link(a:Vector3,end:Vector3,flat:bool):
	var tangent:=a.direction_to(end)
	var side:=tangent.cross(Y).normalized()
	if flat:side=tangent.cross(side)
	var along:=tangent*(a.distance_to(end)*.677)
	var across:=side*.012
	var mid:=(a+end)*.5
	var last:=mid+along
	for i in range(1,9):
		var v:=TAU*i/8.
		var next:=mid+along*cos(v)+across*sin(v)
		pipe(last,next,.0049,ZINC if flat else CAST,4)
		last=next
