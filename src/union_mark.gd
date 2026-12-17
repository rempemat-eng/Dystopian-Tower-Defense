extends RefCounted
const Legible=preload("res://src/access/legibility.gd")
## One cut stencil per job. A bit run is a single pass of paint, on either
## the Ledger or the timber. Keep the neg space open at a 22 px card size.
const TITLES:=["Gunnery","Road gang","Salvage and weighing","Signals"]
const COLOURS:=[Color("973c2a"),Color("f28b26"),Color("61a546"),Color("468ed2")]
const CHALK:=Color("fff0cb")
const STONE:=Color("b3aa91")
const IRON:=Color("667470")
const DEPTS:={
	"ball":2,"ferry_hand":1,"bore":0,
	"repeater":0,"nest":0,"sight":0,"mortar":0,"flak":0,"rack":0,"pitch":0,
	"comb":1,"block":1,"winch":1,"standpipe":1,"gang":1,"grit":1,
	"blade":2,"sorter":2,"decant":2,"scale":2,"capstan":2,
	"watch":3,"bell":3,"condenser":3}
const CUT:={
	"ball":[3,4,8,16,56,56,16],"bore":[0,42,43,126,43,42,0],"ferry_hand":[127,65,8,20,34,62,28],
	"repeater":[0,3,126,120,16,40,68],"nest":[0,73,73,73,127,62,0],
	"sight":[8,62,73,107,73,62,8],"mortar":[3,7,14,28,24,44,127],
	"flak":[8,8,28,127,8,28,0],"rack":[42,42,127,107,107,127,0],
	"pitch":[4,12,29,63,119,99,54],"comb":[0,0,42,42,127,127,0],
	"block":[0,63,63,27,27,127,0],"winch":[12,12,8,12,67,99,62],
	"standpipe":[3,28,97,24,62,28,62],"gang":[3,5,10,20,40,80,96],
	"grit":[127,62,28,8,42,8,65],"blade":[20,62,119,99,119,62,20],
	"sorter":[8,127,8,62,42,42,0],"decant":[8,127,42,73,107,8,28],
	"scale":[8,8,127,99,65,127,0],"capstan":[62,28,127,85,127,28,62],
	"watch":[1,35,55,55,35,17,56],"bell":[8,28,54,54,99,127,8],
	"condenser":[6,38,52,8,22,50,48]}
static func tint(key:String)->Color:return COLOURS[DEPTS[key]]
static func sign_ink(key:String)->Color:return Legible.PIGMENT[DEPTS[key]] if Legible.marked else tint(key)
static func wash(key:String,c:Color)->Color:return c.lerp(sign_ink(key),.235)
static func bars(job:String)->Array:
	var out:=[]
	for y in 7:
		var x:=0
		while x<7:
			if not CUT[job][y]&(64>>x):
				x+=1
				continue
			var start:=x
			while x<7 and CUT[job][y]&(64>>x):x+=1
			out.append(Vector3(start,y,x-start))
	return out

static func draw(canvas:CanvasItem,job:String,p:Vector2,span:float,alpha:=1.):
	var s:=span/9.
	var ink:=Color(CHALK,alpha)
	if Legible.marked:
		var dept:int=DEPTS[job]
		ink=Color(Legible.stencil(dept),alpha)
		canvas.draw_rect(Rect2(p-Vector2.ONE*span*.5,Vector2.ONE*span),Color(sign_ink(job),alpha))
		if span>=20.:
			s=span/10.5
			p.y-=s*.62
			Legible.ticks(canvas,dept,p+Vector2(-3.7*s,3.9*s),s*1.78,ink)
	for line:Vector3 in bars(job):
		var a:=(p+s*Vector2(line.x-3.5,line.y-3.5)).round()
		var b:=(p+s*Vector2(line.x+line.z-3.5,line.y-2.5)).round()
		canvas.draw_rect(Rect2(a,b-a),ink)

# Both the surveyor and the foundry use this front face of the sill.
const WIDTHS:=[.702,.67,.64,.576]
const DEPTHS:=[.71,.558,.71,.597]
# Every sill carries the same low socket on the camera-facing edge. This
# stays below the operator platform, even when the shed follows the road.
# An inclined casting clears the lowest boot sole (0.214) and turns the
# stencil towards the reader. All the trades use the same bracket.
const SHIELD:=Vector3(-.19,.108,.909)
const UP:=Vector3(0.,.8,-.6)
const OUT:=Vector3(0.,.6,.8)
const SHIELD_FACE:=SHIELD+OUT*.023

