extends RefCounted
## Water-main survey. Stop labels, altitude, pipes and the painted landmarks
## share one coordinate system. Only the interface scales with preferences.
const STOPS:=["DEADWATER PASS","LIMEKILN CUT","SALT EXCHANGE","LOW TIDE WORKS"]
const JOINTS:=[Vector2(168,359),Vector2(476,245),Vector2(792,359),Vector2(1101,245)]
const MODES:=["RELIEF","STANDARD","DROUGHT"]
const FITS:=["STOCK","WIDE SPILL","SAFETY CABLE"]
const PRICE:=[0,2,4]
const RULES:=["1 free spill   /   3 s hooks   /   Next train shown","1 water per spill   /   2 s hooks   /   20 water","15 water   /   Extra heavy escorts"]
const SHADE:=0x442737
const IRON:=0x2c1f2c
const RUST:=0xb94427
const CREAM:=0xffdb90
const TEAL:=0x69d8c6

var h
var age:float
var dy:float

func draw(hud):
	h=hud
	age=Time.get_ticks_msec()*.001
	dy=roundf((1.15-h.ui_zoom())*144)
	h._space()
	_basin()
	_pass()
	_cut()
	_exchange()
	_lighthouse()
	_water_main()
	_foreground()
	h._space()
	if h.app.modal=="shop":
		h.box(0,0,1280,720,Color("1c101dd4"))
		h._space(h.CENTER,h.ui_zoom())
		_shop()
	else:
		_route()
	h._space()
	h=null

# Artwork uses opaque swatches and hard edges like the ink pass on the menu.
func _at(x:=0.,y:=0.,scale:=1.,height:=1.):
	h.draw_set_transform(Vector2(x,y+dy),0,Vector2(scale,scale*height))

func _tint(rgb:int)->Color:
	return Color.hex((rgb<<8)|255)

func _points(xy:Array)->PackedVector2Array:
	var path:=PackedVector2Array()
	for i in range(0,xy.size(),2): path.append(Vector2(xy[i],xy[i+1]))
	return path

func _p(rgb:int,xy:Array):
	h.draw_colored_polygon(_points(xy),_tint(rgb))

func _l(rgb:int,width:float,xy:Array):
	h.draw_polyline(_points(xy),_tint(rgb),width)

func _rect(rgb:int,x,y,w,height):
	h.box(x,y,w,height,_tint(rgb))

func _dot(rgb:int,x,y,r):
	h.draw_circle(Vector2(x,y),r,_tint(rgb))

func _basin():
	_at()
	var sky:=Color("683149")
	for i in 64:
		var t:=float(i)/63.
		h.box(0,-42+3*i,1280,3,sky.lerp(Color("e65634"),minf(t*1.58,1.)).lerp(Color("ffca6e"),maxf(0.,t*2.25-1.25)))
	h.draw_circle(Vector2(784,118),117,Color("ff913f59"))
	h.draw_circle(Vector2(784,118),102,Color("ffbe4e5f"))
	_dot(0xffe795,784,118,88)
	for i in 21:
		var x:=fmod(177.*i+age*(i%3+1),1580.)-240
		var y:=17+i*71%113
		var w:=73+i*79%174
		h.draw_colored_polygon(_points([x,y,x+w*.63,y-3-i%5,x+w,y+1,x+w*.25,y+3]),Color("ffb06472"))
	_p(0xef7444,[0,167,0,105,53,95,133,101,158,86,244,83,283,100,355,106,410,82,452,83,492,116,535,126,600,116,636,99,686,103,715,118,790,133,810,142,1280,140,1280,183])
	_p(0xc0513b,[0,92,54,106,65,120,152,125,183,108,225,109,237,118,273,121,304,138,370,142,526,131,609,137,667,126,682,109,695,106,703,114,712,131,777,143,825,145,833,135,870,132,901,142,960,142,1012,124,1027,139,1145,146,1208,113,1280,104,1280,218,0,226])
	_rect(0x7b6060,765,147,515,204)
	_p(0xe97d52,[765,147,1200,147,1142,153,956,153,882,167,789,165])
	_p(0xb87060,[805,157,1280,158,1280,197,1144,190,1111,173,938,186,826,185])
	for i in 39:
		var x:=826+i*67%456
		var y:=148+i*41%98
		_rect(0xffc96d if i%3==1 else 0xee9470,x,y,9+i%5*5,1+(i+int(age))%2)
	# The peninsula crowds the sea as the line turns toward the coast.
	_p(0xe89350,[0,177,281,138,461,145,591,163,748,146,854,158,905,182,1029,187,1050,215,1188,238,1280,297,1280,561,0,561])
	_p(0xac5341,[639,195,710,161,807,184,941,200,993,195,953,213,862,222,807,211,736,207])
	_p(0x99433b,[0,192,169,163,281,173,306,195,322,233,406,284,448,291,472,310,566,337,596,406,563,463,431,511,0,546])
	_p(0xd6693e,[0,202,197,183,252,194,294,228,284,273,335,288,362,334,530,360,606,449,782,538,0,542])
	_p(0xea8042,[0,267,158,244,236,247,260,279,244,294,310,324,355,379,303,423,359,475,0,532])
	_p(0xb3543e,[360,444,492,406,588,376,705,384,776,409,845,455,842,550,200,550])
	_p(0xb86b50,[571,223,663,205,738,225,804,217,870,229,974,210,1128,252,1280,293,1280,554,737,540,652,419,614,312])
	_p(0xe08a51,[609,224,685,214,792,237,932,215,984,228,958,248,1051,265,1119,303,1280,309,1280,489,1002,436,764,403,644,326])
	_p(0xc15939,[0,437,179,409,280,455,370,479,512,460,631,427,845,430,1020,389,1194,373,1280,402,1280,540,0,546])
	_p(0x853c39,[0,477,179,443,306,511,490,492,667,479,807,507,1013,454,1041,405,1241,359,1280,385,1280,552,0,548])
	for i in 76:
		var x:=i*537%1280
		var y:=202+i*97%288
		var w:=i%11*4+9
		h.draw_colored_polygon(_points([x,y,x+w*.77,y-3,x+w,y+1,x+w*.35,y+2]),Color("ffd17957"))
	for mesa in [[-28,259,1.8,1.1],[127,195,1.,.9],[246,171,.62,.88],[318,203,.53,1.3],[608,207,.69,.76],[670,177,.46,1.2],[993,490,1.11,.84]]:
		_butte(mesa[0],mesa[1],mesa[2],mesa[3])

