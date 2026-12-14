extends RefCounted
## One diagonal enamel ticket on every Haul Board vehicle. The perforated
## stub at right carries the last digit of the cab number. Folded panels
## need to supply both tangents, since not every ticket lies on a roof.
const RUST:=Color("d66b39")
const STOCK:=Color("efe0ba")
const TYPE:=Color("382d28")
const DIGITS:=[63,6,91,79,102,109,125,7,127,111]

static func ticket(p,center:Vector3,u:Vector3,v:Vector3,cab:int):
	var lift:=v.cross(u).normalized()*minf(u.length(),v.length())*.014
	p.quad(center-u-v,center+u-v,center+u+v,center-u+v,TYPE)
	var at:=center+lift
	u*=.918
	v*=.918
	p.quad(at-u-v,at+u-v,at+u+v,at-u+v,STOCK)
	at+=lift
	p.triangle(at-u-v,at+u*.14-v,at-u+v,RUST)
	p.quad(at+.174*u-v,at+.225*u-v,at+.225*u+v,at+.174*u+v,TYPE)
	var bit:=1
	for seg:Vector2 in [Vector2(0,-2),Vector2(1,-1),Vector2(1,1),Vector2(0,2),Vector2(-1,1),Vector2(-1,-1),Vector2.ZERO]:
		if DIGITS[cab%10]&bit:
			var c:=at+u*(.59+.179*seg.x)+v*.332*seg.y
			var x:=u*(.185 if not seg.x else .055)
			var y:=v*(.083 if not seg.x else .316)
			p.quad(c-x-y,c+x-y,c+x+y,c-x+y,TYPE)
		bit*=2
