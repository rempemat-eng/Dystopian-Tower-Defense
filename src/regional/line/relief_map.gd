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
	_grid(rng)

func _grid(rng:RandomNumberGenerator):
	for i in 8400:
		h.box(rng.randf_range(12,910),rng.randf_range(75,653),rng.randf_range(.5,2.7),.8,Color("29292c27") if i%2 else Color("f9e8cc24"))
	for i in range(9,906,87):
		h.draw_line(Vector2(i,70),Vector2(i,652),Color("272b3030"),.8,true)
	for j in range(98,660,87):
		h.draw_line(Vector2(8,j),Vector2(915,j),Color("272b3030"),.8,true)

func _conduit(book,runs:Array,source:int,count:int):
	for i in mini(runs.size(),count-source-1):
		var path:=_points(runs[i])
		var filled:bool=book.cleared(source+i)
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

# Second fold. Keep the outlet of the northern railhead visible at the
# western edge. The ticket and the landmark use the same surveyed point.
const BACK:=[Vector2(147,353),Vector2(351,234),Vector2(524,457),Vector2(763,309)]
const EXTENDED:=[Vector2(113,288),Vector2(305,237),Vector2(518,278),Vector2(745,200),Vector2(750,406),Vector2(543,531),Vector2(322,405),Vector2(267,550)]
const RETURN_RUNS:=[
	[0,218,69,218,103,243,101,304,147,353],
	[147,353,269,349,300,313,303,265,351,234],
	[351,234,425,252,429,271,425,327,413,359,413,402,480,459,524,457],
	[524,457,612,460,656,419,660,378,711,324,763,309]]
const LONG_RUNS:=[
	[0,218,40,218,71,249,113,288],[113,288,178,301,206,293,249,199,305,237],
	[305,237,368,220,397,222,436,278,518,278],[518,278,579,295,638,250,671,203,745,200],
	[745,200,820,231,833,309,795,374,750,406],[750,406,768,510,618,537,543,531],
	[543,531,449,508,418,424,322,405],[322,405,270,419,266,477,267,550]]

static func site(index:int,count:int)->Vector2:
	if index<P.size():return P[index]
	return (BACK if count<=12 else EXTENDED)[index-P.size()]

func _return_land(long_line:bool):
	_rect(0xad7c59,0,0,911,660)
	_slope([0,540,56,472,80,464,116,433,176,442,193,488,244,504,334,491,348,527,310,616,293,667,0,667],[6,-9],Color("89503f"),9,Color("733d3963"))
	_slope([0,196,71,184,91,148,135,135,190,148,258,110,258,0,0,0],[4,9],Color("70433b"),9,Color("f3be7851"))
	_slope([143,73,290,136,288,170,254,177,229,227,244,250,331,299,435,288,442,231,499,212,530,74],[4,7],Color("76625a"),7,Color("503b3748"))
	for i in [0,1,3,4,6]:
		for j in 3:_l(0x967868,5,[257+i*19+j*9,160+j*35,269+i*19+j*9,185+j*35])
	_slope([377,660,395,562,355,523,389,402,417,395,466,317,547,258,552,169,616,108,778,124,733,608,600,665],[-6,-4],Color("d1af82"),9,Color("ebd5ab3e"))
	for pan in [[412,508,449,488,482,551,438,567],[451,371,523,344,550,394,479,423],[560,423,602,405,620,459,581,475],[468,486,525,464,565,542,510,565]]:
		_slope(pan,[3,1],Color("e0c699"),2,Color("f1d699c7"))
	var shore:=[673,32,624,84,646,150,711,208,675,272,639,293,647,381,608,403,624,441,676,451,674,484,579,604,513,666]
	_slope(shore+[914,666,914,32],[-6,-1],Color("376268"),6,Color("31717760"))
	_l(0xa2b69c,2,shore)
	var rng:=RandomNumberGenerator.new()
	rng.seed=604709
	for j in 120:
		var x:=rng.randi_range(728,868)
		var y:=rng.randi_range(78,638)
		h.box(x,y,rng.randf_range(4.,26.),1.,Color("d5ebd629"))
	for peak in [[130,171,48,37],[82,178,72,53],[60,412,38,35],[274,519,68,43],[186,505,84,51],[223,526,42,38],[306,489,39,33]]:
		_peak(peak[0],peak[1],peak[2],peak[3],0x693a2f,0xb96842,false)
	if long_line:_headwaters()
	_grid(rng)