func _butte(x,y,s,high):
	_at(x,y,s,high)
	_p(0x8e3b38,[-112,12,-69,-18,-47,-42,-42,-70,-29,-72,-23,-94,-16,-99,21,-98,27,-87,29,-72,43,-68,45,-45,56,-39,66,-15,105,4,55,16,6,13,-29,21])
	_p(0xd05535,[-32,-74,-21,-94,-17,-85,11,-91,16,-70,-4,-57,-27,-52])
	_p(0xf28644,[-23,-94,-16,-99,21,-98,27,-87,29,-72,43,-68,45,-45,56,-39,66,-15,105,4,79,4,43,-7,32,-34,13,-38,18,-72,7,-72,8,-93])
	_p(0x6c3238,[-92,4,-56,-19,-48,-38,-26,-36,-35,-15,-11,-24,4,-47,15,-43,-6,-9,-25,4])
	_p(0xb44731,[-57,-37,-44,-56,-42,-70,-32,-66,-29,-49,-5,-53,14,-55,36,-57,44,-63,45,-51,26,-45,-14,-42,-39,-43])
	_l(0xffae52,3,[15,-96,21,-95,25,-86])
	_p(0xf69a54,[-38,-70,-21,-70,-13,-64,-27,-66])

func _foreground():
	# A line of bent telegraph poles steps into the basin.
	_at()
	_p(0x9e4432,[391,423,522,381,539,399,507,403,469,429])
	_p(0xc36343,[353,464,452,415,511,417,567,444,601,451,521,475])
	_p(0x81363a,[304,437,451,388,428,425,389,453])
	for cable in [0,8]:
		_l(0x763337,2,[326,375+cable,370,390+cable,405,393+cable,460,381+cable,489,398+cable,532,410+cable,558,411+cable,621,401+cable])
	for pole in [[326,375,1.],[460,381,.76],[621,401,.57]]:
		_at(pole[0],pole[1],pole[2])
		_l(SHADE,7,[6,65,0,-8])
		_l(SHADE,4,[-15,0,15,-1])
		_l(SHADE,4,[-10,9,13,8])
		_l(0xf99d52,2,[9,58,3,14])
		_rect(0xe49b60,-12,-7,4,6)
		_rect(0xe49b60,8,-7,4,6)
	# Ridge flyer caught against the sun.
	_at(775+11*sin(age*.34),82+6*sin(age*.68))
	_p(IRON,[-50,11,12,-13,39,18,7,4,-17,1])
	_p(0x8c302b,[-44,9,11,-12,-4,-1])
	_l(IRON,2,[-19,-1,2,17,19,8])
	_dot(SHADE,4,13,5)
	_l(IRON,2,[5,11,7,-6])
	_at()
	_p(SHADE,[0,477,88,461,172,482,274,503,421,492,466,539,0,555])
	_p(0x592c36,[734,539,913,489,1024,465,1125,431,1169,408,1280,403,1280,554])
	for c in [[18,477,1.18],[317,458,.75],[345,459,.38],[1244,422,1.5],[1196,431,.66],[1098,395,.55],[69,254,.4]]:
		_at(c[0],c[1],c[2])
		_l(SHADE,10,[0,0,-3,-60])
		_l(SHADE,7,[-1,-21,12,-34,12,-48])
		_l(SHADE,8,[-2,-30,-14,-36,-17,-51])
		_l(RUST,2,[4,-1,1,-62])
		_l(0xf49744,2,[13,-35,14,-46])

