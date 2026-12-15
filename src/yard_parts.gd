extends RefCounted
## Brackets, machinery and fittings common to the Board's field conversions.
const P=preload("res://src/props.gd")
const Body=preload("res://src/coachwork.gd")
const Shop=preload("res://src/buggy.gd")
const Steel=preload("res://src/fittings.gd")
const Ticket=preload("res://src/dispatch.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const TAR:=Color("252527")
const GLASS:=Color("20333a")
const SKY:=Color("577077")
const IRON:=Color("524941")
const TIN:=Color("958b7b")
const RUST:=Color("87452d")
const OXIDE:=Color("ad5234")
const PRIMER:=Color("74564b")
const BONE:=Color("dccdac")
const OCHRE:=Color("c28b42")
const BLUE:=Color("4d7081")
const PINE:=Color("316260")
const LENS:=Color("fff0cd")
const AMBER:=Color("e79938")
const LEATHER:=Color("684332")
const RED:=Color("9e4230")
const CHALK:=Color("bda985")
const BLACK:=Color("27201f")

var p:=P.new()
var mark:=0

func _box(x:float,y:float,z:float,l:float,h:float,w:float,c:Color):
	p.box(Vector3(x,y,z),Vector3(l,h,w),c)

func _rod(a:Vector3,b:Vector3,r:float,c:Color,n:=4):
	Body.tube(p,a,b,r,c,n)

func _strip(at:Vector3,u:Vector3,v:Vector3,c:Color):
	Shop.plate(p,at,u,v,c)

func _beacon(at:Vector3):
	Body.collar(p,at,.054,.106,IRON,8)
	Body.collar(p,at+Y*.053,.142,.096,AMBER,8,.073)

func _spare(at:Vector3,n:Vector3,r:float):
	Steel._shaft(p,at,at+n*.194,r,TAR,-1,14)
	Shop.disk(p,at+n*.197,n,r*.64,TIN,11)
	Shop.disk(p,at+n*.201,n,r*.43,IRON,10)
	var tang:=Z if absf(n.x)>.5 else X
	_strip(at+n*.208,tang*.041,n.cross(tang)*r,OCHRE)

func _rack(at:Vector3,length:float,width:float,height:float):
	var across:=Z*width*.5
	var along:=X*length*.5
	for s:float in [-1.,1.]:
		var a:=at+across*s
		_rod(a-along+Y*height,a+along+Y*height,.038,IRON)
		_rod(a-along+Y*.062,a+along+Y*.062,.033,TIN)
		for t:float in [-1.,0.,1.]:
			_rod(a+along*t-Y*.015,a+along*t+Y*height,.043,RUST)
		_rod(at+along*s-across+Y*height,at+along*s+across+Y*height,.045,IRON)
		_rod(at+along*s-across+Y*.059,at+along*s+across+Y*.059,.056,IRON)

func line(points:Array,r:float,c:Color):
	for i in range(1,points.size()):
		_rod(points[i-1],points[i],r,c,7)

func stack(foot:Vector3,h:float,r:=.087):
	var top:=foot+Y*h
	var exit:=top-X*r*2.3+Y*r*1.8
	line([foot,top,exit],r,TAR)
	Body.collar(p,foot+Y*h*.12,h*.53,r*1.28,IRON)
	for i in [.15,.59,.87]:
		Body.collar(p,foot+Y*h*i,.054,r*1.37,TIN)
	var normal:=top.direction_to(exit)
	Shop.disk(p,exit,normal,r,TIN)
	Shop.disk(p,exit+normal*.009,normal,r*.79,BLACK)

func tally(c:Vector3,m:float):
	for i in 4:_strip(c+X*m*(i-1.5)*.47,X*m*.071,Y*m*(.67+i*.064)+X*m*.094,BONE)
	_strip(c+Z*.007,X*.97*m+Y*.456*m,Y*.092*m,BONE)

func strap(c:Vector3,w:float,h:float,ink:Color):
	_strip(c+Y*h,Z*w,X*.054,ink)
	for s:float in [-1.,1.]:
		_strip(c+Y*h*.5+Z*w*s,Y*h*.5,X*.053,ink)
		_box(c.x,c.y+.133,c.z+w*s,.163,.094,.055,TIN)

func bars(c:Vector3,half:float,height:float,colour:Color):
	# Fasten folded rail to two different lengths of bent channel.
	for s:float in [-1.,1.]:
		var end:=c+Z*s*half*.68
		_rod(end-X*.432,end+X*.091,.107,IRON)
		_rod(end-Y*.102,end+Y*height,.066,colour)
		_rod(end-X*.293,end+Y*height*.721,.062,RUST)
	var beam:=Z*half+Y*.047
	_rod(c-beam,c+beam,.144,colour)
	_rod(c+Y*height-beam*.814,c+Y*height+beam*.814,.061,TIN)
	for i in 4:
		_strip(c+X*.113+Z*half*(.05+i*.134)+Y*.018,Y*.077-Z*.044,Z*.034,CHALK)

func engine(c:Vector3):
	# The bonnet and the near wing are gone, leaving the cooling fan,
	# rocker covers and one return hose visible over the chassis rails.
	Body.press(p,c,Vector3(.856,.372,.682),IRON,.047)
	for s:float in [-1.,1.]:
		var row:=c+Z*s*.252+Y*.219
		Body.press(p,row,Vector3(.775,.191,.241),OXIDE if s<0 else TIN,.032)
		for i in 4:
			var stub:=row+X*(.164*i-.241)+Z*s*.098
			line([stub,stub+Z*s*.113,stub+Z*s*.113-Y*.246],.041,RUST)
		_rod(row-Z*s*.197+Y*.084,row-Z*s*.207+Y*.202,.074,TAR,7)
	Body.collar(p,c+Y*.268,.117,.212,GLASS,12)
	Body.collar(p,c+Y*.38,.044,.227,CHALK,12)
	var fan:=c+X*.473
	Steel._shaft(p,fan-X*.041,fan+X*.031,.271,TAR,-1,10)
	for i in 6:
		var spoke:=Y.rotated(X,TAU*i/6.)
		_strip(fan+X*.04+spoke*.131,spoke*.093,spoke.cross(X)*.034,TIN)
	line([c-X*.23+Y*.258+Z*.384,c-X*.368+Y*.314+Z*.487,c-X*.419-Y*.174+Z*.505,c+X*.032-Y*.16+Z*.403],.036,TAR)

func visor(center:Vector3,axis:Vector3,up:Vector3,colour:Color):
	# Leave a horizontal sight line under the deep rain lip.
	_strip(center,axis,up,GLASS)
	var normal:=up.cross(axis).normalized()
	if normal.x<-.05:normal=-normal
	var face:=center+normal*.019
	_strip(face-up*.416,axis,up*.576,colour)
	_strip(face+up*.85,axis,up*.15,IRON)
	for side:float in [-1.,1.]:
		_strip(face+axis*side*.835+up*.425,axis*.165,up*.27,colour)
		Shop.disk(p,face+axis*side*.884+normal*.013,normal,.034,TIN,5)
	Shop.wear(p,face-up*.464+axis*.156+normal*.012,axis*.58,up*.21,RUST)

func fitter(hip:Vector3,coat:Color):
	# A fitter sits on a bench with work boots on the boarding step.
	Body.collar(p,hip,.426,.178,coat,8,.23)
	Body.collar(p,hip+Y*.376,.092,.225,BONE,8)
	Body.collar(p,hip+Y*.455,.13,.204,coat,8,.126)
	Body.collar(p,hip+Y*.567,.247,.145,LEATHER,8)
	Body.collar(p,hip+Y*.767,.147,.187,OCHRE,8,.116)
	for s:float in [-1.,1.]:
		var knee:=hip+X*.142*s+Z*.343
		var boot:=knee-Y*.313+Z*.054
		_rod(hip+X*s*.093,knee,.124,IRON)
		_rod(knee,boot,.093,GLASS)
		_box(boot.x,boot.y,boot.z+.067,.183,.128,.253,TAR)
		var elbow:=hip+X*.288*s+Y*.203+Z*.038
		_rod(hip+X*s*.14+Y*.452,elbow,.099,coat)
		_rod(elbow,knee+Y*.118,.072,LEATHER)
