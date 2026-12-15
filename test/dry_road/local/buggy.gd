extends "res://test/dry_road/local/roadster.gd"
## Pipe patrol. The striped gate lies over a short drinking-water tray
## until the first queue raises it for the following drivers.
func build():
	patrol(false)
	axle(1.425,.529,.965,.381,SUN)
	box(Vector3(1.389,.83,0),Vector3(1.659,.147,1.398),BROWN,.031)
	for j in 9:
		box(Vector3(1.389,.922,(j-4)*.149),Vector3(1.551,.046,.143),CORK if j%3 else BROWN,.005)
	for s:float in S:
		var d:=Z*s
		guard(1.425,.529,.965,.487,s,BRICK)
		var side:=Vector3(1.379,1.151,.711*s)
		box(side,Vector3(1.681,.546,.061),BROWN if s<0 else BRICK)
		for y:float in [-.201,.191,.266]:
			var rail:=side+d*.038+Y*y
			beam(rail-X*.832,rail+X*.839,.043,.043,ANVIL)
		for x:float in [-.733,.116,.762]:
			var lug:=side+d*.055+X*x
			beam(lug-Y*.237,lug+Y*.282,.038,.049,STEEL)
			for y:float in [.206,.262]:rivet(lug+d*.023+Y*y,d)
		var vent:=side-X*.482+Y*.114+d*.048
		for j in 3:
			beam(vent-X*.137+Y*.05*j,vent+X*.18+Y*.05*j,.031,.026,INK)
		drum(Vector3(.961,.944,.362*s),.29,.751,INLET if s<0 else Color("849c9a"))
		pipe(Vector3(.439,2.21,.731*s),Vector3(.793,1.431,.742*s),.036,ANVIL)
		var tail:=Vector3(2.283,1.073,s*.626)
		box(tail,Vector3(.091,.151,.156),IRON)
		pipe(tail,tail+X*.082,.063,Color("802a18"),14)
		pipe(tail+X*.081,tail+X*.086,.041,ENAMEL,14)
		var plug:=Vector3(2.05,1.464,.72*s)
		pipe(plug-Y*.084,plug,.027,ANVIL)
		pipe(plug-X*.02,plug+X*.168,.034,IRON)
	box(Vector3(2.213,1.128,0),Vector3(.118,.534,1.443),FIN)
	var hinge:=Vector3(2.169,1.471,0)
	pipe(hinge-Z*.769,hinge+Z*.769,.043,IRON)
	var start:=p.verts.size()
	box(hinge-X*.396,Vector3(.801,.051,1.409),TAR,.014)
	for s:float in S:
		var d:=Z*s
		for face:float in S:
			var tip:=hinge-X*.057+Y*.031*face
			for j in 3:
				var a:=tip+X*(-.26*j)
				var b:=a-X*.119
				sheet(a,b,b-X*.08+d*.673,a-X*.08+d*.673,Y*face,SUN)
		beam(hinge-d*.686,hinge-d*.686-X*.804,.035,.065,STEEL)
	beam(hinge-X*.797-Z*.694,hinge-X*.797+Z*.694,.037,.066,IRON)
	joint(start,"brakelid",hinge)