func _pass():
	_at(168,340)
	_p(0xfcaf55,[-163,-27,-119,-57,-62,-54,-10,-73,49,-72,111,-46,135,-5,112,13,1,43,-116,25])
	_p(0x7a4137,[-159,-27,-125,-49,-75,-52,-48,-45,-4,-65,49,-65,115,-38,126,-7,75,9,54,4,14,-4,-45,11,-113,4])
	_p(0x327075,[-156,-23,-109,-44,-53,-39,5,-59,42,-57,110,-30,117,-7,80,1,31,-11,-42,8,-98,3])
	_p(0x52bbb0,[-138,-24,-102,-39,-63,-34,-41,-16,-87,-1,-123,-8])
	_p(TEAL,[15,-48,36,-54,101,-29,114,-9,78,-5,79,-23])
	_l(0xffdf91,2,[70,-20,94,-18,99,-16])
	_l(0xeed399,2,[-142,-19,-114,-24,-89,-23])
	_p(SHADE,[-117,1,-84,-14,-51,-8,-43,-14,17,-28,60,-9,72,6,13,15,-40,13])
	_p(0xa94730,[-57,1,-26,-14,56,-19,86,3,54,12,-35,11])
	# Riveted water tower on crossed steel legs.
	for x in [-27,18,41]:
		_l(IRON,7,[x,4,x-2,-56])
		_l(0xff8945,2,[x+4,6,x+2,-58])
	_l(IRON,4,[-28,-49,15,0,40,-50])
	_l(IRON,4,[-28,0,17,-49,40,-3])
	_p(IRON,[-37,-57,3,-72,52,-59,53,-47,19,-39,-37,-46])
	_p(0xffa34d,[-33,-96,-13,-107,33,-105,48,-96,49,-52,25,-45,-15,-48,-33,-55])
	_p(0xac3224,[-33,-96,-11,-85,28,-86,26,-45,-10,-45,-33,-55])
	_p(0x782536,[-33,-96,-24,-91,-17,-89,-17,-48,-33,-55])
	_p(0xf35129,[14,-87,34,-89,34,-48,14,-45])
	_l(IRON,4,[-34,-94,-16,-86,27,-86,51,-95])
	_l(CREAM,9,[-32,-79,-17,-74,30,-73,48,-80])
	_l(IRON,3,[-36,-58,-10,-52,26,-50,50,-57])
	_p(0xff8340,[-33,-96,-11,-106,28,-106,48,-96,23,-89,-14,-90])
	_p(0x612831,[-31,-96,-7,-103,22,-104,11,-96,-15,-92])
	_l(IRON,3,[-18,-44,-18,-102,-5,-102,-5,-43])
	for y in 7: _rect(IRON,-18,-97+y*8,13,2)
	_p(TEAL,[11,-86,18,-73,16,-67,11,-64,6,-66,4,-72])
	_dot(CREAM,13,-69,2)
	_l(IRON,3,[24,-104,24,-132])
	_p(0xff4f24,[24,-132,54,-139+sin(age*2)*4,45,-131,53,-124,24,-120])
	# Pump shed, trestle and spinning windmill.
	_rect(0xa43728,14,-20,53,26)
	_rect(0xf07330,52,-23,15,28)
	_p(0xffb951,[9,-21,25,-30,61,-29,73,-21,51,-15])
	_p(IRON,[9,-21,27,-29,57,-29,44,-18])
	_rect(IRON,20,-14,21,20)
	for x in [45,51]: _rect(CREAM,x,-10,4,6)
	_l(IRON,5,[-97,-5,-74,-102,-59,-4])
	_l(IRON,3,[-96,-11,-65,-38,-84,-48,-72,-75,-76,-83])
	_l(0xad5930,3,[-61,-15,-86,-40,-71,-53])
	_rotor(Vector2(-74,-107),12,41,-age*.28)

func _rotor(p:Vector2,count:int,r:float,a:float):
	for i in count:
		var u:=Vector2.from_angle(a+TAU*i/count)
		var v:=u.orthogonal()
		h.draw_line(p,p+u*r*.51,_tint(IRON),2)
		h.draw_colored_polygon([p+u*r*.42,p+u*r+v*3,p+u*(r-2)-v*9,p+u*r*.5-v*4],_tint(0x542633 if i%3 else CREAM))
	_dot(IRON,p.x,p.y,6)
	_dot(0xfe7231,p.x,p.y,3)

