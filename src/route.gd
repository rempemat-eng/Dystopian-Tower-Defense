extends RefCounted
## Water-main survey. Stop labels, altitude, pipes and the painted landmarks
## share one coordinate system. Only the interface scales with preferences.
const Illustration=preload("res://src/illustration.gd")
const Map=preload("res://src/map.gd")
const STOPS:=["DEADWATER PASS","LIMEKILN CUT","SALT EXCHANGE","LOW TIDE WORKS"]
const JOINTS:=[Vector2(168,359),Vector2(476,245),Vector2(792,359),Vector2(1101,245)]
const RADIO:=[
	"Empty on the way in. Ticketed on the way back. You’ll see the same cab twice.",
	"Both benches are on shift. Watch the chalk at the scales.",
	"Assay’s signed. They need the freight stamp on the other side of the line.",
	"The tide stays below the bridge. Which bank do we hold?"
]
const MODES:=["RELIEF","STANDARD","DROUGHT"]
const FITS:=["STOCK","WIDE SPILL","SAFETY CABLE","BACKFLUSH","QUICK WINCH","RESERVE TANK","CREW VAN"]
const PRICE:=preload("res://src/profile.gd").FITTING_STARS
const CHALLENGES:={
	"deadwater":"24 hand pickups",
	"limekiln":"Fan direction locked",
	"salt":"Pad 02 closed",
	"coast":"No sump pump"
}
const ORDERS:={
	"deadwater":"24 by hand. No reels or crew.",
	"limekiln":"Fan locked on the return.",
	"salt":"East rail pad 02 closed.",
	"coast":"Defend all three wet banks."
}
const RULES:=["53% HP   /   20 water   /   3 s hooks","20 water   /   2 s hooks","15 water  /  Escorts  /  Armoured boss"]
const SHADE:=0x372e2b
const IRON:=0x141d21
const RUST:=0x8d4130
const CREAM:=0xd8c2a0
const TEAL:=0x75cec2

var h
var age:float
var dy:float

func draw(hud):
	# The visiting crew signs in against the paused road.
	if hud.app.modal=="relief":
		hud._space()
		preload("res://src/shift_sheet.gd").draw(hud)
		hud._space()
		return
	h=hud
	age=Time.get_ticks_msec()*.001
	dy=roundf((1.15-h.ui_zoom())*144)
	h._space()
	h.draw_rect(h.Frame.bounds(),h.INK)
	_basin()
	_scratches()
	_pass()
	_cut()
	_exchange()
	_lighthouse()
	_foreground()
	_water_main()
	h._space()
	if h.app.modal=="staff":
		preload("res://src/shift_sheet.gd").draw(h)
	elif h.app.modal=="shop":
		h.draw_rect(h.Frame.bounds(),Color("0b1114d4"))
		h._space(h.CENTER,h.ui_zoom())
		_shop()
	else:
		_route()
	h._space()
	h=null

# Painted survey sheets keep hard edges, worksite colours and one stamped seal.
func _at(x:=0.,y:=0.,scale:=1.,height:=1.):
	h.draw_set_transform(Vector2(x,y+dy),0,Vector2(scale,scale*height))

func _tint(rgb:int)->Color:
	return Color.hex((rgb<<8)|255)

func _points(xy:Array)->PackedVector2Array:
	var path:=PackedVector2Array()
	for i in range(0,xy.size(),2): path.append(Vector2(xy[i],xy[i+1]))
	return path

func _p(rgb:int,xy:Array):
	Illustration.silhouette(h,_points(xy),_tint(rgb))

func _l(rgb:int,width:float,xy:Array):
	h.draw_polyline(_points(xy),_tint(rgb),width,true)

func _rect(rgb:int,x,y,w,height):
	h.box(x,y,w,height,_tint(rgb))

func _dot(rgb:int,x,y,r):
	Illustration.disc(h,Vector2(x,y),r,_tint(rgb))

# Each column is a stop's light, from overhead to horizon and ground.
# Between stops the ridgelines carry the next colour across the seam.
const LIGHTS:=[
	[0x5a3e3a,0x945c46,0xd2ae79,0x9b6145,0x603e33],
	[0x141e2a,0x2f4b63,0x839dac,0x48506a,0x273040],
	[0x55495b,0xe7b5b8,0xe1d2b5,0xbe8b88,0x8b575b],
	[0x101d22,0x304e57,0x8caeac,0x385a60,0x142329]]
const LEVELS:=[-42,74,148,270,552]
const EDGE_X:=[0,225,394,542,723,871,1040,1280]

func _glow(x,y,rx,ry,paint:Color):
	Illustration.light(h,Vector2(x,y),rx,ry,paint)

func _sky():
	for i in EDGE_X.size()-1:
		var left:int=EDGE_X[i]
		var right:int=EDGE_X[i+1]
		var near:Array=LIGHTS[i/2]
		var far:Array=LIGHTS[(i+1)/2]
		for level in LEVELS.size()-1:
			var high:int=LEVELS[level]
			var low:int=LEVELS[level+1]
			var slices:=5 if i%2 else 1
			var top:=_tint(near[level])
			var toe:=_tint(near[level+1])
			var horizon:=_tint(far[level])
			var ground:=_tint(far[level+1])
			for n in slices:
				var a:=float(n)/slices
				var b:=float(n+1)/slices
				var l:=lerpf(left,right,a)
				var r:=lerpf(left,right,b)
				a=smoothstep(0.,1.,a)
				b=smoothstep(0.,1.,b)
				h.draw_polygon(_points([l,high,r,high,r,low,l,low]),[
					top.lerp(horizon,a),top.lerp(horizon,b),toe.lerp(ground,b),toe.lerp(ground,a)])

func _basin():
	_at()
	_sky()
	# Amber thermal layer over the pass.
	_glow(101,116,241,128,Color("cf9657af"))
	_p(0xc17e58,[0,94,68,104,114,97,162,109,188,92,223,89,259,114,327,121,310,168,0,195])
	_p(0x8f5546,[0,109,55,113,84,132,173,125,193,145,247,130,278,111,309,106,366,159,342,202,0,234])
	_p(0xab6346,[0,188,78,159,218,141,312,177,342,272,392,355,264,499,0,510])
	_p(0xcc945f,[0,217,145,177,227,179,287,209,341,332,264,369,0,331])
	_p(0xac6e4b,[0,317,218,305,302,255,311,313,371,355,296,454,121,508,0,491])
	_p(0x884b3c,[0,314,95,305,185,330,277,345,335,424,267,448,151,462,0,458])
	for i in 20:
		var x:=fmod(67.*i+age*(i%3+1),405.)-113
		var y:=74+i*47%73
		var w:=38+i*37%89
		h.draw_colored_polygon(_points([x,y,x+w*.72,y-i%5,x+w,y+1,x+w*.26,y+2]),Color("e0d08e95"))
	for mesa in [[-19,231,1.45,1.1],[87,187,.86,1.2],[193,163,.58,1.26],[255,199,.75,.99]]:
		_butte(mesa[0],mesa[1],mesa[2],mesa[3])
	_at()
	# A tongue of scree cuts diagonally across the hot plateau.
	_p(0x4d5771,[241,170,310,101,333,109,352,83,379,78,402,102,435,114,473,98,554,85,589,100,632,92,707,148,635,226,354,215])
	_p(0x2b344c,[270,154,315,116,332,111,358,95,365,83,390,99,402,136,444,146,329,208])
	_p(0x67718d,[296,143,309,118,358,92,360,103,333,124,325,144])
	_p(0x8d8da1,[282,150,319,112,358,95,344,105,319,120,305,143])
	_p(0x29334b,[573,174,541,115,576,120,601,99,630,114,646,112,703,156,670,213])
	_p(0x737996,[576,130,596,106,612,107,645,149,627,145,599,116])
	_p(0x454762,[282,176,390,119,478,150,547,134,613,144,707,224,697,366,631,494,370,513,303,399,276,349,291,281])
	_p(0x282c3c,[270,181,290,163,310,169,328,225,306,309,337,333,366,371,347,410,274,422,307,384,285,352,278,295,293,277])
	_p(0x6c7386,[307,311,395,267,644,298,681,394,595,443,393,406])
	_p(0x3f4256,[288,331,420,318,604,341,667,398,574,416,345,398])
	_p(0x252c3b,[203,505,277,420,344,385,419,402,616,370,672,469,596,548,242,550])
	for i in 25:
		var x:=323+i*43%281
		var y:=i*97%87
		h.box(x,y,1+int(i%5==0),1,Color("b5d0df",.48+.28*sin(i+age*.82)))
	_glow(484,137,200,67,Color("6e7bca4c"))
	# Dawn flattens the horizon over the salt beds.
	_glow(778,129,182,175,Color("d7b07ecf"))
	_glow(778,129,131,131,Color("e3d6a8d5"))
	_dot(0xf6e5c6,778,134,70)
	_p(0xb3868e,[607,138,663,127,709,143,767,154,808,146,847,131,865,125,880,122,906,103,964,123,993,186,728,194])
	_p(0x8d687d,[630,133,680,152,759,163,824,151,890,145,917,132,978,137,987,192,742,228,654,200])
	_p(0xddc5ba,[610,168,879,151,983,172,1065,342,1019,553,571,552,627,435,605,371,656,272,603,222])
	for i in 15:
		var x:=628+fmod(i*93.+age*1.7,243.)
		var y:=90+i*53%68
		var w:int=22+i*17%93
		h.draw_colored_polygon(_points([x,y,x+w*.59,y-3,x+w,y+1,x+w*.2,y+2]),Color("e8e5c0ac"))
	_glow(777,154,148,53,Color("e7e2b7ee"))
	_coast()

