extends Control
const Words=preload("res://src/access/words.gd")
const Frame=preload("res://src/window_frame.gd")
## The last call on the water main. All four plates are rendered in-engine
## at the same scale and with the same ink and hard edges as the survey.
signal finished

const Illustration=preload("res://src/illustration.gd")
const CREDITS := 3
const PAGE_SECONDS := 5.6
const STATIONS := ["DEADWATER PASS", "LOW TIDE WORKS", "DEADWATER PASS"]
const RADIO := ["“Flash a light when you get water.”", "“Which light?”", "“All of them.”"]
const HEAVY := preload("res://art/fonts/barlow-900.ttf")
const BOOK := preload("res://art/fonts/barlow-500.ttf")
const INK := 0x17182b
const COAL := 0x292036
const STEEL := 0x414869
const BRINE := 0x157088
const SEA := 0x27b9c0
const FOAM := 0xb6ffed
const FIRE := 0xfe6931
const FLAME := 0xffac41
const BUTTER := 0xffdc8a
const LIGHT := 0xfff5cb
var page := 0
var age := 0.0
var story_captions:=0
var text_step:=0

func configure(prefs:Dictionary):
	story_captions=int(prefs.get("story_captions",0))
	text_step=int(prefs.get("text_size",0))

func _caption(station:String,phrase:String):
	var n:int=[45,51,58][text_step]
	while n>20 and HEAVY.get_string_size(Words.text(phrase),HORIZONTAL_ALIGNMENT_LEFT,-1,n).x>938:n-=1
	_text(106,612 if n>50 else 617,station,20+text_step*2,BUTTER)
	_text(54,670,phrase,n,LIGHT)

var _done := false


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE
	z_index = 40
	size = Vector2(1280,720)


func advance() -> void:
	if _done: return
	if page == CREDITS:
		_done = true
		set_process(false)
		finished.emit()
		return
	page += 1
	age = 0.
	queue_redraw()


func show_credits() -> void:
	if _done: return
	page = CREDITS
	age = 0.
	queue_redraw()


func _process(delta: float) -> void:
	age += delta
	if page<CREDITS and age>=PAGE_SECONDS:
		if story_captions==1:age=PAGE_SECONDS
		else:advance()
	queue_redraw()


func _draw() -> void:
	draw_rect(Frame.bounds(),_c(INK))
	match page:
		0: _valve()
		1: _outfall()
		2: _harbour(age)
		_: _harbour(PAGE_SECONDS+age)
	_at()
	if page == CREDITS:
		_credits()
	else:
		if story_captions!=2:_radio()
		if page==2:_draw_ticket(age)
	_navigation()
	var shade := 1.-smoothstep(0.,.24,age)
	if page != CREDITS and story_captions!=1: shade += smoothstep(PAGE_SECONDS-.23,PAGE_SECONDS,age)
	if shade > 0.: draw_rect(Frame.bounds(),Color("17182b",shade))


func _at(x:=0.,y:=0.,scale:=1.,rotation:=0.,height:=1.) -> void:
	draw_set_transform(Vector2(x,y),rotation,Vector2(scale,scale*height))


static func _c(rgb: int, alpha:=1.) -> Color:
	return Color(Color.hex((rgb<<8)|255),alpha)


static func _points(coords: Array) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in range(0,coords.size(),2):
		points.append(Vector2(coords[i],coords[i+1]))
	return points


func _p(rgb: int, coords: Array, alpha:=1.) -> void:
	Illustration.silhouette(self,_points(coords),_c(rgb,alpha))


func _l(rgb: int, width: float, coords: Array, alpha:=1.) -> void:
	draw_polyline(_points(coords),_c(rgb,alpha),width,true)


func _r(rgb: int,x,y,w,h,alpha:=1.) -> void:
	draw_rect(Rect2(x,y,w,h),_c(rgb,alpha))


func _o(rgb: int,x,y,r,alpha:=1.) -> void:
	Illustration.disc(self,Vector2(x,y),r,_c(rgb,alpha))


func _glow(rgb: int,x,y,rx,ry,alpha:=.8) -> void:
	Illustration.light(self,Vector2(x,y),rx,ry,_c(rgb,alpha))


func _gradient(y, bottom, a: Color, b: Color) -> void:
	draw_polygon(_points([0,y,1280,y,1280,bottom,0,bottom]),[a,a,b,b])


func _text(x,y,s:String,sz:int,tint:int,bold:=true) -> void:
	draw_string(HEAVY if bold else BOOK,Vector2(x,y),Words.text(s),HORIZONTAL_ALIGNMENT_LEFT,-1,sz,_c(tint))


func _radio() -> void:
	_gradient(476,664,_c(INK,0.),_c(INK,.88))
	_gradient(664,720,_c(INK,.88),_c(INK,.97))
	for i in 7:
		var high := (5.+absf(sin(.8*i+.1))*sin(.49*i)*16.)*(.84+.16*sin(7*age+i))
		_r(0x73e8d4,58+i*5,610-high*.5,3,high)
	_caption(STATIONS[page],RADIO[page])


