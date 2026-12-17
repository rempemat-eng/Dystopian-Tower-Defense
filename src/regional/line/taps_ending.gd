extends "res://src/ending.gd"
## The illustration on the second sheet of the line. The harbour keeps its
## three original plates. All strokes are drawn to the native canvas.
const LINE:=["KILOMETRE ZERO","TAP STREET  /  EAST PUMP","FIRST DRAW  /  CLINIC"]
const VOICE:=["“You should have pressure on both lines.”","“Hang on. Still getting air.”","“Send the next can down.”"]
const WINE:=0x66384b
const DUSK:=0x383150
const COPPER:=0xbb6244
const RUST:=0x8c4439
const WATER:=0x44c4bd
const ENAMEL:=0x246c78
const BRASS:=0xeb9951
const BONE:=0xffdfa0

func _draw():
	var horizon:float=[236.,290.,199.][mini(page,2)]
	var t:=age+page*PAGE_SECONDS
	_at()
	draw_rect(Frame.bounds(),_c(INK))
	_gradient(-Frame.extra,0.,_c(INK),_c(0x29203e))
	_gradient(0,horizon+60,_c(0x29203e),_c(0xff9c5c if page==0 else 0xffbd70))
	_gradient(horizon+60,720,_c(0xffb667),_c(WINE))
	_town(t,horizon)
	if page==0:_headworks(age)
	elif page==1:_market(age)
	else:_porter(age+(PAGE_SECONDS if page==CREDITS else 0.))
	_at()
	if page==CREDITS:_credits()
	else:_call()
	_navigation()
	var shade:=1.-smoothstep(0.,.25,age)
	if page<CREDITS:shade+=smoothstep(PAGE_SECONDS-.28,PAGE_SECONDS,age)
	if shade>0.:draw_rect(Frame.bounds(),_c(INK,shade))

func _call():
	_gradient(485,668,_c(INK,0.),_c(INK,.93))
	_gradient(668,720,_c(INK,.93),_c(INK))
	for i in 7:
		var length:float=6.+(6.+6.*sin(i*2.48))*absf(cos(i*.74+age*6.))
		_r(WATER,58+i*5,610-length*.5,3,length)
	_text(106,617,tr(LINE[page]),20,BUTTER)
	_text(54,670,tr(VOICE[page]),45,LIGHT)

func _town(t:float,y:float):
	var sx:float=[927.,830.,765.][mini(2,page)]
	var sy:float=y+14.-minf(25.,t)
	_glow(0xff8738,sx,sy,584,421,.79)
	_glow(BONE,sx,sy,290,255,.8)
	_o(0xffeda6,sx,sy,64. if page==0 else 85.)
	_o(LIGHT,sx,sy,58. if page==0 else 80.)
	_wisps(t,25.,175,BONE)
	_birds(t,517,y-81,COAL)
	for i in 4:
		var level:=y+40.+i*53.
		var land:int=[0xc16958,0x9d5451,0x754053,0x523247][i]
		var ridge:Array=[0,720]
		for j in 25:
			var v:=level+18.*sin(1.73*j+i)+36.*cos(.41*j+i)
			ridge.append_array([54*j,v,54*j+27,v-1.-(j*47)%17])
		ridge.append_array([1324,720])
		_p(land,ridge)
		for j in 15:
			var x:=float((103*j+i*211)%1380-62)
			var r:=level+21.-((31*j+i*33)%64)
			var w:=43.+(j*23+17*i)%64
			_r(land,x,r,w,103)
			_r(land,x-3,r-6,w+5,5)
			if j%4==i:
				_r(land,x+4,r-23,5,23)
				_l(land,1,[x+6,r-50,x+6,r-23])
			for k in 3:
				_r(0xffd98c,x+7+k*11,r+8,5,8,.68 if (k+j)%4==0 else .09)
	for i in 5:_house(23+i*289,y+260+(i*59%70),2.4 if i%2 else 1.67,WINE,.74)
	_at()

