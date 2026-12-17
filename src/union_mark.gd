extends RefCounted
## One cut stencil per job. A bit run is a single pass of paint, on either
## the Ledger or the timber. Keep the neg space open at a 22 px card size.
const TITLES:=["Gunnery","Road gang","Salvage and weighing","Signals"]
const COLOURS:=[Color("973c2a"),Color("f28b26"),Color("61a546"),Color("468ed2")]
const CHALK:=Color("fff0cb")
const STONE:=Color("b3aa91")
const IRON:=Color("667470")
const DEPTS:={
	"repeater":0,"nest":0,"sight":0,"mortar":0,"flak":0,"rack":0,"pitch":0,
	"comb":1,"block":1,"winch":1,"standpipe":1,"gang":1,"grit":1,
	"blade":2,"sorter":2,"decant":2,"scale":2,"capstan":2,
	"watch":3,"bell":3,"condenser":3}
const CUT:={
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
static func wash(key:String,c:Color)->Color:return c.lerp(tint(key),.235)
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
	for line:Vector3 in bars(job):
		var a:=(p+s*Vector2(line.x-3.5,line.y-3.5)).round()
		var b:=(p+s*Vector2(line.x+line.z-3.5,line.y-2.5)).round()
		canvas.draw_rect(Rect2(a,b-a),ink)

# Both the surveyor and the foundry use this front face of the sill.
const WIDTHS:=[.702,.67,.64,.576]
const DEPTHS:=[.71,.558,.71,.597]
static func shield(job:String)->Vector3:
	var side:=1. if job in ["pitch","gang","watch","blade","decant","mortar","rack","bell","capstan","sorter"] else -1.
	return Vector3((WIDTHS[DEPTS[job]]-.218)*side,.124,DEPTHS[DEPTS[job]]+.045)

# Cast bedding is deliberately broken up. Never run a ring round a post.
# Pairs of edge strips give the four trades different plans from overhead.
static func foundation(b,job:String,level:int):
	var dept:int=DEPTS[job]
	var colour:=tint(job).lerp(Color("977755"),.28)
	var width:float=WIDTHS[dept]
	var depth:float=DEPTHS[dept]
	var centre:=shield(job)
	var side:=signf(centre.x)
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
	b.block(centre,Vector3(.451,.246,.064),.017,Color("587442") if job=="blade" else tint(job))
	for line:Vector3 in bars(job):
		b.block(centre+Vector3((line.x+.5*line.z-3.5)*.029,(3.-line.y)*.029,.034),Vector3(.029*line.z,.029,.004),.001,CHALK)
	for i in level:
		b.block(centre+Vector3((.186-.031*i)*side,0,.034),Vector3(.021,.169,.005),.001,CHALK)

# The same work order travels with both the card and the model. Narrow
# horizontal witness marks count training, vertical cuts count yard refits.
static func training(b,job:String,count:int):
	var dept:int=DEPTS[job]
	var depth:float=DEPTHS[dept]
	var width:float=WIDTHS[dept]
	var side:=signf(shield(job).x)
	# A separate, inclined steel tab on the near sill. The old strokes
	# were under one pixel high at Play and crowded the trade glyph.
	var base:=Vector3((width-.18)*-side,.134,depth+.032)
	var slope:=-.42
	var face:=Basis(Vector3.RIGHT,slope)
	var up:=face.y
	b.beam(base-up*.13,base+up*.13,.322,.063,IRON)
	for i in mini(3,count):
		var stripe:=base+face*Vector3(0.,.078-i*.078,.035)
		b.beam(stripe-up*.022,stripe+up*.022,.24,.009,CHALK)

static func issue(paint:ShaderMaterial,job:String):
	var c:=tint(job).lerp(Color("805840"),.26)
	if DEPTS[job]==0:c=Color("772b19").srgb_to_linear()
	if paint.shader==preload("res://src/traffic_paint.gdshader"):
		paint.set_shader_parameter("banded",DEPTS[job]==0)
	paint.set_shader_parameter("trade_paint",Vector3(c.r,c.g,c.b))
	paint.set_shader_parameter("topcoat",job in ["block","grit","sorter"])