func _coast():
	# Squall moving inland. Light reaches the water through a single slit.
	_at()
	_p(0x405260,[774,-45,1280,-45,1280,85,1209,87,1057,108,987,92,932,62,871,57,854,42,896,45,853,16,802,5])
	_p(0x243742,[815,-45,1280,-45,1280,48,1221,74,1103,72,1075,91,1021,65,974,77,918,46,962,53,904,25,894,8,839,5])
	_p(0x6b7e84,[882,68,942,72,980,91,1012,82,1082,98,1174,77,1280,86,1280,97,1217,89,1119,113,1030,98,973,104])
	_p(0x49636b,[871,121,926,97,997,124,1053,126,1071,137,1134,141,1160,131,1214,124,1280,100,1280,175,997,177])
	_p(0x253c4a,[916,163,971,121,1023,143,1043,141,1079,151,1145,159,1238,125,1280,136,1280,189,940,188])
	_p(0x487078,[927,162,1280,162,1280,478,997,467,918,342,975,249])
	_p(0x274b5a,[945,208,1107,239,1250,207,1280,207,1280,519,1040,546,936,442,938,302])
	_p(0x152e3b,[955,376,1011,344,1058,349,1103,330,1173,331,1226,310,1280,317,1280,551,906,551])
	_glow(1080,119,127,46,Color("a9b4c08f"))
	# Distant mooring towers, pipe bridge and a windbreak.
	for derrick in [[966,169,.64],[1216,164,.78],[1251,182,1.06]]:
		_at(derrick[0],derrick[1],derrick[2])
		_l(0x192d3c,5,[-7,3,-1,-77,11,1])
		_l(0x223440,2,[-5,-9,5,-39,-2,-42,1,-68])
		_rect(0x1f3040,-13,-35,28,6)
		_rect(0x1f3040,-7,-82,12,8)
		_glow(0,-85,13,13,Color("b75549b8"))
		_dot(0xd09678,0,-85,2)
	_at()
	for i in 42:
		var x:=946+i*37%325
		var y:=167+i*37%231
		var w:=11+i%5*6
		h.draw_colored_polygon(_points([x,y,x+w*.47,y-4,x+w*.75,y-4,x+w,y+1,x+w*.3,y-1]),Color("bbddd3",.35+.21*sin(i+age*1.26)))
func _scratches():
	# Light catches broken shale and the wind-scoured salt levees.
	for item in [[342,336,245,87,0xa7b7bd],[672,187,253,108,0xebecd5],[823,421,155,45,0xe4d3c0],[45,185,195,99,0xdabb70]]:
		for i in 24:
			var x:int=item[0]+i*199%item[2]
			var y:int=item[1]+i*113%item[3]
			var span:=6+i*11%39
			var paint:=_tint(item[4])
			h.draw_colored_polygon(_points([x,y,x+span*.75,y-1-i%3,x+span,y,x+span*.56,y+1]),Color(paint,.12+i%4*.044))
	# Long raking light over the pans without tinting the other sites.
	h.draw_colored_polygon(_points([730,137,769,150,687,349,593,385]),Color("ecefd419"))
	h.draw_colored_polygon(_points([873,169,890,157,926,266,895,239]),Color("ecefd24f"))
	for i in 3:
		var x:=754+i*26
		var y:=96+(i-1)*(i-1)*11
		var rise:=sin(age*1.2+i*1.2)*4-3.
		_l(0x846365,2,[x-8,y+rise,x-3,y-3,x,y,x+4,y-4,x+10,y+rise-1])

func _butte(x,y,s,high):
	_at(x,y,s,high)
	_p(0x6c4241,[-112,12,-69,-18,-47,-42,-42,-70,-29,-72,-23,-94,-16,-99,21,-98,27,-87,29,-72,43,-68,45,-45,56,-39,66,-15,105,4,55,16,6,13,-29,21])
	_p(0x9f5d4a,[-32,-74,-21,-94,-17,-85,11,-91,16,-70,-4,-57,-27,-52])
	_p(0xc3885e,[-23,-94,-16,-99,21,-98,27,-87,29,-72,43,-68,45,-45,56,-39,66,-15,105,4,79,4,43,-7,32,-34,13,-38,18,-72,7,-72,8,-93])
	_p(0x52383c,[-92,4,-56,-19,-48,-38,-26,-36,-35,-15,-11,-24,4,-47,15,-43,-6,-9,-25,4])
	_p(0x894f42,[-57,-37,-44,-56,-42,-70,-32,-66,-29,-49,-5,-53,14,-55,36,-57,44,-63,45,-51,26,-45,-14,-42,-39,-43])
	_l(0xd5aa6e,3,[15,-96,21,-95,25,-86])
	_p(0xca996c,[-38,-70,-21,-70,-13,-64,-27,-66])

func _foreground():
	_at()
	# Hard sun on the baked and broken shoulder.
	_p(0xb0754b,[0,326,142,377,201,388,256,376,324,445,203,483,0,449])
	_p(0x5c3a3b,[0,405,151,460,234,457,335,418,396,482,343,540,0,542])
	_p(0x7e493a,[0,439,131,472,213,472,291,444,314,456,227,496,113,517,0,487])
	_p(SHADE,[0,465,56,458,155,492,237,484,316,454,321,527,0,549])
	for i in 15:
		var x:=i*77%305
		var y:=273+i*91%196
		h.draw_colored_polygon(_points([x,y,x+11,y-4,x+36,y-3,x+29,y+1]),Color("dcc1824f"))
	for c in [[20,469,1.18],[312,453,.75],[338,459,.43],[69,254,.4]]:
		_at(c[0],c[1],c[2])
		_l(SHADE,10,[0,0,-3,-60])
		_l(SHADE,7,[-1,-21,12,-34,12,-48])
		_l(SHADE,8,[-2,-30,-14,-36,-17,-51])
		_l(RUST,2,[4,-1,1,-62])
		_l(0xc89661,2,[13,-35,14,-46])
	# A rail link from the quarry feeds the switch stands at the salt yard.
	_at()
	_p(0x2e3243,[318,478,395,419,467,418,590,382,711,445,759,521,308,526])
	_p(0x53546c,[360,467,397,437,484,436,574,407,644,412,695,457,602,480])
	_p(0x696271,[542,478,579,415,667,362,836,418,923,416,982,391,988,550,542,550])
	_p(0x927181,[608,456,642,422,771,394,917,413,971,389,924,470,696,488])
	_p(0xc5999c,[629,387,679,355,830,372,918,343,969,412,855,453,633,431])
	_p(0x3d4252,[915,532,888,448,959,369,992,313,1105,302,1280,360,1280,548])
	_p(0x142634,[868,536,941,445,1015,414,1112,348,1210,405,1280,360,1280,555])
	# The rail bed vanishes under an apron of broken rock.
	_p(0x0d222f,[969,361,1032,331,1175,354,1280,326,1280,517,975,476])
	_p(0x2b4858,[959,363,1002,333,1088,327,1082,353,1027,345])
	_p(0x5b7580,[957,364,1000,331,1054,326,1034,334,1006,335])
	_rect(0x03121d,994,357,48,41)
	_dot(0x03121d,1018,358,24)
	_rail(Vector2(211,513),Vector2(1016,374))
	_rail(Vector2(790,413),Vector2(1103,551))
	_p(0x142631,[1016,379,1016,363,1036,345,1084,332,1127,362,1242,371,1275,424,1202,519,1012,513,961,450])
	_p(0x2f4650,[1016,366,1036,345,1084,332,1061,355,1103,364,1034,382])
	_rect(0x8b5f51,1036,349,7,49)
	_rect(0xc2a482,1037,350,4,27)
	_rect(0x111c25,1040,343,10,6)
	_rect(0xd1a563,1041,343,7,4)
	_glow(1044,345,17,17,Color("dbbc7daf"))
	# Trestle lamps pick out the rail stairs beneath the quarry.
	_l(0x191c2f,4,[308,406,407,370,528,391,604,377])
	for post in [[321,402,39],[512,388,38],[604,377,30]]:
		var px:int=post[0]
		var py:int=post[1]
		_l(0x1d212f,5,[px,py+post[2],px,py-23,px+7,py-31,px+18,py-31])
		_rect(0x121a2b,px+10,py-34,15,5)
		_rect(0xd4e4d6,px+13,py-29,10,4)
		_glow(px+19,py-26,23,23,Color("82c7d9a9"))
		_glow(px+18,py+21,41,15,Color("91bad756"))
		h.draw_colored_polygon(_points([px+13,py-26,px+23,py-26,px+42,py+24,px-2,py+22]),Color("c0e8e40e"))
	for cable in [0,5]:
		_l(0x1c2131,1,[321,379+cable,398,402+cable,458,401+cable,512,366+cable,535,381+cable,566,384+cable,604,356+cable])
	# Chalk wagon and its tail lamp.
	_at(447,455,1.)
	_p(0x565769,[-59,3,-38,-18,-19,-23,-6,-34,9,-27,19,-19,36,-15,50,-8])
	_p(0x9c9ea8,[-42,-14,-19,-23,-6,-34,11,-25,-1,-18,-16,-16,-16,-21])
	for x in [-35,33]:
		_dot(0x141b29,x,17-x*.16,10)
		_dot(0x585f6e,x,17-x*.16,5)
	_p(0x1c1f2a,[-64,-6,54,-26,47,2,24,13,-41,22,-60,15])
	_p(0x673c44,[-62,-3,51,-22,45,-1,27,9,-44,20,-55,13])
	_l(0xd19a6f,3,[-62,-6,53,-25])
	for i in 5:
		_l(0x2f2835,4,[-42+i*19,-6-i*3,-39+i*19,15-i*3])
	_rect(0xd6b06e,-57,1,7,4)
	_glow(-56,2,30,18,Color("bf5d44c2"))
	_at(967,379,.73)
	_l(0x342835,9,[0,10,0,-76])
	_l(0xa3745f,3,[4,10,4,-76])
	_rect(0x222632,-16,6,35,10)
	_p(0x252533,[-51,-74,11,-78,9,-57,-48,-53])
	_p(0xc16255,[-49,-72,9,-76,7,-59,-46,-55])
	_l(0xe8e2ca,8,[-31,-72,-34,-56])
	_dot(0x2c2a34,1,-68,6)
	_dot(CREAM,1,-68,3)
	_at()
	# A broken chain along the sea wall, spray and drifting rain.
	for i in 3:
		var x:=1037+i*107
		var y:=393-i*21
		_rect(0x0d1e26,x,y,20,58)
		_rect(0x496d74,x+12,y,6,57)
		_rect(0x7f544b,x-3,y,26,11)
		_rect(0xb28b6a,x-3,y,27,4)
		if i<2: _l(0x0c1821,6,[x+9,y+14,x+35,y+33,x+63,y+36,x+89,y+25,x+112,y-1])
	_p(0x172c39,[972,502,1057,425,1146,416,1280,362,1280,537,927,515])
	_p(0x3f5c66,[964,487,1058,422,1148,411,1095,425,1062,429,1041,453])
	_p(0x2e4551,[1077,500,1092,436,1143,419,1176,420,1189,470,1130,435,1113,462])
	_p(0x334e59,[1159,410,1280,361,1280,383,1243,383,1195,412,1162,431])
	_p(0x6d8d94,[1255,375,1280,360,1280,367,1258,377,1211,392])
	_l(0x859e9f,2,[1107,424,1129,420,1144,420])
	for i in 22:
		var x:=985+i*239%293
		var y:=460+i*71%65
		h.box(x,y,5+i%5*6,1+i%2,Color("9dc6ca4c"))
	for i in 127:
		var f:=fmod(age*.52+i*.237,1.)
		var x:=973+i*257%367-f*85
		var y:=-48+f*559
		if x<966-y*.05: continue
		h.draw_line(Vector2(x,y),Vector2(x-4,y+15+i%3*4),Color("c4ece1",.19+i%4*.063),1,true)