func _navigation() -> void:
	var y := 655
	if page<CREDITS and story_captions==1:_text(1023,634,"WAIT FOR INPUT",16,LIGHT,false)
	if page < CREDITS:
		for i in 3:
			_r(0x645871,1023+i*36,y,30,3)
			var part := 1. if i<page else (age/PAGE_SECONDS if i==page else 0.)
			_r(0x73e8d4,1023+i*36,y,30*part,3)
	_r(INK,862,676,374,27,.88)
	_text(875,695,"CLICK  /  SPACE  /  ENTER  /  RIGHT      •      ESC   "+("CLOSE" if page==CREDITS else "CREDITS"),16,LIGHT,false)
	var action: String = ["NEXT","NEXT","CREDITS","DONE"][page]
	draw_string(HEAVY,Vector2(1120,y+8),Words.text(action),HORIZONTAL_ALIGNMENT_RIGHT,81,19,_c(LIGHT))
	_l(FLAME,3,[1212,y-6,1219,y+1,1212,y+8])


# Distant details use a shorter palette so the foreground stays in focus.
func _wisps(t:float, y0:float, span:int, tint:int) -> void:
	for i in 24:
		var x := fposmod(i*237.+t*(2+i%4),1670.)-315.
		var y := y0+i*73%span
		var w := 45+i*31%213
		_p(tint,[x,y,x+w*.41,y-i%5-1,x+w*.8,y-2,x+w,y,x+w*.66,y+2],.09+.07*(i%4))


func _birds(t:float,x:float,y:float,tint:int) -> void:
	for i in 5:
		var wing := sin(t*4.8+2.1*i)
		_at(x+i*27+t*13,y+sin(i*2.7)*14+wing*2,.65+.14*(i%3))
		_p(tint,[-13,-5*wing,-4,-2-3*wing,0,0,6,-3-4*wing,14,-6*wing,6,-1-3*wing,0,4,-5,-3*wing])
	_at()


func _mast(x:float,y:float,k:float,tint:int) -> void:
	_at(x,y,k)
	_p(tint,[-6,0,-3,-130,2,-130,7,0])
	for j in 2:
		var top := -118+23*j
		_r(tint,-27,top,54,5)
		_l(tint,3,[-22,top,0,top+16,22,top])
		for col in [-22,-13,14,22]: _r(tint,col-2,top-6,4,7)
	_at()


func _catenary(start: Vector2, end: Vector2, sag:float, tint:int, width:float) -> void:
	var cable := PackedVector2Array()
	for i in 65:
		var f := i/64.
		cable.append(start.lerp(end,f)+Vector2(0,4.*sag*f*(1.-f)))
	draw_polyline(cable,_c(tint),width,true)


func _lamp(x:float,y:float,energy:float,r:=5.) -> void:
	_o(0x392439,x,y,r+2)
	if energy<=0.: return
	_glow(FIRE,x,y,r*8,r*8,.64*energy)
	_glow(FLAME,x,y,r*4,r*4,.72*energy)
	_o(LIGHT,x,y,r,energy)


func _bulbs(start: Vector2, end:Vector2, sag:float, total:int, power:float) -> void:
	_catenary(start,end,sag,INK,3)
	for i in total:
		var f := (i+.5)/total
		var p := start.lerp(end,f)+Vector2(0,4.*sag*f*(1.-f))
		_r(INK,p.x-1,p.y,3,11)
		_r(INK,p.x-5,p.y+8,11,5)
		_lamp(p.x,p.y+17,smoothstep(f-.12,f,power),5.)


func _valve() -> void:
	_at()
	_gradient(0,225,_c(0x752c49),_c(0xfc7436))
	_gradient(225,465,_c(0xfc7436),_c(0xffed92))
	_r(0x7d373d,0,465,1280,255)
	_glow(0xffaa44,317,246,410,354)
	_glow(0xffeb77,317,246,253,229,.96)
	_o(0xfff5bd,317,243,135)
	_wisps(age,51,253,0xffc579)
	# The pipe bridge disappears into the red cut.
	_p(0xd55b39,[0,248,120,235,159,279,221,291,232,311,309,318,366,287,411,289,479,243,598,233,685,193,809,205,910,168,1280,225,1280,549,0,549])
	_p(0x9f3940,[0,320,103,309,123,321,151,317,217,345,322,356,422,323,509,298,728,311,928,272,1280,323,1280,543,0,531])
	_p(0x8b3035,[400,317,465,280,498,270,512,215,537,197,547,130,557,121,660,114,687,126,721,125,748,200,811,213,839,260,910,310,910,408,418,440])
	_p(0xf37532,[442,297,465,279,498,269,514,215,538,196,547,130,558,120,661,114,687,126,578,137,565,196,542,214,534,277])
	_p(0xb04434,[535,270,543,218,568,195,580,140,611,137,596,230,574,257])
	_p(0x612338,[581,279,608,240,621,137,678,134,699,150,718,241,761,248,780,268,833,306,823,337])
	_l(0xfc9142,4,[548,129,603,125,660,117])
	for i in 13:
		var x := 563+i*13
		var y := 179+(i*47)%92
		_l(0xffac46,2,[x,y,x+5,y-1,x+12,y-2],.41)
	_birds(age,187,149,0x833b3b)
	_p(0x49233b,[0,206,94,218,135,305,168,357,194,382,235,401,268,448,276,564,0,566])
	_p(0xb04836,[40,219,91,228,126,301,166,346,190,397,134,373,92,311])
	for i in 9:
		var x := 137+i*48
		var y := 342+i*9
		_l(0x472038,6,[x-6,y+37,x+45,y,x+45,y+56,x-1,y+9,x-1,y+41])
		_l(0x482039,5,[x,y+3,x,y-17])
	_l(0x432138,12,[125,341,585,425])
	_l(0xe06929,8,[125,337,585,421])
	_l(0x432138,4,[125,321,585,404])
	_mast(71,349,1.32,0x3c1b32)
	_mast(439,407,.67,0x5a2131)
	for i in 2:
		_catenary(Vector2(45+54*i,188),Vector2(425+28*i,325),31+18*i,0x532030,2)
		_catenary(Vector2(425+28*i,325),Vector2(872,302),46+9*i,0x532030,2)
	# An arch of black iron under the pump-house roof.
	_p(COAL,[750,0,1280,0,1280,605,1212,567,1181,104,1065,48,751,47])
	_p(0x583046,[630,0,1222,0,1113,29,629,26])
	_l(0x402036,17,[794,-15,586,215])
	_l(0xb64131,4,[764,0,564,215])
	_r(INK,565,0,30,485)
	_r(0x9c3840,567,0,11,457)
	_r(0x54273d,556,193,46,36)
	for x in [563,591]:
		for y in [203,219]: _o(0xd85832,x,y,4)
	_r(INK,1221,0,13,713)
	_r(0x4a3045,1256,63,24,570)
	_r(0x6a2936,1198,104,6,490)
	_r(0x672536,0,420,1280,300)
	_p(0x341d33,[0,436,413,473,850,429,1280,412,1280,720,0,720])
	for i in 8:
		var x := -53+i*172
		_r(0x210f2a,x,420,23,282)
		_r(0xed6835,x+23,420,4,261)
	_r(INK,0,405,1240,18)
	_r(0xff9d49,0,405,1240,4)
	_main_pipe()
	_mechanic()


