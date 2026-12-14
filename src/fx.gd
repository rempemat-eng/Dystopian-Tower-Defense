extends Node2D
const Map = preload("res://src/map.gd")
const font = preload("res://art/fonts/barlow-condensed.ttf")
@onready var app = get_parent()
const INK = Color("25192c")
const GOLD = Color("ffce53")
const ICE = Color("75fcff")

func tag(at:Vector2,text:String,c:Color):
	var p := at.round()
	draw_string_outline(font,p,text,HORIZONTAL_ALIGNMENT_CENTER,42,14,4,INK)
	draw_string(font,p,text,HORIZONTAL_ALIGNMENT_CENTER,42,14,c)

func _draw():
	var g = app.game
	var time:float = app.clock
	for t in g.towers:
		var p := Map.screen(Vector2(t.x,t.z))
		if t.level>1:
			for i in t.level:
				var offset := Vector2(i*6-3*t.level,13)
				draw_rect(Rect2(p+offset-Vector2.ONE,Vector2(7,6)),INK)
				draw_rect(Rect2(p+offset,Vector2(5,4)),GOLD)
		if g.overdrive>0:
			for i in 6:
				var h := fmod(time*44+i*10,60)
				draw_rect(Rect2(p+Vector2(cos(2*i)*23,6-h),Vector2(2,4)),ICE)
	for e in g.enemies:
		var p := Map.screen(Vector2(e.x,e.z))
		var length := 48 if e.type=="boss" else 25
		var bar := (p - Vector2(length*.5,65 if e.type=="kite" else (17 if e.burrowed else e.length*15+8))).round()
		draw_rect(Rect2(bar-Vector2.ONE,Vector2(length+2,5)),INK)
		draw_rect(Rect2(bar,Vector2(length*float(e.hp)/e.max_hp,3)),ICE if e.slow>0 else Color("ff4b35"))
		if e.marked:
			draw_rect(Rect2(bar.x-6,bar.y-1,4,5),GOLD)
		if e.type=="kite": continue
		var dir := Vector2.from_angle(e.angle)*Vector2(1,.75)
		for i in 5:
			var t := fmod(time*3+i*.2,1.0)
			var q: Vector2 = p-dir*(e.length*14+14*t)+dir.orthogonal()*sin(i*4.0)*6
			draw_circle(q,2+t*3,Color(1,.75,.39,(1-t)*.55))
	for w in g.wrecks:
		var p := Map.screen(Vector2(w.x,w.z))
		for i in 5:
			var t := fmod(time*.8+i*.2,1.0)
			draw_circle(p+Vector2(13*t+sin(10*t)*4,-35*t),4+t*6,Color(.2,.13,.18,1-t))
		draw_circle(p,15,INK)
		draw_arc(p,15,-PI/2,TAU*w.time/8-PI/2,40,GOLD,3)
		tag(p+Vector2(-21,5),str(w.value),GOLD)
	for fx in app.effects:
		var p := Map.screen(Vector2(fx.x,fx.z))
		var age:float = fx.age
		var t:float = age/fx.duration
		if fx.kind=="shot":
			var q := Map.screen(Vector2(fx.tx,fx.tz))-Vector2(0,47 if fx.flying else 8)
			if fx.get("jump",false):
				p.y -= 47 if fx.get("origin_flying",false) else 8
			else:
				p.y -= 30
				p += (q-p).normalized()*17
			if fx.type=="arc":
				var path := PackedVector2Array([p])
				for i in range(1,10):
					path.append(p.lerp(q,i*.1)+Vector2(sin(i*13.0+t)*6,cos(i*9.0+t)*7))
				path.append(q)
				draw_polyline(path,Color("09c8ff"),4)
				draw_polyline(path,Color.WHITE,1)
			elif fx.type=="flare":
				draw_line(p,q,Color(1,.38,.03,.53),6)
				draw_line(p,q,Color("fff7b7"),2)
				draw_circle(q,5*(1-t),GOLD)
			elif fx.type=="winch":
				draw_line(p,q,INK,3)
				for i in 7:
					draw_circle(p.lerp(q,(i+t)/7.0),2,GOLD)
			elif fx.type=="mortar":
				var shell := p.lerp(q,minf(1,t*2))-Vector2(0,sin(minf(1,t*2)*PI)*38)
				draw_circle(shell,5,INK)
				draw_circle(shell,3,GOLD)
				if t>.5:
					draw_arc(q,(t-.5)*100,0,TAU,32,Color(1,.7,.24,2-t*2),4)
					draw_circle(q,(1-t)*32,Color("ff9327"))
			else:
				draw_line(p.lerp(q,t),p.lerp(q,minf(t+.4,1)),Color("fff7ae"),2)
				draw_circle(p,4*(1-t),GOLD)
		else:
			if fx.kind=="kill":
				for j in 9:
					var d := Vector2.from_angle(j*.7)
					var loc := p+d*minf(1,t*4)*(15+j)-Vector2(0,t*15)
					draw_circle(loc,maxf(1,6-t*12),Color(1,.45+.4*(j%2),.1,1-t))
			if fx.kind=="strip":
				tag(p-Vector2(21,22+25*t),"+4",ICE)
			elif fx.value:
				var leak:bool = fx.kind in ["leak","theft"]
				var label := "Stolen!" if fx.kind=="theft" else ("-" if leak else "+")+str(fx.value)
				tag(p-Vector2(21,13+27*t),label,Color("ff6944") if leak else GOLD)