func _cut():
	_at(476,227)
	_p(0xffce75,[-185,-22,-152,-60,-65,-87,57,-80,106,-59,164,-22,153,20,62,46,-74,53,-136,37])
	_p(0xa76644,[-171,-19,-154,-52,-69,-75,30,-69,101,-54,151,-22,130,18,56,43,-99,37])
	_p(0xfaa24d,[-161,-17,-146,-39,-48,-58,43,-54,95,-42,124,-16,118,19,-98,30])
	_p(0x8b4437,[-134,-10,-121,-28,-59,-40,44,-36,110,-24,101,8,12,38,-110,14])
	_p(0xe57f41,[-108,0,-88,-24,39,-26,94,-15,74,26,-43,37])
	# A chipped quarry wall, clinker piles and a loading conveyor.
	for i in 15:
		var x:=-166+i*22
		var y:=-42-absi(7-abs(i-7))*4
		_rect(0xffdf88,x,y,8+i%4*2,3)
	for pile in [[-118,9,27],[-92,10,38],[54,2,43],[94,7,32],[121,9,21]]:
		var x:int=pile[0]
		var y:int=pile[1]
		var w:int=pile[2]
		_p(0xffe1a3,[x-w,y,x,y-w,x+w,y])
		_p(0xc38872,[x-w,y,x,y-w,x-2,y-w/2,x+w/3,y])
	_kiln(-30,-13,.75)
	_kiln(12,2,1.)
	_at(476,227)
	_rect(IRON,-51,-37,68,43)
	_rect(0xbb4023,-40,-34,35,42)
	_rect(0xf2632b,-6,-36,21,45)
	for i in 3: _rect(CREAM,-36+i*10,-30,6,10)
	_l(CREAM,4,[-52,-36,-31,-45,17,-42,33,-33,-8,-34,-52,-36])
	_rect(IRON,-27,-12,16,23)
	_l(IRON,6,[-118,-3,-38,-50])
	_l(0xf5bc73,3,[-117,-7,-38,-54])
	for i in 3: _l(IRON,3,[-105+i*24,-9-i*14,-103+i*24,7])
	_l(IRON,4,[50,5,50,-61])
	_rotor(Vector2(50,-62),6,27,age*.46)
	for i in 3:
		var p:=Vector2(-139+i*7,-2-i*15)
		_rect(0x9a3830,p.x,p.y,6,15)
		_rect(CREAM,p.x,p.y,6,5)

func _kiln(x,y,s):
	_at(476+x,227+y,s)
	for i in 8:
		var t:=fmod(i/8.+age*.126,1.)
		h.draw_circle(Vector2(t*57,-123-59*t),9+16*t,Color("ffc58f",.68*(1.-t)))
	_p(0xffde92,[-25,0,-20,-57,-11,-90,-9,-128,11,-128,13,-83,20,-69,27,0])
	_p(0xb3755f,[-22,-8,-19,-57,-10,-86,-10,-128,3,-128,2,-80,-3,-58,-2,-8])
	_p(0x70343c,[-25,-7,-21,-56,-11,-88,-10,-128,-5,-128,-7,-84,-14,-55,-10,-12])
	for top in [-125,-101,-78]:
		_rect(0xb83d25,-11,top,24,10)
		_rect(0xff6d2c,3,top,10,10)
	_rect(IRON,-14,-129,28,5)
	for band in [-65,-41,-17]:
		_rect(IRON,-26,band,53,7)
		_rect(0x97352f,-24,band,47,3)
	_l(IRON,3,[16,-94,17,-31])
	_l(IRON,2,[22,-62,23,-7])

func _exchange():
	_at(792,341)
	_p(0xffc575,[-178,-10,-112,-79,57,-109,153,-69,157,8,18,45,-111,39])
	for row in 3:
		for i in 3:
			var x:=-105+i*76-row*13
			var y:=-64-i*8+row*25
			_p([0x8c766e,0xd69068,0x649390][(row+i)%3],[x,y,x+70,y-7,x+58,y+11,x-10,y+19])
			_l(0xffefb7,2,[x,y+2,x+70,y-6])
	_p(0xffebbd,[-128,5,-75,-42,-49,-11,-18,-24,4,6])
	_p(0xcd8672,[-128,5,-75,-42,-94,-14,-66,6])
	_p(0xffe9ab,[14,4,56,-38,68,-16,87,-47,121,2])
	_p(0xc37256,[47,6,87,-47,90,-35,74,-5,104,2])
	# Overhead recovery gantry. Paired rails frame the salt pans.
	for x in [-59,48]:
		_l(0x582a37,6,[x-19,6,x,-71,x+18,4])
		_l(0xed7130,3,[x-13,-6,x,-67,x+18,-2])
		_rect(IRON,x-23,1,45,7)
	_l(IRON,3,[-109,-68,-27,-113,86,-66])
	_rect(IRON,-30,-115,5,48)
	_rect(IRON,-108,-78,204,18)
	_rect(0xdd592d,-106,-78,202,12)
	_rect(CREAM,-106,-79,202,3)
	for i in 9:
		var x:=-106+i*22
		_p(0x63313a,[x,-75,x+17,-75,x+8,-67])
	_rect(0xb94123,18,-68,33,29)
	_rect(0xff9840,42,-67,10,27)
	_rect(IRON,21,-64,20,11)
	for x in [-10,0]: _l(IRON,2,[x,-66,x,-36])
	_rect(IRON,-16,-36,22,8)
	_l(IRON,4,[-7,-33,-8,-22,1,-22,2,-27])
	_l(IRON,3,[-49,-54,-51,-14])
	_l(IRON,3,[-43,-65,-43,-7])
	for i in 7: _rect(IRON,-52,-54+i*6,10,2)

