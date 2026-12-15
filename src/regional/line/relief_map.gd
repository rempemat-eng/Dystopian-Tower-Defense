extends "res://src/route.gd"
## Printed survey, north up. The cast plates and the feeder pipe share
## the same centres as the picking areas. No texture scale changes.
const P:=[Vector2(115,449),Vector2(192,243),Vector2(524,264),Vector2(611,422),Vector2(342,364),Vector2(406,536),Vector2(772,545),Vector2(773,222)]
const RUNS:=[
	[115,449,104,428,103,366,128,329,183,304,192,243],
	[192,243,249,229,276,203,399,204,447,237,524,264],
	[524,264,563,312,603,331,609,375,611,422],
	[611,422,511,426,484,396,461,369,342,364],
	[342,364,365,387,365,461,406,536],
	[406,536,500,548,538,515,698,517,772,545],
	[772,545,839,518,853,428,819,381,822,302,773,222]]
var origin:=Vector2.ZERO
var factor:=1.
var ref:=Vector2.ZERO

func _at(x:=0.,y:=0.,scale:=1.,height:=1.):
	h.draw_set_transform(origin+(Vector2(x,y)-ref)*factor,0.,Vector2(scale,scale*height)*factor)

func _patch(c:Color,coords:Array):
	Illustration.silhouette(h,_points(coords),c)

func _slope(head:Array,tail:Array,c:Color,levels:int,ink:Color):
	var ridge:=_points(head)
	for i in range(levels,0,-1):
		var line:=PackedVector2Array()
		for j in ridge.size():
			var p:=ridge[j]
			var delta:=Vector2(tail[0],tail[1])*(.81+.18*sin(j*2.7+.8))*i
			line.append(p+delta+Vector2(sin(i*3.1+j),cos(i*.71+j*1.8))*i*.61)
		h.draw_polyline(line,ink,1.2,true)
	Illustration.silhouette(h,ridge,c)

func _peak(x,y,width,height,rock:int,lit:int,snow:bool):
	origin=Vector2(x,y)
	h.draw_set_transform(origin,0,Vector2(width/100.,height/66.))
	_p(rock,[-62,0,-36,-24,-30,-24,-5,-65,9,-49,17,-48,27,-30,35,-28,57,-2,18,-8,-4,4,-28,-6])
	_p(lit,[-62,0,-36,-24,-30,-24,-5,-65,-11,-32,-20,-27,-31,-10,-36,-17])
	_p(lit,[-6,-18,5,-46,15,-42,19,-33,13,-37,5,-34])
	if snow:
		_p(0xd7dfd9,[-30,-24,-5,-65,10,-49,16,-48,23,-35,4,-48,1,-39,-8,-49,-10,-39,-17,-34,-24,-24])
	for j in 3:_l(rock,1.15,[-56+j*8,-2,-67+j*9,7+j])
	h.draw_set_transform(Vector2.ZERO,0)