func _headworks(t:float):
	_catenary(Vector2(-40,53),Vector2(655,153),84,INK,3.)
	_catenary(Vector2(655,153),Vector2(1390,14),110,INK,3.)
	_mast(655,450,2.43,INK)
	_at()
	_p(INK,[0,415,264,398,520,416,692,485,1028,465,1280,433,1280,720,0,720])
	# Two cast mains from the same raised reservoir to the two avenues.
	for i in 3:
		var x:=147.+i*112
		_l(INK,15,[x-12,443,x,211])
		_l(COPPER,3,[x-4,443,x+6,222])
		if i<2:
			_l(INK,6,[x,235,x+107,391,x,385,x+112,237])
			_l(INK,6,[x,309,x+112,308])
	_p(INK,[70,96,187,51,311,51,433,96,422,218,339,256,156,256,82,210])
	_p(ENAMEL,[263,105,424,102,412,205,328,245,263,245])
	_p(0x50928b,[345,106,424,102,412,205,345,240])
	_p(BRASS,[179,55,300,52,427,98,333,100])
	for j in 22:
		var x:=89.+j*15.
		_r(INK,x,111,1.7,88,.38)
		if j%4==1:_r(WINE,x+4,127,4,19+j%7*4,.34)
	for k in [101,128,195,213]:
		_l(INK,8,[77,k-1,248,k+6,431,k])
		_l(BONE,2,[256,k+3,433,k-4])
	_text(285,182,"06",56,BONE)
	_l(INK,4,[76,194,58,194,58,78,110,78])
	for i in 15:_r(COPPER,83,90+20*i,22,3)
	for x in [81,107]:_r(INK,x,82,5,307)
	_r(INK,45,221,401,18)
	for i in 15:_r(INK,51+i*28,181,3,43)
	_r(INK,48,180,400,3)
	_lamp(303,51,1.,5.)
	for k in 2:
		var y:=391.+105*k
		var x:=220.+k*72
		for i in 6:
			var ex:=x+95+i*184
			_r(INK,ex-14,y+18,33,166)
			_r(COPPER,ex+10,y+19,3,121)
		_l(INK,59,[x,240,x,y-31,x+30,y,1340,y])
		_l(ENAMEL,40,[x+4,246,x+4,y-35,x+32,y-5,1340,y-5])
		_l(0x87a38a,6,[x+18,246,x+18,y-43,x+36,y-20,1340,y-20])
		for j in 7:
			var join:=x+94+j*184
			_r(INK,join-8,y-36,22,69)
			_r(COPPER,join-6,y-32,6,50)
			_r(BONE,join-8,y-36,19,3)
			# Needle flags flip as pressure reaches the branch.
			var live:=smoothstep(.96+j*.41+k*.72,1.16+j*.41+k*.72,t)
			_r(INK,join-3,y-60,9,30)
			_o(INK,join+1,y-60,17)
			_o(BRASS,join+1,y-60,12)
			var a:=-2.96+2.41*live
			_l(INK,3,[join+1,y-60,join+1+10*cos(a),y-60+10*sin(a)])
			_lamp(join+10,y-37,live,3.)
	# Inspection walk on the hangers. Leave the gauge faces exposed.
	for anchor in [528,957]:
		_r(INK,anchor,360,135,10)
		_r(BRASS,anchor,360,131,2)
		for j in 2:
			var x:=int(anchor)+j*122+4
			_l(INK,5,[x,309,x,377,x+8,387])
			_l(BRASS,2,[x+3,309,x+3,373])
		_l(INK,4,[anchor+3,307,anchor+127,307])
		_l(RUST,2,[anchor+5,329,anchor+126,329])
		for i in range(8):
			_r(0x267885,anchor+8+i*14,364,9,3)
	for i in range(68):
		var f:=i*43%113
		_r(0x183951,373+int(i*139)%887,387+int(f%13)+105*(i%2),2+i%11,1+i%3,.54)
	_crew(573,360,1.84,t,t-2.)
	_crew(1049,361,1.51,t,t-3.8,true,true)
	for k in 2:_r(INK,0,548+k*43,1280,6)
	for k in 14:_r(INK,39+98*k,545,7,184)