func _rail(a:Vector2,b:Vector2):
	var step:=a.direction_to(b).orthogonal()
	h.draw_line(a,b,Color("272533"),18,true)
	for i in roundi(a.distance_to(b)/17):
		var p:=a.move_toward(b,i*17)
		h.draw_line(p-step*13,p+step*13,Color("483e4e"),7,true)
	for side in [-7,7]:
		h.draw_line(a+step*side,b+step*side,Color("a99494"),3,true)
		h.draw_line(a+step*(side-2),b+step*(side-2),Color("e6dec5"),1,true)

func _pass():
	_at(168,340)
	_p(0xd3ab70,[-163,-27,-119,-57,-62,-54,-10,-73,49,-72,111,-46,135,-5,112,13,1,43,-116,25])
	_p(0x5f453f,[-159,-27,-125,-49,-75,-52,-48,-45,-4,-65,49,-65,115,-38,126,-7,75,9,54,4,14,-4,-45,11,-113,4])
	_p(0x38676a,[-156,-23,-109,-44,-53,-39,5,-59,42,-57,110,-30,117,-7,80,1,31,-11,-42,8,-98,3])
	_p(0x60a89f,[-138,-24,-102,-39,-63,-34,-41,-16,-87,-1,-123,-8])
	_p(TEAL,[15,-48,36,-54,101,-29,114,-9,78,-5,79,-23])
	_l(0xe2d49e,2,[70,-20,94,-18,99,-16])
	_l(0xd4c9a0,2,[-142,-19,-114,-24,-89,-23])
	_p(SHADE,[-117,1,-84,-14,-51,-8,-43,-14,17,-28,60,-9,72,6,13,15,-40,13])
	_p(0x814e40,[-57,1,-26,-14,56,-19,86,3,54,12,-35,11])
	# Riveted water tower on crossed steel legs.
	for x in [-27,18,41]:
		_l(IRON,7,[x,4,x-2,-56])
		_l(0xcd8c60,2,[x+4,6,x+2,-58])
	_l(IRON,4,[-28,-49,15,0,40,-50])
	_l(IRON,4,[-28,0,17,-49,40,-3])
	_p(IRON,[-37,-57,3,-72,52,-59,53,-47,19,-39,-37,-46])
	_p(0xd3a169,[-33,-96,-13,-107,33,-105,48,-96,49,-52,25,-45,-15,-48,-33,-55])
	_p(0x7f3d35,[-33,-96,-11,-85,28,-86,26,-45,-10,-45,-33,-55])
	_p(0x582f39,[-33,-96,-24,-91,-17,-89,-17,-48,-33,-55])
	_p(0xb75d44,[14,-87,34,-89,34,-48,14,-45])
	_l(IRON,4,[-34,-94,-16,-86,27,-86,51,-95])
	_l(CREAM,9,[-32,-79,-17,-74,30,-73,48,-80])
	_l(IRON,3,[-36,-58,-10,-52,26,-50,50,-57])
	_p(0xcb875c,[-33,-96,-11,-106,28,-106,48,-96,23,-89,-14,-90])
	_p(0x492f34,[-31,-96,-7,-103,22,-104,11,-96,-15,-92])
	_l(IRON,3,[-18,-44,-18,-102,-5,-102,-5,-43])
	for y in 7: _rect(IRON,-18,-97+y*8,13,2)
	_p(TEAL,[11,-86,18,-73,16,-67,11,-64,6,-66,4,-72])
	_dot(CREAM,13,-69,2)
	_l(IRON,3,[24,-104,24,-132])
	_p(0xbf5c42,[24,-132,54,-139+sin(age*2)*4,45,-131,53,-124,24,-120])
	# Pump shed, trestle and spinning windmill.
	_rect(0x7a4138,14,-20,53,26)
	_rect(0xbc784e,52,-23,15,28)
	_p(0xd7b36f,[9,-21,25,-30,61,-29,73,-21,51,-15])
	_p(IRON,[9,-21,27,-29,57,-29,44,-18])
	_rect(IRON,20,-14,21,20)
	for x in [45,51]: _rect(CREAM,x,-10,4,6)
	_l(IRON,5,[-97,-5,-74,-102,-59,-4])
	_l(IRON,3,[-96,-11,-65,-38,-84,-48,-72,-75,-76,-83])
	_l(0x875d44,3,[-61,-15,-86,-40,-71,-53])
	_rotor(Vector2(-74,-107),12,41,-age*.28)

func _rotor(p:Vector2,count:int,r:float,a:float):
	for i in count:
		var u:=Vector2.from_angle(a+TAU*i/count)
		var v:=u.orthogonal()
		h.draw_line(p,p+u*r*.51,_tint(IRON),2,true)
		h.draw_colored_polygon([p+u*r*.42,p+u*r+v*3,p+u*(r-2)-v*9,p+u*r*.5-v*4],_tint(0x3f2c34 if i%3 else CREAM))
	_dot(IRON,p.x,p.y,6)
	_dot(0xc67950,p.x,p.y,3)

func _cut():
	# Cold chalk terraces and wet slate catch a little orange furnace light.
	_at(476,227)
	_p(0x868fa6,[-185,-22,-152,-60,-65,-87,57,-80,106,-59,164,-22,153,20,62,46,-74,53,-136,37])
	_p(0x474d67,[-171,-19,-154,-52,-69,-75,30,-69,101,-54,151,-22,130,18,56,43,-99,37])
	_p(0x6a7791,[-161,-17,-146,-39,-48,-58,43,-54,95,-42,124,-16,118,19,-98,30])
	_p(0x2a2e41,[-134,-10,-121,-28,-59,-40,44,-36,110,-24,101,8,12,38,-110,14])
	_p(0x413f52,[-108,0,-88,-24,39,-26,94,-15,74,26,-43,37])
	for i in 14:
		var x:=-141+i*21
		var y:=-42-absi(7-abs(i-7))*4
		_rect(0xb6afbc,x,y,8+i%4*2,2)
		_rect(0x262b40,x,y+2,3,8+i%3*3)
	for pile in [[-109,5,32],[-83,6,21],[67,2,43],[94,7,32],[121,9,21]]:
		var x:int=pile[0]
		var y:int=pile[1]
		var w:int=pile[2]
		_p(0x9ea0ab,[x-w,y,x-3,y-w,x+8,y-w+4,x+w,y])
		_p(0x55566b,[x-w,y,x-3,y-w,x+3,y-w/2,x+w/3,y])
		_l(0xcac5c6,2,[x-3,y-w,x+8,y-w+4,x+w*.65,y-9])
	# Stack vents, coal conveyor and angled loading cranes.
	_l(0x1a2130,4,[64,5,64,-74,97,-41,77,-43])
	_l(0x20283a,1,[77,-43,77,-16,82,-16,82,-39])
	_rect(0x262435,72,-28,15,12)
	for i in 3:
		_l(0x1a2130,3,[58,-58+i*16,70,-42+i*16,58,-42+i*16])
	_glow(64,-76,16,16,Color("69e0dcaa"))
	_dot(0x9fe7dd,64,-76,2)
	_kiln(-25,-9,.96)
	_kiln(23,3,.74)
	_at(476,227)
	_l(0x1f2437,7,[-137,-7,-38,-59])
	_l(0x9ca3ad,3,[-137,-10,-38,-62])
	for i in 4:
		_l(0x121a24,4,[-121+i*24,-14-i*13,-120+i*24,8])
		_l(0x3f3a4d,2,[-122+i*24,-12-i*13,-98+i*24,6])
		for side in [-1,1]:
			_dot(0xd7b16f,-127+i*24+side*3,-13-i*13,2)
	for i in 6:
		var t:=fmod(age*.19+i/6.,1.)
		var x:=-138+t*94
		var y:=-12-t*50
		_p(0xa5adbb,[x,y,x+2,y-7,x+8,y-9,x+10,y-5,x+9,y-3])
		_p(0x50566a,[x,y,x+2,y-7,x+5,y-3,x+6,y])
	_rect(0x181c29,-144,-9,22,17)
	_rect(0x664651,-145,-9,25,4)
	_rect(0xc47d53,-142,-8,16,2)
	_glow(-138,-6,32,27,Color("c6715f80"))
	_glow(6,1,113,30,Color("be594269"))
	# The fan sits just outside the heat.
	_l(0x1f2334,5,[105,-6,105,-39])
	_rect(0x1d2432,91,-10,30,9)
	_dot(0x12202e,105,-42,21)
	h.draw_arc(Vector2(105,-42),21,0,TAU,72,Color("b1bdcd"),2,true)
	_rotor(Vector2(105,-42),6,17,age*.66)
	_glow(104,-42,29,29,Color("74d7b245"))