func _lighthouse():
	_at(1101,230)
	_p(0x41747a,[-87,-20,-41,-35,88,-31,190,-38,193,119,140,107,116,65,39,31])
	_p(0x649591,[21,5,62,-17,221,-14,218,29,154,55,122,52,73,34])
	for i in 11: _rect(0xffc77f,96+i*47%94,-12+i*17%82,14+i%5*5,2)
	# Pier struts, collapsed breakwater and a warning beacon.
	_l(IRON,6,[70,4,132,-17,159,-17])
	for i in 6: _rect(IRON,74+i*16,-1-mini(19,i*5),4,19)
	_p(0x55293a,[-126,16,-121,-7,-91,-13,-56,-35,22,-34,64,-21,82,11,37,29,-6,25,-24,34])
	_p(0xa64b39,[-89,-13,-56,-35,26,-34,68,-16,69,5,44,16,37,3,-11,16,-58,8])
	_p(0xf49449,[-89,-13,-56,-35,26,-34,68,-16,32,-8,-40,-5])
	_rect(0x823735,-60,-38,52,30)
	_rect(0xf16430,-27,-41,25,38)
	_p(IRON,[-68,-39,-47,-56,-10,-55,4,-39,-21,-32])
	_rect(0xffbb61,-54,-29,11,7)
	_rect(CREAM,-35,-28,7,7)
	_p(CREAM,[-9,-9,-3,-106,30,-106,41,-11,21,-3])
	_p(0x9a655a,[-9,-10,-3,-108,14,-108,9,-5])
	for y in [-34,-80]:
		_p(0xd93f24,[-8,y,-5,y-24,32,y-24,36,y,20,y+4])
		_p(0x8e3031,[-8,y,-5,y-24,10,y-21,13,y+1])
	_rect(IRON,7,-21,10,15)
	_rect(IRON,11,-58,5,11)
	_rect(IRON,-10,-108,48,7)
	_rect(0xff9f38,0,-125,28,17)
	for x in [-1,9,26]: _rect(IRON,x,-125,3,18)
	_rect(0xffed99,13,-121,12,11)
	_p(IRON,[-7,-124,13,-140,31,-125])
	_l(IRON,2,[13,-140,13,-153])
	_dot(0xff8726,13,-151,3)
	if sin(age*.66)>0:
		h.draw_colored_polygon(_points([17,-116,183,-141,183,-113]),Color("ffdd93",.31*sin(age*.66)))
	_l(0xf9dc91,2,[66,16,85,15,97,9,121,10])
	_l(0xe7dcc3,2,[102,21,131,21,139,18,149,18])

func _water_main():
	_at()
	var wet:=_points([-20,394,46,358,168,359,244,355,303,309,323,255,372,241,476,245])
	var dry:=_points([476,245,590,244,637,271,652,321,708,356,792,359,882,350,936,296,952,268,986,244,1101,245])
	for path in [wet,dry]:
		h.draw_polyline(path,_tint(SHADE),23)
		h.draw_polyline(path,_tint(0xaa4a2d),17)
		h.draw_polyline(path,_tint(0xffad58),11)
		h.draw_polyline(path,_tint(0x81413c),7)
		if path==wet: h.draw_polyline(path,_tint(TEAL),6)
		for i in range(1,path.size()):
			var v:Vector2=path[i]-path[i-1]
			var u:=v.normalized()
			var n:=u.orthogonal()
			if i>1:
				var j:Vector2=path[i-1]
				_dot(IRON,j.x,j.y,14)
				_dot(0xe36637,j.x,j.y,10)
				_dot(0xffad59,j.x,j.y,6)
				_dot(IRON,j.x,j.y,3)
			var count:=roundi(v.length()/55)
			for k in count:
				var p:Vector2=path[i-1]+v*(k+.5)/count
				h.draw_line(p-n*13,p+n*13,_tint(IRON),10)
				h.draw_line(p-n*10,p+n*9,_tint(0x9c5850),5)
				h.draw_line(p-n*3,p+n*9,_tint(CREAM),5)
			if path==wet:
				var point:Vector2=path[i-1]+v*(.16+fmod(age*.6,.60))
				h.draw_line(point,point+u*9,h.CHALK,4)