func _land():
	var rng:=RandomNumberGenerator.new()
	rng.seed=603192
	_rect(0xa77450,0,0,910,660)
	# Erosion on a clay bench and the pale evaporator bed to the east.
	_slope([-20,319,70,251,87,184,137,127,274,88,316,56,346,0,-20,0], [7,8],Color("84553f"),7,Color("d79a643f"))
	_slope([208,661,209,575,264,508,245,450,208,429,214,388,180,363,164,389,136,499,75,527,0,542,0,661],[6,-5],Color("83513c"),7,Color("643a3367"))
	_patch(Color("be9168"),[214,71,396,77,439,179,391,202,318,234,293,195,256,195,236,122])
	_slope([354,73,548,70,632,150,619,237,553,298,510,296,467,319,441,269,387,250,409,184],[8,4],Color("c5a484"),5,Color("efd5aa65"))
	for i in 56:
		var pos:=Vector2(rng.randf_range(12,560),rng.randf_range(91,620))
		for j in rng.randi_range(2,5):
			var a:=pos+Vector2(j*4,j*6)
			h.draw_polyline([a-Vector2(24,-9),a,a+Vector2(16,-4)],Color("523d3742"),1.,true)
	_slope([471,50,932,47,933,281,895,296,859,278,825,313,751,276,686,281,674,254,622,250,567,182,551,147,495,128],[-4,9],Color("677e87"),4,Color("504c496a"))
	_patch(Color("92a5a3"),[540,55,941,55,930,258,851,231,820,264,742,215,731,192,658,208,643,170,563,140])
	# The berth sits inside a tidal inlet. The south-west pier is
	# connected to the intake by the same route the tanker will take.
	var edge:=[922,258,885,320,836,354,800,336,759,349,749,372,663,384,657,418,674,442,650,479,592,480,592,505,564,520,556,565,481,593,479,661,923,662]
	_slope(edge,[-8,-5],Color("295258"),4,Color("d3c8a060"))
	_patch(Color("3c6667"),[922,304,887,339,827,373,742,393,678,408,698,443,669,494,607,501,578,541,569,595,520,623,911,661])
	for j in 8:
		var y:=374+33*j
		h.draw_polyline([Vector2(816-j*19,y+14),Vector2(856-j*18,y+3),Vector2(934,y-2)],Color("b3cec535"),1.1,true)
	for i in 176:
		var y:=rng.randf_range(370,640)
		var x:=rng.randf_range(814-(y-370)*.76,924)
		h.box(x,y,rng.randf_range(3,23),1.,Color("bad2c039"))
	for p in [[59,245,64,58],[110,201,84,67],[296,171,80,47],[342,176,92,82],[384,199,56,51],[191,530,68,42],[244,554,73,66],[306,573,78,40]]:
		_peak(p[0],p[1],p[2],p[3],0x734638,0xcc8a58,false)
	for p in [[614,206,74,61],[672,184,98,102],[711,215,73,78],[877,233,97,92],[835,186,85,66],[610,151,50,44]]:
		_peak(p[0],p[1],p[2],p[3],0x465560,0xabbab2,true)
	# A narrow chalk wash drains behind the mill.
	var run:=[290,98,278,167,251,194,251,273,206,302,215,338,264,380,303,380,340,422,333,442,372,492,445,499,493,533,539,542,570,557]
	_l(0xcba37b,10,run)
	_l(0x8b7658,6,run)
	_l(0x6d8680,3,run)
	for i in 8400:
		h.box(rng.randf_range(12,910),rng.randf_range(75,653),rng.randf_range(.5,2.7),.8,Color("29292c27") if i%2 else Color("f9e8cc24"))
	for i in range(9,906,87):
		h.draw_line(Vector2(i,70),Vector2(i,652),Color("272b3030"),.8,true)
	for j in range(98,660,87):
		h.draw_line(Vector2(8,j),Vector2(915,j),Color("272b3030"),.8,true)

func _conduit(book):
	for i in RUNS.size():
		var path:=_points(RUNS[i])
		var filled:bool=book.cleared(i)
		h.draw_polyline(path,_tint(0x483c34),12.,true)
		h.draw_polyline(path,_tint(0xe8c087),9.,true)
		h.draw_polyline(path,_tint(0x313b36),6.,true)
		if filled:h.draw_polyline(path,_tint(0x94d7bd),3.,true)
		for k in range(1,path.size()):
			var p:=path[k].lerp(path[k-1],.57)
			var v:=path[k].direction_to(path[k-1])
			var u:=v.orthogonal()
			h.draw_line(p-u*6,p+u*6,_tint(IRON),5,true)
			h.draw_line(p-u*5,p+u*5,_tint(0xc08d5c),2,true)

func _house(x,y,w,roof:int):
	_rect(0x342e30,x,y-49,w,49)
	_p(roof,[x,y-49,x+21,y-73,x+w+18,y-73,x+w,y-49])
	_p(0x4a4241,[x+w,y,x+w,y-49,x+w+18,y-73,x+w+18,y-12])
	_rect(0xceb489,x+4,y-47,w-8,3)
	for j in range(9,w-7,15):_rect(0xdaa060,x+j,y-37,9,10)
	_rect(IRON,x+10,y-21,18,21)

func _boiler(x,y):
	_rect(0x262c33,x,y-111,26,111)
	_rect(0x965641,x+2,y-101,18,85)
	for i in 4:_rect(0xd0b88b,x+1,y-97+i*26,24,7)
	_rect(0x1c252d,x-3,y-112,32,11)
	for i in 6:Illustration.disc(h,Vector2(x+14+i*8,y-123-i*6),6+i*1.5,Color("dee0cd",.48-.065*i))