func _market(t:float):
	# A string of lamps between the baked brick arches and market stalls.
	_bulbs(Vector2(-55,26),Vector2(939,86),109,17,1.)
	_at()
	for j in 2:
		var x:float=-47.+j*1087
		_r(DUSK,x,103,321,478)
		_r(INK,x+16,167,242,390)
		for k in 4:_r(WINE,x+20+k*70,106,53,23)
		_l(BRASS,6,[x-4,105,x+301,105])
		_r(INK,x-8,236,330,16)
		_p(COPPER,[x,249,x+286,249,x+364,314,x+16,308])
		for k in 10:_l(WINE,4,[x+k*29,250,x+k*33+33,307],.61)
		_l(INK,9,[x+349,315,x+343,555])
		_l(INK,4,[x+310,310,x+348,361])
		_l(BONE,2,[x,309,x+365,315])
	_r(WINE,0,470,1280,250)
	for i in 24:
		_r(INK,(i*721)%1280,482+(i*71)%155,38+i*11%115,1+i%7,.52)
	for j in 4:
		var px:float=[170.,247.,356.,452.][j]
		var py:float=[475.,482.,492.,504.][j]
		_r(INK,px-45,py-1,99,5,.41)
		_crew(px,py,[1.62,1.49,1.63,1.81][j],t,(-.2 if j==0 else -1.),j!=3,j==1 or j==3)
		var x:=px+23.
		_r(INK,x,py-32,27,32)
		_l(INK,4,[x+3,py-28,x+9,py-40,x+19,py-40,x+24,py-28])
		_r(ENAMEL if j%2==0 else COPPER,x+4,py-28,17,21)
		_r(BRASS,x+18,py-28,4,14)
		_r(INK,x+4,py-20,17,5)
	# The open standpipe exhausts air and three short slugs of water.
	_r(INK,221,543,904,167)
	_r(COPPER,219,543,915,12)
	_r(0x47707b,242,537,793,6)
	_at(863.,517.,1.15)
	_spout()
	_at()
	for j in 24:
		var emitter:=j/8
		var v:=clampf((t-1.08-emitter*1.51-(j%8)*.042)/.57,0.,1.)
		if v<=0. or v>=1.:continue
		var x:=598.5+sin(j*43.)*(12.+v*43.)
		var y:=316.+221.*v*v
		_l(WATER,3+j%6,[x,y-13.-v*27.,x+sin(j)*6,y])
		_l(FOAM,1.4,[x,y-5,x,y])
		if v>.85:_l(FOAM,3,[x-12,536,x+29,536])
	for j in 3:
		var d:=t-1.63-j*1.51
		if d>0. and d<1.15:
			_at(599.,537.,1.,0.,.09)
			draw_arc(Vector2.ZERO,130.*d,0.,TAU,52,_c(FOAM,1.-d*.86),4.,true)
			_at()
	_r(INK,0,555,1280,185)
	_r(RUST,224,555,529,9)
	_r(0x986050,766,555,365,9)
	for i in 14:_r(COAL,239+i*63,572,60,45,.52)