func _route():
	var z:float=h.ui_zoom()
	h._space(Vector2(19,17),z)
	h._enamel(Rect2(19,17,266,55),h.BASE)
	h._drop(Vector2(49,43),h.AQUA)
	h.label(74,54,"THE WATER MAIN",28,h.CHALK,-1,h.heavy)
	h._stud(272,28)
	h._stud(272,60)
	h._space(Vector2(1261,17),z)
	h._enamel(Rect2(1004,17,120,50),h.BASE)
	h._star(Vector2(1028,41),14,true)
	h.label(1047,49,_star_count(h.app.profile.total_stars()),19,h.CHALK,71,h.heavy)
	h._key("resume",Rect2(1132,17,129,50),h.BASE)
	h.label(1132,50,"BACK",21,h.CHALK,129,h.heavy)
	for i in 4: _stop(i)
	_footer()

func _stop(i:int):
	var joint:Vector2=JOINTS[i]+Vector2(0,dy)
	h._space(joint,h.ui_zoom())
	var key:="stop"+str(i)
	var chosen:bool=i==h.app.stop
	var locked:=i>=2
	var x:=joint.x
	var y:=joint.y
	var r:=Rect2(x-121,y+21,242,64 if not locked else 49)
	var clickable:=Rect2(x-121,y-111,242,196)
	var hot:bool=not locked and h._register(key,clickable)
	var paint:Color=h.GOLD if chosen else (h.IRON if hot else h.BASE)
	h._enamel(r,paint)
	h.draw_circle(joint,24,h.DARK)
	h.draw_circle(joint,20,h.GOLD if chosen else h.IVORY if not locked else h.SUB)
	h.draw_circle(joint,16,h.BASE)
	if locked:
		_lock(joint)
		h.label(x-121,y+54,STOPS[i],21,h.SUB,242,h.heavy)
		return
	h.label(x-25,y+8,"%02d"%(i+1),19,h.GOLD if chosen else h.CHALK,50,h.heavy)
	var text:Color=h.STAMP if chosen else h.CHALK
	h.label(x-121,y+48,STOPS[i],22,text,242,h.heavy)
	var best:Dictionary=h.app.profile.best_for(i)
	for n in 3:
		if chosen: h.draw_circle(Vector2(x-95+n*21,y+65),11,h.STAMP)
		h._star(Vector2(x-95+n*21,y+65),8,n<best.stars)
	var result:="NO CLEAR"
	if best.stars: result="BEST %02d   /   %s"%[best.water,MODES[best.mode]]
	if best.stars:
		h._drop(Vector2(x-21,y+64),h.STAMP if chosen else h.AQUA)
		h.label(x-8,y+71,result,15,text,126,h.font)
	else:
		h.label(x-40,y+71,result,15,text,151,h.font)

func _lock(p:Vector2):
	h.draw_arc(p-Vector2(0,1),6,PI,TAU,12,h.SUB,3)
	h.box(p.x-8,p.y-2,16,11,h.SUB)
	h.draw_circle(p+Vector2(0,2),2,h.BASE)

func _footer():
	var z:float=h.ui_zoom()
	var w:=floorf(1280./z)
	var y:=515
	h._space(Vector2(0,720),z)
	h.box(0,y,w+1,205,h.INK)
	h.box(0,y,w+1,3,h.DARK)
	h.box(0,y+3,w+1,2,h.BRASS)
	var stop:int=h.app.stop
	var mode:int=h.app.mode
	var a:=roundf(.289*w)
	var b:=roundf(.726*w)
	for x in [a,b]:
		h.box(x,y+16,1,171,h.EDGE)
		h._stud(x,y+16)
		h._stud(x,y+187)
	h.label(28,y+42,STOPS[stop],25,h.IVORY,-1,h.heavy)
	h.label(28,y+67,"10 WAVES     /     %d WATER     /     160 SCRAP"%(15 if mode==2 else 20),17,h.SUB)
	var goals:=["Hold the depot","Keep at least 10 water","Save 20 wrecks" if stop==0 else "No leaks in wave 10"]
	for i in 3:
		h._star(Vector2(39,y+94+i*33),10,true)
		h.label(62,y+101+i*33,goals[i],20,h.CHALK,-1,h.book)
	var width:=b-a-40
	h.label(a+20,y+34,"DIFFICULTY",18,h.IVORY,-1,h.heavy)
	for i in 3:
		var r:=Rect2(a+20,y+46+49*i,width,41)
		var active:=mode==i
		var text:Color=h.STAMP if active else h.CHALK
		h._key("mode"+str(i),r,h.IRON,active)
		h.label(r.position.x+14,r.position.y+27,MODES[i],19,text,-1,h.heavy)
		var rule:String=RULES[i]
		h.label(r.position.x+118,r.position.y+27,rule,17,text,-1,h.book)
	h.label(b+21,y+34,"FITTING",18,h.IVORY,-1,h.heavy)
	var span:=w-b-48
	var fit:int=h.app.fitting
	h._key("shop",Rect2(b+21,y+46,span,62),h.IRON)
	_spanner(Vector2(b+53,y+77))
	h.label(b+89,y+72,"WORKSHOP",20,h.CHALK,-1,h.heavy)
	h.label(b+89,y+94,FITS[fit],17,h.IVORY)
	h._triangle(Vector2(w-52,y+76),8,h.CHALK)
	h._key("depart",Rect2(b+21,y+119,span,66),h.GOLD)
	h.label(b+21,y+162,"START RUN",27,h.STAMP,span-21,h.heavy)
	h._triangle(Vector2(w-65,y+151),11,h.STAMP)