func _kiln(x,y,s):
	_at(476+x,227+y,s)
	# Smoke is hot only where it leaves the mouth.
	for i in 9:
		var t:=fmod(i/9.+age*.15+x*.013+1.,1.)
		var p:=Vector2(-13+t*(68+9*sin(PI*t+age*.5)),-119-69*t)
		Illustration.disc(h,p,6+20*t,Color("979bb1",.27*(1.-t)))
		Illustration.disc(h,p+Vector2(0,5),4+16*t,Color("ca8770",.39*pow(1.-t,4)))
	_p(0x1c2233,[-23,-56,-19,-121,-5,-121,1,-56])
	_p(0x686474,[-17,-56,-16,-118,-7,-118,-5,-56])
	for top in [-116,-99,-82]:
		_rect(0x6c383d,-21,top,18,8)
		_rect(0xb76d55,-16,top,10,7)
	_rect(0x0f1826,-23,-125,22,6)
	_rect(0xb59693,-21,-124,20,2)
	_glow(-11,-124,25,16,Color("c3694d66"))
	_p(0x555761,[-30,-63,-14,-76,12,-76,31,-59,27,1,-28,1])
	_p(0x292c3c,[-29,-59,-12,-52,-9,-4,-29,-1])
	_p(0x353546,[11,-54,31,-59,24,-4,10,-1])
	_p(0x191a28,[-28,-63,-12,-73,15,-72,30,-63,19,-54,-15,-54])
	_p(0xc06145,[-22,-63,-11,-69,11,-69,23,-62,14,-56,-11,-56])
	_p(0xdfce79,[-16,-64,-9,-68,10,-66,18,-62,8,-59,-9,-59])
	_p(0xe7e4ae,[-11,-64,0,-67,11,-63,7,-61,-8,-61])
	for top in [-51,-40,-12]:
		_rect(0x181e2c,-31,top,62,7)
		_rect(0x785966,-20,top,34,2)
	_l(0x202333,4,[27,-78,27,-20])
	for i in 7: _rect(0x837f8c,23,-70+i*6,8,2)
	_rect(0x101724,-15,-32,30,20)
	for i in 3:
		_rect(0xb0503e,-11,-30+i*6,22,4)
		_rect(0xd6b160,-10,-30+i*6,13,3)
	_glow(0,-64,63,57,Color("c16447",.69+.05*sin(age*3.+x)))
	_glow(0,-63,36,17,Color("e3d79ac5"))
	_glow(0,-21,60,39,Color("bc5233a1"))
	_glow(0,-17,27,16,Color("c6793cad"))
	for i in 11:
		var t:=fmod(age*.65+i*.23+1.,1.)
		h.box(15*sin(i*2.1)+t*15,-65-t*54,2,3,Color("ddc47f",1.-t))

func _exchange():
	_at()
	# A low sun reflects in shallow beds behind the exchange.
	_p(0xe1d0c4,[628,184,770,162,912,161,956,200,949,254,928,338,910,391,700,420,637,334])
	for row in 3:
		for i in 3:
			var x:=631+i*89+row*10
			var y:=188-i*9+row*24
			var shade:int=[0xb97883,0xcb969f,0xbf8395,0xaa6d7b][(row+i*2)%4]
			_p(shade,[x,y,x+85,y-9,x+94,y+8,x+7,y+17])
			_l(0xe9e7c8,3,[x,y,x+85,y-9,x+94,y+8])
			_l(0xd8b3a0,2,[x+11,y+10,x+56,y+4])
	_glow(767,183,113,65,Color("e8e5b0bd"))
	for i in 17:
		var x:=736+(i*41%63)
		var y:=165+(i*77%61)
		h.box(x,y,6+i%5*5,1+i%3,Color("eceedd",.53+.35*sin(i*5.+age*.9)))
	# Remote derrick and a salt train behind the main gantry.
	_l(0x764f5e,4,[868,161,859,117,878,102,908,105])
	_l(0x8a6168,2,[853,162,858,116,883,150,865,138,853,153])
	_l(0x8d5c67,3,[831,115,906,109])
	_l(0x6b4a59,1,[893,111,893,145,897,145,897,111])
	_l(0xa37a78,3,[644,177,796,155,910,150])
	for i in 5:
		_rect(0x8e5b65,656+i*21,164-i*3,20,10)
		_rect(0xd9b698,656+i*21,164-i*3,20,2)
	_at(792,341)
	_p(0xe9e3d4,[-156,-36,-101,-88,33,-110,152,-72,122,8,18,45,-111,39])
	_p(0xb58d98,[-140,-3,-87,-57,83,-77,151,-62,128,8,18,13])
	_p(0xc28091,[-109,-5,-90,-41,-9,-49,15,-13])
	_p(0xd39da1,[25,-12,5,-50,73,-57,100,-17])
	_l(0xe8e0cd,3,[-140,-9,-12,-20,91,-27])
	# Shadows on white salt are violet, even directly under the crane.
	for bank in [[-99,3,39],[-68,5,33],[-39,7,25],[81,-5,42],[113,-16,26]]:
		var x:int=bank[0]
		var y:int=bank[1]
		var w:int=bank[2]
		_p(0xebecdb,[x-w,y,x-7,y-w,x+5,y-w-5,x+w,y])
		_p(0xb492a1,[x-w,y,x-7,y-w,x+1,y-w/2,x+w/3,y])
		_p(0xe1d8d5,[x+4,y-w,x+w/2,y-w/3,x+7,y-w/3])
	_l(0x533e4e,4,[-137,10,109,-4])
	_l(0xe9e5ce,2,[-137,7,109,-7])
	# Weathered handling containers, markings and hoist.
	_container(-84,-23,0x336e79)
	_container(-56,-43,0x7e4f4f)
	_container(-22,-26,0xca8458)
	_container(32,-26,0x447073)
	_container(31,-46,0xb57154)
	for x in [-65,63]:
		_l(0x3d2a37,7,[x-15,6,x,-78,x+18,3])
		_l(0xab6444,4,[x-13,3,x,-74,x+19,-6])
		_rect(0x302330,x-21,-1,46,8)
	_l(0x583845,3,[-118,-81,-27,-128,99,-82])
	_rect(0x302533,-30,-132,6,54)
	_rect(0x362738,-115,-97,221,19)
	_rect(0x864f40,-113,-94,218,12)
	_rect(0xdcc37f,-115,-98,221,4)
	for i in 10:
		var x:=-113+i*22
		_p(0x49333d,[x,-93,x+18,-93,x+9,-84])
	_rect(0x7b473a,22,-82,31,27)
	_rect(0xd09b5d,43,-80,10,25)
	_rect(IRON,25,-77,16,11)
	var offset:=roundi(sin(age*.36)*11.)
	for x in [-18,-10]: _l(0x403646,2,[x+offset,-81,x+offset,-61])
	_rect(IRON,-28+offset,-62,28,6)
	_container(-39+offset,-55,0xc39e69)
	for i in 7: _rect(0x4f3a45,-64,-56+i*6,10,2)
	# Crosswind catches the crests of the piles, blowing salt to the east.
	for i in 18:
		var t:=fmod(age*.37+i*.36,1.)
		var x:=(-123 if i%2 else 48)+107*t
		var y:=-32-7*sin(i*17.)-17*t
		h.draw_colored_polygon(_points([x,y,x+26,y-2,x+39,y,x+12,y+1]),Color("eceed9",.78*sin(PI*t)))

func _container(x,y,paint):
	_rect(0x3f2e3e,x,y,52,21)
	_rect(paint,x+1,y+1,49,18)
	_rect(0xdec3a0,x+1,y,50,2)
	for i in 6:
		h.box(x+6+i*7,y+4,2,13,Color("35283388"))
	_rect(0x4e3642,x+40,y+3,8,15)
	_rect(0xe1cfa3,x+4,y+5,9,4)
	_rect(0xe1cfa3,x+4,y+11,3,2)