func _spout():
	# Local origin is the standpipe shoe. Delivery lip at (-230,-175).
	_r(INK,-48,-14,97,17)
	_r(BRASS,-44,-16,77,5)
	_l(INK,60,[0,-16,0,-280,-19,-303,-53,-309])
	_l(ENAMEL,46,[0,-16,0,-280,-19,-303,-53,-309])
	_l(0x67a492,7,[-15,-14,-15,-275,-29,-293,-51,-295])
	for y in [-37,-152,-243]:
		_r(INK,-41,y-5,82,17)
		_r(BRASS,-36,y-4,58,4)
		for a in [-34,-7,25]:_r(WINE,a,y,7,10)
	_p(INK,[-10,-340,-215,-340,-260,-306,-260,-197,-199,-197,-199,-268,-9,-273])
	_p(RUST,[-26,-333,-210,-333,-252,-299,-251,-201,-206,-202,-206,-274,-25,-281])
	_p(BRASS,[-38,-333,-206,-333,-249,-295,-249,-209,-239,-209,-238,-286,-197,-321,-38,-321])
	_l(COPPER,10,[-146,-299,-192,-299,-213,-279])
	for i in 17:_r(INK,-192+9*i,-323+(i*47)%22,1+i%4,2,.48)
	for x in [-180,-121,-77]:
		_r(INK,x,-345,18,79)
		_r(COPPER,x+2,-341,6,68)
		_r(BONE,x+2,-342,11,8)
		for y in [-337,-311,-276]:_o(INK,x+11,y,3.8)
	_r(INK,-266,-212,74,37)
	_r(BRASS,-265,-207,70,5)
	_r(ENAMEL,-266,-198,70,15)
	for x in [-256,-236,-202]:_r(INK,x,-201,5,20)
	# A valve wheel, spindle, yoke and locking pin.
	_r(INK,-26,-376,54,46)
	_l(COPPER,10,[-19,-327,-19,-369,20,-369,20,-327])
	_r(WINE,-7,-381,14,44)
	_o(INK,0,-319,45)
	_o(COPPER,0,-319,38)
	_o(INK,0,-319,27)
	draw_arc(Vector2(0,-319),37.,PI*.88,TAU*.94,42,_c(BRASS),3.,true)
	for q in 5:
		var a:=q*TAU/5.
		_l(COPPER,7,[0,-319,33*cos(a),-319+33*sin(a)])
	_o(BONE,0,-319,9)
	_o(INK,0,-319,5)
	_r(INK,-32,-108,62,31)
	_r(BRASS,-29,-105,54,23)
	_text(-21,-87,"W 16",17,INK)
	for k in 5:_r(COAL,-26+7*k,-223+(31*k)%94,2+k%3,5+(9*k)%23,.55)