func _spanner(p:Vector2):
	var d:=Vector2(11,-11)
	h.draw_line(p-d,p+d,h.IVORY,8)
	h.draw_circle(p-d,7,h.IVORY)
	h.draw_circle(p-d,3,h.IRON)
	h.draw_circle(p+d,10,h.IVORY)
	h.draw_line(p+d,p+d*1.84,h.IRON,9)

const NOTES:=[
	["Standard spill lasts 5 s in a 4 m radius.","Blue valves give 10 s in a 5.5 m radius.","Sorting tray prepays two wreck passes."],
	["50% more reach for half the time.","Road    /    6 m for 2.5 s","Blue valve    /    8.25 m for 5 s"],
	["Pickers need 1.5 s longer to hook","within range of a Sorting tray.","Its wrecks lose both prepaid passes."]
]

func _shop():
	var stars:int=h.app.profile.total_stars()
	h._fascia(Rect2(118,74,1044,572),"WORKSHOP",_star_count(stars))
	h.label(151,189,"Fit one part before departure. Swaps are free and you keep your stars.",21,h.CHALK,-1,h.book)
	for i in 3:
		_fitting(i,stars)
	h.label(152,605,"EQUIPPED     /     "+FITS[h.app.fitting],19,h.IVORY,-1,h.heavy)
	h.button("route",786,577,340,"BACK TO THE LINE",true)

func _fitting(i:int,stars:int):
	var x:=151+i*332
	var active:bool=h.app.fitting==i
	var locked:bool=stars<PRICE[i]
	var card:=Rect2(x,210,312,346)
	var hot:bool=not locked and h._register("fit"+str(i),card)
	h._enamel(card,h.IRON.lightened(.12) if hot else h.IRON)
	if active: h.slab(card.grow(-1),h.GOLD)
	h.slab(card.grow(-4),h.BASE)
	h.slab(Rect2(x+8,218,296,144),h.WELL)
	_blueprint(Vector2(x+156,290),i)
	h.label(x,395,FITS[i],25,h.CHALK,312,h.heavy)
	for j in 3:
		h.label(x,425+j*23,NOTES[i][j],18,h.PAPER,312,h.book)
	var button:=Rect2(x+11,493,290,51)
	h._enamel(button,h.WELL if locked else (h.GOLD if active else h.IVORY))
	if locked:
		_lock(Vector2(x+55,519))
		h.label(x,526,"UNLOCK AT %d STARS"%PRICE[i],19,h.SUB,312,h.heavy)
	else:
		h.label(x,526,"EQUIPPED" if active else "FIT PART",20,h.STAMP,312,h.heavy)
		if active:
			h.draw_polyline([Vector2(x+50,517),Vector2(x+57,524),Vector2(x+69,510)],h.STAMP,5)

func _blueprint(center:Vector2,id:int):
	# Isolate model coordinates. Restore the UI transform before placing hits.
	h.draw_set_transform_matrix(h._zone*Transform2D(0,center))
	_dot(0x453033,0,0,65)
	h.draw_arc(Vector2.ZERO,64,0,TAU,64,h.EDGE,2)
	for i in 24:
		var dir:=Vector2.from_angle(i*TAU/24)
		h.draw_line(dir*56,dir*64,h.EDGE,1)
	for side in [-1,1]:
		_l(0x684436,1,[93*side,0,132*side,0])
		for x in [100,110,120,130]: _rect(0x684436,x*side,-4,1,8)
		for y in [-59,59]: h._stud(134*side,y)
	match id:
		0: _gate()
		1: _split()
		2: _cable()
	h.draw_set_transform_matrix(h._zone)

func _wheel(x:int,y:int,r:int):
	_dot(IRON,x,y+3,r+5)
	_dot(0xb82d23,x,y+2,r+1)
	_dot(0xfe6732,x,y,r)
	_dot(SHADE,x,y,r-5)
	for i in 5:
		var v:=Vector2.from_angle(TAU*i/5-.3)
		h.draw_line(Vector2(x,y),Vector2(x,y)+r*v,_tint(0xe54e29),5)
	h.draw_arc(Vector2(x,y),r,-2.45,-.49,12,h.IVORY,2)
	_dot(0xe24924,x,y,8)
	h.nut(x,y,6,h.GOLD)

