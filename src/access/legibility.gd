extends RefCounted
## Applied at each controller handoff. Keep raw production paint and the
## simulation untouched. Only the markings and printed labels use this ink.
static var marked:=false
static var text_size:=0
const PREFS:=["text_size","shake","story_captions","scale","colorblind","bindings"]
# High contrast inks. Black or white stencil selected by measured luminance.
const PIGMENT:=[Color("aa3f0e"),Color("efcf5e"),Color("0b7258"),Color("76c7ea")]
const DARK:=Color("101a20")
const LIGHT:=Color("fffaf2")
const SIZE:=[1.,1.15,1.30]

static func configure(prefs:Dictionary):
	marked=prefs.get("colorblind",false)
	text_size=clampi(int(prefs.get("text_size",0)),0,SIZE.size()-1)

static func stencil(dept:int)->Color:
	return DARK if PIGMENT[dept].srgb_to_linear().get_luminance()>.20 else LIGHT

static func set_size(base:int,upper:=24)->int:
	return maxi(base,mini(upper,roundi(base*SIZE[text_size])))

# Do not squeeze neighbouring controls or move a hit box for a long name.
static func fitted(face:Font,text:String,base:int,width:float,upper:=24)->int:
	if not text_size or width<=0 or base<12:return base
	var size:=set_size(base,upper)
	while size>base and face.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>width:size-=1
	return size

static func ticks(canvas:CanvasItem,dept:int,at:Vector2,pitch:float,ink:Color):
	for i in dept+1:
		canvas.draw_rect(Rect2(at.x+i*pitch,at.y,maxf(1.,pitch*.57),maxf(1.,pitch*.86)),ink)