func _main_pipe() -> void:
	# A broad enamel barrel, cast flanges, repeated pressure arrows.
	_r(INK,-10,458,1290,238)
	_r(0x273147,0,466,1280,151)
	_r(0x167685,0,469,1280,102)
	_r(0x5bb79e,0,487,1280,43)
	_r(0xffda85,0,486,1280,9)
	_r(0x26747a,0,552,1280,19)
	_r(0x365a69,0,608,1280,11)
	for i in 54:
		var x := i*193%1240
		var y := 492+i*71%68
		_r(0xffcf8c,x,y,5+i*37%36,1+i%3,.35)
	for x in [77,551,1147]:
		_r(INK,x-24,447,55,220)
		_r(0x9d3330,x-19,449,35,153)
		_r(FIRE,x-19,472,35,72)
		_r(BUTTER,x-19,473,35,12)
		for y in [461,512,564,610]:
			_o(INK,x+1,y,10)
			_o(0xb16140,x+2,y-2,7)
			_l(BUTTER,3,[x-3,y-6,x+6,y-6])
	for i in 3:
		var x := 142+i*53
		_p(0x114352,[x,503,x+20,503,x+44,528,x+20,554,x,554,x+25,528])
		var f := smoothstep(.9+i*.25,1.35+i*.25,age)
		_p(FOAM,[x,503,x+20,503,x+44,528,x+20,554,x,554,x+25,528],f)
		_glow(FOAM,x+19,527,51,57,f*.4)
	_r(INK,377,412,76,112)
	_r(0x975237,389,414,40,108)
	_at(409,421)
	for ring in [[INK,86],[0x96513c,78],[0xf7b05c,70],[INK,65],[0xffe398,57]]:
		_o(ring[0],0,0,ring[1])
	draw_arc(Vector2.ZERO,49,2.66,5.4,56,_c(0x8b3428),3.,true)
	draw_arc(Vector2.ZERO,49,5.4,6.8,28,_c(0x128287),6.,true)
	for i in 17:
		var dir := Vector2.from_angle(2.66+i*.259)
		draw_line(dir*48,dir*(35 if i%4==0 else 41),_c(INK),3,true)
	var angle := 2.76+3.21*smoothstep(.66,2.36,age)+.028*sin(age*22.)
	draw_line(Vector2.from_angle(angle)*-13,Vector2.from_angle(angle)*46,_c(0xbb2421),5,true)
	_o(INK,0,0,9)
	_o(FLAME,-1,-1,4)
	_at()
	# Main gate and the yoke supporting the wheel.
	_p(INK,[644,574,669,453,696,422,699,342,810,342,811,439,852,483,876,576])
	_p(0x774047,[661,541,683,449,722,437,720,355,750,354,758,473,731,535])
	_r(0xf99a4b,689,417,128,9)
	_r(0x993636,684,426,138,18)
	_r(INK,676,444,163,10)
	for i in 5: _o(BUTTER,701+29*i,435,4)
	_r(INK,629,530,263,33)
	_r(0xb05336,626,521,251,21)
	_r(FLAME,626,521,251,6)
	_text(706,513,"01",38,BUTTER)


