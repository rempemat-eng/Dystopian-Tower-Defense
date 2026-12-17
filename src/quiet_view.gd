extends RefCounted
const Frame=preload("res://src/window_frame.gd")
## Use wall time. A 2× convoy must not shorten the time available to read
## a receipt. The screen edges remain active when the paint disappears.
const HOLD:=1.4
const DISSOLVE:=.24
var idle:=0.

func wake(layer:CanvasItem):
	idle=0.
	layer.self_modulate.a=1.

static func edge(at:Vector2,scale:float)->bool:
	return at.y<89.*scale-Frame.extra or at.y>720.+Frame.extra-97.*scale

func step(layer:CanvasItem,dt:float,enabled:bool,at:Vector2,scale:float,pinned:bool):
	if not enabled or pinned or edge(at,scale):
		if idle>0. or layer.self_modulate.a!=1.:wake(layer)
		return
	idle=minf(HOLD+DISSOLVE,idle+dt)
	if idle>HOLD:layer.self_modulate.a=1.-smoothstep(HOLD,HOLD+DISSOLVE,idle)

func input(layer:CanvasItem,event:InputEvent,scale:float):
	if (event is InputEventKey and event.pressed) or event is InputEventMouseButton or (event is InputEventMouseMotion and edge(event.position,scale)):
		wake(layer)

static func danger(g)->bool:
	if g.phase!="wave":return false
	if g.water<=3:return true
	for cab in g.enemies:
		if cab.get("warning",0.)>0. or cab.get("valve",0.)>0. or cab.get("service_left",0.)>0.:return true
		if cab.get("tow",-1)>=0 or cab.get("hook",-1)>=0:return true
		if cab.get("shielded",false) or cab.get("unfolded",false):return true
		if cab.get("hp",1)<cab.get("max_hp",0) and cab.hp<=cab.max_hp*.15:return true
	for wreck in g.wrecks:
		if g.contested(wreck):return true
	return false
