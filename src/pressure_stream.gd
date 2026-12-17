extends RefCounted
## The Standpipe's coherent core and broken sheet share one transient mesh.
## All presentation coordinates derive from the simulation clock and camera.
const Map=preload("res://src/map.gd")
const SECTIONS:=39
const BANDS:=[-1.31,-1.,-.64,-.31,.07,.49,.88,1.31]
const INK:=[Color("49778600"),Color("425b63a8"),Color("65909bcf"),Color("98bcc6e2"),
	Color("e6f1f1f8"),Color("bededdfa"),Color("8fbac6ca"),Color("b2dadd00")]
const FOAM:=Color("d4edef")
const WATER:=Color("678e9e")
var vertices:=PackedVector2Array()
var inks:=PackedColorArray()
var indices:=PackedInt32Array()

func _init():
	var bands:=BANDS.size()
	vertices.resize(SECTIONS*bands)
	inks.resize(vertices.size())
	for slice in SECTIONS-1:
		for band in bands-1:
			var k:=slice*bands+band
			indices.append_array([k,k+1,k+bands,k+bands,k+1,k+bands+1])

static func point(p:Vector2,q:Vector2,t:float,u:float)->Vector2:
	if u<=0.:return p
	if u>=1.:return q
	var arch:=4.*u*(1.-u)
	var bow:=minf(p.distance_to(q)*.058,Map.lift(.27).y)
	var flutter:=sin(21.*u-24.*t)*u*minf(bow*.17,1.6)
	return p.lerp(q,u)+arch*(Vector2.UP*bow+p.direction_to(q).orthogonal()*flutter)

static func radius(width:float,surge:bool)->float:
	# Only the atomised spray thins in a busy queue. The mouth must
	# remain a full bore, even at Fit with a reduced particle allowance.
	return Map.pixels().x*(.108 if surge else .091)*(.86+.14*width)

static func taper(u:float)->float:
	return (1.-.66*pow(u,1.26))*(1.-.86*smoothstep(.72,1.,u))

# Resolve after drive and after the map camera has changed. Keep the
# last world point if the vehicle breaks up before the valve closes.
static func contact(cue:Dictionary,id:int,rig,game,key:String,fallback:Vector2)->Vector2:
	var joint:=Vector3.INF
	if rig and rig.has_method("water_contact"):joint=rig.water_contact(id)
	if not joint.is_finite() and game:
		for cab in game.enemies:
			if cab.id!=id:continue
			var at:=Map.anchor(cab)
			var floor_y:float=cab.get("height",0.)+cab.get("axle_rise",0.)+cab.get("deck_rise",0.)
			joint=Vector3(at.x,floor_y+.3*Map.vehicle_height(),at.y)
			break
	if joint.is_finite():cue[key]=joint
	elif cue.has(key):joint=cue[key]
	else:return fallback
	return Map.screen(Vector2(joint.x,joint.z))-Map.lift(joint.y)

func ribbon(p:Vector2,q:Vector2,t:float,alpha:float,r:float)->bool:
	var tail:=smoothstep(.55,.94,t)
	if tail>=1. or p.distance_squared_to(q)<.25:return false
	var normal:=p.direction_to(q).orthogonal()
	if normal.y>0.:normal=-normal
	var bands:=BANDS.size()
	for slice in SECTIONS:
		var k:=slice*bands
		var u:=lerpf(tail,1.,float(slice)/(SECTIONS-1))
		var wave:=sin(20.*u-31.*t)
		var froth:=cos(39.*u-42.*t)
		# Pockets of air move with the water. Split the outer third into
		# irregular strands while keeping the pressure core at the lip.
		var broken:=smoothstep(.41,.92,u)
		var air:=.5+.5*sin(64.*u-54.*t+1.33*froth)
		var strength:=alpha*(1.-smoothstep(.61,.99,u)*(.79+.20*froth))*(1.-broken*air*.89)
		var span:=r*taper(u)*(1.+(.091*wave+.044*froth)*u)
		var at:=point(p,q,t,u)
		for band in bands:
			vertices[k+band]=at+normal*span*(BANDS[band]+.11*wave*u)
			var base:Color=INK[band]
			var glint:=maxf(0.,sin(band*4.73+46.*u-48.*t+.85*wave))
			base=Color(base.lerp(FOAM,.40*glint*glint),base.a)
			inks[k+band]=Color(base,base.a*strength*(.936+.064*wave))
	return true

func paint(f,p:Vector2,q:Vector2,t:float,a:float,width:float,extra:String):
	var r:=radius(width,extra=="surge")
	var forward:=p.direction_to(q)
	var side:=forward.orthogonal()
	if ribbon(p,q,t,a,r):
		RenderingServer.canvas_item_add_triangle_array(f.get_canvas_item(),indices,vertices,inks)
		# Foam peels off the core. The fastest drops catch the grained
		# edge while the smallest collapse into a curtain of mist.
		for i:int in 9+f._count(18):
			var life:=fposmod(i*.618+2.1*t,1.)
			var u:=.25+.75*life
			if u<smoothstep(.54,.98,t):continue
			var at:=point(p,q,t,u)
			var slip:=r*life*life*sin(i*17.8)*(1.3+.44*absf(cos(i*6.96)))
			var drift:=side*slip*2.45+Vector2.DOWN*(r*life*life*1.74)
			var drop:=at+drift
			var opacity:=a*sin(life*PI)
			var strand:=r*(.23+.19*absf(sin(i*8.1)))
			f._streak(drop-forward*r*(.37+1.42*life),drop,strand,Color(FOAM,.96*opacity))
			if i%2==0 and life>.37:
				var bead:=drop+forward*r*.45
				f.draw_circle(bead,strand*.68,Color(FOAM,.88*opacity),true,-1.,true)
			if i%3==0:f._puff(drop,r*(.38+life*1.23),Color(FOAM,.52*opacity))
	# A broad impact fan turns back towards the nozzle, then falls.
	# Reserve a few large drops independently of the shared mist quota.
	f._puff(q,r*(1.85+1.07*t),Color(FOAM,.88*a))
	var scale:=Map.pixels().x
	for i:int in 6+f._count(14):
		var u:=clampf((t-(i%5)*.052)*1.55,0.,1.)
		if u<=0. or u>=1.:continue
		var radial:=side*sin(i*7.46)*(.27+.058*(i%5))-forward*(.11+.19*cos(i*2.3))
		var up:=Map.lift(.24+.078*(i%4))
		var at:=q+radial*scale*u-up*4.*u*(1.-u)+Map.lift(.23)*u
		var heading:=(radial*scale-up*(4.-8.*u)+Map.lift(.23)).normalized()
		var alpha:=a*(1.-u*u)
		f._streak(at-heading*r*(.61+.33*(i%3)),at,r*.42,Color(FOAM,.94*alpha))
		if i%2==1:
			f._puff(at,r*(.67+u*1.74),Color(FOAM,.48*alpha))
		else:
			f.draw_circle(at,r*.28,Color(WATER,.81*alpha),true,-1.,true)
