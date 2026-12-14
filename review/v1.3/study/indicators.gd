extends Node2D
const FONT=preload("res://art/fonts/barlow-condensed.ttf")
const BLACK=Color("10191b")
const ICE=Color("a3d6c7")
const BONE=Color("f1e7ca")
const GOLD=Color("eab45a")
var cars:Array
var style:=0
var focus:=1
func fine(a,b,ink=BONE,w=1.2):
	draw_line(a,b,Color(BLACK,.72),w+1.6,true)
	draw_line(a,b,ink,w,true)
func _draw():
	draw_set_transform(Vector2(1060,532)/1.5,0,Vector2.ONE/1.5)
	var foot=Vector2(277,100)
	var axis=Vector2(1,.75)
	for i in 74:
		var r=TAU*i/74.
		var a=foot+Vector2.from_angle(r)*axis*151
		var b=foot+Vector2.from_angle(r+.041)*axis*151
		if a.y>124 and a.y<186:continue
		fine(a,b,Color(BONE,.68),1)
	match style:
		0:
			for s in [1,-1]:
				for d in [1,-1]:
					var a=foot+Vector2(s*31,d*22)
					fine(a,a-Vector2(8*s,0),ICE,1.5)
					fine(a,a-Vector2(0,6*d),ICE,1.5)
		1:
			for j in 19:
				var a=TAU*j/19.
				fine(foot+Vector2.from_angle(a)*axis*37,foot+Vector2.from_angle(a+.192)*axis*37,ICE,1.3)
		2:
			for j in 4:
				var a=Vector2.from_angle(PI*j/2)*axis
				fine(foot+a*34,foot+a*45,ICE,1.5)
	var tag=foot+Vector2(13,-44)
	fine(foot+Vector2(5,-34),tag-Vector2(0,5),BONE,1)
	var stamp=["1ST","FIRST","01"][style]
	draw_string_outline(FONT,tag,stamp,0,-1,14,3,BLACK)
	draw_string(FONT,tag,stamp,0,-1,14,BONE)
	for i in cars.size():
		var car=cars[i]
		if car.hp==1 and i!=focus:continue
		var at=(Vector2(car.ground_pixel[0],car.ground_pixel[1])-Vector2(1060,532)).round()
		var point=at-Vector2(0,{"bike":18,"buggy":25,"hauler":29}[car.type])
		var ink=ICE if i==focus else BONE
		for k in 5:
			var lit=clampf(5*car.hp-k,0,1)
			var a=point+Vector2((k-2)*4-1,0)
			var length=Vector2(2.5,0)
			if style==1:
				a=point+Vector2((k-2)*4,abs(k-2)*1.5)
				length=Vector2((k-2)*.84,-3)
			if style==2:
				a=point+Vector2(-2,-k*3)
				length=Vector2(5 if k%2==0 else 3,0)
			draw_line(a,a+length,BLACK,3,true)
			if lit>0:fine(a,a+length*lit,ink,1.55)
		if car.marked:
			var m=point-Vector2(15,0)
			draw_circle(m,3.9,BLACK)
			draw_arc(m,2.16,0,TAU,7,GOLD,1.55,true)
		if i==focus:
			var p=point-Vector2(0,6 if style==0 else 16)
			for t in [-1,1]:
				fine(p,p+Vector2(t*4,-4),ICE,1.55)