func _mechanic() -> void:
	var spin := 1.43*smoothstep(.35,2.1,age)
	var wheel := Vector2(754,337)
	var far := wheel+Vector2.from_angle(-1.18+spin)*106
	var near := wheel+Vector2.from_angle(.19+spin)*106
	var bob := sin(spin*2.15)*12.
	# The far arm is behind the gate. Hands stay on the turning iron.
	_l(INK,65,[1005,335+bob,922,288+spin*50,far.x,far.y])
	_l(0xbb4936,51,[1005,329+bob,922,282+spin*50,far.x,far.y])
	_l(FLAME,8,[1005,309+bob,922,261+spin*50,far.x,far.y-21])
	_at(1005-bob,218+bob)
	_p(INK,[-59,-50,75,-68,89,6,65,62,20,79,-25,57])
	_p(0xc25438,[-66,-43,30,-43,37,5,52,85,-13,81,-20,44,-55,44,-61,16,-78,9,-62,-12])
	_p(FLAME,[-63,-32,-38,-29,-40,-2,-52,8,-67,12,-81,6,-65,-12])
	_p(0x622436,[-50,41,-23,30,5,3,16,53,-18,76])
	_l(INK,4,[-62,23,-42,19])
	_p(INK,[-74,-43,59,-54,47,-26,-30,-20,-50,-2,-72,-1])
	_p(SEA,[-69,-34,-31,-37,-54,-9,-68,-8])
	_p(LIGHT,[-68,-33,-49,-35,-67,-17])
	_o(INK,16,-19,23)
	_o(STEEL,15,-19,16)
	_l(FLAME,4,[5,-13,7,-26,15,-30])
	# Hard hat, with a weld seam and lamp.
	_p(INK,[-104,-46,-93,-59,-80,-64,-61,-101,-25,-121,21,-120,61,-101,82,-67,86,-41,-71,-31])
	_p(0xe76427,[-99,-49,-80,-60,-56,-101,-25,-113,21,-115,53,-97,75,-63,79,-49,-48,-39])
	_p(FLAME,[-73,-59,-55,-98,-22,-112,4,-111,-23,-96,-39,-61])
	_p(BUTTER,[-63,-84,-49,-103,-24,-114,11,-114,-28,-105,-51,-85])
	_l(BUTTER,5,[-100,-49,-46,-52,4,-59])
	_l(0x8e3630,6,[-23,-60,-16,-89,7,-112])
	_r(INK,-62,-83,25,28)
	_r(FOAM,-64,-81,10,22)
	_glow(FOAM,-63,-70,46,48,.41)
	_p(INK,[-44,92,11,70,69,47,126,71,180,180,211,513,-86,525,-53,251,-68,177])
	_p(0xa34a34,[-35,102,26,86,67,63,126,86,128,265,-57,366,-40,235,-61,180])
	_p(FLAME,[-60,181,-34,101,27,81,-6,118,-33,232,-57,296])
	_p(0x263551,[1,76,31,77,7,212,24,396,-89,441,-52,208,-18,206])
	_r(0xde9343,-25,187,38,24)
	_r(INK,-20,191,28,11)
	var flick := sin(6.*age)*10.
	_p(0xaa2831,[38,57,145,22,227,33+flick,307,-4,272,43,193,70+flick,139,58,46,87])
	_p(FIRE,[56,54,145,22,227,33+flick,307,-4,227,48+flick,145,34])
	_p(0x8e2230,[-53,52,53,28,76,38,56,68,-16,106,-35,84,-61,78])
	_p(FIRE,[-52,52,54,28,13,55,-43,70,-60,74])
	_l(FLAME,3,[-56,55,-20,51,32,35])
	_at(wheel.x,wheel.y,1.,spin)
	for i in 6:
		var d := Vector2.from_angle(i*TAU/6.)
		draw_line(d*10,d*104,_c(INK),21,true)
		draw_line(d*8,d*104,_c(0xce3223),12,true)
	draw_arc(Vector2.ZERO,107,0,TAU,168,_c(INK),30,true)
	draw_arc(Vector2.ZERO,106,0,TAU,168,_c(0xc72a24),19,true)
	draw_arc(Vector2.ZERO,114,2.65-spin,5.45-spin,76,_c(FLAME),4,true)
	for radius in [[INK,39],[0xe74029,31],[INK,22],[0xa05642,15]]: _o(radius[0],0,0,radius[1])
	_l(BUTTER,4,[-8,-9,8,-9])
	_at()
	_l(INK,83,[1094-bob,334+bob,1038,481,near.x,near.y])
	_l(0xb44832,68,[1090-bob,333+bob,1030,476,near.x,near.y-2])
	_l(0xe77729,48,[1086-bob,329+bob,1026,461,near.x,near.y-14])
	_l(FLAME,15,[1068-bob,322+bob,1014,439,near.x,near.y-23])
	_l(BUTTER,19,[1048-bob,369+bob,1108-bob,392+bob])
	_l(0x683344,7,[1015,412,1029,446,1001,426])
	_l(COAL,8,[1054,461,1042,487,1014,499])
	for hand in [far,near]:
		_at(hand.x,hand.y,1.,.18)
		_p(INK,[-28,-11,-14,-26,12,-21,27,-14,37,-23,58,18,21,36,10,21,-20,17])
		_p(0x3f5670,[-23,-11,-15,-21,12,-17,29,3,10,12,-17,10])
		_l(0xf29154,4,[-25,-7,-18,-21,6,-18])
		for j in 3: _l(COAL,4,[-16+10*j,-4,-10+10*j,12])
	_at()


func _sea(t:float,horizon:int) -> void:
	_gradient(horizon,720,_c(0x46919c),_c(0x141c37))
	for i in 130:
		var x := fposmod(i*421.+sin(t*.77+float(i))*14.,1400.)-120.
		var y := horizon+4+(i*353)%374
		var width := 8+i*23%77
		_r(FOAM if i%4==0 else INK,x,y,width,1+i%4,.13+.1*sin(i+t))
		_r(INK,x+16,y+5,width*.43,2,.16)


func _reflection(t:float,x:float,y:float,tint:int,energy:float,width:float) -> void:
	for i in 31:
		var d := i/31.
		var dx := width*(.25+d)*sin(t*1.6+i*2.3)
		_r(tint,x-width*.63+dx,y+d*190,width*(.86+.44*cos(t+i*4.2)),2+i%4,(1.-d)*energy)


