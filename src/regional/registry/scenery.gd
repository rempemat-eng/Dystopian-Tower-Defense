extends "res://src/regional/site.gd"
## Gusts drive the bore pump, lift the wind sleeve and push a ground-hugging
## veil of ochre grit over the cut. The soft salt in the pan holds no buildings.
const B=preload("res://src/fieldworks.gd")
const Geology=preload("res://src/geology.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const CLAY:=[Color("53473d"),Color("736965"),Color("968e7b"),Color("c3bba7")]
const TANK:=Vector3(23.61,0,6.5925)
const MILL:=Vector3(-19.2,0,-6.2375)
const SHED:=Vector3(-23.,0,-6.0475)
const PUMP:=Vector3(22.97,0,2.2725)
const Yard=preload("res://src/regional/workyards.gd")
const Local=preload("res://src/regional/regions/site_kit.gd")
var rotor:MeshInstance3D
var cups:MeshInstance3D
var vane:MeshInstance3D
var veil:ShaderMaterial
var turn:=0.
var last:=-1.
var sand:MeshInstance3D
var flag:MeshInstance3D
var level:MeshInstance3D
var fill:=0.

func stock_pin()->Vector3:return TANK-X*1.24+Y*1.74

func light(sun,camera):
	preload("res://src/regional/return/fleet/field_light.gd").light(11,camera,sun)

func _mark_road(at:Vector3)->bool:
	# Both the survey arc and the shortcut join at these points.
	var flat:=Vector2(at.x,at.z)
	const Plan=preload("res://src/regional/registry/register.gd")
	for corner:Vector2 in [Plan.CUT[3],Plan.CUT.back()]:
		if flat.distance_squared_to(corner)<2.14*2.14:return false
	return true

func _fd_pave(batch,path:Array,layer:float):
	# The two manifests share the western entrance. Pave it only once.
	super._fd_pave(batch,path.slice(3*18) if layer>0. else path,layer)

func _windhead(b:B):
	var top:=MILL+Y*3.55
	var hub:=top+Z*.82
	var vanes:=B.new()
	var wheel:=PackedVector3Array()
	for side in [-1.,1.]:
		for rear in [-1.,1.]:
			var delta:=Vector3(.91*side,0,.85*rear)
			var foot:=MILL+delta
			b.block(foot+Y*.08,Vector3(.41,.2,.39),.03,B.CAST)
			b.beam(foot,top+delta*.19,.102,.092,B.PINE)
			b.beam(foot,top+Vector3(-delta.x,0,delta.z)*.19,.055,.066,B.TIMBER)
			b.beam(foot,top+Vector3(delta.x,0,-delta.z)*.19,.055,.066,B.TIMBER)
	b.block(top-Y*.63,Vector3(1.14,.14,1.12),.036,B.TIMBER)
	b.pipe(hub-Z*1.6,hub+Z*.12,.13,B.CAST,12)
	b.pipe(hub,hub+Z*.23,.205,B.RUST,12)
	var axle:=hub
	hub=Vector3.ZERO
	for i in 18:
		var radius:=X.rotated(Z,TAU*i/18.+.078)
		var tangent:=radius.rotated(Z,PI*.5)
		var spoke:=hub+radius*1.21
		wheel.append(spoke)
		vanes.beam(hub,spoke,.039,.028,B.CAST)
		if i in [4,5,11,16]:continue
		var root:=hub+radius*.59
		var tip:=hub+radius*(1.33 if i!=14 else 1.)
		var side:=tangent*.16+Z*.051
		vanes.quad(root,root+side*.5,tip+side,tip-side*.44,B.ZINC if i%3 else B.RUST)
	for i in wheel.size():vanes.beam(wheel[i-1],wheel[i],.041,.041,B.CAST)
	rotor=vanes.finish("Bore vanes")
	rotor.position=axle
	add_child(rotor)
	b.pipe(MILL,MILL+Y*1.06,.355,B.PATINA,14)
	b.pipe(MILL+Y*1.06,top,.068,B.CAST,10)
	b.supply(MILL+Y*.31,SHED+X*1.781+Y*.31,.088,0.)
	b.pipe(SHED+X*1.781+Y*.31,SHED+X*1.287+Y*.31,.088,B.PATINA,10)
	b.pipe(SHED+X*1.287+Y*.31,SHED+X*1.287+Y*.662+Z*.524,.082,B.PATINA,10)
	# Wind sleeve on the instrument tower. It lifts as the drift arrives.
	var mast:=MILL+X*1.59+Z*.46
	b.block(mast+Y*.09,Vector3(.34,.19,.33),.035,B.ZINC)
	b.pipe(mast,mast+Y*2.37,.055,B.CAST,9)
	var sock:=B.new()
	for i in 5:
		sock.pipe(X*(i*.22),X*((i+1)*.22),.23-i*.03,B.RUST if i%2==0 else B.LINEN,10,.20-i*.03)
	flag=sock.finish("Windsock")
	flag.position=mast+Y*2.35
	add_child(flag)

func _station(b:B):
	var stock:=[B.CAST,B.ZINC,B.PATINA,B.ZINC,B.RUST,B.ZINC]
	b.bay(PUMP,stock)
	b.bay(SHED,[B.RUST,B.TIMBER,B.ZINC,B.RUST,B.CAST])
	Yard.vent(b,PUMP+Y*1.664+X*.42,1.96)
	# Carry both enamel plates past the eaves on the lintel brackets.
	for building:Vector3 in [PUMP,SHED]:
		for edge:float in [-1.376,-.55]:
			var lintel:=building+X*edge+Y*1.238
			b.beam(lintel+Z*.852,lintel+Z*1.195,.041,.045,B.CAST)
	Local.plate(b,PUMP+Y*1.23+Z*1.193-X*.97,"BORE 11",1.12,.232,B.PATINA,.12)
	Local.plate(b,SHED+Y*1.23+Z*1.193-X*.94,"WIND 11",1.2,.232,B.CAST,.12)
	var tower:=SHED+X*.53-Z*.22+Y*1.568
	b.block(tower,Vector3(.84,.25,.81),.028,B.CAST)
	for d in [X,-X,Z,-Z]:
		b.beam(tower+d*.36,tower+Y*1.12,.047,.053,B.ZINC)
	b.pipe(tower,tower+Y*1.47,.06,B.RUST,9)
	var head:=B.new()
	for i in 3:
		var arm:=X.rotated(Y,TAU*i/3.)
		var bowl:=arm*.416
		var normal:=arm.cross(Y)
		head.pipe(Vector3.ZERO,bowl,.024,B.CAST,7)
		head.pipe(bowl-normal*.115,bowl+normal*.076,.052,B.ZINC,10,.147)
		head.pipe(bowl+normal*.076,bowl+normal*.083,.126,B.TAR,10)
	cups=head.finish("Registry speed cups")
	cups.position=tower+Y*1.425
	add_child(cups)
	b.block(TANK-X*1.77,Vector3(2.61,.036,2.5),.131,Color("786a56"))
	b.block(TANK-X*1.84+Y*.015,Vector3(1.01,.048,1.29),.045,B.CAST)
	b.pipe(TANK-Y*.04,TANK+Y*.16,1.6,B.CAST,32)
	b.pipe(TANK+Y*.16,TANK+Y*2.22,1.42,B.PATINA,32)
	for h in [.19,.76,1.53,2.17]:
		b.pipe(TANK+Y*h,TANK+Y*(h+.054),1.464,B.CAST,32)
	b.pipe(TANK+Y*2.22,TANK+Y*2.63,1.5,B.ZINC,32,.39)
	b.pipe(TANK+Y*2.63,TANK+Y*2.71,.42,B.RUST,22)
	b.supply(PUMP+X*.64+Y*.32+Z*.88,TANK-Z*1.28+Y*.32,.172,0.)
	b.pipe(PUMP+X*.64+Y*.32+Z*.88,PUMP+X*.64+Y*.654+Z*.524,.119,B.ENAMEL,10)
	Local.tank_access(b,TANK,1.42,2.22,.8,.16,B.CAST)
	var foot:=TANK+Z*1.426+Y*.31
	b.block(foot+Y*.84,Vector3(.38,1.83,.1),.011,B.CAST)
	for i in 6:b.block(foot+Y*(.34*i)+X*.126+Z*.067,Vector3(.096,.029,.04),0.,B.LINEN)
	var gauge:=B.new()
	gauge.box(Y*.854,Vector3(.177,1.708,.066),Color("88b4a9"))
	level=gauge.finish("BoreLevel")
	level.position=foot+Z*.065-X*.058
	add_child(level)

func _drifts(_b:B,map):
	var brush:=B.new()
	var prev:Array=[]
	# The shoulder fills with one continuous windrow. Short pointed
	# triangles laid separately at road samples left a toothed kerb.
	for i in range(1,map.lower.size()-1):
		var p:Vector2=map.lower[i]
		if p.x < -11.2 or p.x>10.3 or p.y>0.:continue
		var n:Vector2=map.lower[i-1].direction_to(map.lower[i+1]).orthogonal()
		var end:=smoothstep(-11.2,-9.9,p.x)*(1.-smoothstep(8.85,10.3,p.x))
		var crest:=1.062+.06*sin(p.x*3.1)+.043*cos(p.y*5.1)
		var spill:=end*(.33+.14*sin(.92*p.x+1.2*p.y)+.053*cos(p.x*4.7-p.y))
		var width:=end*(.35+.13*sin(1.43*p.x-.89*p.y))
		var rise:=end*(.087+.02*cos(p.x*2.37)+.014*sin(p.x*1.31))
		var side:=[-spill,-spill*.42,0.,width*.38,width]
		var heights:=[.025,.035+rise*.43,.037+rise,.021+rise*.58,.002]
		var tints:=[Color("836448"),Color("c49761"),Color("d6af73"),Color("d4b583"),Color("b8a482")]
		var row:=[]
		for j in 5:
			var q:=p+n*(crest+float(side[j]))
			row.append([Vector3(q.x,heights[j],q.y),tints[j].darkened(.05+.05*sin(p.x*2.64+float(j)))])
			if prev and j:
				var bank:=[prev[j-1],prev[j],row[j],row[j-1]]
				brush.quad(bank[0][0],bank[1][0],bank[2][0],bank[3][0],tints[j])
				var k:=brush.colors.size()-6
				for slot in [0,1,2,2,3,0]:
					brush.colors[k]=bank[slot][1]
					k+=1
		prev=row
	sand=brush.finish("Shoulder drift")
	sand.visible=false
	add_child(sand)
	# Depth-tested sand ribbons follow the bend, below the axles. Their
	# alpha falls to zero before the edges and before either junction.
	var haze:=B.new()
	var prior:=[]
	for i in range(1,map.lower.size()-1):
		var p:Vector2=map.lower[i]
		if p.x < -12.5 or p.x>11.2:continue
		var n:Vector2=map.lower[i-1].direction_to(map.lower[i+1]).orthogonal()
		var row:=[]
		for j in 7:
			var q:=p+n*((j-3)*.875+.94)
			var y:=.056+.072*maxf(0.,sin(1.25*q.x+.8*q.y))
			var taper:=smoothstep(-12.5,-9.,q.x)*(1.-smoothstep(8.,11.2,q.x))*sin(PI*j/6.)
			row.append([Vector3(q.x,y,q.y),Color(1.,1.,1.,taper)])
			if prior and j:
				haze.quad(prior[j-1][0],prior[j][0],row[j][0],row[j-1][0],Color.WHITE)
				var k:=haze.colors.size()-6
				for c in [prior[j-1],prior[j],row[j],row[j],row[j-1],prior[j-1]]:
					haze.colors[k]=c[1]
					k+=1
		prior=row
	var sheet:=haze.finish("Blowing salt")
	sheet.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	veil=ShaderMaterial.new()
	var grit:=Shader.new()
	grit.code="""
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform float gust;
uniform float drift;
uniform sampler2D dust:repeat_enable,filter_linear_mipmap;
varying vec2 field;
void vertex(){field=VERTEX.xz;}
void fragment(){
	vec2 s=field-vec2(.67,1.)*drift;
	vec2 uv=vec2(s.x-.67*s.y,.31*s.y+.214*s.x);
	float bulk=texture(dust,uv*.27).r;
	float grain=texture(dust,uv*.65+vec2(2.1,-.07*drift)).g;
	float wisp=smoothstep(.34,.72,bulk*.65+grain*.35);
	ALBEDO=OUTPUT_IS_SRGB ? vec3(.91,.695,.414) : vec3(.81,.44,.145);
	ALPHA=gust*COLOR.a*.334*wisp;
}"""
	veil.shader=grit
	veil.set_shader_parameter("dust",preload("res://art/surface.png"))
	sheet.material_override=veil
	add_child(sheet)

func build_site(map):
	var b:=B.new()
	var flatbed:=B.new()
	flatbed.block(Vector3(0,-.143,0),Vector3(80,.28,54),.12,Color("b1aa9b"))
	var geo:=Geology.new(881)
	geo.escarpment(b,Vector3(31,-.065,-12.68),Vector3(-32,-.065,-12.84),2.04,CLAY)
	var dice:=RandomNumberGenerator.new()
	dice.seed=771
	# Sediment colours are sampled on shared vertices so neither individual
	# flecks nor a circular outline read as marked pads at Fit.
	var dry:=Vector3(-2.,.003,.4125)
	var prev:=[]
	var row:=[]
	var noise:=FastNoiseLite.new()
	noise.seed=1103
	noise.frequency=.27
	for j in 91:
		prev=row
		row=[]
		for i in 137:
			var p:=Vector3((i-68)*.5+dice.randf_range(-.109,.113),.001,(j-45)*.44+dice.randf_range(-.098,.094))
			var tint:=noise.get_noise_2d(p.x,p.z*1.86)
			var layer:=noise.get_noise_2d(p.x*.51,p.z*.95)
			# Broad banks of pale evaporite rise and fall through the older
			# clay. Drift tails follow the crosswind, without raised collision
			# geometry or a transparent weather layer over the travelling cabs.
			var crust:=Vector2((p.x-dry.x)/16.,(p.z-dry.z)/7.6).length()
			crust+=.56*layer+.22*tint+.11*sin(.63*p.x+.17*p.z)
			var soil:=Color("886b4f").lerp(Color("b59a78"),clampf(.48+tint+.83*layer,0.,1.))
			var grain:=noise.get_noise_2d(p.x*.33,p.z*1.07+.24*p.x)
			var salt:=Color("aaa18a").lerp(Color("d5d1be"),clampf(.52+.72*tint+.4*layer+.72*grain,0.,1.))
			soil=soil.lerp(salt,1.-smoothstep(.57,1.65,crust))
			var lines:=noise.get_noise_2d(p.x*.53+.6*tint,(p.z+p.x*.23)*2.11+layer*2.7)
			var drift:=smoothstep(.16,.62,lines-.26*layer)*(.36+.36*smoothstep(.4,1.6,crust))
			soil=soil.lerp(Color("c38c4c"),drift)
			row.append([p,soil])
			if i and j:
				var corners:=[prev[i-1],prev[i],row[i],row[i-1]]
				flatbed.quad(corners[0][0],corners[1][0],p,corners[3][0],soil)
				var k:=flatbed.colors.size()-6
				for slot in [0,1,2,2,3,0]:
					flatbed.colors[k]=corners[slot][1]
					k+=1
	# One horizontal skin under every road. It receives all of the
	# working shadows. No caster or visible surface exists below it.
	var floor_mesh:=flatbed.finish("Pan sediment")
	floor_mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(floor_mesh)
	# Broken crust seams stop below the paving. Occasional small forks
	# have a chalk lip on the sunward side.
	for i in 500:
		var crack:=dry+Vector3(dice.randf_range(-11.75,13.3),.001,dice.randf_range(-4.98,5.14))
		var axis:=X.rotated(Y,dice.randf_range(-1.,2.1))
		var turn:=crack+axis*dice.randf_range(.08,.41)
		var tip:=turn+axis.rotated(Y,dice.randf_range(-1.17,1.06))*.23
		var lip:=axis.cross(Y)*.033
		b.triangle(crack,turn,turn+lip,Color("aaa38a"))
		b.triangle(turn,tip,turn+lip,Color("aba590"))
		if i%3==0:
			b.triangle(turn,turn+lip,turn+lip*10.-axis*.16,Color("9b988b"))
			b.triangle(crack,turn-lip*2.,turn,Color("f1e9d0"))
	# Two seams of sandstone rise through the southern clay. Their long faces
	# follow the survey markers and leave an open notch between the two arcs.
	for slot in map.SCENERY:
		if slot[0]!="spine":continue
		var base:=Vector3(slot[1].x,-.03,slot[1].y)
		var yaw:float=slot[3]
		# A broken seam, with the low eroded end nearest each crew.
		# Keep the same surveyed length and sight-blocking footprint.
		var axis:=X.rotated(Y,yaw)
		var side:=axis.cross(Y)
		var west:=base.x<0.
		var blocks:=[
			[-1.192,.425,.217,.71],[-.467,.584,.207,.94],
			[.279,.437,.191,.55],[1.047,.566,.225,.41]] if west else [
			[-1.084,.528,.204,.49],[-.409,.412,.223,.62],
			[.243,.51,.192,.87],[1.081,.492,.219,.67]]
		for i in blocks.size():
			var block_rock:Array=blocks[i]
			var rock:=base+axis*float(block_rock[0])+side*(.019*cos(i*2.44))
			geo.stone(b,rock,block_rock[1],block_rock[2],block_rock[3],yaw,CLAY[0],CLAY[1].lerp(CLAY[2],.16*i),CLAY[2])
			for j in 3:
				var ankle:=rock+axis*(.206*j-.166)+side*(.126+.028*cos(i+j*2.89))
				geo.stone(b,ankle,.103+.029*sin(i+j),.086,.121+.046*cos(j),yaw,CLAY[0],CLAY[1],CLAY[2])
	_pan(b,Vector3(-5.487,0,.431),3.53,1.44,.896)
	_pan(b,Vector3(-.694,0,.206),1.187,.803,3.233)
	_sampling_bay(b)
	_salt_lips(b)
	_rut(b,[Vector3(6.204,0,-4.936),Vector3(4.088,0,-3.476),Vector3(3.142,0,-1.692),Vector3(3.107,0,.448)],true)
	_rut(b,[Vector3(-23.,0,-2.951),Vector3(-23.8,0,-3.792),Vector3(-23.9,0,-4.79)])
	_rut(b,[Vector3(-20.66,0,-1.184),Vector3(-18.191,0,1.92),Vector3(-17.97,0,4.27),Vector3(-18.293,0,6.63),Vector3(-19.52,0,8.54)])
	_rut(b,[Vector3(15.,0,4.853),Vector3(18.135,0,1.24),Vector3(18.204,0,-3.751),Vector3(18.912,0,-5.48)])
	_rut(b,[Vector3(18.222,0,-2.001),Vector3(20.263,0,-3.549),Vector3(22.47,0,-3.009)])
	_rut(b,[Vector3(19.82,0,5.833),Vector3(21.53,0,4.059),Vector3(22.08,0,3.45)])
	_yard_stock(b,_loose)
	_skids.back()[0].add_child(vane)
	# At Play the opposed yards often leave the camera separately.
	var east:=B.new()
	var wind_yard:=B.new()
	_station(east)
	_windhead(wind_yard)
	add_child(east.finish("Gauge house"))
	add_child(wind_yard.finish("Bore house"))
	_drifts(b,map)
	add_child(b.finish("Survey bank"))

func sync_local(g,_time:float):
	_clear_stock(g.towers)
	# Slide the drift away during the lull, without leaving a sand-coloured
	# UI stripe on the lane when the shoulder is usable.
	var phase:float=g.rules.phase()
	direction=-1. if g.rules.reversed else 1.
	fill=0. if g.rules.ploughed>0. else smoothstep(7.5,9.,phase)*(1.-smoothstep(16.4,17.,phase))
	level.scale.y=clampf(g.water/20.,.002,1.)

var direction:=1.
var gust_turn:=0.
func advance(time:float):
	var dt:=0. if last<0. else clampf(time-last,0.,.1)
	last=time
	turn+=dt*(1.5+.28*sin(.7*time)+3.45*fill)
	rotor.rotation.z=-turn
	cups.rotation.y=turn*1.41
	vane.rotation.y=turn*1.23
	veil.set_shader_parameter("gust",.084+.916*fill)
	gust_turn+=direction*dt*(1.18+.22*sin(.7*time)+2.7*fill)
	veil.set_shader_parameter("drift",gust_turn)
	flag.rotation.z=lerpf(-.94,-.08,fill)+.042*sin(time*5.2)
	flag.rotation.y=lerp_angle(flag.rotation.y,(PI if direction<0. else 0.)+lerpf(.014,-.64,fill)+.038*sin(time*3.17),minf(1.,dt*5.))
	sand.visible=fill>.02
	sand.position.z=lerpf(-.91,0.,fill)

# Breaks in the salt show why a concrete footing cannot go here. Each
# successive lip is eroded by the same wash, with a thin band of new salt.
func _pan(b:B,o:Vector3,rx:float,rz:float,seed_angle:float):
	var coast:=[]
	var previous:=[]
	var colour:=[Color("557875"),Color("778e81"),Color("a2aa8f"),Color("9b8a6c"),Color("e1ddc6"),Color("f5ecd0"),Color("cdc0a3")]
	for i in 47:
		var a:=TAU*i/46.
		var branch:=1.+.079*sin(a*5.+seed_angle)+.087*cos(a*3.-.54)+.061*cos(a*9.+seed_angle)
		var outward:=(X*rx*cos(a)+Z*rz*sin(a))*branch+Z*(.098*cos(a*2.)+.074*sin(a*4.))
		var height:=.016+.05*absf(sin(a*4.))+.016*cos(a*8.)
		coast=[]
		for j in 7:
			var stretch:float=[.42,.64,.76,.804,.86,.91,1.][j]
			var lip:float=[.0,.0,.0,.003,height,height*.49,.0][j]
			coast.append(o+outward*stretch+Y*(.005+lip))
			if i==0:continue
			var c:Color=colour[j].darkened(.032*(sin(a*7.11+float(j))+.93))
			if j==0:b.triangle(o+Y*.005,previous[j],coast[j],c)
			else:b.quad(previous[j-1],previous[j],coast[j],coast[j-1],c)
		previous=coast
	for i in 11:
		var p:=o+X*(cos(i*4.21)*rx*.35)+Z*(sin(i*3.22)*rz*.32)+Y*.007
		b.triangle(p-X*.23,p+X*(.07+.063*cos(i)),p+Z*.019,Color("a8b8a5"))

func _sampling_bay(b:B):
	var p:=Vector3(-5.72,0,-1.26)
	# One low sloping gangway. The stringers end at the first pair of
	# piles, with a broad sleeper at the foot dug into the salt crust.
	var shore:=p-Z*.923
	b.box(shore+Y*.025,Vector3(.827,.083,.194),B.TIMBER,.031)
	for sign_:float in [-1.,1.]:
		var rail:=X*sign_*.237
		b.beam(shore+rail+Y*.047,p+rail+Y*.106,.092,.102,B.TIMBER)
	for i in 5:
		var board:=shore.lerp(p,(i+.43)*.2)+Y*(.099+.012*i)
		b.box(board,Vector3(.67+.016*cos(i),.056,.174),B.PINE.darkened(.31-.057*i),.016*sin(i))
		for sign_:float in [-1.,1.]:
			var pin:=board+X*sign_*.237+Y*.026
			b.pipe(pin,pin+Y*.013,.018,B.ZINC,6)
	for j in 11:
		var q:=p+Z*(j*.174)
		if j in [0,5,10]:
			for side:float in [-1.,1.]:
				var at:=q+X*.342*side
				b.pipe(at,at+Y*(.37 if j<10 else .73),.058,B.TIMBER,8)
				b.pipe(at+Y*.239,at+Y*.275,.065,B.ZINC,9)
		b.box(q+Y*.182,Vector3(.656+.02*cos(j),.07,.165),B.PINE.darkened(.17+.13*sin(j*4.)),.028*cos(j))
	for side:float in [-1.,1.]:
		b.beam(p+Y*.105+X*.24*side,p+Y*.105+X*.24*side+Z*1.881,.092,.123,B.TIMBER)
	b.beam(p+Z*1.74-X*.37+Y*.693,p+Z*1.74+X*.38+Y*.693,.062,.083,B.TIMBER)
	var probe:=p+Z*1.932+X*.11
	b.beam(probe+Y*.616,probe-Z*.23+Y*.616,.053,.057,B.BRASS)
	b.pipe(probe,probe+Y*.89,.064,B.PATINA,10)
	b.pipe(probe+Y*.811,probe+Y*.918,.102,B.ZINC,10)
	b.block(p+Z*1.685-X*.167+Y*.604,Vector3(.274,.283,.193),.025,B.CAST)
	b.block(p+Z*1.79-X*.167+Y*.621,Vector3(.201,.072,.029),.011,B.LINEN)
	b.beam(p-X*.282+Y*.231,p-X*.282+Z*1.71+Y*.229,.021,.024,B.TAR)

# Traffic on the service drives deposits ochre before polishing two deeper ruts.
func _rut(b:B,via:Array,brine:=false):
	var last_pt:=Vector3.ZERO
	var phase:=.0
	for j in range(1,via.size()):
		var first:Vector3=via[j-1]+Y*.0034
		var end:Vector3=via[j]+Y*.0034
		var side:=first.direction_to(end).cross(Y)
		var count:=ceili(first.distance_to(end)/.27)
		for k in count+1:
			var at:=first.lerp(end,float(k)/count)+side*(.062*sin(phase*.56)+.016*cos(phase*1.34))
			if k:
				b.line(last_pt,at,1.26+.146*cos(phase*.69),Color("c4b99d") if brine else Color("a48c6f"))
				for s:float in [-1.,1.]:
					var tire:=side*s*(.321+.023*cos(phase*.428))+Y*.0014
					b.line(last_pt+tire,at+tire,.102+.025*cos(phase),Color("aca384") if brine else Color("8d755c") if sin(phase*.477)<.65 else Color("a28a6a"))
			last_pt=at
			phase+=1.

func _core_rack(b:B,at:Vector3,n:int):
	Yard.skid(b,at,2.32,1.16)
	for s:float in [-1.,1.]:
		var bearer:=at+X*.832*s+Y*.24
		b.beam(bearer-Z*.56,bearer+Z*.56,.139,.131,B.PINE)
		for side:float in [-1.,1.]:
			b.beam(bearer+Z*side*.52,bearer+Z*side*.52+Y*.492,.064,.052,B.CAST)
	for j in n:
		var axis:=at+Y*(.412+.179*floorf(j/4.))+Z*((j%4-1.5)*.233)
		var end:=axis+X*(1.07+.061*cos(j*5.))
		b.pipe(axis-X*1.044,end,.104,B.ZINC if j%3 else B.RUST,10)
		b.pipe(end,end+X*.007,.081,B.TAR,10)
		for s:float in [-1.,1.]:
			b.pipe(axis+X*.74*s,axis+X*.816*s,.113,B.CAST,10)

func _derrick(b:B,p:Vector3):
	# A skid-mounted sample winch, wash pump and a short mast over the casing.
	Yard.skid(b,p,3.76,1.52)
	var collar:=p+X*.676
	b.pipe(collar+Y*.16,collar+Y*.506,.282,B.ENAMEL,14)
	b.pipe(collar+Y*.5,collar+Y*.562,.314,B.RUST,14)
	b.pipe(collar+Y*.562,collar+Y*.57,.209,B.TAR,14)
	var top:=collar+Y*3.34
	for s:float in [-1.,1.]:
		var head:=top+Z*.131*s
		var foot:=collar+Z*.592*s+Y*.172
		b.beam(head,foot-X*.83,.095,.101,B.CAST)
		b.beam(head,foot+X*.83,.095,.101,B.RUST)
		for j in 6:
			var k:=.832 if j%2 else -.832
			b.beam((foot+X*k).lerp(head,j/6.),(foot-X*k).lerp(head,(j+1)/6.),.057,.053,B.TIMBER)
		b.pipe(top+Z*s*.13,top+Z*s*.177,.232,B.CAST,14)
	b.pipe(top-Z*.155,top+Z*.155,.209,B.BRASS,14)
	var winch:=p-X*.965+Y*.64
	b.pipe(winch-Z*.451,winch+Z*.451,.23,B.CAST,16)
	for s:float in [-1.,1.]:
		b.block(winch+Z*s*.422-Y*.187,Vector3(.522,.581,.095),.047,B.PATINA)
		b.pipe(winch+Z*.312*s,winch+Z*.375*s,.356,B.RUST,16)
	for j in 9:b.pipe(winch+Z*(j*.064-.29),winch+Z*(j*.064-.234),.256,B.TIMBER,16)
	b.pipe(winch-X*.241,top-X*.18+Y*.079,.02,B.TAR,6)
	b.pipe(top+X*.196,collar+X*.196+Y*1.01,.018,B.TAR,6)
	b.pipe(collar+X*.196+Y*1.044,collar+Y*.562,.055,B.ZINC,8)
	Local.plate(b,winch+Z*.483-Y*.101,"11",.346,.176,B.CAST,.1)

func _windbreak(b:B,p:Vector3,l:float,yaw:float):
	var lead:=X.rotated(Y,yaw)
	var norm:=lead.cross(Y)
	var edge:=p+lead*l
	for h:float in [.148,.463]:
		b.beam(p+Y*h,edge+Y*h,.052,.044,B.TIMBER)
	var count:=ceili(l/.2)
	for i in count+1:
		var foot:=p+lead*l*float(i)/count
		var post:=i%6==0 or i==count
		if post:
			b.beam(foot,foot+Y*.706,.085,.088,B.TIMBER)
			b.beam(foot+norm*.36,foot+Y*.476,.057,.053,B.CAST)
		else:
			b.beam(foot+norm*.044,foot+Y*(.593+.089*sin(i*3.655))+norm*.063,.132,.053,B.PINE.darkened(.14+.13*sin(i)))
		b.triangle(foot+norm*.047+Y*.197,foot+norm*(.64+.344*cos(i))+lead*.32+Y*.002,foot+lead*.18,Color("c89e68"))

func _loose(_fixed:B,store:Callable):
	# Movable survey trains, sample racks and wind screens vacate the affected
	# square before a crew moves in. Static plant only sits on reserved land.
	_derrick(store.call(),Vector3(-20.9,0,4.34))
	_core_rack(store.call(),Vector3(-23.52,0,6.38),8)
	_core_rack(store.call(),Vector3(-20.67,0,7.56),4)
	var b:B=store.call()
	b.park(Vector3(-18.09,.003,5.93),1.388,2,B.PATINA)
	_windbreak(store.call(),Vector3(-24.38,0,2.14),4.4,.11)
	_windbreak(store.call(),Vector3(-22.27,0,9.84),5.407,.162)
	_windbreak(store.call(),Vector3(-14.53,0,-8.57),4.63,.205)
	_windbreak(store.call(),Vector3(9.13,0,-9.65),3.27,.071)
	_windbreak(store.call(),Vector3(17.12,0,-9.34),6.514,-.055)
	_windbreak(store.call(),Vector3(.12,0,10.65),2.29,.12)
	# Wash the borings, settle them in the paired tubs, then rack for loading.
	b=store.call()
	var bench:=Vector3(19.05,0,-6.57)
	Yard.skid(b,bench,4.407,1.99)
	for i in 2:
		var basin:=bench+X*(i*1.595-1.32)+Y*.173
		Yard.basin(b,basin,.699,B.RUST if i else B.PATINA,Color("8c9b8c") if i else Color("876d52"))
		b.pipe(basin-Z*.798,basin-Z*.798+Y*1.133,.061,B.CAST,9)
		b.pipe(basin-Z*.814+Y*1.133,basin-Z*.258+Y*1.133,.061,B.CAST,9)
		b.pipe(basin-Z*.258+Y*1.19,basin-Z*.258+Y*1.039,.077,B.BRASS,9)
	b.supply(bench-X*1.329-Z*.798+Y*.459,bench+X*1.694-Z*.798+Y*.459,.065,.174)
	b.pump_motor(bench+X*1.59+Y*.17)
	b.pipe(bench+X*1.694-Z*.798+Y*.459,bench+X*1.69+Y*.575,.075,B.PATINA,9)
	_core_rack(store.call(),Vector3(22.963,0,-6.64),6)
	b=store.call()
	b.park(Vector3(21.73,.003,-3.181),-2.867,0,Color("966645"))
	_windbreak(store.call(),Vector3(15.76,0,-5.063),2.038,-1.37)
	# Wind chart recorder skid on the solid bank. The paired support
	# bars carry a slatted screen and folding anemometer case.
	b=store.call()
	var pier:=Vector3(5.151,0,.411)
	Yard.skid(b,pier,2.305,1.306)
	var screen:=pier+X*.383
	for s:float in [-1.,1.]:
		for q:float in [-1.,1.]:
			var foot:=screen+X*.409*s+Z*.316*q
			b.beam(foot+Y*.133,foot+Y*1.33,.069,.065,B.TIMBER)
		b.beam(screen+X*.409*s+Z*.32+Y*.217,screen-X*.41*s+Z*.32+Y*.758,.038,.05,B.CAST)
	b.block(screen+Y*.972,Vector3(.84,.611,.585),.024,B.PATINA)
	for i in 6:
		b.box(screen+Z*.316+Y*(.758+i*.084),Vector3(.756,.036,.131),B.ZINC)
	b.roof(screen+Y*1.405-Z*.423,Z*.908-Y*.115,1.187,[B.PINE,B.ZINC,B.RUST])
	var pole:=pier-X*.716
	b.pipe(pole+Y*.17,pole+Y*2.123,.042,B.CAST,8)
	for v in [X,Z,-Z]:
		b.beam(pole+Y*.931,pole+v*.38+Y*.17,.042,.047,B.PINE)
	var cap:=B.new()
	for i in 3:
		var dir:=X.rotated(Y,TAU*i/3.+.373)
		var bearing:=Vector3.ZERO
		cap.pipe(bearing,bearing+dir*.358,.025,B.CAST,6)
		cap.pipe(bearing+dir*.358,bearing+dir*.358+dir.cross(Y)*.139,.079,B.RUST,8,.122)

	vane=cap.finish("Recorder head")
	vane.position=pole+Y*2.113

# Low stepped edges of the older salt pans trace the receding waterline.
# Build from drifting partial arcs, with old clay showing between crust lips.
func _salt_lips(b:B):
	var rng:=RandomNumberGenerator.new()
	rng.seed=775
	for i in 29:
		var centre:=Vector3(-4.074,.0032,.397)
		var r:=rng.randf_range(1.,1.89)
		var a:=rng.randf_range(-PI,PI)
		var before:=Vector3.ZERO
		var tip:=Vector3.ZERO
		var count:=rng.randi_range(6,28)
		for j in count+1:
			var t:=a+.032*j
			var rim:=X*6.121*cos(t)+Z*2.604*sin(t)
			var w:=1.+.034*cos(t*4.7)+.046*sin(t*11.)+rng.randf_range(-.013,.011)
			var at:=centre+rim*r*w
			var lip:=at+rim.normalized()*sin(PI*j/count)*rng.randf_range(.053,.149)
			if j:
				b.quad(before,tip,lip,at,Color("b7a989") if i%3==0 else Color("dfd9b9"))
				b.line(before+Y*.001,at+Y*.001,.024,Color("aca287"))
			before=at
			tip=lip
	# Faults reaching the surface at the older strand line, scattered in
	# broken runs. All sit below the paving and below any new foundation.
	for k in 52:
		var root:=Vector3(rng.randf_range(-17.,14.),.0022,rng.randf_range(-10.,10.))
		for j in rng.randi_range(4,12):
			var scatter:=root+Vector3(rng.randf_range(-.735,.74),0.,rng.randf_range(-.29,.284))
			var chip:=X.rotated(Y,rng.randf_range(-1.1,.71))*rng.randf_range(.024,.083)
			var edge:=chip.cross(Y)*rng.randf_range(.35,1.03)
			var hue:=Color("ac9978").lightened(rng.randf_range(.01,.198))
			b.quad(scatter-chip,scatter-edge*.63,scatter+chip*.79-edge*.28,scatter+edge,hue)