func _lighthouse():
	_at(1101,230)
	_p(0x416974,[-87,-20,-41,-35,88,-30,190,-38,193,119,140,107,116,65,39,31])
	_p(0x669598,[21,5,62,-17,221,-14,218,29,154,55,122,52,73,34])
	for i in 14: _rect(0xaec9c0,96+i*47%94,-12+i*17%82,14+i%5*5,2)
	# Pier struts, collapsed breakwater and a warning beacon.
	_l(0x16202e,6,[70,4,132,-17,159,-17])
	for i in 6: _rect(0x1e2431,74+i*16,-1-mini(19,i*5),4,19)
	_p(0x192633,[-126,16,-121,-7,-91,-13,-56,-35,22,-34,64,-21,82,11,37,29,-6,25,-24,34])
	_p(0x2d434d,[-89,-13,-56,-35,26,-34,68,-16,69,5,44,16,37,3,-11,16,-58,8])
	_p(0x60797a,[-89,-13,-56,-35,26,-34,68,-16,32,-8,-40,-5])
	_rect(0x332834,-60,-38,52,30)
	_rect(0x70474a,-27,-41,25,38)
	_p(0x15202f,[-68,-39,-47,-56,-10,-55,4,-39,-21,-32])
	_l(0xa1afa7,2,[-68,-39,-47,-56,-10,-55])
	_rect(0xd8b57a,-54,-29,11,7)
	_rect(CREAM,-35,-28,7,7)
	_glow(-41,-24,31,21,Color("ca82525b"))
	_p(0xbbc7ba,[-9,-9,-3,-106,30,-106,41,-11,21,-3])
	_p(0x596d7a,[-9,-10,-3,-108,14,-108,9,-5])
	for y in [-34,-80]:
		_p(0x8b453d,[-8,y,-5,y-24,32,y-24,36,y,20,y+4])
		_p(0x563542,[-8,y,-5,y-24,10,y-21,13,y+1])
	_l(0xe8e2c2,2,[30,-105,40,-12])
	_rect(IRON,7,-21,10,15)
	_rect(IRON,11,-58,5,11)
	_rect(0x17232e,-10,-108,48,7)
	_rect(0xd19d5b,0,-125,28,17)
	var sweep:=sin(age*.55)
	var shift:=190 if sweep>=0 else -188
	h.draw_colored_polygon(_points([13,-115,shift,-139,shift,-95]),Color("e3d5af",.10+.27*absf(sweep)))
	for x in [-1,9,26]: _rect(IRON,x,-125,3,18)
	_rect(0xecf0d9,13,-121,12,11)
	_p(0x1d2736,[-7,-124,13,-140,31,-125])
	_l(0x213442,2,[13,-140,13,-147])
	_dot(0xcb894c,13,-147,3)
	_glow(15,-116,64,54,Color("d9b680b9"))
	_glow(15,-116,26,29,Color("eaeac5ba"))
	_l(0xd6eede,2,[66,16,85,15,97,9,121,10])
	_l(0xd6eede,2,[102,21,131,21,139,18,149,18])

func _water_main():
	_at()
	var reaches:=[
		_points([-20,394,46,358,168,359]),
		_points([168,359,244,355,303,309,323,255,372,241,476,245]),
		_points([476,245,590,244,637,271,652,321,708,356,792,359]),
		_points([792,359,882,350,936,296,952,268,986,244,1101,245])
	]
	for reach in reaches.size():
		var path:PackedVector2Array=reaches[reach]
		h.draw_polyline(path,_tint(SHADE),23,true)
		h.draw_polyline(path,_tint(0x82513f),17,true)
		h.draw_polyline(path,_tint(0xcf955b),11,true)
		h.draw_polyline(path,_tint(0x644643),7,true)
		if reach<Map.MAPS.size(): h.draw_polyline(path,_tint(TEAL),6,true)
		for i in range(1,path.size()):
			var v:Vector2=path[i]-path[i-1]
			var u:=v.normalized()
			var n:=u.orthogonal()
			if i>1:
				var j:Vector2=path[i-1]
				_dot(IRON,j.x,j.y,14)
				_dot(0xb3573b,j.x,j.y,10)
				_dot(0xd69961,j.x,j.y,6)
				_dot(IRON,j.x,j.y,3)
			var count:=roundi(v.length()/55)
			for k in count:
				var p:Vector2=path[i-1]+v*(k+.5)/count
				h.draw_line(p-n*13,p+n*13,_tint(IRON),10,true)
				h.draw_line(p-n*10,p+n*9,_tint(0x814434),5,true)
				h.draw_line(p-n*3,p+n*9,_tint(CREAM),5,true)
			if reach<Map.MAPS.size():
				var point:Vector2=path[i-1]+v*(.16+fmod(age*.6,.60))
				h.draw_line(point,point+u*9,h.CHALK,4,true)

func _route():
	var z:float=h.ui_zoom()
	h._space(Vector2(19,17),z)
	h._enamel(Rect2(19,17,278,55),h.BASE)
	h.stationery(h,Vector2(50,43),15)
	h.label(83,44,"THE WATER MAIN",24,h.CHALK,-1,h.heavy)
	h.label(83,63,"BEST ACROSS ALL MODES",15,h.AQUA,-1,h.font)
	h._stud(283,28)
	h._stud(283,60)
	h._space(Vector2(1261,17),z)
	if h.app.has_save:
		var resume:String="CONTINUE   /   "+h.continue_label()
		h._key("continue",Rect2(600,17,218,50),h.BASE)
		h.label(600,49,resume,h.fit_size(resume,h.heavy,18,204),h.GOLD,218,h.heavy)
	h._key("catalog",Rect2(826,17,170,50),h.BASE)
	h._sign(Vector2(849,41),"help",h.IVORY)
	h.label(871,49,"FIELD GUIDE",18,h.CHALK,-1,h.heavy)
	h.keycap(963,32,"L")
	h._enamel(Rect2(1004,17,120,50),h.BASE)
	h._star(Vector2(1028,41),14,true)
	h.label(1047,49,_star_count(h.app.profile.total_stars()),19,h.CHALK,71,h.heavy)
	h._key("resume",Rect2(1132,17,129,50),h.BASE)
	h.label(1132,49,"ESC   /   BACK",17,h.CHALK,129,h.heavy)
	for i in JOINTS.size(): _stop(i)
	_footer()

func _stop(i:int):
	var joint:Vector2=JOINTS[i]+Vector2(0,dy)
	h._space(joint,h.ui_zoom())
	var key:="stop"+str(i)
	var chosen:bool=i==h.app.stop
	var locked:=i>=Map.MAPS.size()
	var x:=joint.x
	var y:=joint.y
	var r:=Rect2(x-121,y+21,242,64 if not locked else 49)
	var clickable:=Rect2(x-121,y-111,242,196)
	var hot:bool=not locked and h._register(key,clickable)
	var paint:Color=h.AQUA if chosen else (h.IRON if hot else h.BASE)
	h._enamel(r,paint)
	# A bolted block number fixed over the joint, clear of the vignette.
	h.slab(Rect2(x-26,y-16,52,35),h.DARK,5)
	h.slab(Rect2(x-25,y-15,50,32),paint if chosen else h.EDGE,4)
	h.slab(Rect2(x-23,y-13,46,28),h.BASE,3)
	for side in [-1,1]:h._stud(x+side*18,y+1)
	if not locked:h.label(x-14,y+8,"%02d"%(i+1),19,h.AQUA if chosen else h.IVORY,28,h.heavy)
	if locked:
		_lock(joint)
		h.label(x-121,y+54,STOPS[i],21,h.SUB,242,h.heavy)
		return
	if chosen or hot:
		var bracket:Color=h.ENAMEL if chosen else h.AQUA
		for d in [-1,1]:
			var p:=Vector2(x+d*111,y+32)
			h.draw_polyline([p-Vector2(d*9,0),p,p+Vector2(0,15)],bracket,2,true)
	var text:Color=h.STAMP if chosen else h.CHALK
	h.label(x-121,y+48,STOPS[i],22,text,242,h.heavy)
	var fuel:bool=chosen and h.app.reserve_id=="fuel"
	if not fuel and h.app.profile.challenge_wins(i)>0:
		_flag(Vector2(x+100,y+38),h.STAMP if chosen else h.AQUA)
	var best:Dictionary=h.app.profile.reserve_record(i,"fuel") if fuel else h.app.profile.best_for(i)
	for n in 3:
		if chosen: Illustration.disc(h,Vector2(x-95+n*21,y+65),11,h.STAMP)
		h._star(Vector2(x-95+n*21,y+65),8,n<best.stars)
	if fuel:
		var mark:="BEST DIESEL   %02d"%best.best_water if best.wins else "NO DIESEL CLEAR"
		h.label(x-40,y+71,mark,15,text,151,h.font)
	else:
		if best.stars:h.water_quantity(Vector2(x-21,y+64),h.STAMP if chosen else h.AQUA)
		h.label(x-8 if best.stars else x-40,y+71,_best_water(best),15,text,126 if best.stars else 151,h.font)
	# The second ticket hangs from the selected Works plate. Keep its
	# switch separate from Challenge and Overtime at every interface scale.
	if chosen and h.app.profile.can_reserve(i,"fuel"):
		for dx in [-84,84]:h.box(x+dx,y+85,4,7,h.EDGE)
		h._key("fuel",Rect2(x-116,y+92,232,39),h.IRON)
		var duty:="WATER DUTY" if fuel else "DIESEL BERTH"
		h.label(x-114,y+117,"SWITCH TO  /  "+duty,17,h.CHALK,228,h.heavy)