func _porter(t:float):
	# The next morning. A hand on the handle keeps the can under the tap.
	var time:=minf(t,7.)
	var b:=1.8*sin(time*2.3)
	_birds(time,781.,67.,COAL)
	_catenary(Vector2(410,51),Vector2(1312,8),103,WINE,2.)
	_r(COAL,0,482,1280,248)
	_r(BRASS,0,481,1280,5)
	for i in 19:_r(INK,(i*647)%1232,490+(17*i)%110,45+i*9%129,3+i%5)
	_at(1096.,541.,1.27)
	_spout()
	_at()
	# Scratched clinic can. Both welded lugs carry the same bail.
	_p(INK,[582,651,556,454,612,397,736,375,903,391,951,446,930,657])
	_p(0x34777b,[585,639,567,456,612,405,742,382,901,397,941,445,919,643])
	_p(0x9eb493,[576,452,619,406,747,385,890,399,929,444])
	_p(0x1e5364,[588,475,782,478,789,630,604,631])
	_r(INK,708,358,183,39)
	_r(BONE,715,358,160,8)
	_r(INK,733,358,119,12)
	_r(WINE,708,379,183,8)
	for i in 4:
		var v:=i*45.
		_l(0xd9d19b,2,[862+v*.31,459+v*.29,878+v*.31,461+v*.29])
	_l(INK,17,[578,486,548,364,598,339,653,338,686,381,683,464])
	_l(BRASS,6,[574,481,542,360,598,334,654,333,691,382,689,444])
	for x in [578,687]:
		_o(INK,x,468,15)
		_o(BRASS,x,466,7)
	_text(726,530,"CLINIC",43,BONE)
	_r(BONE,727,541,112,4)
	# Stream accelerates out of the fixed nozzle and breaks at the neck.
	var flow:=smoothstep(.22,.90,time)
	_at(804.,318.7)
	for j in 15:
		var u:=j*2.13+t*11.
		var x:float=(j-7)*4.*flow
		var end:=flow*52.
		_l(WATER if j%4 else FOAM,(2.+j%4)*flow+.05,[x,-1,x*.9+.9*sin(u),end*.41,x*.85+1.6*cos(u),end],flow)
		var v:=fposmod(t*2.4+j*.53,1.)
		var px:float=sin(j*13.)*(27.+68.*v)
		var py:=47.-79.*v+82.*v*v
		if time>.92 and py<44.:_o(FOAM,px,py,1.+j%3,.9-v*.55)
	_at()
	_glow(FOAM,805,358,86,35,.18*flow)
	# Porter in three-quarter profile. Cool reflected light below the brim.
	_at(0,b)
	_p(INK,[0,193,126,145,181,185,312,154,371,234,469,281,512,397,485,609,392,728,0,728])
	_p(ENAMEL,[0,262,113,207,240,237,445,312,469,458,260,661,0,711])
	_p(0x518b84,[79,233,125,203,222,226,280,283,193,254,125,266,33,320])
	_p(INK,[259,60,413,76,449,149,457,186,480,212,458,222,456,242,441,261,391,282,331,247,299,271,188,188])
	_p(0xa44936,[292,139,434,137,449,191,470,209,448,216,440,250,401,270,339,236,316,189])
	_p(BRASS,[361,173,437,145,445,192,470,209,446,215,433,239,391,210])
	_p(0xf3ae66,[399,199,448,215,442,224,425,215])
	_p(WINE,[335,203,381,235,420,244,446,233,438,254,402,275,372,257])
	_l(INK,4,[425,225,433,229,446,227])
	_l(INK,7,[395,172,421,170,434,178])
	_l(INK,4,[406,185,422,189,430,186])
	_o(BONE,423,192,2)
	_o(COPPER,316,176,22)
	_l(WINE,5,[304,166,317,162,326,173,317,188])
	_p(INK,[153,106,232,34,352,23,418,54,453,95,545,116,407,145,295,152,230,173,191,141])
	_p(ENAMEL,[173,103,237,44,344,33,409,59,431,93,325,104,252,143,180,138])
	_p(0x438f88,[309,37,344,33,402,56,428,91,332,104])
	_l(BRASS,5,[254,137,365,104,504,115,450,128])
	_r(BONE,346,55,35,33)
	_text(351,80,"06",24,INK)
	_p(COPPER,[118,210,218,164,298,246,365,284,432,273,404,314,303,339,207,269])
	_p(BRASS,[229,202,304,247,376,291,427,275,405,294,356,305,284,270])
	_l(WINE,8,[175,194,204,232,306,298,365,311])
	_p(INK,[108,268,202,247,302,278,358,367,479,384,534,321,600,309,648,329,630,360,560,393,495,473,279,524,81,447])
	_p(0x2b606b,[113,276,196,254,289,289,336,369,307,432,233,477,117,432])
	_p(0x54877b,[127,277,198,255,283,287,336,362,261,304,187,289])
	_p(ENAMEL,[323,393,447,385,481,453,323,486,278,461])
	_l(BONE,6,[401,391,436,453])
	_p(0x225260,[160,332,227,345,216,406,150,392])
	_l(0x64a098,4,[153,353,178,367,222,362])
	_o(BRASS,180,360,4)
	_l(ENAMEL,4,[131,293,172,279,201,283])
	_l(0x154357,8,[370,456,339,441,360,444])
	# Rolled sleeve seam, repairs and a scuffed thumb.
	for j in range(5):
		_l(BRASS,2,[225+j*9,436+j*4,221+j*9,445+j*4],.54)
	for j in range(18):
		_l(BRASS,1.5,[587+j*9,494+(j*71)%102,588+j*9+j%9,490+(j*71)%102],.40)

	_p(BRASS,[458,387,522,342,537,381,483,429])
	_p(RUST,[516,349,547,317,590,310,645,327,635,356,558,392,533,385])
	for j in 4:
		var x:=573.+j*18.
		_l(INK,18,[x,327,x-10,351,x-5,367])
		_l(BRASS,12,[x,325,x-9,349,x-5,361])
	_l(BRASS,15,[541,332,579,313,602,318])
	_at()
