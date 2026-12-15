extends SceneTree
class Pickup extends "res://test/dry_road/runner.gd":
	var wheels:=[]
	var tins:=[]
	var start:=-1
	var boots:=[]
	func wheel(center:Vector3,radius:float,width:float,side:float,rimcolor:Color,big_treads:=true):
		var first:=p.verts.size()
		super(center,radius,width,side,rimcolor,big_treads)
		var r:=0.
		for i in range(first,p.verts.size()):
			var v:=p.verts[i]-center
			r=maxf(r,Vector2(v.x,v.y).length())
		wheels.append(center.x-r)
	func box(center:Vector3,size:Vector3,paint:Color,bevel:=.016):
		var i:=p.verts.size()
		if size.is_equal_approx(Vector3(.449,.046,.287)):start=i
		super(center,size,paint,bevel)
		if size.is_equal_approx(Vector3(.243,.124,.157)):
			var foot:=-INF
			for j in range(i,p.verts.size()):foot=maxf(foot,p.verts[j].x)
			boots.append(foot)
	func tally(center:Vector3,width:float,height:float,side:=1.):
		super(center,width,height,side)
		if start<0:return
		var shelf:=AABB(p.verts[start],Vector3.ZERO)
		for i in range(start,p.verts.size()):shelf=shelf.expand(p.verts[i])
		start=-1
		tins.append(shelf)
func _initialize():
	var m:=Pickup.new()
	m.build()
	var passed:bool=m.wheels.size()==2 and m.tins.size()==2 and m.boots.size()==2
	if passed:
		for i in 2:
			var box:AABB=m.tins[i]
			var sole:float=box.position.x-m.boots[i]
			var gap:float=m.wheels[i]-box.end.x
			print("side ",i," shelf ",box," boot ",sole," wheel ",gap)
			passed=passed and sole>.08 and gap>.037
	print("Runner clearances: 4 checks, ",int(not passed)," failed")
	quit(int(not passed))