# These records can be set on different runs. Keep water on the site plate
# and the hardest clear beside the selected stop's difficulty settings.
static func _best_water(best:Dictionary)->String:
	return "BEST WATER   %02d"%best.water if best.stars else "NO CLEAR"

static func _hardest(best:Dictionary,prior:=false)->String:
	if not best.stars:return ""
	return ("BEST MODE   /   "+MODES[best.mode]+"   •   INCLUDES PRE-1.3 WINS") if prior else "TOUGHEST CLEAR    /    "+MODES[best.mode]

func _lock(p:Vector2):
	h.draw_arc(p-Vector2(0,1),6,PI,TAU,12,h.SUB,3,true)
	h.box(p.x-8,p.y-2,16,11,h.SUB)
	Illustration.disc(h,p+Vector2(0,2),2,h.BASE)

func _footer():
	var z:float=h.ui_zoom()
	var w:=floorf(1280./z)
	var y:=515
	h._space(Vector2(0,720),z)
	var stop:int=h.app.stop
	h.box(0,y+11,w+1,194,h.INK)
	h.box(0,y-18,w+1,3,h.DARK)
	h.box(0,y-15,w+1,26,h.BASE)
	h.box(0,y+11,w+1,1,h.RULE)
	h._margin(0,y-15,220)
	h.label(40,y+4,"R A D I O     /     %02d"%(stop+1),14,h.AQUA)
	h.box(131,y-9,1,15,h.EDGE)
	var fuel:bool=h.app.reserve_id=="fuel"
	var note:String="Keep one drum for the tide pumps. Berth stars count here only." if fuel else RADIO[stop]
	h.label(145,y+4,note,17,h.PAPER,-1,h.book)
	var mode:int=h.app.mode
	var a:=roundf(.289*w)
	var b:=roundf(.726*w)
	for x in [a,b]:
		h.box(x,y+16,1,171,h.EDGE)
		h._stud(x,y+16)
		h._stud(x,y+187)
	h.label(40,y+42,"DIESEL BERTH" if fuel else STOPS[stop],26,h.PAPER,-1,h.heavy)
	h.label(a-66,y+41,"%02d"%(stop+1),24,h.AQUA,47,h.heavy)
	var site:Dictionary=Map.MAPS[stop].definition()
	var available:bool=h.app.profile.can_challenge(stop)
	var challenge:bool=available and h.app.challenge
	var overtime:bool=available and h.app.overtime
	var length:="ENDLESS" if overtime else "10 WAVES"
	var unit:="diesel" if fuel else "water"
	h.label(40,y+67,"%s     /     %d %s     /     160 SCRAP"%[length,15 if mode==2 else 20,unit.to_upper()],17,h.SUB)
	if overtime:
		h.label(40,y+102,"OVERTIME    /    NO STARS",19,h.AQUA,-1,h.heavy)
		h.label(40,y+129,"Hold ten waves, then an inspection",17,h.CHALK,-1,h.book)
		h.label(40,y+150,"every fifth wave. Pause to stand",17,h.CHALK,-1,h.book)
		h.label(40,y+171,"down between waves.",17,h.CHALK,-1,h.book)
	elif challenge:
		var wins:int=h.app.profile.challenge_wins(stop)
		_flag(Vector2(40,y+97),h.AQUA)
		h.label(62,y+102,"CHALLENGE  /  %d WIN%s"%[wins,"" if wins==1 else "S"],19,h.AQUA,-1,h.heavy)
		h.label(40,y+137,ORDERS[site.id],21,h.CHALK,-1,h.book)
		h.label(40,y+169,"Challenge runs award no stars.",18,h.SUB,-1,h.book)
	else:
		var goals:=["Hold the berth" if fuel else "Hold the depot","Keep at least %d %s"%[site.star_water,unit],site.objective.capitalize()]
		for i in 3:
			h._star(Vector2(51,y+94+i*33),10,true)
			h.label(74,y+101+i*33,goals[i],20,h.CHALK,-1,h.book)
	var width:=b-a-40
	if not h.app.test_difficulties:
		h.label(a+20,y+34,"QUICK PLAY     /     ORIGINAL FOUR",18,h.IVORY,-1,h.heavy)
		var summary:String="Quick play has its own workshop and records."
		var preview:String=site.waves[0].name
		if overtime:summary="Best wave here    /    %d"%h.app.profile.overtime_best(stop,mode)
		elif fuel:summary="Most diesel held    /    %d"%h.app.profile.reserve_record(stop,"fuel",mode).best_water
		for row in [["OPENING",preview],["CREWS","Check your roster before you start."],["RECORDS",summary]]:
			var py:int=y+46+["OPENING","CREWS","RECORDS"].find(row[0])*49
			h._enamel(Rect2(a+20,py,width,41),h.WELL)
			h.label(a+34,py+27,row[0],17,h.SUB,-1,h.heavy)
			h.label(a+132,py+27,row[1],h.fit_size(row[1],h.book,18,width-130),h.PAPER,width-130,h.book)
	else:
		h.label(a+20,y+34,"DIFFICULTY",18,h.IVORY,-1,h.heavy)
		var record:="BEST COMPLETED WAVE    /    EACH MODE" if overtime else _hardest(h.app.profile.best_for(stop),h.app.profile.prior_best(stop))
		if fuel:
			var result:Dictionary=h.app.profile.reserve_record(stop,"fuel",mode)
			record=("%s    /    BEST DIESEL  %02d    /    %d WIN%s"%[MODES[mode],result.best_water,result.wins,"" if result.wins==1 else "S"]) if result.wins else "NO DIESEL CLEAR    /    "+MODES[mode]
		if record!="":
			var measure:float=h.font.get_string_size(record,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x
			h.label(b-20-measure,y+34,record,16,h.SUB)
		for i in 3:
			var r:=Rect2(a+20,y+46+49*i,width,41)
			var active:=mode==i
			var text:Color=h.STAMP if active else h.CHALK
			h._key("mode"+str(i),r,h.IRON,active)
			h.label(r.position.x+14,r.position.y+27,MODES[i],19,text,-1,h.heavy)
			var rule:String=RULES[i]
			if i==0:
				var opening:=str(site.equipment.get("relief",53))
				if site.equipment.has("relief_end"):opening+="–"+str(site.equipment.relief_end)
				rule=rule.replace("53%",opening+"%")
			if i==2:rule=site.equipment.get("hard_rule",rule)
			if fuel:rule=rule.replace("water","fuel")
			if overtime:
				var score:int=h.app.profile.overtime_best(stop,i)
				var stamp:="W%02d"%score if score else "—"
				var slot:=maxf(54.,h.heavy.get_string_size(stamp,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+18.)
				h.slab(Rect2(r.end.x-slot-6,r.position.y+6,slot,29),h.STAMP if active else h.WELL,3)
				h.label(r.end.x-slot-6,r.position.y+26,stamp,16,h.AQUA if active else h.IVORY,slot,h.heavy)
				h.label(r.position.x+104,r.position.y+27,rule,h.fit_size(rule,h.book,17,width-slot-119),text,-1,h.book)
			else:h.label(r.position.x+118,r.position.y+27,rule,17,text,-1,h.book)
	var span:=w-b-48
	var x:=b+21
	var half:=floorf((span-6.)*.5)
	if available:
		_variant(Rect2(x,y+14,half,53),"challenge",challenge,"Water  /  No pump" if fuel else CHALLENGES[site.id])
		_variant(Rect2(x+half+6,y+14,half,53),"overtime",overtime,"Water  /  Endless" if fuel else "Endless shift")
	else:
		h._enamel(Rect2(x,y+14,span,53),h.WELL)
		_lock(Vector2(x+25,y+41))
		h.label(x+49,y+37,"CHALLENGE   /   OVERTIME",17,h.SUB,-1,h.heavy)
		h.label(x+49,y+56,"Clear this stop to unlock",17,h.SUB,-1,h.book)
	h._key("shop",Rect2(x,y+75,half,52),h.IRON)
	h.label(x,y+97,"WORKSHOP",18,h.CHALK,half,h.heavy)
	h.label(x,y+116,FITS[h.app.fitting],15,h.IVORY,half)
	h._key("staff",Rect2(x+half+6,y+75,half,52),h.IRON)
	h.label(x+half+6,y+97,"CREWS",18,h.CHALK,half,h.heavy)
	var shift:Array=h.app.profile.shift(stop)
	h.label(x+half+6,y+116,"%d ON DUTY"%shift.size() if h.app.game.Stock.relief(shift) else "NO AIR COVER",15,h.IVORY if h.app.game.Stock.relief(shift) else h.GOLD,half)
	h._key("depart",Rect2(x,y+136,span,52),h.AQUA)
	var start:="START OVERTIME" if overtime else ("START CHALLENGE" if challenge else "START RUN")
	h.label(x,y+160,"DEFEND DIESEL BERTH" if fuel else start,21,h.STAMP,span-21,h.heavy)
	h.label(x,y+179,"SPACE   /   ENTER",15,h.STAMP,span-21,h.font)
	h._sign(Vector2(w-54,y+162),"arrow",h.STAMP)

func _flag(p:Vector2,paint:Color):
	h.draw_line(p+Vector2(-8,-11),p+Vector2(-8,12),paint,3,true)
	h.draw_colored_polygon([p+Vector2(-6,-11),p+Vector2(13,-11),p+Vector2(8,-4),
		p+Vector2(13,3),p+Vector2(-6,3)],paint)

func _variant(r:Rect2,key:String,active:bool,rule:String):
	h._key(key,r,h.IRON,active)
	var x:=r.position.x
	var y:=r.position.y
	var width:=r.size.x
	var paint:Color=h.STAMP if active else h.CHALK
	var detail:Color=h.STAMP if active else h.IVORY
	h.label(x,y+22,key.to_upper(),18,paint,width,h.heavy)
	var note:="ON    /    Clear" if active else rule
	h.label(x,y+41,note,h.fit_size(note,h.font,15,width-10),detail,width)
	if active:
		h.box(x+5,y+9,3,35,h.STAMP)
		h.box(r.end.x-8,y+9,3,35,h.STAMP)

func _spanner(p:Vector2):
	var d:=Vector2(11,-11)
	h.draw_line(p-d,p+d,h.IVORY,8,true)
	Illustration.disc(h,p-d,7,h.IVORY)
	Illustration.disc(h,p-d,3,h.IRON)
	Illustration.disc(h,p+d,10,h.IVORY)
	h.draw_line(p+d,p+d*1.84,h.IRON,9,true)

const NOTES:=[
	["The Spillway costs 60 scrap.","Click anywhere on the road.","High line pays two kill marks."],
	["A 50% wider pool that lasts","half as long. Catch a whole queue","before it breaks apart."],
	["Run back delays Picker hooks","by 1.5 s within reach. High line","gives up its second kill mark."],
	["Double the spill duration.","Each use costs twice as much","scrap. Save it for a long queue."],
	["Tow reels take 1 s per wreck.","Reels collect up to 18 scrap.","Manual salvage pays in full."],
	["Repair the depot for 40 scrap","instead of 80. You can only","repair once per run."],
	["Swap one unused crew once.","Pause between waves from wave 6.","No depot repairs for the entire run."]
]

func _shop():
	h._fascia(Rect2(111,63,1058,594),"WORKSHOP",_star_count(h.app.profile.total_stars()))
	for i in FITS.size():
		_fitting(i)
	var note:=_card(7)
	h.slab(note,h.WELL)
	h.box(note.position.x,note.position.y,3,note.size.y,h.GOLD)
	h.label(669,508,"QUICK PLAY    /    SERVICE NOTE",18,h.GOLD,-1,h.heavy)
	h.label(669,534,"Fit one part before departure. You keep your stars.",18,h.PAPER,-1,h.book)
	h.label(669,557,"The van changes the roster. Normal build costs apply.",18,h.PAPER,-1,h.book)
	h.label(139,623,"EQUIPPED     /     "+FITS[h.app.fitting],19,h.IVORY,-1,h.heavy)
	h.button("route",806,596,334,"ESC    /    BACK TO THE LINE",true)

static func _card(i:int)->Rect2:
	return Rect2(136+i%2*512,145+floori(i/2.)*111,496,105)

func _fitting(i:int):
	var card:=_card(i)
	var x:=int(card.position.x)
	var y:=int(card.position.y)
	var active:bool=h.app.fitting==i
	var blocked:bool=h.app.fitting_blocked(i)
	var locked:bool=blocked or not h.app.profile.can_fit(i)
	var hot:bool=not locked and h._register("fit"+str(i),card)
	h._enamel(card,h.AQUA if active else h.IRON)
	h.slab(card.grow(-4 if active else -2),h.IRON if hot else h.BASE)
	h.slab(Rect2(x+9,y+7,139,91),h.WELL)
	_blueprint(Vector2(x+78,y+52),i)
	h.label(x+159,y+26,FITS[i],21,h.AQUA if active else h.CHALK,-1,h.heavy)
	for j in NOTES[i].size():
		var text:String=NOTES[i][j].replace("water",h.app.reserve_id)
		h.label(x+159,y+49+j*21,text,18,h.SUB if locked else h.PAPER,-1,h.book)
	var button:=Rect2(x+366,y+7,116,26)
	h._enamel(button,h.WELL if locked else (h.AQUA if active else h.IVORY))
	if blocked:
		h.label(x+366,y+26,"NO SPARE" if i==6 else "NO REELS",17,h.SUB,116,h.heavy)
	elif locked:
		_lock(Vector2(x+385,y+20))
		h.label(x+397,y+26,"%d STARS"%PRICE[i],17,h.SUB,80,h.heavy)
	elif active:
		h.draw_polyline([Vector2(x+378,y+20),Vector2(x+383,y+25),Vector2(x+392,y+14)],h.STAMP,3,true)
		h.label(x+395,y+26,"FITTED",17,h.STAMP,78,h.heavy)
	else:
		h.label(x+366,y+26,"FIT PART",17,h.STAMP,116,h.heavy)

func _blueprint(center:Vector2,id:int):
	# Each drawing shares the workshop's scale and its own centre.
	var scale:=.53 if id==1 else .61
	h.draw_set_transform_matrix(h._zone*Transform2D(0,Vector2.ONE*scale,0,center))
	_dot(0x343e3f,0,0,65)
	h.draw_arc(Vector2.ZERO,64,0,TAU,128,h.EDGE,2,true)
	for i in 24:
		var dir:=Vector2.from_angle(i*TAU/24)
		h.draw_line(dir*56,dir*64,h.EDGE,2,true)
	for side in [-1,1]:
		for y in [-58,58]: h._stud(96*side,y)
	match id:
		0: _gate()
		1: _split()
		2: _cable()
		3: _backflush()
		4: _winch()
		5: _tank()
		6: _crew_van()
	h.draw_set_transform_matrix(h._zone)

func _wheel(x:int,y:int,r:int):
	_dot(IRON,x,y+3,r+5)
	_dot(0x863a34,x,y+2,r+1)
	_dot(0xc4704e,x,y,r)
	_dot(SHADE,x,y,r-5)
	for i in 5:
		var v:=Vector2.from_angle(TAU*i/5-.3)
		h.draw_line(Vector2(x,y),Vector2(x,y)+r*v,_tint(0xac5943),5,true)
	h.draw_arc(Vector2(x,y),r,-2.45,-.49,32,h.IVORY,2,true)
	_dot(0xa9553e,x,y,8)
	h.nut(x,y,6,h.GOLD)

func _gate():
	# Cast iron sluice with a tall hand wheel and bolted inlet flanges.
	_rect(IRON,-100,6,200,36)
	_rect(0x5f4747,-99,8,194,31)
	_rect(0xa58263,-99,9,196,16)
	_rect(CREAM,-96,11,190,6)
	for x in [-96,-64,46,80]:
		_rect(IRON,x,0,16,47)
		_rect(0x823f34,x+2,2,10,40)
		_rect(0xc4744e,x+3,4,10,19)
		_rect(CREAM,x+2,6,11,5)
		h.nut(x+7,34,5,h.IVORY)
	_rect(IRON,-31,-20,60,69)
	_rect(0x77554d,-28,-16,52,62)
	_rect(0xcba265,-18,-12,40,48)
	_rect(CREAM,9,-5,11,34)
	_rect(IRON,-36,-17,70,13)
	_rect(0x934f3b,-33,-16,64,7)
	_wheel(0,-28,28)
	# Direction cast into the body between the two flanges.
	_rect(IRON,-19,13,39,22)
	_l(CREAM,4,[-13,24,12,24])
	_p(CREAM,[3,16,14,24,3,32])

func _split():
	# Two forward-facing outlets on a common feed.
	for d in [-1,1]:
		var path:=[0,-53,0,-22,56*d,-22,74*d,-5,74*d,9]
		_l(IRON,32,path)
		_l(0x795145,25,path)
		_l(0xbe855c,18,path)
		_l(CREAM,5,[13*d,-27,57*d,-27,81*d,-8])
		_rect(IRON,74*d-21,-1,42,16)
		_rect(0xa75740,74*d-20,1,39,9)
		_rect(CREAM,74*d-12,1,17,6)
		_p(0x568e91,[61*d,15,86*d,15,116*d,42,86*d,38,47*d,49])
		_p(TEAL,[64*d,15,83*d,15,92*d,31,72*d,28,55*d,39])
		_l(0xc0e7e4,3,[68*d,16,65*d,25,57*d,30])
		_l(TEAL,2,[98*d,27,120*d,34])
		_l(0xe9e7c6,3,[91*d,22,95*d,26])
	h.draw_arc(Vector2(0,14),23.+fmod(age*14,9.),.36,PI-.36,40,h.AQUA,2,true)
	_rect(IRON,-22,-58,44,13)
	_rect(0xd6ae65,-21,-56,41,7)
	_wheel(0,-14,27)
	h.draw_line(Vector2(-36,35),Vector2(36,35),h.AQUA,3,true)
	for d in [-1,1]: _l(TEAL,3,[27*d,28,37*d,35,27*d,42])

func _cable():
	# Safety winch, braided cable and a drop-forged hook.
	_rect(IRON,-101,24,119,20)
	_rect(0x884b39,-95,27,112,10)
	_rect(0xc47b4f,-93,28,103,4)
	_rect(IRON,-93,-27,107,46)
	_rect(0x74533d,-83,-22,84,34)
	_rect(0xc09854,-86,-21,79,21)
	for i in 9:
		var x:=-80+8*i
		_l(SHADE,3,[x,-23,x+4,14])
		_l(CREAM,3,[x+4,-20,x+6,-11])
	for x in [-96,-17]:
		_rect(IRON,x,-37,24,66)
		_rect(0xa1513c,x+2,-32,18,54)
		_rect(0xcb875c,x+4,-30,12,24)
		_rect(CREAM,x+5,-28,12,7)
		h.nut(x+10,5,8,h.IVORY)
	_l(IRON,12,[-7,-17,26,-17,51,-44,80,-44,90,-24,79,-10])
	_l(0xb68b53,6,[-7,-17,26,-17,51,-44,80,-44,90,-24,79,-10])
	_l(CREAM,2,[4,-19,25,-20,49,-46,78,-46])
	_rect(IRON,62,-17,31,18)
	_rect(0xd2aa5b,64,-14,28,11)
	_l(IRON,19,[78,-4,78,28,67,40,47,38,37,26,41,12])
	_l(0xa0a095,13,[78,-4,78,28,67,40,47,38,37,26,41,12])
	_l(0xe8e4c5,4,[74,3,74,23,64,35,49,33,42,25])
	_p(0xe6dcbb,[35,18,46,7,48,18])

func _backflush():
	# Return bend and paired check valves. The white arrows follow the water.
	var bend:=[-88,15,-88,-14,-61,-41,61,-41,88,-14,88,15]
	_l(IRON,34,bend)
	_l(0x834936,25,bend)
	_l(0xb6845b,19,bend)
	_l(0xe1d092,7,[-94,11,-94,-16,-62,-48,62,-48,94,-16,94,10])
	for i in [-1,1]:
		_rect(IRON,88*i-22,1,44,21)
		_rect(0xb97050,88*i-18,5,36,12)
		_rect(CREAM,88*i-15,5,9,12)
		_l(0x578284,11,[88*i,22,88*i,29,74*i,43,47*i,43])
		_l(TEAL,5,[88*i,22,88*i,29,74*i,43,47*i,43])
		_p(TEAL,[52*i,31,34*i,43,52*i,55])
		_rect(IRON,42*i-6,-61,12,38)
		_rect(CREAM,42*i-4,-56,8,30)
	_rect(IRON,-30,-45,60,93)
	_rect(0x88513d,-25,-38,50,81)
	_rect(0xc88c59,-25,-38,50,58)
	_wheel(0,-16,24)
	# Indicator notch on the return spindle points to the check valve.
	_dot(IRON,0,29,11)
	_dot(0x92836e,0,29,8)
	_l(IRON,4,[-4,33,5,25])

func _winch():
	# Fast reel with a caged flywheel, cable drum and foot brake.
	_rect(IRON,-94,36,180,20)
	_rect(0xac694a,-90,40,171,10)
	_rect(IRON,-55,-34,132,65)
	for i in 8:
		var x:=10+i*9
		_l(0x62534b,9,[x,-30,x-6,29])
		_l(CREAM,4,[x-2,-30,x-8,28])
	_rect(IRON,69,-44,19,85)
	_rect(0xad5d42,72,-39,12,76)
	_rect(CREAM,72,-34,5,35)
	_l(0x766150,8,[57,15,91,15,105,0])
	h.nut(78,15,8,h.GOLD)
	_dot(IRON,-29,-5,54)
	for i in 12:
		var dir:=Vector2.from_angle(i*PI/6)
		h.draw_line(Vector2(-29,-5)+dir*46,Vector2(-29,-5)+dir*57,h.IVORY,9,true)
	_dot(0xa96549,-29,-5,47)
	_dot(0xc4965d,-29,-5,40)
	_dot(IRON,-29,-5,35)
	h.draw_arc(Vector2(-29,-5),29,-1.3,1.7,40,h.AQUA,4,true)
	_p(0xe4dba6,[-28,-34,-11,-34,-27,-10,-11,-10,-38,26,-31,1,-48,1])
	for i in 3:
		_rect(TEAL,-108+i*6,-22+i*16,26-i*4,6)

func _tank():
	# Riveted pressure vessel with a sight glass and a single repair hose.
	_l(IRON,22,[-40,-1,-77,-1,-89,11,-89,41])
	_l(0xa8704f,14,[-40,-1,-77,-1,-89,11,-89,41])
	_l(CREAM,4,[-40,-5,-78,-5,-93,9,-93,38])
	_rect(IRON,-104,32,30,16)
	_rect(0xc48f5f,-100,35,22,8)
	for x in [-31,33]:
		_rect(IRON,x-10,28,20,29)
		_rect(0x856150,x-6,38,12,15)
	_p(IRON,[-62,-24,-46,-41,47,-41,62,-25,62,20,46,40,-46,40,-62,21])
	_p(0x2f5e64,[-56,-21,-43,-36,44,-36,56,-22,56,18,44,34,-44,34,-56,18])
	_p(0x509793,[-56,-21,-43,-36,43,-36,56,-22,56,10,-56,10])
	_rect(0xaddbce,-48,-26,97,7)
	for x in [-39,39]:
		_rect(IRON,x-9,-40,18,78)
		_rect(0xa06e4a,x-6,-35,12,68)
		_rect(CREAM,x-6,-28,12,8)
		h.nut(x,20,6,h.IVORY)
	_rect(IRON,-11,-58,22,20)
	_rect(0xac5f42,-24,-61,48,11)
	_rect(CREAM,-18,-60,31,4)
	_rect(0xeaebce,-6,-19,12,37)
	_rect(0xeaebce,-18,-7,36,12)
	_l(IRON,12,[58,9,81,9,81,-21])
	_l(0xbd945b,6,[58,9,81,9,81,-21])
	_dot(IRON,81,-28,24)
	_dot(CREAM,81,-28,18)
	h.draw_arc(Vector2(81,-28),13,-2.8,-.4,24,h.STAMP,4,true)
	h.draw_line(Vector2(81,-28),Vector2(91,-42),h.RUST,4,true)
	_dot(IRON,81,-28,4)

func _crew_van():
	# Ex-service bus. A ladder above three seats, a chipped cab door,
	# a transfer stencil and one spare wheel on the rear.
	_rect(IRON,-103,-7,13,38)
	_rect(0x756256,-98,-4,6,21)
	_l(IRON,6,[-88,-36,-88,-51,11,-51,11,-36])
	_l(CREAM,4,[-93,-48,17,-48])
	for x in [-76,-47,-19,4]:_rect(0xb79970,x,-47,5,11)
	_rect(IRON,39,-46,17,16)
	_rect(0xbb6341,42,-44,11,10)
	_rect(0xe8b16c,42,-44,11,5)
	_p(IRON,[-95,32,-95,-39,57,-39,79,-5,99,1,99,33])
	_p(0x32656a,[-91,27,-91,-34,54,-34,76,-1,95,5,95,27])
	_p(0x50918d,[-91,3,-91,-34,54,-34,76,-1,91,4])
	_rect(CREAM,-93,-36,150,6)
	_rect(0xad6244,-91,5,185,7)
	_rect(0xe7c38b,-90,5,182,3)
	for x in [-84,-49,-14]:
		_rect(IRON,x,-26,31,24)
		_rect(0x203842,x+3,-23,25,16)
		_p(0x638483,[x+3,-23,x+22,-23,x+8,-10,x+3,-10])
		_rect(0xab8262,x+21,-17,4,10)
	_l(0x24454c,3,[20,26,20,-29])
	_p(IRON,[25,-2,25,-26,54,-26,69,-2])
	_p(0x77a5a1,[30,-22,52,-22,54,-17,31,-9])
	_rect(CREAM,24,1,11,3)
	_rect(0x6c4433,76,22,20,7)
	_rect(IRON,85,26,17,7)
	_rect(0xedca88,89,5,6,10)
	_rect(0xc45a40,-94,5,6,12)
	_rect(IRON,-34,26,64,7)
	_rect(0xa69378,-31,26,59,3)
	for x in [-60,61]:
		_dot(IRON,x,30,23)
		_dot(0x465256,x,30,17)
		_dot(IRON,x,30,14)
		_dot(CREAM,x,30,10)
		h.nut(x,30,5,h.EDGE)
		h.draw_arc(Vector2(x,30),23,PI+.13,TAU-.1,20,h.PAPER,3,true)
	# Opposed arrows on a sliding door identify the relief bus.
	_rect(0x2a4849,-18,2,34,23)
	for d in [-1,1]:
		var y:int=13-5*d
		_l(CREAM,3,[-13*d-1,y,11*d-1,y])
		_p(CREAM,[5*d-1,y-4,13*d-1,y,5*d-1,y+4])

func badge(hud):
	var stars:int=hud.app.profile.total_stars()
	if not stars: return
	var height:=46+32*Map.MAPS.size()
	var top:=691-height
	hud._space(Vector2(1230,691),hud.ui_zoom())
	hud._enamel(Rect2(924,top,306,height),hud.BASE)
	hud.label(944,top+26,"CAMPAIGN",18,hud.GOLD,-1,hud.heavy)
	hud.label(1116,top+26,_star_count(stars),18,hud.GOLD,94,hud.heavy)
	hud.box(944,top+35,264,1,hud.EDGE)
	for i in Map.MAPS.size():
		var best:Dictionary=hud.app.profile.best_for(i)
		hud.label(944,top+60+31*i,STOPS[i],18,hud.CHALK,-1,hud.font)
		for n in 3:
			hud._star(Vector2(1135+n*29,top+53+31*i),11,n<best.stars)

func _star_count(value:int)->String:
	return "1 STAR" if value==1 else "%d STARS"%value