func _outfall() -> void:
	var power := 1.22*smoothstep(1.45,4.05,age)-.18
	_gradient(0,254,_c(0x282549),_c(0xc85557))
	_gradient(254,361,_c(0xc85557),_c(BUTTER))
	_wisps(age,56,235,0xfda583)
	_birds(age,779,195,0x4c2a4d)
	_p(0x7a3c53,[0,327,344,289,497,331,577,331,667,357,859,327,987,291,1087,301,1133,276,1280,267,1280,369,0,369])
	for i in 10:
		var x := 879+i*43
		var h := 23+i*43%58
		_r(0x462946,x,363-h,54,h)
		_r(0x462946,x+18,334-h,9,35)
		_r(0xfd854a,x+6,375-h,6,9)
	_sea(age,361)
	_reflection(age,492,362,FLAME,.72,64)
	# Riveted sluice with a flared nozzle.
	for i in 2:
		var x := 50+i*151
		_r(INK,x,294,29,406)
		_r(0xb84339,x,294,6,406)
		_l(INK,15,[x-148,534,x+8,317,x+8,411,x-147,712])
	_r(INK,0,86,272,219)
	_r(0x22516a,0,99,266,153)
	_r(0x2b8594,0,118,260,97)
	_r(0x92eae0,0,119,261,7)
	_r(0x622c44,0,270,267,16)
	for x in [86,213,248]:
		_r(INK,x-6,78,41,241)
		_r(0xad3530,x,84,22,217)
		_r(FIRE,x,107,22,96)
		_r(FLAME,x,109,22,8)
		for i in 5: _o(INK,x+11,92+48*i,6)
	_at(283,197,1.,0.,1.96)
	for ring in [[INK,66],[0xe65a29,61],[0x753142,53],[INK,45]]: _o(ring[0],0,0,ring[1])
	for i in 16:
		var d := Vector2.from_angle(i*TAU/16.)*54.
		_o(INK,d.x,d.y,4)
		_o(FLAME,d.x,d.y-1,2)
	_at()
	var turn := maxf(0.,age-.89)
	_paddlewheel(turn)
	_jet()
	# The shift are already on deck to meet the flow.
	for i in 5:
		var x := 999+82*i
		_l(INK,10,[x,439,x+81,566,x+81,443,x,569])
		_r(INK,x-4,381,10,325)
		_r(0x953542,x-3,451,3,192)
	_r(INK,998,378,282,6)
	_crew(1058,436,1.62,age,turn)
	_crew(1184,436,1.4,age+1.,turn-.8,false,true)
	_r(INK,944,433,336,24)
	_r(0xf38047,944,433,336,5)
	_l(INK,22,[757,476,1087,560,1234,719])
	_l(0x74344a,8,[757,467,1087,551,1234,710])
	_r(INK,1243,20,22,610)
	_r(INK,1215,49,65,10)
	_l(INK,6,[1217,56,1245,89])
	_bulbs(Vector2(-35,-49),Vector2(1229,54),128,16,power)
	_catenary(Vector2(-20,-54),Vector2(1278,54),109,INK,2)


func _paddlewheel(t:float) -> void:
	for i in 12:
		_at(755,474,1.,i*TAU/12.+t*.84)
		_p(INK,[4,-12,214,-18,207,9,4,10])
		_r(0x8e3035,22,-7,176,8)
		_p(INK,[146,-12,189,-65,231,-41,215,2,167,9])
		_p(0xb34734,[160,-14,192,-55,221,-39,210,-12])
		_p(0xff854a,[161,-14,190,-57,218,-42,193,-46])
		_l(0x6f3141,5,[199,-43,180,-16])
		_o(BUTTER,203,-24,4)
	_at(755,474)
	for ring in [[INK,174,39],[0xbe3526,173,19],[0xff8338,182,3],[INK,142,6]]:
		draw_arc(Vector2.ZERO,ring[1],0.,TAU,224,_c(ring[0]),ring[2],true)
	for i in 24:
		var d := Vector2.from_angle(i*TAU/24.+t*.84)*172
		_o(INK,d.x,d.y,6)
		_o(BUTTER,d.x,d.y-2,3)
	for ring in [[INK,65],[FIRE,53],[0x762f35,45],[INK,37],[STEEL,22]]: _o(ring[0],0,0,ring[1])
	_at()
	if t<=0.: return
	var wet := smoothstep(.25,1.12,t)
	_p(0x163552,[354,618,701,587,1046,620,1158,692,286,700],wet)
	for i in 55:
		var f := fposmod(t*1.07+.712*i,1.)
		var x := 604.+i*73%335
		var y := 532+f*82.
		_l(FOAM if i%3==0 else SEA,2+i%3,[x,y,x-5,y+13],wet*.81)
		var splash := absf(sin(i+t*7.))*22
		_o(FOAM if i%4==0 else SEA,x,625-splash,11+i%9,wet*.83)
		_r(FOAM if i%3==0 else SEA,x-122+sin(i+t)*9,620+i*33%45,85,3+i%3,wet*.8)