func _branch(i:int):
	_p(0x473f39,[-153,12,-98,-37,17,-56,121,-20,149,12,48,49,-77,41])
	if i==2:
		_p(0x315155,[-116,-33,79,-31,136,9,-67,22])
		for j in 3:_l(0xc98852,4,[-102+55*j,-46,-51+55*j,19])
		for k in [-92,73]:
			_rect(IRON,k,-98,12,111)
			_rect(0xb76142,k+3,-96,6,94)
			_l(IRON,7,[k-21,5,k+6,-96,k+27,3])
		_l(IRON,12,[-92,-96,87,-96])
		_l(0xeeb872,5,[-86,-101,83,-101])
		_l(0x232d33,3,[-47,-89,-47,-60,-21,-60,-21,-89])
		_p(0xb58b51,[-92,-58,78,-58,98,-36,-66,-36])
		_l(IRON,6,[-67,-36,98,-36])
		_l(0xead09b,3,[-89,-58,79,-58])
		for k in 6:_l(0x644231,2,[-69+k*22,-57,-54+k*22,-39])
		_rect(0x7b4730,-11,-92,32,23)
		_rect(0xe5ad54,-6,-89,21,12)
		_l(0x463431,3,[8,-70,8,-63,18,-63,18,-70])
		for j in 2:
			var x:=-86+j*48
			_dot(IRON,x,0,21)
			_dot(0xb57342,x,0,15)
			_dot(0x453832,x,0,6)
	elif i==3:
		_boiler(-94,-43)
		_boiler(-52,-17)
		_house(-119,-7,148,0x874339)
		for k in 3:_house(-53+k*45,17,44,0xb36248)
		for j in 3:
			_rect(0x8a634c,62+24*j,-21,24,20)
			_dot(0xdfc194,74+j*24,-3,11)
			_dot(0x3b3833,74+j*24,-3,4)
			_l(0x463431,3,[63+24*j,-22,63+24*j,-9])
		_l(IRON,6,[61,10,145,10])
		_rect(0x693c31,-45,-57,21,16)
		_rect(0xe7b562,-42,-54,15,7)
	elif i==6:
		_p(0x1a383d,[-168,-8,-109,-43,147,-12,89,29,-126,22])
		_l(0x342a2a,14,[-76,8,-57,-92,-9,-89,13,14])
		_l(0xc56c45,7,[-76,8,-57,-92,-9,-89,13,14])
		_l(IRON,8,[-37,-142,-51,-89,135,-63,-37,-142])
		_l(0xd79c4b,6,[-38,-143,-50,-92,134,-63])
		_rect(0x8c463b,-79,-83,68,49)
		for k in 7:_rect(0x683a31,-75+k*8,-80,3,43)
		_l(0xe39154,3,[-80,-83,-15,-83])
		_l(0x935f35,3,[-29,-138,4,-81,10,-121,46,-75,55,-101,85,-71])
		_rect(0xe3b563,-24,-83,32,31)
		_rect(0x26393d,-20,-78,25,17)
		_l(0x354042,3,[113,-67,113,-29,121,-29,121,-67])
		_p(IRON,[7,-18,160,-27,136,11,27,20])
		_l(0xc95742,7,[18,-8,149,-16])
		_rect(0xdfd3ba,25,-49,37,31)
		_rect(IRON,29,-43,27,9)
		_rect(0x854a38,31,-67,12,18)
		_rect(IRON,30,-68,14,5)
		for k in 3:_rect(0xa46143,70+21*k,-30,18,9)
	else:
		_boiler(-70,-38)
		_house(-52,5,123,0xe8e8d3)
		_l(0x313942,4,[-101,-129,-88,9,-126,9,-101,-129])
		for k in [-121,-109]:_rect(0x282f33,k,-95,37,5)
		for x in [-76,48]:
			_rect(0x6c6870,x,-45,55,61)
			_rect(0x42444b,x,-45,21,61)
			for y in [-32,2]:_rect(0xca864b,x,y,55,5)
			_p(0xe8e6d6,[x-2,-45,x+24,-57,x+57,-45])
			_l(0xaba7a2,3,[x+40,-44,x+40,13])
			_l(0x353941,3,[x+8,-44,x+8,16])
			for j in 6:_rect(0x999896,x+6,-37+j*8,10,2)
		_l(0x535055,4,[-102,-115,-75,-88,-47,-78,2,-74])

func print_chart(canvas,book):
	h=canvas
	age=2.1
	_land()
	_conduit(book)
	for i in P.size():
		ref=Vector2.ZERO
		origin=P[i]-Vector2(0,11)
		factor=.466
		_at()
		match i:
			0:
				ref=Vector2(168,340)
				_pass()
			1:
				ref=Vector2(476,227)
				_cut()
			2:
				ref=Vector2(792,341)
				factor=.391
				_exchange()
			3:
				ref=Vector2(1101,230)
				_lighthouse()
			_:
				_branch([0,1,4,5,2,3,6,7][i])
	h.draw_set_transform(Vector2.ZERO,0)
	h=null