# Survey marks on the final approach to town. Violet shade in the streets,
# warm rock at the head spring, glacial blue and a reed-lined wash basin.
func _headwaters():
	_slope([0,664,0,463,85,437,133,451,169,436,260,471,316,516,345,548,367,664],[3,-5],Color("544651"),5,Color("7e5b5249"))
	for j in range(8):
		var p:=132+j*24
		_l(0x6d5351,3,[p,483+j*6,p-28,545+j*6,p-51,555+j*7])
	for j in range(4):
		_l(0x6c5554,3,[86-j*7,471+j*30,306-j*7,539+j*30])
	_slope([103,385,138,353,212,369,242,326,285,339,335,303,393,309,419,352,498,380,443,444,354,434,302,478,237,449,167,454],[-6,5],Color("a85c42"),5,Color("8c463556"))
	_slope([297,662,342,566,430,503,510,487,568,448,618,464,674,513,734,544,787,667],[-3,-5],Color("96acb0"),5,Color("cfdbcc47"))
	_slope([576,418,636,371,660,322,692,343,734,337,759,317,791,323,814,341,830,337,834,328,913,348,914,559,823,544,789,514,687,493,659,436],[-3,5],Color("737f5b"),5,Color("a3c99e47"))
	for ridge in [[481,604,86,42],[561,607,123,52],[632,576,124,87],[699,595,96,53],[411,580,89,50]]:
		_peak(ridge[0],ridge[1],ridge[2],ridge[3],0x425764,0x667782,true)
	for shelf in [[209,350,52,30],[386,358,65,43],[418,371,47,50],[317,460,69,39]]:
		_peak(shelf[0],shelf[1],shelf[2],shelf[3],0x6d3933,0xc4734b,false)
	for j in 6:
		var y:=j*17
		h.draw_polyline(_points([644,412+y*.29,723,404+y*.54,782,400+y*.61,881,362+y]),Color("b9b78270"),1.5,true)
	_l(0x536c6c,14,[797,325,762,359,792,398,810,456,884,470,911,518])
	_l(0x82a69b,3,[797,325,762,359,792,398,810,456,884,470,911,518])