func _jet() -> void:
	var flow := clampf((age-.11)*1.24,0.,1.)
	if flow<=.001: return
	var start := Vector2(278,204)
	_at(281,204,1.,0.,1.81)
	_o(BRINE,0,0,23)
	_o(SEA,0,-5,18)
	_o(0x66e5d1,0,-10,13)
	_o(FOAM,0,-18,5)
	_at()
	for k in 4:
		var path := PackedVector2Array()
		for i in 30:
			var f := i/29.*flow
			path.append(start+Vector2(361*f,128*f*f-13*k+sin(age*13.+i*.8+k)*1.8))
		draw_polyline(path,_c([BRINE,SEA,0x66e5d1,FOAM][k]),81.-24*k,true)
	for i in 33:
		var f := fposmod(.713*i+age*(1.1+i%3*.08),1.)
		if f>flow: continue
		var x := 273+f*353
		var y := 192+128*f*f+i*59%65-32
		_l(FOAM if i%3 else BRINE,2+i%3,[x,y,x+32,y+f*22],.7)
	if flow<1.: return
	for i in 65:
		var f := fposmod(i*.679+age*(.83+.21*(i%3)),1.)
		var x := 614+f*(i*71%306-115)
		var y := 316-4*f*(1.-f)*(52+i*37%106)+207*f*f
		_o(FOAM if i%3 else SEA,x,y,1.+(1.-f)*(2+i%10))
	for i in 11: _o(FOAM,607+4*i,309+14*sin(i*1.3+age*15),14)


func _crew(x:float,y:float,k:float,t:float,signal_time:float,right:=false,lantern:=false) -> void:
	# Oilskins, cap, boots and a hand raised to answer the signal.
	_at(x,y,-k if right else k,0.,-1. if right else 1.)
	var up := smoothstep(.08,.8,signal_time)
	var hand := -27.-38.*up
	var reach := -19.+(sin(t*7.)*8. if not lantern else -11.)*up
	var coat := 0xef7029 if not lantern else 0x2b8f9a
	_l(INK,7,[-8,0,-3,-26,6,-23,10,0])
	_l(INK,4,[-14,-1,-7,-1])
	_l(INK,4,[4,-1,13,-1])
	_p(INK,[-9,-41,3,-46,11,-38,14,-17,-10,-20])
	_p(coat,[-9,-41,3,-46,10,-37,7,-23,-9,-25])
	_l(FLAME,3,[-9,-38,-11,-29,6,-27])
	_l(INK,6,[-5,-38,-15,-30-up*13,reach,hand])
	_l(coat,3,[-5,-38,-15,-30-up*13,reach,hand+3])
	if lantern:
		_l(INK,2,[reach-4,hand+9,reach,hand+2,reach+4,hand+9])
		_r(INK,reach-5,hand+8,10,15)
		_lamp(reach,hand+15,up,4.)
	_o(INK,-2,-50,8)
	_p(0xb4553b,[-10,-51,-6,-51,-5,-45,-9,-46])
	_l(0xffca87,1,[-11,-51,-7,-51])
	_p(FLAME,[-13,-52,-8,-58,2,-59,6,-53])
	_r(BUTTER,-13,-53,17,2)
	_at()


func _harbour(t:float) -> void:
	var power := smoothstep(.18,2.65,t)*1.31-.24
	_gradient(0,259,_c(0x121932),_c(0x636282))
	_gradient(259,376,_c(0x636282),_c(0xff906b))
	_glow(0x7ebdbf,1075,262,731,381,.66)
	_o(LIGHT,393,122,32)
	_glow(BUTTER,393,122,98,98,.39)
	for i in 87:
		var x := (i*367+46)%1280
		var y := (i*i*67+34)%237
		_o(LIGHT,x,y,1+i%2,.44+.25*sin(t*.87+i))
	_wisps(t,179,142,0xffcbab)
	_p(0x454263,[0,295,134,277,298,321,404,317,476,342,530,329,618,351,685,326,724,333,826,290,914,284,992,319,1149,264,1280,289,1280,387,0,387])
	_p(0x2e3857,[0,314,109,333,250,315,475,370,581,367,735,383,877,327,1020,301,1177,284,1280,311,1280,387,0,387])
	_sea(t,380)
	_reflection(t,392,382,BUTTER,.51,44)
	for i in 19:
		var x := 309+i*13
		var y := 385-i*23%17
		_r(0x352748,x,y,18,396-y)
		_lamp(x+3,y+4,smoothstep(.78,1.27,t),1.82)
	# The point and its beacon are the same red bands as on the survey.
	_p(INK,[781,405,815,366,868,357,902,326,1040,318,1091,339,1150,365,1280,346,1280,413,1120,422,994,407,913,419])
	_p(0x345068,[792,397,819,366,868,357,902,326,1040,318,1097,348,1042,347,994,369,924,363,890,386,833,378])
	_l(0x849998,4,[816,367,868,358,902,326,937,322])
	_lighthouse(t)
	_house(868,367,.86,0x87505a,power-.72)
	_house(1089,363,1.21,0x753644,power-.73)
	_house(1194,381,1.42,0x43576f,power-.79)
	for i in 3:
		_reflection(t,878+135*i,418,FLAME,.69*smoothstep(.75,1.01,power),18+i*5)
	# Row houses on the opposite shore.
	_p(INK,[0,294,170,339,244,359,309,389,406,398,440,436,130,452,0,503])
	_house(97,317,1.08,0x6d445b,power)
	_house(209,362,1.22,0x2d485c,power-.1)
	_house(11,359,1.4,0x404568,power-.18)
	_house(314,398,.78,0x6f404f,power-.34)
	_house(145,400,1.45,0x804858,power-.22)
	_house(41,422,1.04,0x3b455f,power-.28)
	_mast(260,401,1.2,INK)
	_mast(386,416,.79,INK)
	_catenary(Vector2(-80,99),Vector2(256,255),59,INK,2)
	_catenary(Vector2(256,255),Vector2(386,322),11,INK,2)
	_bulbs(Vector2(-80,134),Vector2(256,278),45,8,power)
	_bulbs(Vector2(256,278),Vector2(386,336),21,5,power-.1)
	_birds(fposmod(t,27.),441,207,INK)
	for i in 4:
		_reflection(t,96+i*95,446,FLAME,.86*smoothstep(.06,.56,power),23)
	_trawler(t)
	# Inky pier frames a fresh water tap, and the workers waving out to sea.
	for i in 8:
		var x := i*82
		_l(INK,19,[x-73,547,x,632,x,533])
		_r(INK,x-12,510,24,176)
		_r(0x754055,x-11,509,18,6)
		_r(0x914043,x-13,527,26,5)
	_r(INK,0,538,598,29)
	_r(0xa65947,0,538,598,5)
	_crew(517,539,2.,t,.86+sin(.92*t)*.27,true,true)
	_crew(431,539,1.39,t+1.,.84+sin(1.7*t)*.39,true)
	_crew(266,539,1.78,t+2.,-1.)
	_r(INK,0,455,170,34)
	_r(0x22576b,0,458,168,13)
	_r(0x78b2ab,0,458,169,4)
	_l(INK,17,[164,469,212,469,212,487])
	_l(0xd96338,8,[164,467,212,467,212,484])
	_r(INK,173,444,9,28)
	_r(0xf35028,153,442,47,6)
	_r(INK,200,478,24,10)
	var run := smoothstep(.1,.4,t)
	_l(SEA,9,[211,488,211,488+run*41],run)
	_l(FOAM,4,[208,488,208,488+run*38],run)
	for i in 11:
		var u := fposmod(t*1.7+i*.37,1.)
		_o(FOAM,211+u*(i*23%35-18),516-u*(1-u)*(40+i%4*12),2,run)
	_p(0x253249,[191,511,235,511,230,542,196,542])
	_r(0xf08b51,191,510,45,4)
	_l(INK,6,[28,540,28,157,114,157,114,189])
	_p(INK,[88,214,106,183,122,183,140,214])
	_lamp(114,216,smoothstep(.21,.34,t),12.)
	_bulbs(Vector2(-136,46),Vector2(28,157),23,5,power)
	_p(INK,[1280,477,1222,524,1079,530,1036,579,973,573,919,680,702,720,1280,720])