func _gate():
	# Cast iron sluice with a tall hand wheel and bolted inlet flanges.
	_rect(IRON,-100,6,200,36)
	_rect(0x794243,-99,8,194,31)
	_rect(0xc98252,-99,9,196,16)
	_rect(CREAM,-96,11,190,6)
	for x in [-96,-64,46,80]:
		_rect(IRON,x,0,16,47)
		_rect(0xb03421,x+2,2,10,40)
		_rect(0xfc6d30,x+3,4,10,19)
		_rect(CREAM,x+2,6,11,5)
		h.nut(x+7,34,5,h.IVORY)
	_rect(IRON,-31,-20,60,69)
	_rect(0x975044,-28,-16,52,62)
	_rect(0xf4a646,-18,-12,40,48)
	_rect(CREAM,9,-5,11,34)
	_rect(IRON,-36,-17,70,13)
	_rect(0xc44524,-33,-16,64,7)
	_wheel(0,-28,28)
	_dot(0x86332e,0,27,21)
	_dot(IRON,0,26,17)
	h._drop(Vector2(0,27),h.AQUA)

func _split():
	# Two forward-facing outlets on a common feed.
	for d in [-1,1]:
		var path:=[0,-53,0,-22,56*d,-22,74*d,-5,74*d,9]
		_l(IRON,32,path)
		_l(0x9c4b38,25,path)
		_l(0xec8342,18,path)
		_l(CREAM,5,[13*d,-27,57*d,-27,81*d,-8])
		_rect(IRON,74*d-21,-1,42,16)
		_rect(0xde4c26,74*d-20,1,39,9)
		_rect(CREAM,74*d-12,1,17,6)
		_p(0x4e9ca2,[61*d,15,86*d,15,116*d,42,86*d,38,47*d,49])
		_p(TEAL,[64*d,15,83*d,15,92*d,31,72*d,28,55*d,39])
		_l(0xc1faff,3,[68*d,16,65*d,25,57*d,30])
		_l(TEAL,2,[98*d,27,120*d,34])
		_l(0xfff5c9,3,[91*d,22,95*d,26])
	h.draw_arc(Vector2(0,14),23.+fmod(age*14,9.),.36,PI-.36,20,h.AQUA,2)
	_rect(IRON,-22,-58,44,13)
	_rect(0xffb442,-21,-56,41,7)
	_wheel(0,-14,27)
	h.draw_line(Vector2(-36,35),Vector2(36,35),h.AQUA,3)
	for d in [-1,1]: _l(TEAL,3,[27*d,28,37*d,35,27*d,42])

func _cable():
	# Safety winch, braided cable and a drop-forged hook.
	_rect(IRON,-101,24,119,20)
	_rect(0xb54224,-95,27,112,10)
	_rect(0xfa7530,-93,28,103,4)
	_rect(IRON,-93,-27,107,46)
	_rect(0x94502c,-83,-22,84,34)
	_rect(0xe99c30,-86,-21,79,21)
	for i in 9:
		var x:=-80+8*i
		_l(SHADE,3,[x,-23,x+4,14])
		_l(CREAM,3,[x+4,-20,x+6,-11])
	for x in [-96,-17]:
		_rect(IRON,x,-37,24,66)
		_rect(0xd84523,x+2,-32,18,54)
		_rect(0xff8340,x+4,-30,12,24)
		_rect(CREAM,x+5,-28,12,7)
		h.nut(x+10,5,8,h.IVORY)
	_l(IRON,12,[-7,-17,26,-17,51,-44,80,-44,90,-24,79,-10])
	_l(0xe08c34,6,[-7,-17,26,-17,51,-44,80,-44,90,-24,79,-10])
	_l(CREAM,2,[4,-19,25,-20,49,-46,78,-46])
	_rect(IRON,62,-17,31,18)
	_rect(0xfcaf34,64,-14,28,11)
	_l(IRON,19,[78,-4,78,28,67,40,47,38,37,26,41,12])
	_l(0xb3a79a,13,[78,-4,78,28,67,40,47,38,37,26,41,12])
	_l(0xfff1c9,4,[74,3,74,23,64,35,49,33,42,25])
	_p(0xffe8bb,[35,18,46,7,48,18])

func badge(hud):
	var stars:int=hud.app.profile.total_stars()
	if not stars: return
	hud._space(Vector2(1230,675),hud.ui_zoom())
	hud._enamel(Rect2(924,565,306,110),hud.BASE)
	hud.label(944,591,"CAMPAIGN",18,hud.GOLD,-1,hud.heavy)
	hud.label(1116,591,_star_count(stars),18,hud.GOLD,94,hud.heavy)
	hud.box(944,600,264,1,hud.EDGE)
	for i in 2:
		var best:Dictionary=hud.app.profile.best_for(i)
		hud.label(944,625+31*i,STOPS[i],18,hud.CHALK,-1,hud.font)
		for n in 3:
			hud._star(Vector2(1135+n*29,618+31*i),11,n<best.stars)

func _star_count(value:int)->String:
	return "1 STAR" if value==1 else "%d STARS"%value