func _return_stop(i:int):
	_p(0x413934,[-147,13,-105,-27,-45,-39,94,-34,151,18,76,38,-72,39])
	match i:
		8:
			# Flume, pressure break and the siphon's flywheel.
			_house(8,4,92,0xd2a058)
			for x in [-97,-65,-33]:
				_l(0x353433,11,[x,-67,x,-2])
				_l(0xcc9357,3,[x-2,-62,x-2,-5])
			_l(0x303238,25,[-145,-72,0,-72,20,-55,52,-55,80,-30,80,6])
			_l(0x53837c,17,[-144,-74,-2,-74,19,-58,54,-58,83,-31,83,10])
			for x in [-136,-74,-17]:_rect(0x2c4443,x,-88,7,29)
			_rect(0x292928,-87,-8,88,19)
			_dot(0x352929,-46,-51,52)
			_dot(0xba6842,-46,-51,44)
			_dot(0x57322a,-46,-51,37)
			for k in 8:
				var p:=Vector2.from_angle(k*PI/4)*40.
				_l(0xce8044,6,[-46,-51,p.x-46,p.y-51])
			_dot(0xe8ae62,-46,-51,14)
			_dot(IRON,-46,-51,8)
		9:
			# Ward signs face both streets on the clinic block.
			for house in [[-93,66,103],[-33,93,146],[45,63,80]]:
				var x:int=house[0]
				var w:int=house[1]
				var top:int=-house[2]
				_rect(0x292f35,x,top,w,-top+9)
				_rect(0x594740,x+23,top,w-23,-top+8)
				_rect(0x977269,x-3,top,w+6,8)
				for j in range(top+18,-6,21):
					for k in range(x+7,x+w-10,17):_rect(0xdda669 if (j+k)%3 else IRON,k,j,8,11)
			_rect(0xe5d9b8,-12,-125,49,43)
			_rect(0x9a4035,-4,-109,33,11)
			_rect(0x9a4035,7,-119,11,32)
			_house(-73,8,94,0x618f84)
			_l(IRON,5,[-115,8,-115,-39,-31,-39,-31,5])
		10:
			_house(-54,10,137,0xb77149)
			_l(IRON,8,[-126,0,-94,-151,-62,0])
			for j in 4:
				var x:=6+j*6
				var y:=-128+j*32
				_l(0x453836,5,[-94-x,y,-94+x,y,-94-x-6,y+32])
			_l(0x27282a,4,[-94,-147,-33,-135])
			_p(0xbe5732,[-83,-159,-30,-139,-32,-126,-86,-135])
			_l(CREAM,8,[-72,-155,-75,-133])
			_l(CREAM,5,[-52,-146,-55,-130])
			_l(IRON,5,[49,-68,49,-116,16,-109,82,-124])
			for x in [16,82]:_dot(0x413532,x,-105-.23*x,11)
			for j in 3:
				_rect(0x5d7270,62+20*j,-25,17,30)
				_rect(0xe4c591,62+20*j,-17,17,5)
		11:
			_p(0x1d4b56,[-157,1,-18,-40,164,-15,105,35,-86,39])
			# Both chain posts are set into timber piers.
			for x in [-160,92]:
				_rect(0x51433c,x,-15,66,17)
				_rect(0xad885d,x,-15,66,5)
				for k in 4:_rect(IRON,x+4+k*16,-18,6,37)
			for y in [17,25]:
				_l(0x698d81,2,[-135,y,-76,y-3,-32,y+3])
				_l(0x698d81,2,[5,y+3,65,y,113,y-5])
			for x in [-126,104]:
				_rect(IRON,x,-99,20,104)
				_rect(0x97533e,x+5,-97,10,94)
				for y in [-98,-80,-38]:_rect(CREAM,x,y,20,8)
			_l(0x283138,5,[-115,-90,-70,-76,5,-69,59,-75,115,-90])
			_l(0x202530,15,[-151,6,-89,-2,-11,10,82,-1,157,4])
			_p(0x222b30,[-109,-24,113,-24,87,13,-85,15])
			_l(0xc36743,9,[-95,-11,96,-11])
			_rect(0xe2cfa6,-58,-54,115,29)
			_rect(0x344a4f,-47,-48,92,14)
			for j in 5:_rect(0xbba97a,-33+j*17,-48,4,14)
			_l(0xcba758,3,[-100,-25,-100,-46,-58,-46])
			_l(0xcba758,3,[56,-46,98,-46,98,-25])
			for k in [-82,73]:_rect(0xcba758,k,-46,3,21)
			_rect(0xe0cba2,-12,-86,42,30)
			_rect(0x32474f,-5,-82,28,12)
			_rect(IRON,-36,-96,18,42)
			_rect(0xb35538,-36,-86,18,10)

		12:
			# Sluice gates, paired filter beds and one narrow catwalk.
			_p(0x546049,[-153,-19,-83,-91,101,-109,160,-25,126,14,-119,31])
			_house(-35,-52,92,0xac8264)
			for x in [-130,12]:
				_p(0xb3a57b,[x,12,x+22,-69,x+127,-69,x+107,12])
				_p(0x244b4b,[x+10,2,x+28,-60,x+118,-60,x+100,2])
				for k in 4:
					var y:=-55+14*k
					_l(0x488079,3,[x+34-k*4,y,x+94,y])
				for k in 4:
					var px:int=x-9+6*k
					_l(0x343728,4,[x,6,px,-15-k%3*9])
					_dot(0xb28042,px,-15-k%3*9,3)
			_l(IRON,11,[8,-76,-10,14])
			_l(CREAM,4,[7,-74,-11,14])
			_l(0x343126,11,[-65,-53,-65,-83,82,-83,82,-40])
			_l(0xbb783b,5,[-65,-53,-65,-84,83,-84,83,-40])
			_dot(0xb95735,-32,-82,12)
			_dot(0x383533,-32,-82,7)
		13:
			# Oil-fired shed above a snow gallery, one turnout in sunshine.
			_p(0xb7cbd0,[-151,-37,-86,-79,14,-82,117,-113,165,-23,130,28,-124,26])
			_boiler(45,-32)
			_house(-42,-47,102,0xf1e6cf)
			_p(0x34414a,[-137,-51,-53,-70,125,-46,120,19,-122,19])
			_p(0xf1e8d6,[-147,-54,-65,-78,140,-58,128,-35,-125,-35])
			for x in [-127,-78,-29,20,69]:
				_rect(0x1f2e35,x,-28,39,41)
				_rect(0xa27f58,x,-31,7,46)
				_l(0xd5ac71,4,[x,-10,x+21,-30,x+36,-21])
			_l(0xc66d3f,6,[-137,-32,125,-32])
			_rect(0xf5ebd7,-140,14,265,6)
		14:
			# The pump gate, the camp and quarry rails, the travelling lamp.
			_house(-122,8,68,0xbe804b)
			_house(16,5,78,0x64878e)
			_l(0x312d2a,10,[-148,8,-148,-16,-51,-16,-42,-35,64,-35,87,-12,139,-12,139,9])
			_l(0xc16f43,5,[-148,8,-148,-18,-51,-18,-42,-36,64,-36,87,-14,139,-14,139,9])
			_l(IRON,8,[-57,12,-29,-123,6,12])
			for k in 4:
				var x:=9+k*5
				var y:=-98+k*29
				_l(0x4d4033,5,[-29-x,y,-29+x,y,-29-x-6,y+29])
			_p(0xd39a5b,[-34,-131,-128,-75,-91,-45,-34,-110])
			_rect(IRON,-52,-149,39,28)
			_rect(0xffdc96,-54,-146,9,22)
			_rect(CREAM,-39,-124,14,9)
			_l(0x322f2a,6,[91,8,91,-85,122,-85,122,11])
			_rect(0x9f5231,94,-83,23,12)
		15:
			# Dusk at the two taps. Both feed from the same gravity tank.
			_dot(0xe6a157,62,-91,39)
			_house(-139,4,78,0x53646a)
			_house(37,6,85,0x434f55)
			for side in [-1,1]:
				_l(IRON,10,[side*41,12,side*23,-83,side*15,12])
				_l(0xb48352,5,[side*40,9,side*23,-84])
				_l(0x272b2a,9,[side*22,-75,side*22,-32,side*95,-32,side*95,9])
				_l(0x9eb4a7,4,[side*22,-75,side*22,-33,side*95,-33,side*95,7])
				_l(IRON,5,[side*128,6,side*128,-86,side*114,-86])
				_dot(0x914632,side*114,-80,13)
				_rect(0xffcc72,side*114-6,-86,12,14)
			_rect(0x24373c,-50,-131,100,61)
			_rect(0x508077,-42,-131,58,61)
			for y in [-130,-106,-79]:_rect(0xc18857,-53,y,106,6)
			_p(0x393a3e,[-56,-131,-2,-158,55,-131])
			_p(0xc6844f,[-56,-131,-2,-158,-17,-131])
			_rect(0x3a3830,-13,-153,19,8)
			_l(IRON,3,[25,-128,25,-72])
			_l(IRON,3,[37,-128,37,-72])
			for j in 6:_rect(CREAM,25,-123+j*8,12,3)

func print_chart(canvas,book,first:=0,count:=8):
	h=canvas
	age=2.1
	if first:
		_return_land(count>12)
		_conduit(book,RETURN_RUNS if count<=12 else LONG_RUNS,first-1,count)
	else:
		_land()
		_conduit(book,RUNS,0,count)
	for i in range(first,mini(first+P.size(),count)):
		ref=Vector2.ZERO
		origin=site(i,count)-Vector2(0,11)
		factor=.565 if first and count<=12 else .466
		_at()
		if first:
			_return_stop(i)
			continue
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
