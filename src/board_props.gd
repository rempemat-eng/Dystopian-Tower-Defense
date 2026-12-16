extends RefCounted
## Fictional solid costume pieces on the two exposed Board lookouts.
## These have no separate actions, targets, ammo or simulation stats.
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const SOOT=Color("352f2b")
const EDGE=Color("a29376")
const BLUE=Color("404b4a")
const CLAY=Color("90452c")
const STRAP=Color("583623")
const BONE=Color("e6d8ad")
static func model(b,at:Vector3,roof:bool,f:=1.):
	var root:=at
	var long:=.57 if roof else .454
	var paint:=Color("807048") if roof else CLAY
	# The lookout carries a battered painted casing. The step rider
	# has a split leather cover, with a pale seam readable against his coat.
	var finish:=Color("486265") if roof else Color("a96138")
	for sign_:float in [-1.,1.]:
		var cheek:=root+Z*.032*sign_*f
		b.beam(cheek-X*.047*f,cheek+X*.089*f,.048*f,.012*f,finish)
		b.beam(cheek-X*.046*f+Y*.022*f,cheek+X*.092*f+Y*.022*f,.007*f,.012*f,BONE)
		for n in range(3 if roof else 2):
			var dot:=cheek+X*(.01+.022*n)*f
			b.beam(dot+Y*.012*f,dot-X*.009*f-Y*.014*f,.008*f,.017*f,BONE if roof else SOOT)
		for n in range(3):
			var strap:=root-X*(.066+.014*n)*f-Y*.014*f
			b.block(strap,Vector3(.008,.046,.038)*f,.003,CLAY if n==1 else EDGE)
	b.block(root+X*.049*f,Vector3(.196,.064,.049)*f,.008*f,SOOT)
	b.beam(root-X*.043*f,root+X*.106*f,.027*f,.057*f,BLUE)
	b.beam(root-X*.135*f-Y*.017*f,root-X*.022*f,.044*f,.034*f,STRAP)
	b.block(root+Vector3(-.14,-.021,0)*f,Vector3(.022,.068,.038)*f,.006*f,EDGE)
	b.pipe(root+X*.116*f,root+X*(long-.147)*f,(.019 if roof else .013)*f,BLUE,10)
	b.pipe(root+X*(long-.167)*f,root+X*(long-.14)*f,.022*f,SOOT,10)
	b.pipe(root+X*(long-.138)*f,root+X*(long-.136)*f,.014*f,EDGE,10)
	b.pipe(root+X*(long-.136)*f,root+X*(long-.135)*f,.009*f,SOOT,10)
	b.block(root+Vector3(.103,.004,0)*f,Vector3(.111,.044,.056)*f,.007*f,paint)
	b.block(root+Vector3(.015,.035,0)*f,Vector3(.077,.014,.018)*f,.003*f,EDGE)
	b.beam(root+Y*.011*f,root+Vector3(-.014,-.06,0)*f,.022*f,.026*f,STRAP)
	for side:float in [-1.,1.]:
		var panel:=root+Z*.029*f*side
		b.beam(panel-X*.024*f,panel+X*.031*f,.018*f,.005*f,paint)
		for j in 3:
			var m:=panel+X*(.085+j*.013)*f
			b.beam(m-Y*.013*f,m+Y*.012*f+X*.006*f,.004*f,.004*f,BONE)
		for j:float in [-.027,.044,.141]:
			var v:=panel+X*j*f
			b.pipe(v,v+Z*.004*side*f,.004*f,EDGE,6)
	b.beam(root+Vector3(-.022,.031,.019)*f,root+Vector3(.148,.031,.019)*f,.007*f,.007*f,BONE)
	if roof:
		b.beam(root+Vector3(.182,.004,0)*f,root+Vector3(.219,-.104,0)*f,.046*f,.027*f,BLUE)
		b.block(root+Vector3(.216,-.097,0)*f,Vector3(.044,.012,.032)*f,.004*f,EDGE)
		b.block(root+Vector3(-.126,.021,.0)*f,Vector3(.051,.041,.034)*f,.004*f,STRAP)
		b.block(root+Vector3(.041,-.044,-.031)*f,Vector3(.059,.059,.064)*f,.007*f,paint)
		for i in 5:
			var pt:=root+X*(.187+.026*i)*f
			b.pipe(pt,pt+X*.011*f,.021*f,SOOT,9)
	else:
		var end:=root+X*(long-.135)*f+Z*.031*f
		b.pipe(root+X*.09*f+Z*.031*f,end,.017*f,BLUE,10)
		b.pipe(end-X*.029*f,end,.019*f,EDGE,10)
		b.pipe(end,end+X*.002*f,.013*f,SOOT,9)
		b.block(root+Vector3(.151,-.013,.01)*f,Vector3(.072,.029,.058)*f,.006*f,STRAP)
		var old:=root-X*.11*f
		for i in range(1,9):
			var h:=float(i)/8.
			var pt:=root+Vector3(-.11+.251*h,-.081*sin(PI*h),-.02)*f
			b.beam(old,pt,.011*f,.006*f,STRAP)
			old=pt