# Cast bedding is deliberately broken up. Never run a ring round a post.
# Pairs of edge strips give the four trades different plans from overhead.
static func foundation(b,job:String,_level:int):
	var dept:int=DEPTS[job]
	var colour:=tint(job).lerp(Color("977755"),.28)
	var width:float=WIDTHS[dept]
	var depth:float=DEPTHS[dept]
	var wood:=Color("967e64")
	if dept==0:colour=Color("743923")
	if job=="blade":colour=Color("596445")
	for d in [-1.,1.]:
		var slab:=Vector3((width-.093)*d,.024,0)
		b.block(slab,Vector3(.19,.078,depth*2),.029,wood if dept==0 else STONE)
		if dept==1:
			b.block(slab+Vector3(0,.05,.019),Vector3(.132,.052,1.01),.023,Color("908e7c"))
			# The bearing surface wears through first. Two short lengths
			# of surviving paint bracket the pale survey bars.
			for edge in [-.30,.314]:
				b.block(slab+Vector3(0,.078,edge),Vector3(.118,.009,.311),.002,colour)
			for end in [-.38,.39]:
				b.block(slab+Vector3(0,.079,end),Vector3(.136,.012,.095),.003,CHALK,.24)
		if dept==2:
			b.beam(slab+Vector3(0,.036,-.53),slab+Vector3(-d*.139,.326,0),.059,.068,IRON)
			b.beam(slab+Vector3(0,.036,.53),slab+Vector3(-d*.139,.326,0),.059,.068,colour)
		if dept==3:
			b.beam(slab+Vector3(0,.042,-.446),slab+Vector3(0,1.076,-.446),.071,.064,IRON)
			b.beam(slab+Vector3(0,.045,-.205),slab+Vector3(0,.67,-.446),.047,.047,colour)
		b.block(Vector3(0,.032,depth*d),Vector3(2*width,.097,.117),.019,wood if dept==0 else STONE)
	if dept==3:
		b.block(Vector3(0,1.079,-.446),Vector3(width*2,.099,.1),.012,colour)
		for d in [-.42,.42]:b.block(Vector3(d,1.081,-.446),Vector3(.061,.104,.104),.01,CHALK)
	# Department paint on the structural sill, visible even from behind.
	for s in [-1.,1.]:
		b.beam(Vector3(-width,.078,depth*s),Vector3(width,.078,depth*s),.126,.054,IRON if dept<=1 or job=="blade" else colour)
		if job=="blade":
			# A scuffed strip on a bare steel sleeper.
			for i in 6:
				var scar:=Vector3(i*.196-.49,.084,(depth+.065)*s)
				b.block(scar,Vector3(.179+.009*sin(i*3),.031,.007),.002,colour.lightened(.05*sin(i)))
				b.block(scar+Vector3(.028*cos(i*5),.009,.005*s),Vector3(.029+.011*cos(i),.009,.006),0.,STONE)
		if dept==1:
			for at in [-.464,.459]:
				b.block(Vector3(at,.084,depth*s),Vector3(.315,.054,.132),.006,colour)
		if dept==0:
			b.block(Vector3((width-.091)*s,.067,0),Vector3(.055,.027,depth*.39),.007,colour)

static func badge(b,job:String,level:int):
	var centre:=SHIELD
	# Bolted tongue from the bedding to the foot of the shield.
	b.block(Vector3(centre.x,.021,.68),Vector3(.295,.041,.59),.01,IRON)
	b.block(Vector3(centre.x,.069,.867),Vector3(.313,.12,.053),.008,Color("403e34"))
	b.beam(centre-UP*.097,centre+UP*.097,.451,.04,Color("587442") if job=="blade" else tint(job))
	for line:Vector3 in bars(job):
		var p:=SHIELD_FACE+Vector3.RIGHT*(line.x+.5*line.z-3.5)*.026+UP*(3.-line.y)*.024
		b.beam(p-UP*.012,p+UP*.012,.026*line.z,.006,CHALK)
	for i in level:
		var p:=SHIELD_FACE+Vector3.RIGHT*(-.186+.031*i)
		b.beam(p-UP*.071,p+UP*.071,.021,.006,CHALK)

# Training stripes sit below the glyph. Never count these as shift tiers.
static func training(b,count:int):
	for i in mini(3,count):
		var p:=SHIELD_FACE+Vector3.RIGHT*(-.135+i*.135)-UP*.092
		b.beam(p-UP*.009,p+UP*.009,.106,.009,CHALK)

static func issue(paint:ShaderMaterial,job:String):
	var c:=tint(job).lerp(Color("805840"),.26)
	if DEPTS[job]==0:c=Color("772b19").srgb_to_linear()
	if paint.shader==preload("res://src/traffic_paint.gdshader"):
		paint.set_shader_parameter("banded",DEPTS[job]==0)
	paint.set_shader_parameter("trade_paint",Vector3(c.r,c.g,c.b))
	paint.set_shader_parameter("topcoat",job in ["block","grit","sorter"])