func _house(x:float,y:float,k:float,tint:int,power:float) -> void:
	_at(x,y,k)
	_r(INK,-27,-71,8,34)
	_p(tint,[-48,0,-48,-42,34,-47,48,-34,48,0])
	_p(0x27263c,[-47,-44,14,-43,12,0,-47,0])
	_p(INK,[-55,-39,-34,-64,28,-64,55,-35,30,-50,12,-39])
	_l(0x918187,2,[-55,-40,-34,-64,27,-63])
	for i in 3:
		var wx := i*29-38
		_r(INK,wx,-31,19,23)
		var light := smoothstep(.01*i,.13+i*.06,power)
		_glow(FIRE,wx+9,-16,27,39,light*.6)
		_r(BUTTER,wx+2,-29,13,15,light)
		_r(0xff8732,wx+2,-18,13,4,light)
		_r(COAL,wx+7,-29,2,15)
		_r(COAL,wx+2,-24,13,2)
	_r(INK,-52,-4,104,6)
	_at()


func _lighthouse(t:float) -> void:
	var on := smoothstep(1.88,2.32,t)
	_at(961,342,1.85)
	_p(0xabbac0,[-25,0,-16,-110,17,-110,29,0,9,4])
	_p(0x456381,[0,-110,17,-110,29,0,9,4,-1,1])
	for y in [-81,-34]:
		_p(0xcd3c2d,[-23,y,-19,y-23,19,y-23,23,y,6,y+3])
		_p(0x6c2541,[-1,y+2,0,y-19,20,y-23,24,y,7,y+3])
	_l(BUTTER,2,[-25,-1,-16,-110])
	_r(INK,-13,-18,11,20)
	_r(INK,-6,-56,6,12)
	_r(FLAME,-5,-54,4,7,on)
	_r(INK,-25,-111,52,7)
	_r(INK,-27,-118,54,2)
	for i in 7: _r(INK,i*9-27,-118,1,10)
	_r(INK,-17,-132,34,22)
	_r(0xe66229,-14,-131,28,19,on)
	_r(LIGHT,-8,-130,15,16,on)
	for x in [-15,-8,9,14]: _r(INK,x,-133,1,21)
	_p(INK,[-22,-130,-5,-144,4,-144,21,-130])
	_l(INK,2,[0,-142,0,-154])
	_o(FIRE,0,-155,3)
	_at()
	var sweep := .12+.13*sin(t*.68)
	var low := 114+1112*sweep
	draw_polygon(_points([962,110,962,124,-10,low+103,-10,low-106]),[_c(LIGHT,.52*on),_c(BUTTER,.4*on),_c(BUTTER,0.),_c(BUTTER,.03*on)])
	_glow(FIRE,961,116,175,172,.6*on)
	_glow(BUTTER,961,116,81,75,on)
	_glow(LIGHT,961,116,220,9,.61*on)
	_lamp(961,116,on,8.)
	_reflection(t,953,417,BUTTER,.72*on,29)


