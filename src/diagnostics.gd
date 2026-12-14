extends Node2D
## Wall time between rendered frames. The game's speed, build phase and
## pause screens do not affect this clock. Keep polling out of the hot path.
const FACE=preload("res://art/fonts/barlow-condensed.ttf")
const GOLD=Color("ffc352")
const WHITE=Color("fce9c3")
var previous:=0
var period:=0
var count:=0
var peak:=0
var fps:=0.
var average:=0.
var worst:=0.
var renderer:=""
var resolution:=""

func _ready():
	hide()
	set_process(false)

func toggle():
	visible=not visible
	set_process(visible)
	previous=0
	period=0
	count=0
	peak=0
	fps=0.
	average=0.
	worst=0.
	if visible:
		refresh()
		queue_redraw()

func refresh():
	var method:=RenderingServer.get_current_rendering_method()
	var driver:=RenderingServer.get_current_rendering_driver_name()
	renderer="%s   /   %s"%[method.replace("gl_compatibility","Compatibility"),driver.to_upper()]
	var size:=get_window().size
	var world:Vector2i=get_parent().rigs.size
	var quality=get_parent().quality
	renderer+="   /   "+quality.NAMES[quality.tier].to_upper()
	resolution="WINDOW   %d × %d     /     WORLD   %d × %d"%[size.x,size.y,world.x,world.y]

func sample(now:int) -> bool:
	var elapsed:=now-previous
	previous=now
	if elapsed<=0 or elapsed==now:return false
	period+=elapsed
	count+=1
	peak=maxi(peak,elapsed)
	if period<500000:return false
	fps=count*1000000./period
	average=period*.001/count
	worst=peak*.001
	count=0
	period=0
	peak=0
	return true

func _process(_dt):
	if sample(Time.get_ticks_usec()):
		refresh()
		queue_redraw()

func _draw():
	var pos:=Vector2(905,117)
	draw_rect(Rect2(pos,Vector2(356,92)),Color("241c24f8"))
	draw_rect(Rect2(pos,Vector2(5,92)),GOLD)
	var numbers:="F3    /    SAMPLING" if not fps else "%.1f FPS     %.1f ms     PEAK %.1f ms"%[fps,average,worst]
	draw_string(FACE,pos+Vector2(18,28),numbers,HORIZONTAL_ALIGNMENT_LEFT,-1,21,GOLD)
	draw_string(FACE,pos+Vector2(18,53),renderer,HORIZONTAL_ALIGNMENT_LEFT,-1,18,WHITE)
	draw_string(FACE,pos+Vector2(18,77),resolution,HORIZONTAL_ALIGNMENT_LEFT,-1,16,WHITE)