func _trawler(t:float) -> void:
	var x := 644.+143.*exp(-t*.19)
	var y := 479.+3.*sin(t*2.)
	_reflection(t,x,y+6,FLAME,.77,24)
	_at(x,y,1.,.03*sin(t*2.+1.))
	_p(INK,[-119,-55,-49,-44,97,-42,81,-6,38,4,-84,1])
	_p(0xa82b37,[-112,-51,-48,-40,91,-37,85,-26,-79,-30])
	_l(BUTTER,3,[-118,-55,-51,-44,96,-42])
	_r(INK,-42,-98,77,58)
	_r(0x864b48,-41,-88,64,41)
	_r(INK,-52,-101,97,11)
	_r(INK,40,-84,17,42)
	_r(FIRE,39,-75,19,10)
	for i in 3:
		_r(BUTTER,-37+19*i,-84,14,18)
		_glow(FLAME,-29+19*i,-75,42,45,.54)
	_l(INK,5,[-11,-91,-11,-166])
	_l(INK,4,[-37,-130,19,-130])
	_l(INK,2,[-106,-53,-11,-150,87,-45])
	_p(FIRE,[-10,-161,22,-159+sin(t*3)*3,34,-149,-10,-149])
	_lamp(-11,-167,.97,4.)
	_lamp(-108,-52,.97,4.)
	for i in 8:
		var px := -103+i*44
		_l(FOAM,2,[px,-12+sin(t*6+i)*4,px+13,-3,px+37,-2],1.-i*.1)
	_at()


func _credits() -> void:
	var deep := _c(0x11132a,.96)
	var veil := _c(0x11132a,0.)
	draw_polygon(_points([0,0,480,0,480,720,0,720]),[deep,deep,deep,deep])
	draw_polygon(_points([480,0,805,0,805,720,480,720]),[deep,veil,veil,deep])
	_r(SEA,71,73,42,5)
	_text(68,152,"CREDITS",79,LIGHT)
	_text(73,217,"A GAME BY",20,FLAME)
	_text(71,260,"Matthias Rempe",42,LIGHT)
	_text(73,338,"ENGINE",20,FLAME)
	_text(73,373,"Godot Engine contributors",29,LIGHT,false)
	_text(73,403,"godotengine.org/license",22,0xbadad8,false)
	_text(73,439,"TYPE",20,FLAME)
	_text(73,474,"Barlow Condensed",29,LIGHT,false)
	_text(73,505,"The Barlow Project Authors   /   SIL OFL 1.1",22,0xbadad8,false)
	_text(73,548,"ORIGINAL SCORE",20,FLAME)
	_text(73,577,"Windlass   /   Cut Loose   /   First Draw",26,LIGHT,false)
	_text(73,607,"Wheel Slip   /   Glass Float   /   Points Locked",26,LIGHT,false)
	_text(73,637,"Slack Water   /   Breakers   /   Outfall",26,LIGHT,false)
	_text(73,667,"North Line   /   Town Line   /   Marsh Line",26,LIGHT,false)

# The final plate belongs to a driver waiting on the pier. The front
# carries the fleet diagonal, the reverse carries the clerk's next slot.
const RETURN_TIME := "05.40"
static func stub_face(t:float)->int:
	if t<1.18:return -1
	return int(t>=2.03)

func _draw_ticket(t:float):
	if stub_face(t)<0:return
	var lift:=smoothstep(1.18,1.85,t)
	var turn:=smoothstep(1.83,2.23,t)
	var flip:=maxf(.017,absf(cos(turn*PI)))
	var at:=Vector2(1043+9*turn,558+214*(1.-lift))
	# Sleeve, worn cuff and three fingers behind the stub.
	_at(at.x,at.y,1.,-.094)
	_p(INK,[57,11,110,5,156,45,193,79,316,103,303,222,209,199,99,113,60,76])
	_p(0x63413c,[74,-20,113,-19,142,14,168,47,133,85,94,73,48,54,51,5])
	for i in 3:
		_l(0xab6246,16,[78+i*13,-12+i*8,86+i*13,-46+i*10,101+i*13,-67+i*14])
		_l(0xe39a60,4,[84+i*13,-45+i*10,100+i*13,-66+i*14])
	_p(0x3f4b5b,[104,98,168,30,200,59,151,124])
	_l(0xba6b45,7,[122,100,177,43])
	_l(0x968272,2,[125,105,183,45])
	draw_set_transform(at,-.094,Vector2(1.,flip))
	_p(0x8d523b,[-149,-51,117,-55,121,61,-148,62])
	_p(0xf3cf92,[-148,-56,118,-56,118,57,-148,57,-148,30,-142,23,-148,18])
	_p(0xe9bb7b,[-143,57,-2,42,86,51,101,57])
	for index in 9:
		_o(0x8e643f,74,-45+index*11,1.6)
	_l(0xa4754b,1,[-15,-55,-17,55])
	if stub_face(t)==0:
		_p(0xae4f31,[-148,-56,-44,-56,-148,15])
		_text(-67,2,"HAUL BOARD",23,INK)
		_text(-117,35,"INLAND  /  NO. 042",20,INK,false)
	else:
		_text(-130,-23,"COAST CLERK    /    06",17,0x88452a)
		_l(0x92513a,2,[-131,-13,61,-13])
		_text(-129,14,"NEXT INLAND",21,INK)
		_text(-129,38,"DRAW",21,INK)
		_text(-52,38,RETURN_TIME,39,0x194450)
		_l(0x194450,2,[-54,44,-12,43,55,45])
	_at(at.x,at.y,1.,-.094)
	_p(0x884b40,[133,26,111,5,86,1,68,11,73,28,98,37,113,54])
	_p(0xcf7952,[131,22,112,1,89,-1,70,10,71,21,101,28,117,45])
	_p(0xf3b26d,[74,10,91,3,102,10,93,21,75,19])
	_l(0x793e35,2,[111,9,108,20])
	_at()
