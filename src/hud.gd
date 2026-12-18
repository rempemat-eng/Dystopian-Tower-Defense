extends Node2D
const Words=preload("res://src/access/words.gd")
const Frame=preload("res://src/window_frame.gd")
const WindowControls=preload("res://src/window_controls.gd")
const PaintCode=preload("res://src/union_mark.gd")
const Legible=preload("res://src/access/legibility.gd")
const OrderNotes=preload("res://src/dispatch_aim.gd")
const Notes=preload("res://src/field_notes.gd")
const Actions=preload("res://src/spells.gd")
const Dry=preload("res://src/dry_ticket.gd")
const Offer=preload("res://src/field_offer.gd")
const FieldPerks=preload("res://src/field_perks.gd")
const Shifts=preload("res://src/regional/line/shifts.gd")

var _trial_manifest:=[]
func trial_specs()->Array:
	if _trial_manifest.is_empty():_trial_manifest=app.DryGame.new().convoy.values()
	return _trial_manifest

const Reserve = preload("res://src/reserve.gd")
const Map = preload("res://src/map.gd")
const Game = preload("res://src/game.gd")
const font = preload("res://art/fonts/barlow-condensed.ttf")
const heavy = preload("res://art/fonts/barlow-900.ttf")
const book = preload("res://art/fonts/barlow-500.ttf")
# Pressed steel, chalk stencils and red lead. Reserve gold for orders
# and payment, and waterline green for the depot and its equipment.
const INK = Color("192629")
const DARK = Color("0b1417")
const EDGE = Color("637472")
const PAPER = Color("ebe9df")
const SUB = Color("bdc9c4")
const GOLD = Color("eac05c")
const ORANGE = Color("ef9a7f")
const ICE = Color("a2cec8")
const TIPS = ["Rapid","Trap","Blast","Tow","Focus","Burn","Air","Burst","Spot","Push"]
const CATALOGUE := ["repeater","comb","mortar","winch","sight","pitch","flak","rack","watch","standpipe"]
@onready var app = get_parent()
var controls := {}
const Focus=preload("res://src/menu_focus.gd")
var menu_cursor:Focus
const Bindings=preload("res://src/access/bindings.gd")
var manual_bindings:Dictionary={}
var keyboard:=preload("res://src/access/keyboard_desk.gd").new()

func key_label(id:String)->String:
	if not app:return Bindings.caption(manual_bindings,id)
	var standalone:bool=app is SceneTree and game and game.line_contract<0
	if "prefs" in app and app.prefs is Dictionary:return Bindings.caption(app.prefs.get("bindings",{}),id,standalone)
	if "host" in app and app.host and "prefs" in app.host:return Bindings.caption(app.host.prefs.get("bindings",{}),id)
	return Bindings.caption(manual_bindings,id)


var key_survey:=preload("res://src/access/key_survey.gd").new()
var text_probe:Callable

func navigate(event:InputEvent,main:=false)->bool:
	if not menu_cursor:
		if not event is InputEventKey or event.keycode not in [KEY_UP,KEY_DOWN,KEY_TAB]:return false
		menu_cursor=Focus.new()
		add_child(menu_cursor)
		draw.connect(menu_cursor._refresh)
	return menu_cursor.handle(self,event,main)

# The geometry test samples the real typeface and effective submission size.
func menu_text(face:Font,at:Vector2,text:String,align:int,width:float,px:int,ink:Color):
	text=Words.text(text)
	if Legible.text_size:px=Legible.fitted(face,text,px,width-2.,20)
	if text_probe.is_valid():text_probe.call(face,at,text,align,width,px,_zone)
	draw_string(face,at,text,align,width,px,ink)

var survey:=preload("res://src/route.gd").new()
var game
var line_book
var line_index:=-1

func bind_line(records,index:int):
	line_book=records
	line_index=index

# The book also owns the field cards, which use this HUD's Ledger.
# Resolve its constants only once the controller has issued a Line shift.
func _line_rules():
	return load("res://src/regional/line/book.gd")

func _contract()->int:
	return game.line_contract if game else -1

func _line_stop()->int:
	return line_index if line_index>=0 else _line_rules().IDS.find(game.map.id)

# Keep going retains the underlying dispatch cursor. Only the waves after
# the handover count toward the next stamp and the Infinite record.
func wave_number(live=null)->int:
	if live==null:live=game
	if live.line_contract==2:return live.infinite_held()+1
	return live.wave

func _infinite_record()->int:
	return line_book.best_infinite(_line_stop()) if line_book else game.infinite_held()

func _infinite_stamps()->int:
	if line_book:return line_book.infinite_points(_line_stop())
	return mini(_line_rules().INFINITE_LIMIT,floori(float(_infinite_record())/_line_rules().INFINITE_STEP))

func _stamp_progress()->String:
	var count:=_infinite_stamps()
	if count>=_line_rules().INFINITE_LIMIT:return Words.line("ALL {count} STAMPS BANKED",{"count":count})
	return Words.line("STAMP {stamp} AT WAVE {wave}",{"stamp":count+1,"wave":(count+1)*_line_rules().INFINITE_STEP})

func _challenge_rule()->String:
	if game.restriction=="manual":
		return "%d OF %d BY HAND"%[game.hand_salvage() if _contract()>=0 else game.pickups.saved,game.map.equipment.quota]
	return Shifts.TWISTS[_line_stop()]

var drawn_modal := ""
var drawn_selection := -1
var drawn_level := 0
var drawn_repairs := 0
var drawn_scale := 0

# Godot retains drawing commands. Only invalidate the live HUD for a change
# the player can see. Reuse the sample storage, including on still frames.
class Readout:
	var data:=[]
	var index:=0
	var changed:=false

	func begin():
		index=0
		changed=false

	func observe(value):
		if index==data.size():
			data.append(value)
			changed=true
		elif typeof(data[index])!=typeof(value) or data[index]!=value:
			data[index]=value
			changed=true
		index+=1

var _readout:=Readout.new()
var _portraits:=preload("res://src/rigs.gd").PortraitCache.new()
var quiet:=preload("res://src/quiet_view.gd").new()
var alarm:=preload("res://src/hud_alert.gd").new()
var _plates:={}
const PLATE_LIMIT:=128
const Plate=preload("res://src/hud_plate.gd")

func fold(dt:float):
	if not app.prefs.get("fade_hud",false):
		if quiet.idle:quiet.wake(self)
		return
	var needed:bool=app.modal!="" or app.lesson!="" or app.tutor.practicing() or app.chosen!="" or app.selected>=0 or app.dragging or app.aimed_spell or app.aiming or app.lifting
	needed=needed or app.navigation._frame.has_point(app.cursor) or (app.game.fan and app.wind.hit(app.cursor))
	needed=needed or _loss_left>0. or app.wave_intro>0. or app.wave_clear>0. or app.duration>0. or cab_hint!="" or app.game.water!=_target.x
	needed=needed or (alarm.cue!="" and (alarm.cue!="tide" or (app.game.phase=="wave" and alarm.left<=4))) or quiet.danger(app.game)
	quiet.step(self,dt,true,app.cursor,ui_zoom(),needed or key_survey.visible)

func refresh():
	# Menus include the animated survey, result gauges and hover controls.
	if app.modal!="" or drawn_modal!="" or game!=app.game:
		queue_redraw()
		return
	var r:=_readout
	r.begin()
	r.observe(game.get_instance_id())
	r.observe(game.wave)
	r.observe(game.phase)
	r.observe(game._cursor)
	r.observe(game.enemies.size())
	r.observe(game.pickups.rebuilt)
	r.observe(game.pickups.saved)
	r.observe(game.scrap)
	r.observe(game.water)
	r.observe(game.repairs)
	r.observe(game.sweep)
	r.observe(game.wrecks.size())
	r.observe(game.spell_count)
	for id in Actions.IDS:r.observe(ceili(game.spell_cooldown(id)*10.))
	r.observe(app.prefs.scale)
	r.observe(app.prefs.tilt)
	r.observe(app.speed)
	r.observe(app.muted)
	r.observe(app.selected)
	r.observe(app.chosen)
	r.observe(app.lifting)
	r.observe(app.aimed_spell)
	r.observe(app.aiming)
	r.observe(app.dragging)
	r.observe(app.lesson)
	r.observe(app.wave_intro)
	r.observe(app.wave_clear)
	r.observe(app.notice)
	r.observe(cab_hint)
	r.observe(app.duration>0.)
	r.observe(hit(app.cursor))
	r.observe(key_survey.visible)
	if app.selected>=0:
		var tower:Dictionary=game.tower_at(app.selected)
		if tower:
			r.observe(Offer.step(tower))
			r.observe(tower.priority)
			r.observe(tower.reel)
			if tower.type=="standpipe":
				r.observe(ceili(tower.valve))
				r.observe(game.can_surge(app.selected))
			elif tower.type=="comb":
				r.observe(tower.teeth)
				r.observe(tower.retracted)
				r.observe(tower.gate)
				r.observe(tower.deploy>=.999)
	if game.map.equipment.has("tool") or (game.fan and _contract()>=0):
		r.observe(tool_status())
	alarm.read(game)
	r.observe(alarm.cue)
	r.observe(alarm.left)
	r.observe(alarm.bank)
	if game.map.id=="deadwater" and game.inspection():
		var cab:=collector()
		r.observe(roundi(100.*ram_fill(cab)))
		r.observe(cab.get("rush",0.)>0.)
		r.observe(cab.get("hp",0))
		r.observe(cab.get("rest",0.)>0.)
	if game.fan:r.observe(app.wind.hit(app.cursor))
	# Ground targets, moving wrecks and held reels have live context text.
	var live:bool=app.aimed_spell or app.lifting or app.aiming or app.chosen!="" or (not game.wrecks.is_empty() and app.on_board(app.cursor) and not app.wreck_at(app.cursor).is_empty())
	r.observe(live)
	if live or r.changed or drawn_selection!=app.selected or drawn_scale!=app.prefs.scale:queue_redraw()

func hit(p:Vector2) -> String:
	# A second input can arrive before the next redraw.
	if drawn_modal!=app.modal or drawn_selection!=app.selected or drawn_scale!=app.prefs.scale: return ""
	for key in controls:
		if controls[key].has_point(p): return key
	return ""

# Refit and repair buttons change price in place. Consume a second click
# before redraw without buying the next offer or clicking through to the road.
func current_offer(key: String) -> bool:
	match key:
		"upgrade","alternate","sell":
			return drawn_level == Offer.step(app.game.tower_at(app.selected))
		"repair":
			return drawn_repairs == app.game.repairs
	return true

func box(x,y,w,h,color):
	draw_rect(Rect2(x,y,w,h),color)

# Canvas stretch handles window density. The per-panel transform is applied
# after text layout, so include that scale only in glyph rasterization.
const JUSTIFY:=TextServer.JUSTIFICATION_KASHIDA|TextServer.JUSTIFICATION_WORD_BOUND
func label(x,y,s,size,color=PAPER,width=-1,f=font):
	s=Words.text(str(s))
	if Legible.text_size:size=Legible.fitted(f,s,int(size),float(width)-4.,mini(21,floori(y/.73)) if y<20 else 21)
	if text_probe.is_valid():text_probe.call(f,Vector2(x,y),str(s),HORIZONTAL_ALIGNMENT_CENTER if width>0 else HORIZONTAL_ALIGNMENT_LEFT,width,size,_zone)
	draw_string(f,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_CENTER if width>0 else HORIZONTAL_ALIGNMENT_LEFT,width,size,color,
		JUSTIFY,TextServer.DIRECTION_AUTO,TextServer.ORIENTATION_HORIZONTAL,get_viewport().get_oversampling()*_zone.get_scale().x)

func slab(rect:Rect2,color:Color,r:int=5):
	var p := rect.position
	var s := rect.size
	var a := Vector2(r,0)
	var b := Vector2(0,r)
	var w := Vector2(s.x,0)
	var h := Vector2(0,s.y)
	draw_colored_polygon([p+a,p+w-a,p+w+b,p+s-b,p+s-a,p+h+a,p+h-b,p+b],color)

func nut(x,y,r,c):
	var p := Vector2(x,y)
	var poly := PackedVector2Array()
	for j in 6:
		poly.append((p+Vector2.from_angle(PI*j/3.0)*r).round())
	draw_colored_polygon(poly,c)
	draw_circle(p,r*.45,INK,true,-1.,true)

# Ledger stencil and ruled margin for Union stationery.
const REGISTER = preload("res://art/register.svg")
const RULE = Color("425558")
const ENAMEL = Color("215f59")
const MARGIN = Color("134844")

# The glyphs can be under 30 px at play scale. Resample the original
# high-density ink once for each printed size instead of rounding thin
# strokes into a lower-resolution mip. Window changes clear this small cache.
var _register_size:=Vector2i.ZERO
var _ink:Dictionary={}
var _sheet:Image
var _can_print:=DisplayServer.get_name()!="headless"

func _register_icon(cell:int,center:Vector2,span:int,opacity:=1.):
	if not _can_print:return
	var transform:=get_viewport_transform()*global_transform*_zone
	var px:=clampi(roundi(transform.get_scale().x*span),1,256)
	var key:=Vector2i(cell,px)
	if _register_size!=app.rigs.size:
		_ink.clear()
		_register_size=app.rigs.size
	if not _ink.has(key):
		if _sheet==null:_sheet=REGISTER.get_image()
		var icon:=_sheet.get_region(Rect2i((cell%10)*256,(cell/10)*256,256,256))
		icon.resize(px,px,Image.INTERPOLATE_LANCZOS)
		_ink[key]=ImageTexture.create_from_image(icon)
	var dest:=Rect2((transform*center-Vector2.ONE*(px*.5)).round(),Vector2.ONE*px)
	draw_texture_rect(_ink[key],transform.affine_inverse()*dest,false,Color(1.,1.,1.,opacity))

# The two-colour Union stamp belongs on printed headings. The gaps in
# its frame and the chip in the lower left corner expose the plate itself.
static func stationery(page,p:Vector2,r:float):
	var ink:=Color("76988e")
	var edge:=Color("7f9489")
	var x:=Vector2(r,0)
	var y:=Vector2(0,r)
	var nib:=maxf(1.5,r*.115)
	page.draw_polyline([p-x*.16-y,p+x*.4-y,p+x-y*.4,p+x+y*.33],edge,nib,true)
	page.draw_polyline([p+x*.91+y*.49,p+x*.4+y,p-x*.36+y],ink,nib,true)
	page.draw_polyline([p-x*.6+y*.8,p-x+y*.4,p-x-y*.4,p-x*.4-y],edge,nib,true)
	page.draw_colored_polygon([p-y*.68,p+x*.51,p-x*.51],Color("b4b5a1"))
	page.draw_colored_polygon([p-x*.47+y*.13,p+x*.47+y*.13,
		p+x*.27+y*.56,p-x*.22+y*.56,p-x*.32+y*.38,p-x*.18+y*.31,p-x*.40+y*.28],ink)

func keycap(x,y,key:String):
	slab(Rect2(x,y,19,18),EDGE,2)
	slab(Rect2(x+1,y+1,17,16),DARK,1)
	label(x,y+13,key,13,IVORY,19)

func _margin(x,y,height):
	box(x,y,18,height,MARGIN)
	box(x+18,y,2,height,AQUA)
	for i in int((height-6)/8):
		box(x,y+5+i*8,8 if i%5==0 else 4,1,Color("53877c"))

func _sign(p:Vector2,key:String,paint:Color):
	match key:
		"help":
			for d in [-1,1]:
				draw_polyline([p+Vector2(0,8),p+Vector2(6*d,6),p+Vector2(11*d,6),p+Vector2(11*d,-8),
					p+Vector2(6*d,-8),p+Vector2(0,-6),p+Vector2(0,8)],paint,1.65,true)
				for i in [-4,0,4]:draw_line(p+Vector2(3*d,i),p+Vector2(8*d,i-1),paint,1.2,true)
		"route","regional":
			var points:=PackedVector2Array([p+Vector2(-11,5),p+Vector2(-5,-4),p+Vector2(4,3),p+Vector2(11,-5)])
			draw_polyline(points,paint,2,true)
			for q in points:
				draw_circle(q,3.5,paint,true,-1,true)
				draw_circle(q,2.,BASE,true,-1,true)
		"quit":
			draw_polyline([p+Vector2(2,-6),p+Vector2(2,-10),p+Vector2(-9,-10),
				p+Vector2(-9,10),p+Vector2(2,10),p+Vector2(2,6)],paint,1.75,true)
			draw_line(p+Vector2(-4,0),p+Vector2(10,0),paint,1.75,true)
			draw_polyline([p+Vector2(5,-5),p+Vector2(10,0),p+Vector2(5,5)],paint,1.75,true)
		"trial":
			for i in range(-1,2):
				var q:=p+Vector2(i*7,0)
				draw_line(q+Vector2(-2,8),q+Vector2(2,-8),paint,3,true)
		"training":
			# A start flag on the route ledger.
			draw_line(p+Vector2(-8,-10),p+Vector2(-8,10),paint,1.8,true)
			draw_polyline([p+Vector2(-8,-9),p+Vector2(10,-5),p+Vector2(-8,0)],paint,1.8,true)
			draw_line(p+Vector2(-12,10),p+Vector2(-4,10),paint,2,true)
		"benchmark":
			draw_arc(p+Vector2.DOWN*4,10,PI,TAU,20,paint,1.8,true)
			draw_line(p+Vector2.DOWN*4,p+Vector2(5,-3),paint,2,true)
			draw_circle(p+Vector2.DOWN*4,2,paint,true,-1,true)
			box(p.x-10,p.y+8,20,2,paint)
		"settings":
			for i in 3:
				var at:=p+Vector2(0,-7+7*i)
				draw_line(at+Vector2(-10,0),at+Vector2(10,0),paint,1.75,true)
				var q:=at+Vector2([-4,6,-1][i],0)
				draw_circle(q,3.3,paint,true,-1,true)
				draw_circle(q,1.6,BASE,true,-1,true)
		"sound":
			box(p.x-10,p.y-4,5,8,paint)
			draw_colored_polygon([p+Vector2(-7,-3),p+Vector2(-1,-8),p+Vector2(-1,8),p+Vector2(-7,3)],paint)
			if app.muted:
				for d in [-1,1]:draw_line(p+Vector2(3,-4*d),p+Vector2(11,4*d),paint,1.75,true)
			else:
				for r in [6,10]:draw_arc(p,r,-.8,.8,7,paint,1.75,true)
		"play","resume","begin_line":_triangle(p,9,paint)
		"restart":
			draw_arc(p,9,-.9,PI*1.45,24,paint,1.75,true)
			draw_polyline([p+Vector2(4,-7),p+Vector2(-2,-9),p+Vector2(1,-14)],paint,1.75,true)
		"arrow":
			draw_line(p-Vector2(11,0),p+Vector2(11,0),paint,3,true)
			draw_polyline([p+Vector2(3,-9),p+Vector2(11,0),p+Vector2(3,9)],paint,3,true)

func _wordmark():
	slab(Rect2(-14,47,556,188),DARK,12)
	_enamel(Rect2(-14,47,553,184),INK,10)
	slab(Rect2(-12,52,546,173),RULE,9)
	slab(Rect2(-13,53,546,171),BASE,8)
	box(0,53,18,171,MARGIN)
	box(18,53,2,171,AQUA)
	for x in [9,525]:
		for y in [65,209]:_stud(x,y)
	stationery(self,Vector2(58,88),17.)
	label(95,96,"T H E    W A T E R    M A I N",20,AQUA)
	box(290,88,88,1,EDGE)
	_enamel(Rect2(392,75,116,26),BASE,3)
	label(392,93,"REGIONAL LINE",16,CHALK,116,heavy)
	# Split the stencil where a metal letter would lose its counter.
	var text:="DUSTLINE"
	var size:=122
	var width:=heavy.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	# Include the stencil stretch when rasterising the extra-wide word.
	var prior:=_zone
	_zone*=Transform2D(0,Vector2(475./width,1.),0,Vector2(30,203))
	draw_set_transform_matrix(_zone)
	label(0,0,text,size,PAPER,-1,heavy)
	for i in [0,2,6]:
		var at:=heavy.get_string_size(text.left(i),HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
		var span:=heavy.get_string_size(text[i],HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
		if i==0:box(at+span*.49,-89,2.8,92,BASE)
		else:box(at+1,-46,span-2,2.7,BASE)
	_zone=prior
	draw_set_transform_matrix(_zone)
	box(0,215,523,5,ENAMEL)
	box(0,215,427,1,AQUA)
	for i in 5:draw_line(Vector2(438+12*i,215),Vector2(435+12*i,220),AQUA,5,true)
	for i in 46:box(39+int(fposmod(i*71.3,453)),116 if i%3 else 202,1+i%4,1,Color("14232580"))

func _menu_row(id:String,text:String,r:Rect2,primary:=false,enabled:=true):
	var hot:=enabled and _register(id,r)
	var p:=r.get_center().round()
	var x:=r.position.x
	var ink:=DARK if primary else (AQUA if hot else IVORY) if enabled else SUB
	if primary:
		_enamel(r,AQUA.lightened(.10) if hot else AQUA,5)
	elif hot:
		box(x,r.position.y,r.size.x,r.size.y,ENAMEL if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) else BASE)
		box(x,r.position.y+8,3,r.size.y-16,AQUA)
	var glyph:String={"retry_wave":"restart","resume_line":"arrow","continue":"arrow"}.get(id,id)
	_sign(Vector2(x+24,p.y),glyph,ink)
	var key:String={"help":"L","resume":"P","retry_wave":"Y"}.get(id,"")
	var enter:bool=primary and app.modal=="menu"
	var room:=int(r.size.x)-(112 if enter else 96)
	var face:Font=heavy if primary else font
	label(x+48,p.y+7,text,fit_size(text,face,Legible.set_size(22 if primary else 20,26),room),ink,-1,face)
	if enter:
		label(r.end.x-64,p.y+5,"ENTER",14,MARGIN,56)
	elif not key.is_empty() and enabled:
		keycap(r.end.x-32,p.y-9,key)
	elif enabled:
		var center:=Vector2(r.end.x-22,p.y)
		draw_polyline([center-Vector2(3,5),center+Vector2(2,0),center+Vector2(-3,5)],ink,1.4,true)
	if not primary:box(x,r.end.y-1,r.size.x,1,RULE)

const DISPATCH:=[
	"Coast needs one full line before the tide turns.",
	"The Board’s sent the town orders through early.",
	"Take the Pass shift."
]

func continue_label()->String:
	var saved:Dictionary=app.profile.checkpoint
	var depot:String="DIESEL" if saved.get("reserve_id")=="fuel" else ["PASS","CUT","SALT","WORKS"][saved.stop]
	return "%s   /   %s%02d"%[depot,"OT " if saved.get("overtime",false) else "W",app.save_wave]

func title():
	_space(Vector2(0,360),menu_zoom())
	var border:=maxf(48.,(360.+Frame.extra)/menu_zoom()-360.)
	box(0,-border,374,720.+border*2,DARK)
	box(0,-border,371,720.+border*2,EDGE)
	box(0,-border,370,720.+border*2,INK)
	_margin(0,-border,720.+border*2)
	box(25,-border,1,720.+border*2,RULE)
	box(35,18,308,10,DARK)
	box(35,19,308,5,IRON)
	box(35,19,308,1,EDGE)
	for x in [42,299]:
		_enamel(Rect2(x,14,36,16),IRON,2)
		for a in [6,30]:box(x+a,14,1,15,INK)
	_wordmark()

	# The top action is always the destination of Enter. A title without
	# a current shift keeps the same slot instead of moving the list up.
	var last:int=app.prefs.get("line_stop",0)
	var fresh:bool=not last and not app.has_save and app.profile.first_launch()
	var first:String="resume_line" if last else "continue" if app.has_save else "begin_line"
	var available:bool=last>0 or app.has_save or fresh
	var place:String=Words.caps(app.last_stop_name()) if last else continue_label() if app.has_save else "DEADWATER PASS" if fresh else "NO ACTIVE SHIFT"
	label(40,264,"LAST STOP" if last else "QUICK PLAY" if app.has_save else "FIRST STOP" if fresh else "CAMPAIGN",15,SUB)
	box(128,258,32,1,RULE)
	label(168,264,place,fit_size(place,heavy,18,176),AQUA,176,heavy)
	_menu_row(first,"BEGIN AT DEADWATER" if fresh else "CONTINUE",Rect2(40,280,304,40),available,available)
	var rows:=[["regional","CAMPAIGN"],["play","QUICK PLAY"],["training","TRAINING"],["help","FIELD GUIDE"],["settings","SETTINGS"]]
	for i in rows.size():
		_menu_row(rows[i][0],rows[i][1],Rect2(40,328+48*i,304,40),not available and i==0)
	_menu_row("quit","QUIT",Rect2(40,576,304,40))
	_key("credits",Rect2(40,632,148,40),BASE)
	label(40,658,"ENDING  /  CREDITS" if app.profile.seen_ending else "CREDITS",15,PAPER,148)
	_key("sound",Rect2(196,632,148,40),BASE)
	_sign(Vector2(216,652),"sound",AQUA)
	label(236,658,"UNMUTE" if app.muted else "MUTE",15,PAPER)
	keycap(312,643,"M")
	if app.has_method("_back"):
		_key("haven",Rect2(392,632,296,40),BASE)
		box(392,632,4,40,ORANGE)
		label(410,658,"HAVEN  /  FINALE PREVIEW",15,PAPER,270)
	if app.profile.checkpoint_notice:
		var copy:String=app.profile.checkpoint_notice
		_enamel(Rect2(392,248,544,40),BASE)
		box(392,248,4,40,ORANGE)
		label(408,274,copy,fit_size(copy,font,19,512),PAPER)
	elif fresh:
		_enamel(Rect2(392,248,320,80),BASE)
		box(392,248,4,80,AQUA)
		for i in DISPATCH.size():label(408,270+i*20,DISPATCH[i],15,AQUA if i==2 else SUB,-1,book)
	# A legacy save and the opt-in trial never displace the main actions.
	_space(Vector2(1280,0),menu_zoom())
	if app.has_save and last:
		button("continue",976,24,272,"QUICK PLAY    /    "+continue_label())
	if app.prefs.dry_road:
		button("trial",976,72 if app.has_save and last else 24,272,"THE DRY ROAD")
	survey.badge(self)

# The dry dock's fixed atlas slots are independent of map roster order.
const VEHICLE_SLOT = {"bike":5,"buggy":6,"hauler":7,"scrapper":8,"kite":9,"crawler":10,"boss":11,"tipper":12,"tender":19}
const BOSS_SLOT = {"rake":16,"jack":17,"tug":18}
const LOCAL_VEHICLE = 15
const BEHAVIOR = [
	"Passes jams. Faster on shoulders from wave 6.",
	"From wave 3, brakes at its first jam. Striped tailboard.",
	"Leaves a wreck. Shoves traffic and crushes scrap.",
	"Hooks for %.0f s. Destroy it to recover its tow."%Game.HOOK_SECONDS,
	"Skims the lake. Flies the ridge from wave 8.",
	Game.AUGER_DIG+" Watch its dust trail.",
	"Jam or wreck ahead? %.0f s warning, then a 3 s ram."%Game.WARNING_SECONDS
]

var _zone := Transform2D.IDENTITY
var _summary_time := 0.0
var _summary := {}
const CENTER := Vector2(640,360)
const SCRAP_HUB := Vector2(141,21)
var SCRAP_POSITION:Vector2:
	get: return SCRAP_HUB*ui_zoom()-Vector2(0,Frame.extra)

func ui_zoom() -> float:
	# Keep the two live rails clear of each other. Full sheets also need
	# a visible footer on the 720-point design canvas.
	return minf(app.prefs.scale / 100.0,1.15)

func menu_zoom()->float:
	return minf(ui_zoom(),1.0)

func _large() -> bool:
	return app.prefs.scale>100

func on_board_y(y:float) -> bool:
	return y>=48*ui_zoom()-Frame.extra and y<720+Frame.extra-70*ui_zoom()

# Each piece of hardware scales around its own bolted corner. World geometry
# stays fixed. Store hits in screen space for input, drag, tests and lessons.
func _space(anchor:=Vector2.ZERO, zoom:=1.0, edge:=0.):
	_zone=Transform2D(0,Vector2.ONE*zoom,0,anchor*(1.-zoom)+Vector2(0,edge*Frame.extra))
	draw_set_transform_matrix(_zone)

func _register(id:String,rect:Rect2) -> bool:
	# Project adjoining edges identically at non-integer interface scales.
	var start:=_zone*rect.position
	# Use the gap below the statistics for the short action's pointer area.
	# Keep the visible paint and the common bottom inset unchanged.
	if id in ["priority","surge","reel"]:
		var end_y:float=(_zone*rect.end).y
		start.y=maxf((_zone*Vector2(0,684)).y,minf(start.y,end_y-25.))
	controls[id]=Rect2(start,_zone*rect.end-start)
	return controls[id].has_point(app.cursor)

var _visible_plates:Array[ArrayMesh]=[]

func _draw():
	_visible_plates.clear()
	game = app.game
	controls.clear()
	if drawn_modal!=app.modal:
		_summary_time=0.0
		_summary=game.run_summary() if app.modal in ["won","lost"] else {}
	drawn_modal = app.modal
	drawn_selection = app.selected
	drawn_level = Offer.step(game.tower_at(app.selected)) if app.selected >= 0 else 0
	drawn_repairs = game.repairs
	drawn_scale = app.prefs.scale
	_space()
	if app.modal=="menu":
		title()
	elif app.modal in ["route","shop","staff","relief"]:
		survey.draw(self)
	elif showing_breach():
		_last_draw()
	elif app.modal!="":
		draw_rect(Frame.bounds(),Color("080f12ac"))
		_space(CENTER,menu_zoom())
		match app.modal:
			"help":
				if not app.guide:guide()
			"ledger": ledger()
			"settings": settings()
			"trial":app.trial_ticket.draw(self)
			"pause": pause_panel()
			"leave": leave_confirm(_line_exit_only() or Dry.active(game),app.leave_target)
			"confirm": confirm()
			"won","lost": outcome()
	else:
		if app.chosen:
			_space(app.layer.position,1.)
			draw_set_transform(app.layer.position,0.)
			Notes.pads(self,game,app.chosen,app.cursor-app.layer.position)
			_space()
		top_bar()
		dock()
		if not app.tutor.practicing():
			_crew()
			if game.mode==0:_preview()
			if app.lesson in ["","traffic"]:
				_dispatch()
				if not app.chosen and app.selected<0 and not app.aimed_spell and not app.lifting and not app.aiming:
					spend_receipt()
		elif app.lesson in ["lift","pump","vent"]:_crew()
		if app.lesson in ["","traffic"]:hint()
	_portraits.finish()
	_space()
	if key_survey.visible:key_survey.paint(self,app.cursor,not app.modal and not app.guide and not app.ending)

func tool_status() -> String:
	return game.rules.call("tool_status",game)

func _crew():
	# Orders stay bolted below the depot at every scale and on every stop.
	# During hands-on drills expose just the piece of kit being taught.
	_space(Vector2.ZERO,ui_zoom(),-1.)
	var y:=50
	var practice:bool=app.tutor.practicing()
	var x:=7
	if not practice and (_contract()<0 or game.restriction=="manual"):
		var r:=Rect2(x,y,130,30)
		if game.restriction=="manual":
			slab(r,WELL,3)
			label(x,y+21,"%d / %d BY HAND"%[game.hand_salvage() if _contract()>=0 else game.pickups.saved,game.map.equipment.quota],16,GOLD,130,heavy)
		elif game.yard_ready():
			_key("yard",r,IRON,true)
			keycap(x+8,y+5,"V")
			label(x+34,y+21,Words.line("TAKE {amount}",{"amount":unclaimed_value()}),16,STAMP,90,heavy)
		else:
			_key("sweep",r,IRON,game.sweep)
			keycap(x+8,y+5,"V")
			var auto_text:="AUTO SCRAP ON" if game.sweep else "AUTO SCRAP OFF"
			label(x+31,y+20,auto_text,fit_size(auto_text,heavy,15,94),STAMP if game.sweep else PAPER,94,heavy)
		x+=135
	if game.fan and _contract()>=0:
		var vane:="FAN    /    "+tool_status().to_upper()
		slab(Rect2(x,y,200,30),WELL,3)
		label(x+4,y+21,vane,fit_size(vane,heavy,16,192),CHALK,192,heavy)
		x+=205
	elif game.fan or game.map.equipment.has("tool"):
		var state:String
		var nameplate:String
		if game.fan:
			state="SET" if app.aiming else "AIM" if game.phase=="build" else "RUNNING"
			if game.restriction=="fixed":state="FIXED"
			nameplate="FAN"
		else:
			var tool:Dictionary=game.map.equipment.tool
			state="PICK" if app.lifting else tool_status()
			nameplate=tool.label
		var ready:=state in ["AIM","SET","READY","PICK"]
		var active:bool=app.lifting or app.aiming
		_key("aim" if game.fan else "tool",Rect2(x,y,150,30),IRON,active)
		keycap(x+7,y+5,"G" if game.fan else key_label("tool"))
		label(x+29,y+21,nameplate,15,STAMP if active else CHALK,46,heavy)
		slab(Rect2(x+77,y+4,68,21),WELL,3)
		label(x+77,y+20,state,15,GOLD if ready else SUB,68,heavy)
		x+=155
	if not practice:
		if game.fitting==Game.CREW_VAN:
			if van_ready():
				_key("van_pause",Rect2(x,y,164,30),WELL)
				keycap(x+6,y+5,"P")
				label(x+37,y+21,"CREW VAN READY",16,AQUA,-1,heavy)
		elif _contract()<0 and game.wave>=Game.REPAIR_WAVE:_repair_plate(x,y)
	_space()

func van_ready()->bool:
	return game.relief_ready() and app.profile.pool(game.stop).size()>game.loadout.size()

func repair_status() -> String:
	if game.fitting==Game.CREW_VAN:return "VAN"
	if game.repairs>=game.repair_limit():return "USED"
	if game.water>=game.starting_water():return "FULL"
	return str(game.repair_cost())

func next_repair_wave(live)->int:
	if live.line_contract!=2:return maxi(15,ceili(live.wave/5.)*5)
	var end:int=live.waves.size()
	var extra:=maxi(1,ceili((live.wave-end)/5.))
	return end+5*extra-live.infinite_origin

func repair_hint(live=game) -> String:
	if live.fitting==Game.CREW_VAN:return "Crew van    /    Depot repairs unavailable this shift."
	if live.repairs>=live.repair_limit():
		if live.overtime and live.fitting!=5:return "No spare seals. Finish wave %d for another repair at %d scrap."%[next_repair_wave(live),Game.RETURN_REPAIR]
		return "All depot repairs used this run."
	if live.water>=live.starting_water():return "J    /    Spend scrap to restore 1 %s. Depot full at %d."%[Reserve.unit(live.reserve_id),live.starting_water()]
	var cost:int=live.repair_cost()
	var text:="Repair %d of %d    /    Spend %d scrap to restore 1 %s"%[live.repairs+1,live.repair_limit(),cost,Reserve.unit(live.reserve_id)]
	if live.scrap<cost:text+="    /    Need %d more scrap"%(cost-live.scrap)
	return text

func _repair_plate(x:int,y:int):
	var ready:bool=game.can_repair()
	_key("repair",Rect2(x,y,165,30),AQUA if ready else IRON)
	keycap(x+8,y+5,"J")
	label(x+33,y+21,"+1 "+_stock(),16,STAMP if ready else SUB,-1,heavy)
	slab(Rect2(x+101,y+4,59,21),WELL,3)
	var status:=repair_status()
	if status.is_valid_int():
		nut(x+113,y+14,7,GOLD if ready else SUB)
		label(x+122,y+20,status,16,GOLD if ready else ORANGE,36,heavy)
	else:label(x+101,y+20,status,15,SUB,59,heavy)

func _preview():
	var group:String=game.preview_train()
	if group.is_empty() or app.lesson!="":return
	_space(Vector2(1280,0),ui_zoom(),-1.)
	var pitch:=mini(27,212/group.length())
	var x:=1273-58-group.length()*pitch
	_enamel(Rect2(x,50,1273-x,30),BASE)
	label(x+9,71,"NEXT",15,GOLD,-1,heavy)
	for i in group.length():
		var spec:Dictionary=game.convoy[group[i]]
		var start:=x+52+pitch*i
		if Dry.bespoke(spec):Dry.ink(self,spec,Vector2(start+pitch*.5,65),pitch)
		else:portrait(vehicle_slot(spec),start,65-pitch/2,pitch)
	_space()

# Highlight the largest new demand on the defence. Compare dispatches,
# never enemy HP or a hard-coded wave table. The register above the road
# still lists the count of every class, including Drought reinforcements.
func pressure(board)->Dictionary:
	var row:Dictionary=board.dispatch()
	var total:int=row.formation.replace(" ","").length()
	var previous:String=board.waves[board.wave-2].formation if board.wave>1 and board.wave<=board.waves.size() else ""
	var best:={}
	var rise:=-INF
	for code in board.convoy:
		var count:int=row.formation.count(code)
		if not count:continue
		var spec:Dictionary=board.convoy[code]
		var kind:String=spec.type
		var delta:int=count-previous.count(code)
		var basic:=kind in ["bike","buggy"]
		var specialist:bool=not basic or (kind=="bike" and board.wave==board.map.shoulder_run and count*2>=total)
		if best:
			if kind!="boss":
				if not specialist and best.specialist:continue
				if specialist==best.specialist and (delta<rise or (delta==rise and count<=best.count)):continue
		var names:=vehicle_name(spec)
		if count>1:names=names.trim_suffix("y")+"ies" if kind=="buggy" else names+"s"
		best={"class":kind,"total":total,"count":count,"label":names if kind=="boss" and count==1 else "%d %s"%[count,names],
			"specialist":specialist,"advice":_advice(board,spec)}
		rise=delta
		if kind=="boss":break
	return best

func _advice(board,spec:Dictionary)->String:
	if spec.has("trial"):return Dry.JOBS[spec.type][2]
	match spec.type:
		"bike":return "Cover shoulders" if board.wave>=board.map.shoulder_run else "Slip past jams"
		"buggy":return "%d %s on arrival"%[manifest_take(spec,board),_unit()]
		"hauler":return "Collect wrecks"
		"scrapper":return "Collect before tow"
		"crawler":return "Fit Listening set"
		"kite":return "Ratchet or Cloudburst"
		"tipper":return "Fan clears dust"
		"flatbed":return "Lift wrecks early"
		"tender":return "Guard wet banks" if board.restriction=="dry" else "Pump wet banks"
		"boss":
			if board.mode==2:return "Strip boss armour"
			match spec.get("machine",""):
				"jack":return "Lift its marked wreck"
				"rake":return "Fan clears dust"
				"tug":return "Opens all gates"
			return "Guard the last bend"
	return spec.get("hint","")

# The double chevron marks one reinforced cab. Its base type, load
# and plate count do not change. Only the first matching hull is tougher.
static func foreman_label(live:Game)->String:
	var code:String=live.dispatch().get("foreman","")
	if not code:return ""
	return "Reinforced %s   •   double chevron"%vehicle_name(live.convoy[code])

static func hull_label(live:Game,spec:Dictionary)->String:
	var row:=live.dispatch()
	var hp:=maxi(1,roundi(spec.hp*row.scale))
	var code:String=row.get("foreman","")
	if not code or live.convoy[code].type!=spec.type:return "%d HP"%hp
	if live.phase=="wave" and live._cursor>row.formation.find(code):
		# Once the reinforced cab is gone, all remaining hulls are standard.
		if not live.enemies.any(func(cab):return cab.get("foreman",false)):return "%d HP"%hp
	var special:="Double chevron %d HP"%roundi(hp*Game.FOREMAN_SCALE)
	return special if row.formation.count(code)==1 else "%d HP   /   %s"%[hp,special]

func dispatch_preview(board)->String:
	var note:=pressure(board)
	var advice:String=note.advice
	if alarm.cue=="tide":advice="Bank %d floods at %d s"%[alarm.bank+1,alarm.left]
	elif board.dispatch().has("foreman"):return ("%d inbound · %s"%[note.total,foreman_label(board)]).to_upper()
	return ("%d inbound · %s · %s"%[note.total,note.label,advice]).to_upper()

# One sign hangs off the manifest rail. The two brass stops run in first,
# the type seats on the rebound, then a rule sweeps under the line.
func _stamp(age:float,number:int,title:String,receipt:String,tint:Color):
	var zoom:=minf(ui_zoom(),1.)
	_space(Vector2(734,0),zoom,-1.)
	var seat:=smoothstep(0.,.17,age)
	var y:=roundf(56.*ui_zoom()/zoom+4.*(1.-seat))
	var reach:=roundf(184.*smoothstep(-.07,.13,age))
	slab(Rect2(734.-reach,y,2*reach,48),WELL)
	for side in [-1.,1.]:
		var stop_x:float=734.+side*(reach-8.)
		box(stop_x-2,y+6,4,34,tint)
		_stud(stop_x,y+23)
	if age>=.13:
		var x:=568.
		box(x,y+6,42,35,IRON)
		label(x,y+33,"%02d"%number,26,tint,42,heavy)
		label(623,y+21,title,fit_size(title,heavy,20,271),CHALK,-1,heavy)
		label(623,y+39,receipt,fit_size(receipt,font,16,271),tint)
		box(623,y+44,roundf(271.*smoothstep(.14,.52,age)),1,tint)
	_space()

const BREACH_TIME:=.68
func showing_breach()->bool:
	# The result and checkpoint are final on the decisive tick. Keep the
	# world in view just long enough to follow the last load to its gate.
	return app.modal=="lost" and not _fatal.is_empty() and not game.water and _summary_time<BREACH_TIME

func _last_draw():
	var gate:=Map.screen(game.map.road.back())
	var tip:=gate.clamp(Vector2(8,10),Vector2(1272,710))
	var x:=clampf(tip.x,204.,1076.)
	var y:=clampf(tip.y+(-130. if tip.y>360. else 84.),18.,620.)
	var prog:=smoothstep(.035,.5,_summary_time)
	draw_rect(Frame.bounds(),Color(INK,.10+.31*prog))
	draw_line(tip,Vector2(x,y+35),ORANGE,1.5,true)
	slab(Rect2(x-182.,y,364.,75),WELL)
	box(x-174,y+7,5,60,RUST)
	label(x-155,y+30,"DEPOT DRY",26,CHALK,-1,heavy)
	var cause:=loss_reason()
	label(x-155,y+52,cause,fit_size(cause,font,18,316),PAPER)
	var levels:=maxi(1,_fatal.amount)
	for i in levels:
		var slot:=90./levels
		box(x+69+i*slot,y+14,slot-2,15,ORANGE if float(i)+.5<levels*(1.-prog) else IRON)
	box(x-155,y+62,315,2,IRON)
	box(x-155,y+62,315.*(1.-prog),2,ORANGE)

func collector()->Dictionary:
	if game.map.id=="deadwater" and game.inspection():
		for e in game.enemies:
			if e.type=="boss" and not e.has("machine") and not e.has("tanks"):return e
	return {}

static func ram_fill(cab:Dictionary)->float:
	if cab.get("rush",0.)>0:return 1.
	var seconds:float=cab.get("warning",0.)
	return clampf(1.-seconds/maxf(seconds,cab.get("warning_seconds",Game.WARNING_SECONDS)),0.,1.) if seconds>0 else 0.

const SPARE:=250

func ready_refit()->Dictionary:
	if game.scrap<SPARE:return {}
	var choice:Dictionary={}
	for post in game.towers:
		if not post.upgrade_cost or post.upgrade_cost>game.scrap:continue
		if not choice or post.upgrade_cost<choice.upgrade_cost:choice=post
	return choice

func idle_tip()->String:
	if game.scrap<SPARE:return ""
	var post:=ready_refit()
	if post:return Words.line("View {crew} upgrade",{"crew":Words.text(game.tower_spec(post.type).name)})
	if game.can_repair():return "J   Restore 1 "+_unit()
	return "Spend spare scrap on another crew."

func spend_receipt():
	# Never compete with a deadline or the next dispatch for its text slot.
	# Opening this ticket only selects the suggested crew. Only the highlighted control spends scrap.
	if game.scrap<SPARE:return
	var post:=ready_refit()
	if not post:return
	_space(Vector2.ZERO,ui_zoom(),-1.)
	var r:=Rect2(7,89,251,29)
	_key("view_refit",r,GOLD)
	var text:=idle_tip()
	label(17,109,text,fit_size(text,heavy,16,177),STAMP,-1,heavy)
	_cost_mark(204,103,STAMP)
	label(213,109,str(post.upgrade_cost),16,STAMP,30,heavy)
	label(241,109,"›",18,STAMP,13,heavy)
	_space()

# The route sheet owns this line. On a first visit it replaces the generic
# placement sentence. Keep the forecast, urgent prompts and spell aim free.
func first_move(live:Game)->String:
	if live.line_contract!=0 or live.phase!="build" or live.wave!=1:return ""
	if live.challenge or live.overtime or not line_book:return ""
	if line_index<0 or line_index>=line_book.IDS.size() or line_book.IDS[line_index]!=live.map.id:return ""
	if line_book.cleared(line_index) or line_book.taught(live.map.id):return ""
	return Words.text(line_book.MOVE[line_index])

func lesson_tip()->String:
	if not game.postings or game.challenge or game.overtime or game.line_contract==3:return ""
	match game.map.id:
		"deadwater":
			var last:int=game.waves.size()
			if game.wave in [last-1,last]:
				var when:="WAVE %d"%last if game.wave==last-1 else "FINAL WAVE"
				var cost:int=game.wave_limit() if game.wave==last-1 else game.take_at_gate(game.convoy.X.damage)
				if not cost:return "Depot sealed this wave."
				return "%s   /   Toll collector can take up to %d water."%[when,cost]
			if game.phase=="build":
				if game.wave==last-2:return "Guard the last bend. The Toll collector charges in wave %d."%last
				match game.wave:
					3:return Words.line("Select a crew. Press {upgrade} twice, then choose {left} or {right}.",{"upgrade":key_label("upgrade"),"left":key_label("left"),"right":key_label("right")}) if _contract()>=0 else "Select a crew and choose one of its two upgrades."
					4:return "Spillway    /    Optional flood for %d scrap during a wave."%game.spill_cost()
					5:return "Each light vehicle adds scrap to a wreck, up to 42."
			elif game.wave==2 and game.wrecks:return "Click for scrap now or risk a Picker stealing a bigger haul."
			elif game.wave==4 and can_spill():return Words.line("{spell}    /    Click the road to slow a queue for {cost} scrap.",{"spell":key_label("spill"),"cost":game.spill_cost()})
		"limekiln":
			if game.phase=="build":
				match game.wave:
					3:return "Tow hook holds the cab carrying the biggest load."
					4:return "Loose wrecks pay at wave clear. Click early to beat a Picker." if _contract()>=0 else "Press V to change automatic scrap collection."
					5:return "Spend scrap at the merge to cover both roads." if _contract()>=0 else "Buy back lost water with scrap beside the water gauge."
		"salt":
			if game.phase=="build":
				match game.wave:
					3:return Words.line("Select a crew and press {key} to change its target.",{"key":key_label("priority")})
					4:return "Sell a crew to cover a different bend."
	return ""

# On a clear the dispatch cursor has already advanced to the next wave.
func clear_receipt(live,paid:int)->String:
	var bonus:int=live.clear_bonus(live.wave-1)
	if not bonus:return Words.line("{earned} earned",{"earned":paid})
	return Words.line("{earned} earned    +    {bonus} clear bonus",{"earned":paid-bonus,"bonus":bonus})

func _dispatch():
	# The launch card gives way to the next deadline. Keep this space
	# clear of commands at 115% and clear of the Relief train on the right.
	alarm.read(game)
	var text:String=alarm.text(game)
	var opening:bool=app.wave_intro>0 and game.phase=="wave" and alarm.cue in ["","tide"]
	var tint:=ORANGE
	var y:=50.
	if game.phase=="build":
		if app.wave_clear>0:
			_stamp(1.95-app.wave_clear,wave_number()-1,Words.line("ROAD CLEAR     /     +{scrap} SCRAP",{"scrap":app.paid}),
				clear_receipt(game,app.paid),AQUA)
			return
		text=dispatch_preview(game)
		tint=AQUA if alarm.cue=="tide" else IVORY
	elif opening:
		var line:=foreman_label(game)
		if not line:line="%d inbound    /    %s"%[_dispatch_size,pressure(game).label]
		_stamp(1.55-app.wave_intro,wave_number(),Words.caps(game.dispatch().name),line,GOLD)
		return
	elif alarm.cue=="tide":tint=GOLD if alarm.left<=3 else AQUA
	elif alarm.cue=="surge":tint=AQUA
	var boss:=collector()
	var meter:=-1.
	if boss:
		var action:="RAM READY"
		if boss.warning>0:action="RAM IN %.1f s"%(.1*ceili(boss.warning*10.))
		elif boss.rush>0:action="RAMMING"
		elif boss.rest>0:action="RAM RESETTING"
		else:action="TOLL COLLECTOR"
		text="%s   /   −%d WATER AT DEPOT"%[action,boss.damage]
		if boss.has("toll_line"):
			var urgent:bool=boss.warning>0 or boss.rush>0
			var debit:int=game.take_at_gate(boss.damage)
			var counter:=spill_status() if not can_spill() else key_label("spill")+"   STOP RAM"
			if boss.rush>0:counter="TOO LATE"
			if not debit:counter="DEPOT SEALED"
			var x0:=553.
			var y0:=50.*ui_zoom()-Frame.extra
			var height:=76 if urgent else 56
			_space()
			slab(Rect2(x0,y0,362,height),WELL,5)
			box(x0,y0,4,height,ORANGE if urgent else GOLD)
			label(x0+12,y0+25,action,22 if urgent else 18,ORANGE if urgent else PAPER,-1,heavy)
			if urgent:label(x0+167,y0+25,counter,20,GOLD,183,heavy)
			else:label(x0+170,y0+24,"−%d WATER AT DEPOT"%debit if debit else "DEPOT SEALED",16,GOLD,180)
			if urgent:
				for i in 24:box(x0+12+14*i,y0+33,13,7,ORANGE if i<24*ram_fill(boss) else EDGE)
			var foot:=y0+height-18
			var health:float=clampf(float(boss.hp)/boss.max_hp,0.,1.)
			var span:=118 if urgent and debit else 176
			box(x0+12,foot-4,span,7,EDGE)
			box(x0+12,foot-4,span*health,7,AQUA)
			label(x0+span+16,foot+5,Words.line("{current} / {max} HP",{"current":int(boss.hp),"max":int(boss.max_hp)}),16,IVORY,130,heavy)
			if urgent and debit:label(x0+267,foot+5,"−%d WATER"%debit,16,GOLD,85,heavy)
			return
		tint=ORANGE if boss.warning>0 or boss.rush>0 else GOLD
		meter=ram_fill(boss)
	elif not app.chosen and app.selected<0 and not app.aimed_spell and not app.lifting and not app.aiming:
		var teach:=lesson_tip()
		if game.phase=="build" or not text:
			var spend:=idle_tip()
			if teach and (game.phase=="build" or game.wave in [2,4]):
				text=teach
				tint=ORANGE if game.wave>=game.waves.size()-1 else IVORY
			elif spend and not ready_refit() and not text:
				text=spend
				tint=GOLD
	if not text:return
	var width:=heavy.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+38
	var zoom:=minf(ui_zoom(),380./width)
	# Compress only the ticket. Its top edge stays below the scaled rail.
	y*=ui_zoom()/zoom
	_space(Vector2(734,0),zoom,-1.)
	var x:=734.-width*.5
	slab(Rect2(x,y,width,30),WELL)
	for side in [-1,1]:
		box(732+side*(width/2-7),y+7,4,16,tint)
	label(x,y+21,text,17,tint,width,heavy)
	if meter>=0:
		var span:=(width-20.)/20.
		for i in 20:box(x+10+i*span,y+29,span-1.,5,ORANGE if meter*20>i else EDGE)
	_space()


static func vehicle_slot(spec:Dictionary)->int:
	if spec.type=="boss":return BOSS_SLOT.get(spec.get("machine",""),VEHICLE_SLOT.boss)
	return VEHICLE_SLOT.get(spec.type,LOCAL_VEHICLE)

static func vehicle_name(spec:Dictionary)->String:
	return spec.get("name",Game.LEAK_NAMES.get(spec.type,spec.type.capitalize()))

# Slots 5–19 are reserved for vehicles and tools. Branch rows use the
# catalogue index directly. A loadout position never selects the model.
static func tower_slot(index:int,branch:int=-1)->int:
	return index+15 if index>=5 and branch<0 else index

func portrait(index:int,x,y,size,branch:=-1,level:=2):
	var source := Rect2(index*100,0,100,100) if branch<0 else Rect2((index*2+branch)*120,100+(level-2)*116,120,116)
	_portraits.draw(self,app.rigs.portraits,source,Rect2(x,y,size,size),_zone,app.rigs.size.x/1280.)

# Odometers update over a short, fixed interval. Affordability always checks
# the simulation's balance, even on the first frame of a transaction.
var _run_id := -1
var _source := Vector2.ZERO
var _target := Vector2.ZERO
var _display := Vector2i.ZERO
var _tick := 0.0
const TICK_TIME := .23
const LOSS_TIME := 2.1
var _lost := 0
var _loss_left := 0.

var _arrivals:=0
var _hauler:=""
var _forfeit:=0
var _fatal:={}

func _unit()->String:
	return Reserve.unit(game.reserve_id)

func _stock()->String:
	return Reserve.short_name(game.reserve_id)

static func entry_goal(live:Game)->String:
	if live.line_contract==3:return "Hold all four waves. A loss restarts this contract."
	if live.line_contract==2:return "Survive as long as you can. Every five waves earn a stamp, up to three."
	if live.reserve_id!="water":
		return Words.line("{waves} waves. Raiders take {resource} at the depot. At zero you lose.",{"waves":live.waves.size(),"resource":Words.text(Reserve.unit(live.reserve_id))})
	if live.overtime:return "Protect the depot. Stand down between waves before the water runs out."
	return Words.line("{waves} waves. Each raider at the depot takes water. At zero you lose.",{"waves":live.waves.size()})

func breach_receipt()->String:
	var subject:=Words.count("{count} vehicle","{count} vehicles",_arrivals) if _arrivals>1 else _hauler
	var line:=Words.line("{who} reached the depot    /    −{amount} {resource}",{"who":Words.text(subject),"amount":_lost,"resource":Words.text(_unit())})
	if _forfeit:line+=Words.line("    /    {amount} scrap stolen",{"amount":_forfeit})
	return line

func pressure_loss(amount:int,unit:="",forfeit:=0):
	# Keep a short impression in the empty cells of the gauge. Voluntary
	# a Standpipe surge never calls this.
	if _run_id!=app.game.get_instance_id():snap_counters()
	# A later arrival in the same tick can still carry a load away
	# but cannot take any more water or replace the decisive vehicle.
	if amount<=0:
		if _fatal:_fatal.stolen+=forfeit
		return
	if _loss_left<=0.:
		_arrivals=0
		_forfeit=0
	_arrivals+=1
	_hauler=unit if unit else app.game.last_leak
	_forfeit+=forfeit
	if app.game.water==0:
		_fatal={"unit":_hauler,"amount":amount,"stolen":_forfeit}
	_lost=mini(_lost+amount,app.game.starting_water()-app.game.water)
	_loss_left=LOSS_TIME
	queue_redraw()

func snap_counters():
	# A restart can change duty between two draws. Costs and receipts must
	# switch with the odometer, including on the frame of departure.
	game=app.game
	if _run_id!=app.game.get_instance_id():_fatal.clear()
	_lost=0
	_loss_left=0.
	_run_id = app.game.get_instance_id()
	_target = Vector2(app.game.water,app.game.scrap)
	_source = _target
	_display = Vector2i(_target)
	_tick = TICK_TIME

func _process(delta):
	if app.modal in ["won","lost"] and _summary_time<1.:
		_summary_time=minf(1.,_summary_time+delta)
		queue_redraw()
	if _run_id!=app.game.get_instance_id() or app.modal!="":
		snap_counters()
		return
	if _loss_left>0.:
		_loss_left=maxf(0.,_loss_left-delta)
		if _loss_left==0.:_lost=0
		queue_redraw()
	var actual := Vector2(app.game.water,app.game.scrap)
	if actual!=_target:
		_source = Vector2(_display)
		# A debit must agree with the cards immediately, even if an
		# income tick was halfway up when a player spent the money.
		if actual.y<_target.y:_source.y=actual.y
		if actual.x>_target.x:_lost=maxi(0,_lost-int(actual.x-_target.x))
		_target = actual
		_tick = 0
	if _tick>=TICK_TIME: return
	_tick = minf(_tick+delta,TICK_TIME)
	_display = Vector2i(_source.lerp(_target,1.-pow(1.-_tick/TICK_TIME,2.)).round())
	queue_redraw()

const STAMP = Color("141b1c")
const BASE = Color("203235")
const IRON = Color("2d4143")
const BRASS = Color("c4a37c")
const IVORY = Color("c4cdc4")
const CHALK = Color("ebe9df")
const WELL = Color("101c1f")
const RUST = Color("814034")
const AQUA = Color("85d4c5")
const PAINT = [Color("ab4934"),Color("83beae"),Color("c1b8a5"),Color("dda453"),Color("adc4cf"),Color("e59b74"),
	Color("92bbcf"),Color("cfac8b"),Color("c4c790"),Color("8ed1bd")]

func _stud(x,y):
	box(x-2,y-2,5,6,Color("0f1618"))
	box(x-1,y-2,3,5,BRASS)
	box(x-2,y-1,5,3,BRASS)
	box(x-1,y-1,2,1,CHALK)
	draw_line(Vector2(x-1,y+1),Vector2(x+2,y-1),BASE,1,true)

func _enamel(r:Rect2,paint:Color,notch:int=5):
	draw_mesh(plate_mesh(r,paint,notch,_visible_plates),null)

# draw_mesh queues an RID, not a strong reference. The HUD, guide and
# lesson each retain their own visible plates until their next repaint.
# A cache turnover in one canvas must not erase a neighbour's buttons.
func plate_mesh(r:Rect2,paint:Color,notch:int,visible_list:Array[ArrayMesh])->ArrayMesh:
	# A fixed vocabulary of plate sizes, keyed by local position rather
	# than screen coordinates. Zoom, window size and wave do not add copies.
	var style:=(paint.to_rgba32()<<8)|notch
	if not _plates.has(r):
		if _plates.size()>=PLATE_LIMIT:_plates.clear()
		_plates[r]={}
	var options:Dictionary=_plates[r]
	if not options.has(style):
		options[style]=Plate.new().make(r,paint,notch)
	visible_list.append(options[style])
	return options[style]

func _key(id:String,r:Rect2,paint:Color,active:=false):
	var hot:=_register(id,r)
	var steel:=AQUA if active else paint
	var press:=hot and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	_enamel(r,steel.darkened(.12) if press else steel.lightened(.09) if hot else steel,4)
	if hot:box(r.position.x+6,r.end.y-4,r.size.x-12,1,MARGIN if active else AQUA)

func _triangle(center:Vector2,size:int,c:Color):
	draw_colored_polygon([center+Vector2(-size*.56,-size),center+Vector2(size*.87,0),center+Vector2(-size*.56,size)],c)

# A solid silhouette always accompanies a water count.
func water_quantity(center:Vector2,paint:Color):
	Reserve.stamp(self,center,"water",paint)

func _control_glyph(id:String,r:Rect2):
	var p:=r.get_center().round()-Vector2(0,1)
	var paint:=CHALK
	_key(id,r,IRON if id=="pause" else INK,id=="speed" and app.speed==2)
	match id:
		"speed":
			if app.speed==2:paint=STAMP
			_triangle(p-Vector2(16,0),6,paint)
			_triangle(p-Vector2(7,0),6,paint)
			label(p.x+3,p.y+6,"%d×"%app.speed,17,paint,-1,heavy)
		"sound","help":_sign(p,id,paint)
		"pause":
			for x in [-7,2]:box(p.x+x-(23 if r.size.x>60 else 0),p.y-7,5,14,AQUA)
			if r.size.x>60:label(p.x-6,p.y+6,"PAUSE",17,paint,-1,heavy)

func _divider(x):
	box(x,5,1,35,DARK)
	box(x+1,5,1,35,RULE)

# The top register has one shared name source. A long two-word
# entry gets two baselines and a shorter icon row, never ellipses.
static func call_sign(spec:Dictionary)->String:
	return Words.caps(vehicle_name(spec))

static func register_lines(text:String,face:Font,width:int)->PackedStringArray:
	if face.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x<=width-3 or " " not in text:
		return PackedStringArray([text])
	return text.split(" ",false,1)

func _manifest_name(x:int,width:int,text:String,ink:Color):
	var rows:=register_lines(text,heavy,width)
	var parent:=_zone
	for i in rows.size():
		var line:=rows[i]
		var em:=12 if rows.size()==1 else 11
		var span:=heavy.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,em).x
		var squeeze:=minf(1.,(width-3.)/span) if span else 1.
		var anchor:=Vector2(x+width*.5,(40 if rows.size()==1 else 30+i*12))
		_zone=parent*Transform2D(0.,Vector2(squeeze,1.),0.,anchor)
		draw_set_transform_matrix(_zone)
		label(-span*.5,0,line,em,ink,-1,heavy)
	_zone=parent
	draw_set_transform_matrix(_zone)

# Keep the same portrait slots when a type runs out. Units already on the
# road and entries waiting at the gate both count toward the live total.
var _convoy:=[]
var _codes:=[]
var _pending:={}
var _traffic:={}
var _lineup:=PackedInt32Array()
var _formation:=""
var _dispatch_index:=-1
var _manifest_id:=-1
var _dispatch_size:=0
var _remaining:=0

func _read_counts():
	# Lessons swap boards before the next draw. Count the active manifest.
	var live=app.game
	var formation:String=live.dispatch().formation
	if _manifest_id!=live.get_instance_id() or _convoy.size()!=live.convoy.size():
		_manifest_id=live.get_instance_id()
		_convoy=live.convoy.values()
		_codes=live.convoy.keys()
		_dispatch_index=-1
		_pending.clear()
		_traffic.clear()
		_lineup.resize(_codes.size())
	if _formation!=formation or _dispatch_index!=live._cursor:
		_formation=formation
		_dispatch_index=live._cursor
		_dispatch_size=0
		for i in _codes.size():
			var code:String=_codes[i]
			_pending[_convoy[i].type]=formation.count(code,_dispatch_index)
			_dispatch_size+=formation.count(code)
	for type in _pending:_traffic[type]=_pending[type]
	if not app.tutor.practicing():
		for unit in live.enemies:_traffic[unit.type]+=1

func lineup_counts() -> Dictionary:
	_read_counts()
	return _traffic.duplicate()

func inspection_label()->String:
	if game.inspection():return "INSPECTION NOW"
	var next:int=maxi(game.waves.size(),game.wave+(5-game.wave%5)%5)
	return "INSPECTION  W%d"%next if next<10000 else "INSPECTION  +%d"%(next-game.wave)

# A manifest shows a single fresh arrival. A cab hover uses its actual
# current load, including dropped trailers and any local crew reductions.
static func manifest_take(spec:Dictionary,live:Game=null)->int:
	var debit:int=spec.damage
	if live and spec.get("trial","")=="train" and live.tractor:debit=live.tractor.damage
	return live.take_at_gate(debit) if live and live.limited() else debit

static func gate_debit(spec:Dictionary,live:Game=null)->String:
	var amount:=manifest_take(spec,live)
	return "−%d"%amount if amount else "0"

static func gate_terms(spec:Dictionary,remaining:int,kind:="water",live:Game=null)->String:
	var amount:=manifest_take(spec,live)
	if live and live.limited():
		if not live.exposure():return "Depot sealed this wave"
		if amount<remaining:return "Up to %d "%amount+Reserve.unit(kind)
	return ("Takes all remaining " if amount>=remaining else "Each takes %d "%amount)+Reserve.unit(kind)

func limit_note()->String:
	return Words.line("Up to {amount} {resource} per wave for raids and surges.",{"amount":game.wave_limit(),"resource":Words.text(_unit())})

func reserve_hint()->String:
	if not game.exposure():return "Depot sealed until the next wave. Pickers can still steal wrecks."
	return Words.line("{amount} {resource} at risk this wave. Raiders and Standpipe surges share the limit of {limit}.",
		{"amount":game.take_at_gate(game.wave_limit()),"resource":Words.text(_unit()),"limit":game.wave_limit()})

func _planned_vehicle(spec:Dictionary,amount:int,x:int,width:int):
	# Preserve the bottom line for the call sign at all three UI scales.
	# On the densest register the left 20 pixels still carry the portrait.
	var span:=mini(30,width-32)
	var left:=x+(width-span-30)/2
	var column:=left+span+1
	Dry.ink(self,spec,Vector2(left+span/2,16),span)
	label(column,14,"×%d"%amount,15,CHALK,28,heavy)
	var p:=Vector2(column+4,25)
	# Match the depot counter, including the Works return. Only scale
	# the stencil. Portraits, call signs and hit tests keep the row transform.
	var ink:=Reserve.ink(game.reserve_id)
	draw_set_transform_matrix(_zone*Transform2D(0,Vector2(.42,.42),0,p))
	Reserve.stamp(self,Vector2.ZERO,game.reserve_id,ink)
	draw_set_transform_matrix(_zone)
	label(column+9,29,gate_debit(spec,game),14,ink,20,heavy)

func top_bar():
	_space(Vector2.ZERO,ui_zoom(),-1.)
	var w:=1280./ui_zoom()
	var compact:=_large()
	if _run_id!=game.get_instance_id():snap_counters()
	box(0,0,w+.5,48,DARK)
	box(0,0,w+.5,45,BASE)
	box(0,46,w+.5,1,EDGE)
	var ink:=Reserve.ink(game.reserve_id)
	box(0,0,4,45,ink)
	Reserve.stamp(self,Vector2(22,20),game.reserve_id,ink)
	var limited:bool=game.limited()
	var risk:int=game.take_at_gate(game.wave_limit()) if limited else 0
	if limited:_register("reserve",Rect2(4,0,117,45))
	if _lost or limited:
		label(39,15,_stock(),12,SUB)
		if limited and not game.exposure():label(36,30,"SEALED",13,ink,44,heavy)
		elif _lost:label(37,31,"−%d"%_lost,16,ORANGE,39,heavy)
		else:label(36,30,"%d AT RISK"%risk,12,GOLD,44,heavy)
	else:label(39,25,_stock(),14,SUB)
	label(81,30,"%02d"%_display.x,27,ink if _display.x>5 else ORANGE,34,heavy)
	var capacity:int=game.starting_water()
	for j in capacity:
		var left:=roundi(94.*j/capacity)
		var len_px:=roundi(94.*(j+1)/capacity)-left-1
		box(15+left,35,len_px,4,ink if j<game.water else WELL)
		if j<game.water and j>=game.water-risk:box(15+left,40,len_px,2,GOLD)
		if j>=game.water and j<game.water+_lost:
			# Below the full gauge and half height, so it also reads in monochrome.
			var fall:=smoothstep(.0,.32,LOSS_TIME-_loss_left)
			box(15+left,35+roundi(fall*4),len_px,2,Color(ORANGE,smoothstep(0.,.31,_loss_left)))
	_divider(121)
	if _register("ledger",Rect2(123,0,135,45)):box(123,0,135,45,IRON)
	nut(SCRAP_HUB.x,SCRAP_HUB.y,12,GOLD)
	if game.scrap>=SPARE:
		box(124,2,132,40,Color(GOLD,.14))
		box(124,42,132,3,GOLD)
		label(156,17,"SCRAP",12,GOLD)
		label(156,34,"SPEND",13,GOLD,-1,heavy)
	else:label(157,26,"SCRAP",14,SUB)
	var value:="%02d"%_display.y
	label(199,30,value,fit_size(value,heavy,23,43) if _display.y>999 else 26,GOLD,43,heavy)
	draw_polyline([Vector2(245,19),Vector2(249,23),Vector2(245,27)],SUB,1.25,true)
	_divider(258)
	var wave:Dictionary=game.dispatch()
	_read_counts()
	var total:=0
	_remaining=0
	for i in _codes.size():
		var amount:int=_traffic[_convoy[i].type]
		_remaining+=amount
		if _codes[i] in wave.formation or amount>0:
			_lineup[total]=i
			total+=1
	var left:=453 if compact else 496
	var title_text:String=Words.caps(wave.name)
	if Dry.active(game):title_text="TRIAL   /   "+title_text
	box(260,0,62,45,ENAMEL)
	if game.overtime:
		var infinite:=_contract()==2
		var number:="%02d"%wave_number()
		label(260,14,"INFINITE" if infinite else "OVERTIME",12,CHALK,62)
		label(260,38,number,fit_size(number,heavy,25,56),CHALK,62,heavy)
		label(335,21,title_text,fit_size(title_text,heavy,19,left-346),CHALK,-1,heavy)
		var due:=_stamp_progress() if infinite else inspection_label()
		label(335,39,due,fit_size(due,font,15,left-346),GOLD if game.inspection() else ICE)
	else:
		label(260,14,"ULTRA %d/3"%(game.map.equipment.ultra_leg+1) if _contract()==3 else "CHALLENGE" if _contract()==1 else "W A V E",12,CHALK,62)
		label(268,37,"%02d"%game.wave,25,CHALK,-1,heavy)
		label(298,36,"/ %d"%game.waves.size(),14,SUB)
		label(335,25,title_text,fit_size(title_text,heavy,21,left-346),CHALK,-1,heavy)
		var step:=minf(13.,float(left-346)/game.waves.size())
		for j in game.waves.size():box(335+roundi(j*step),33,roundi(step)-2,4,AQUA if j<game.wave else WELL)
	_divider(left)
	var right:=w-(239 if compact else 290)
	var pitch:=minf(93.,(right-left-4.)/maxi(1,total))
	var first:=(right+left-pitch*total)*.5
	for j in total:
		var index:=_lineup[j]
		var spec:Dictionary=_convoy[index]
		var amount:int=_traffic[spec.type]
		# Share the rounded boundary with the next cell at fractional scales.
		var x:=roundi(first+j*pitch)
		var cell_width:=roundi(first+(j+1)*pitch)-x
		if _register("enemy"+str(index),Rect2(x,0,cell_width,45)):box(x,0,cell_width,45,IRON)
		if j>0:box(x,7,1,31,RULE)
		var words:=call_sign(spec)
		var two:=register_lines(words,heavy,cell_width).size()>1
		if game.phase=="build":
			var hold:=_zone
			if two:
				_zone=_zone*Transform2D(0.,Vector2(.77,.72),0.,Vector2((x+cell_width*.5)*.23,0))
				draw_set_transform_matrix(_zone)
			_planned_vehicle(spec,amount,x,cell_width)
			_zone=hold
			draw_set_transform_matrix(_zone)
		else:
			var span:=mini(21 if two else 30,cell_width-22)
			var cx:=x+cell_width/2
			Dry.ink(self,spec,Vector2(cx-10,11 if two else 16),span,1. if amount else .35)
			label(cx+span/2-8,16 if two else 23,str(amount),15 if two else 18,CHALK if amount else SUB,21,heavy)
		_manifest_name(x,cell_width,words,SUB if amount else Color("91a09c"))
	_divider(right)
	_control_glyph("speed",Rect2(right+9,6,67,34))
	_control_glyph("sound",Rect2(right+80,6,45,34))
	_control_glyph("help",Rect2(right+129,6,45,34))
	_control_glyph("pause",Rect2(right+178,6,50 if compact else 100,34))

# The three calls keep their slots as dispatches unlock them. A clock
# around the key refills with simulation time, including at double speed.
func _spell_button(index:int,x:int,w:int):
	var id:String=Actions.IDS[index]
	var issued:bool=index<game.spell_count
	var dry:bool=id=="spill" and game.restriction=="dry_shift"
	var active:bool=app.aimed_spell==id
	var ready:bool=game.spell_ready(id)
	var ink:=STAMP if active else (CHALK if issued and not dry else SUB)
	var left:float=game.spell_cooldown(id)
	var title:String=["SPILLWAY","CHARGE","ROADBLOCK"][index]
	if id=="spill" and ready and game.charging_ram():title="STOP RAM"
	_key(id,_dock_slot(x,w),BASE if issued else INK,active)
	label(x+2,675,title,fit_size(title,font,16,w-6),ink,w-4)
	var center:=Vector2(x+16,693)
	draw_circle(center,11.,DARK,true,-1.,true)
	draw_arc(center,11.5,0,TAU,32,EDGE,2.,true)
	if left>0.:
		var fill:=1.-clampf(left/Actions.COOLDOWNS[index],0.,1.)
		draw_arc(center,11.5,-PI*.5,TAU*fill-PI*.5,32,GOLD,2.5,true)
	elif ready:
		draw_arc(center,11.5,0,TAU,32,AQUA,2.,true)
	label(x+5,698,key_label(id),14,CHALK if issued else SUB,22,heavy)
	if not issued or dry:
		label(x+29,698,"Off" if dry else "Stop %d"%Actions.STOPS[index],13,SUB,w-31)
		return
	var cost:int=game.spell_cost(id)
	var color:=STAMP if active else (ORANGE if cost>game.scrap else (SUB if left>0 else GOLD))
	nut(x+35,693,5,color)
	label(x+40,699,str(cost),fit_size(str(cost),heavy,16,w-42),color,w-41,heavy)

# Four-unit gutters. A change of loadout must never move Start or Spillway.
func _dock_slot(x:int,w:int)->Rect2:
	return Rect2(x,656,w,56)

func card_layout(count:int)->Vector3i:
	var span:=792 if _large() else 920
	var pitch:=4*floori(span/(4.*clampi(count,3,6)))
	if pitch<152:return Vector3i(pitch,32,14)
	if pitch<160:return Vector3i(pitch,40,16)
	return Vector3i(pitch,48,18)

func _cost_mark(x,y,paint:Color,active:=false):
	nut(x,y,7,paint)
	if active:draw_circle(Vector2(x,y),3,GOLD,true,-1.,true)

func card_type_size(text:String,layout:Vector3i)->int:
	var room:=layout.x-layout.y-(16 if layout.x<160 else 44)
	return fit_size(Words.caps(text),heavy,Legible.set_size(layout.z,20),room)

func _build_role(key:String)->String:
	return TIPS[CATALOGUE.find(key)]

func _build_card(i:int,key:String,layout:Vector3i):
	var t:Dictionary=game.tower_spec(key)
	var active:bool=app.chosen==key
	var available:bool=t.cost<=game.scrap
	var pitch:=layout.x
	var x:=8+i*pitch
	var r:=_dock_slot(x,pitch-4)
	_key(key,r,PaintCode.wash(key,BASE if available else INK),active)
	var span:=layout.y
	var compact:=pitch<160
	slab(Rect2(x+4,660,span,48),PaintCode.sign_ink(key).darkened(.29),4)
	# In the compact card, the number has its own line below the stencil.
	PaintCode.draw(self,key,Vector2(x+4+span/2,674 if compact else 684),28 if compact else 40)
	if compact:keycap(x+4+(span-19)/2,690,key_label("crew"+str(i+1)))
	else:keycap(x+pitch-32,664,key_label("crew"+str(i+1)))
	var left:=x+span+8
	label(left,678,Words.caps(t.name),card_type_size(t.name,layout),STAMP if active else CHALK,-1,heavy)
	var paint:=STAMP if active else (GOLD if available else ORANGE)
	_cost_mark(left+7,695,paint,active)
	label(left+18,701,str(t.cost),18,paint,-1,heavy)
	var sep:=left+(48 if compact else 52)
	box(sep,688,1,14,MARGIN if active else EDGE)
	var role:String=t.get("tip",_build_role(key))
	label(sep+4,700,role,fit_size(role,font,Legible.set_size(15,18),x+pitch-sep-12),STAMP if active else SUB)
	if active:
		for edge in [r.position+Vector2(1,1),r.end-Vector2(1,3)]:
			var d:=1. if edge.x<r.get_center().x else -1.
			draw_polyline([edge+Vector2(0,d*11),edge,edge+Vector2(d*13,0)],CHALK,2,true)

func dock():
	var wide:=_large()
	_space(Vector2(0 if wide else 640,720),ui_zoom(),1.)
	var selected:Dictionary=game.tower_at(app.selected)
	box(-180,649,1640,73,DARK)
	box(-180,652,1640,68,INK)
	box(-180,651,1640,1,EDGE)
	var x:=808 if wide else 936
	for pin in [4,x-8]:
		_stud(pin,660)
		_stud(pin,708)
	if selected:
		workshop(selected)
	else:
		var types:Array=game.tower_types()
		var layout:=card_layout(types.size())
		for i in types.size():_build_card(i,types[i],layout)
	var pitch:=68 if wide else 76
	for index in Actions.IDS.size():
		_spell_button(index,x,pitch-4)
		x+=pitch
	var w:=96 if wide else 112
	if app.tutor.practicing():
		_enamel(_dock_slot(x,w),INK)
		var drill:="FAN DRILL" if game.fan else ("PUMP DRILL" if game.rules.has_method("pump") else "CRANE DRILL" if game.map.equipment.has("tool") else "REFIT DRILL" if app.lesson in ["inspect","refit","trade","paid"] else "TOW DRILL")
		label(x,680,drill,fit_size(drill,heavy,22,w-16),CHALK,w,heavy)
		label(x,700,"PRACTICE",15,GOLD,w)
	elif game.phase=="build":
		var unclaimed:bool=not game.wrecks.is_empty()
		_key("launch",_dock_slot(x,w),ORANGE if unclaimed else AQUA)
		label(x+4,680,"START WAVE",fit_size("START WAVE",heavy,20,w-8),STAMP,w-8,heavy)
		var note:=Words.line("LOSE {cost} SCRAP",{"cost":unclaimed_value()}) if unclaimed else key_label("launch")
		label(x+4,700,note,fit_size(note,font,15,w-8),STAMP,w-8)
	else:
		_enamel(_dock_slot(x,w),INK)
		var count:=_dispatch_size
		var remain:="%02d / %02d"%[_remaining,count]
		label(x+4,677,remain,fit_size(remain,heavy,20,w-8),CHALK,w-8,heavy)
		label(x,694,"REMAIN",14,IVORY,w)
		for i in 20:
			var tick:=4 if wide else 5
			box(x+(8 if wide else 6)+i*tick,700,tick-1,5,AQUA if i*count<_remaining*20 else RULE)

func can_spill() -> bool:
	return game.spell_ready("spill")

func spill_status() -> String:
	if game.phase!="wave":return "IN WAVE"
	var wait:float=game.spell_cooldown("spill")
	if wait>0.:return "READY IN %d s"%ceili(wait)
	var cost:int=game.spell_cost("spill")
	if game.scrap<cost:return Words.line("NEED {cost} SCRAP",{"cost":cost-game.scrap})
	if game.charging_ram():return "STOP RAM"
	return "AIM AT ROAD" if app.spilling else Words.line("{amount} SCRAP",{"amount":cost})

func priority_hint(t:Dictionary) -> String:
	match t.type:
		"winch":
			if _contract()>=0:return "Biggest load first    /    "
			if t.level==3 and t.branch==1: return "Active Pickers, then new marks    /    "
			return "Unmarked heavies first    /    "
		"repeater":
			if t.level==3 and t.branch==1:return "Second crew tracks Gliders first    /    "
		"rack": return "Boss warnings first    /    " if t.branch==1 else "Heavy traffic first    /    "
		"flak": return "Gliders first    /    "
		"sight": return "Changing priority breaks focus    /    "
		"watch": return "Active Pickers first    /    " if t.branch==1 else "Current sighting first    /    "
	return "Targets in range    /    "

func wreck_hint(wreck:Dictionary) -> String:
	var note:=""
	if wreck.get("scorched",false):note+="Scorched −25%    /    "
	elif wreck.get("cooled",false):note+="Cooled    /    "
	if wreck.get("protected",false):note+="One crush blocked    /    "
	return note+_claim_hint(wreck)

func _claim_hint(wreck:Dictionary) -> String:
	if wreck.get("hooked",false):
		return "In tow    /    Destroy the Picker or cut its line with the Spillway to recover %d scrap"%wreck.value
	if wreck.get("owner",-1)>=0:
		if not game.rules.can_collect(game,wreck):return "Rebuilding    /    Use water or stop the flatbed before the load is lost"
		return "Picker attaching    /    Click now for %d scrap or break the hook with the Spillway"%wreck.value
	var reel:=""
	if wreck.get("reeling",-1)>=0:reel="Reeling    /    %.1f s left    •    "%(game.reel_seconds()-wreck.wound)
	if game.phase=="wave":
		var nearby:Dictionary={}
		var gap:=INF
		for e in game.enemies:
			var d:float=game.load_approach(e,wreck)
			if d<gap:
				gap=d
				nearby=e
		if nearby and not reel and not wreck.get("scorched",false):
			return "Take %d now or risk up to %d    /    %s approaching"%[wreck.value,Game.WRECK_CAP,vehicle_name(nearby)]
		if nearby:
			return reel+"%s %.1f m behind    /    Click for %d scrap"%[vehicle_name(nearby),maxf(.1,gap),wreck.value]
	if reel:return reel+"Click to take %d scrap now"%wreck.value
	if _contract()<0 and game.sweep and game.phase=="wave":
		var hold:String=game.rules.crew_hold(game,wreck)
		if not hold.is_empty():return "%s    /    Click for %d scrap"%[hold,wreck.value]
		return "Crew arriving in %.1f s    /    Click for %d scrap"%( [(Game.SWEEP_SECONDS-wreck.get("safe_time",0.)),wreck.value] )
	var gross:int= wreck.get("gross",wreck.value)
	var limit:=Game.WRECK_CAP
	var next_val:int=gross+Game.crossing_gain(gross)
	if wreck.get("scorched",false):
		next_val=Game.scorched_price(next_val)
		limit=Game.scorched_price(limit)
	var payout:="Full value" if wreck.value>=limit else "Next light crossing adds %d    /    Limit %d"%[next_val-wreck.value,limit]
	return "Salvage %d scrap    /    %s    /    Heavy vehicles crush wrecks"%[wreck.value,payout]

static func fit_size(text:String,face:Font,size:int,width:int)->int:
	text=Words.text(text)
	while size>12 and face.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>width:size-=1
	return size

# Issued ranges use five-centimetre increments. Do not promise reach
# outside the surveyed line, e.g. 3.8 m for the Pitch pot's 3.75 m.
static func reach_text(metres:float)->String:
	return String.num(metres,2)+" m"

func performance(stats:Dictionary) -> String:
	if stats.has("summary"):return stats.summary
	var floor_damage:int=stats.get("min_damage",stats.damage)
	var damage:=str(floor_damage)
	if stats.get("max_damage",floor_damage)>floor_damage: damage+="-"+str(stats.max_damage)
	return Words.line("{hit} hit   {rate}/s   {reach}",{"hit":damage,"rate":"%.2f"%stats.rate,"reach":reach_text(stats.range)})

func strip_state(t:Dictionary)->String:
	if t.retracted:return "FLOODED   /   FOLDED"
	if not t.teeth:return "WAITING FOR GAP"
	if t.deploy<.999:return "LAYING"
	if t.level==3 and t.branch==1:return "HEAVY NEXT"
	var state:="INBOUND" if t.gate>=0 else "READY"
	return "%s    /    %d LEFT"%[state,t.teeth]

func surge_state(t:Dictionary)->String:
	if not game.exposure():return "SEALED"
	if game.water<=1:return "LAST "+_stock()
	if t.valve>0:return "%d s"%ceili(t.valve)
	if game.phase!="wave":return "IN WAVE"
	if not game.can_surge(t.id):return "NO TARGET"
	return "1 "+_stock()

func refit_note(t:Dictionary,branch:int)->String:
	var path:Dictionary=game.tower_paths(t.type)[branch]
	if _contract()<0 and t.type=="winch" and branch==1 and game.restriction=="manual":
		if t.level==1:return "Shorter hold. Reel disabled."
		return "Targets hooking Pickers first. Collect by hand."
	if game.fitting==2 and t.type=="winch" and branch==0:
		if t.level==1:return "Longer hold. One kill mark."
		return "Pull light vehicles back. Pickers need 1.5 extra seconds in range."
	return path.cap_description if t.level>1 else path.description

const GAIN:=Color("afe398")

func refit_delta(t:Dictionary,branch:int)->String:
	if not t.get("upgrade_cost",0):return "Fully upgraded"
	var diff:=Offer.delta(t,Offer.preview(game,t,branch==1))
	return diff if diff else "New ability, same base stats"

func refit_benefit(t:Dictionary,branch:int)->String:
	if t.has("stage"):return FieldPerks.benefit(t.type,Offer.preview(game,t,branch==1))
	if t.level!=1:return refit_note(t,branch)
	var m:Dictionary=t.get("practice",{})
	match t.type:
		"repeater":
			if branch==0:
				return "Burst grows from %d to %d shots"%[Game.ratchet_burst(-1,m),Game.ratchet_burst(0,m)]
			var ratio:=Game.swap_delay(-1,true,m)/Game.swap_delay(1,true,m)
			if ratio<2.95:return "Switches to aircraft faster"
			return "Switches to aircraft 3× faster"
		"mortar":
			return "Bigger blast, faster repeat shots" if branch==0 else "Pierce Augers’ drill shields"
		"pitch":return "Wider spray, slower first burn" if branch==0 else "Narrow jet spares wrecks"
	return refit_note(t,branch)

func _post_image(t:Dictionary,x:int,y:int,span:int,branch:int,level:int):
	var idx:=CATALOGUE.find(t.type)
	portrait(tower_slot(idx,branch),x,y,span,branch,level)

func _priority_key()->String:return key_label("priority")

func _sale_key()->String:return key_label("sell")

# The fork is the only time the two cards compete for space. Keep the
# character of the department plate, price and signed gain in both widths.
func _refit_card(t:Dictionary,i:int,x:int,w:int):
	var branch:=Offer.branch(t,i==1)
	var fork:=Offer.fork(t)
	var path:Dictionary=game.tower_paths(t.type)[branch]
	var rect:=_dock_slot(x,w)
	var available:bool=t.upgrade_cost<=game.scrap
	if t.upgrade_cost:_key("alternate" if i else "upgrade",rect,IRON if available else BASE)
	else:_enamel(rect,BASE)
	var span:=32 if w<260 or (fork and t.has("stage")) else 52
	var title:String=Words.caps(path.name) if fork else Words.caps(path.cap_name)+"   /   "+Words.caps(path.name)
	var model_level:=mini(3,t.level+1)
	var model_branch:=branch
	if t.has("stage"):
		var next:=Offer.preview(game,t,i==1)
		var head:=Words.caps(Offer.title(game,t.type,next,fork,key_label("left"),key_label("right")))
		if not fork:
			_post_image(t,x+4,684-span/2,span,next.branch,next.level)
		var left:=x+6 if fork else x+span+8
		var room:=x+w-6-left
		var pad:=0
		if t.upgrade_cost:
			if not fork:
				keycap(left,658,key_label("upgrade"))
				pad=24
			var ink:=GOLD if available else ORANGE
			_cost_mark(x+w-44,665,ink)
			label(x+w-32,670,str(t.upgrade_cost),fit_size(str(t.upgrade_cost),heavy,16,28),ink,-1,heavy)
		label(left+pad,670,head,fit_size(head,heavy,16,room-pad-48),PAPER,-1,heavy)
		var detail:=FieldPerks.benefit(t.type,next)
		var readout:=performance(next)+"   /   "+FieldPerks.effect(t.type,next)
		var gain:=refit_delta(t,branch)
		label(left+pad,683,detail,fit_size(detail,book,14,room-pad),PAPER,-1,book)
		label(left+pad,696,readout,fit_size(readout,book,14,room-pad),CHALK,-1,book)
		label(left+pad,709,gain,fit_size(gain,book,14,room-pad),GAIN if t.upgrade_cost else SUB,-1,book)
		return
	_post_image(t,x+4,684-span/2,span,model_branch,model_level)
	var left:=x+span+8
	var room:=w-span-16
	if t.upgrade_cost:
		keycap(left,659,key_label(("right" if i else "left") if fork else "upgrade"))
		var ink:=GOLD if available else ORANGE
		_cost_mark(x+w-44,667,ink)
		label(x+w-32,673,str(t.upgrade_cost),fit_size(str(t.upgrade_cost),heavy,17,28),ink,-1,heavy)
		label(left+24,673,title,fit_size(title,heavy,17,room-72),PAPER,-1,heavy)
	else:label(left,673,title,fit_size(title,heavy,17,room),CHALK,-1,heavy)
	var detail:=refit_benefit(t,branch)
	label(left,690,detail,fit_size(detail,book,15,room),PAPER,-1,book)
	var delta:=refit_delta(t,branch)
	label(left,706,delta,fit_size(delta,book,16,room),GAIN if t.upgrade_cost else SUB,-1,book)

func refit_hint(t:Dictionary,alternate:bool)->String:
	if not t or not t.upgrade_cost:return ""
	var branch:=Offer.branch(t,alternate)
	var msg:String
	if t.has("stage"):
		var next:=Offer.preview(game,t,alternate)
		msg="Upgrade %d of 5   /   "%t.stage
		if t.stage==3:msg+="Locks this post to the %s path.   "%("right" if alternate else "left")
		var note:=FieldPerks.conditions(t.type,next)
		if note:msg+=note+"   "
		msg+="Costs %d scrap. Sell afterwards for %d."%[t.upgrade_cost,next.refund]
	else:
		msg="Level %d    /    %s"%[t.level+1,refit_benefit(t,branch)]
		if t.level==1:msg+="    •    Level 3    /    "+game.tower_paths(t.type)[branch].cap_name
	if t.upgrade_cost>game.scrap:msg+="     /     Need %d more scrap"%(t.upgrade_cost-game.scrap)
	return msg

func workshop(t:Dictionary):
	# Read from the installed post to each possible refit. Keep Back with
	# the selection and the sale beyond the far end of both choices.
	var wide:=_large()
	var x:=8
	var span:=176 if wide else 232
	var spec:Dictionary=game.tower_spec(t.type)
	var staged:=t.has("stage")
	if not (wide and staged):_post_image(t,x,656,27 if staged else 32,t.branch,t.level)
	var heading:String=Words.caps(spec.name)+"   /   L%d"%t.level
	var stats:=performance(t)
	if staged:
		heading=Offer.heading(game,t).to_upper()
		for j in 5:box(x+j*6,683,5,3,AQUA if j<t.stage-1 else EDGE)
		var inset:=0 if wide else 32
		label(x+inset,669,heading,fit_size(heading,heavy,17,span-4-inset),CHALK,-1,heavy)
		label(x+32,684,stats,fit_size(stats,book,16,span-36),IVORY,-1,book)
	else:
		label(x+36,669,heading,fit_size(heading,heavy,17,span-40),CHALK,-1,heavy)
		label(x+36,684,stats,fit_size(stats,book,16,span-40),IVORY,-1,book)
	var tow:bool=_contract()<0 and t.type=="winch" and game.restriction!="manual"
	var surge:bool=t.type=="standpipe"
	var w:=(span-4)/2 if tow or surge else span
	if _contract()>=0 and t.type=="winch":
		label(x,705,"HOLD BIGGEST LOAD",15,GOLD,w,heavy)
	elif t.type=="comb" or t.get("detector",false):
		var state:String=strip_state(t) if t.type=="comb" else spec.get("hint",reach_text(t.range)+" range")
		label(x,705,state,fit_size(state,font,15,w-8),GOLD,w)
	else:
		_key("priority",Rect2(x,688,w,24),GOLD)
		var caption:String=_priority_key()+"   "+("" if tow or surge else "TARGET   ")+t.priority.to_upper()
		label(x,705,caption,fit_size(caption,heavy,16,w-8),STAMP,w,heavy)
	if tow or surge:
		var active:bool=t.reel if tow else game.can_surge(t.id)
		var text:String="R  REEL "+("ON" if active else "OFF") if tow else key_label("surge")+"  "+("SURGE −1" if active else surge_state(t))
		var at:=x+w+4
		_key("reel" if tow else "surge",Rect2(at,688,w,24),(ICE if tow else AQUA) if active else IRON)
		label(at,705,text,fit_size(text,heavy,15,w-8),STAMP if active else CHALK,w,heavy)
	var back:=x+span+4
	_key("close",_dock_slot(back,40),IRON)
	label(back,679,"ESC",14,SUB,40,heavy)
	label(back,697,"BACK",15,CHALK,40,heavy)
	var start:=back+48
	var step:=252 if wide else 288
	var fork:=Offer.fork(t)
	for i in (2 if fork else 1):
		_refit_card(t,i,start+i*step,step-4 if fork else 2*step-4)
	# A ruled, three-gutter break protects Sell even at the smallest scale.
	var sale:=start+2*step+8
	box(sale-6,660,1,48,RULE)
	_key("sell",_dock_slot(sale,48),RUST)
	var key:=_sale_key()
	if key:label(sale,671,key,13,IVORY,48,heavy)
	label(sale,687 if key else 679,"SELL",16,CHALK,48,heavy)
	var refund:="+%d"%t.refund
	label(sale,704 if key else 698,refund,fit_size(refund,heavy,16,40),PAPER,48,heavy)

func unclaimed_value() -> int:
	var total:=0
	for w in game.wrecks: total+=w.value
	return total

func arrival_load(spec:Dictionary)->int:
	return manifest_take(spec,game)

# Use the same hovered cab as the in-world ticks, never another marker
# over traffic. Brief passes under a stationary mouse stay quiet.
var _cab_id:=-1
var _cab_game:=-1
var _cab_time:=0.
var cab_hint:=""

static func cab_receipt(live:Game,cab:Dictionary)->String:
	var stock:=Reserve.unit(live.reserve_id)
	var amount:=live.take_at_gate(cab.damage)
	var take:="At depot   −%d %s"%[amount,stock]
	if not live.exposure():take="Depot sealed this wave"
	elif amount>=live.water:take+="   •   Empties depot"
	var extra:=""
	if cab.get("armor",0)>0:extra="    /    %d plate%s"%[cab.armor,"" if cab.armor==1 else "s"]
	elif Game.protected_core(cab):
		extra="    /    Jacket · use a mortar" if cab.type=="hauler" else "    /    Outrider · use fast guns"
	if cab.get("tow",-1)>=0:
		var w:=live._wreck(cab.tow)
		if w:extra="    /    Towing %d scrap"%w.value
	var title:="Reinforced "+vehicle_name(cab) if cab.get("foreman",false) else vehicle_name(cab)
	return "%s    /    %d of %d HP%s    /    %s"%[title,cab.hp,cab.max_hp,extra,take]

func track_cab(live:Game,id:int,delta:float):
	if live.phase!="wave":id=-1
	if _cab_game!=live.get_instance_id() or id!=_cab_id:
		_cab_game=live.get_instance_id()
		_cab_id=id
		_cab_time=0.
		cab_hint=""
	if id<0:return
	_cab_time+=minf(delta,.06)
	if _cab_time<.11:return
	# The previous frame owns the hover. A cab may have escaped, died
	# or shed a trailer before this draw. Only quote a live amount.
	for cab in live.enemies:
		if cab.id==id:
			cab_hint=cab_receipt(live,cab)
			return
	cab_hint=""

func vehicle_hint(id:int)->String:
	# Rebuilds exchange a flatbed for a Buggy mid-wave. The dispatch
	# sheet is no longer an upper bound for a live vehicle count.
	var spec:Dictionary=game.convoy.values()[id]
	if spec.get("trial","")=="train" and game.tractor:
		var cab:Dictionary=game.tractor
		if game.limited():
			return "Last Draw   /   %s   /   %s   •   %s"%[["Cab only","1 tank","2 tanks"][cab.tanks],gate_terms(spec,game.water,game.reserve_id,game),behavior(id) if cab.tanks else "Stop the cab."]
		return "Last Draw   /   %s   /   Takes %d water   •   %s"%[["Cab only","1 tank","2 tanks"][cab.tanks],cab.damage,"Stop the cab." if cab.tanks==0 else "Each dropped tank saves 8 water."]
	if game.phase=="build":
		return "%s    /    %d inbound    /    %s    /    %s      •      %s"%[vehicle_name(spec),lineup_counts()[spec.type],hull_label(game,spec),gate_terms(spec,game.water,game.reserve_id,game),behavior(id)]
	return "%s    /    %d left    /    %s    /    %s      •      %s"%[vehicle_name(spec),lineup_counts()[spec.type],hull_label(game,spec),gate_terms(spec,game.water,game.reserve_id,game),behavior(id)]

# Read the same five chalk vents as the rake, including its last puff
# at the seam. The grade totals are samples, not a guarantee for a route.
func fan_hint(bearing:float)->String:
	var sites:Array=game.rules.rake_sites(game.map)
	var high:=0
	var rail:=0
	for i in [0,2]:
		high+=int(game.fan_covers(sites[i],bearing))
		rail+=int(game.fan_covers(sites[i+1],bearing))
	var merge:bool=game.fan_covers(sites[4],bearing)
	return "Dust vents covered    /    HIGH %d of 2    •    RAIL %d of 2    •    Merge %s    /    Click to set"%[high,rail,"clear" if merge else "outside"]

func crane_hint(wreck:Dictionary)->String:
	var value:int=game.rules.crane_value(game,wreck)
	if value==wreck.value:return "Already worth %d scrap    /    Esc then click to save the crane."%value
	return "Lift for %d scrap    /    +%d over a click    /    Clears this jam"%[value,value-wreck.value]

func pump_hint(bank:int)->String:
	if bank<0:return "Sump pump    /    Choose bank 1, 2 or 3 to dry for 16 s. Spillway stays active."
	var sea=game.rules
	var span:int=sea.PUMP_DURATION
	var wait:int=sea.wait(bank)
	# A surge can end before the next scheduled rise within this order.
	# Count that second flooded interval, never double-count an overlap.
	var wet:=0
	if sea.flooded(bank):wet=mini(span,preload("res://src/tide_signs.gd").wet_left(sea,bank))
	if wait>wet:wet+=maxi(0,span-wait)
	if wet==0:return "Bank %d    /    Dry for %d s. Wait to use the 16 s pump."%[bank+1,ceili(wait/60.)]
	return "Bank %d    /    %.1f s of tide covered by a 16 s pump now    /    Click to pump"%[bank+1,wet/60.]

func air_hint(point:Vector2,radius:float)->String:
	var seconds:=preload("res://src/site_survey.gd").flight_seconds(game,point,radius)
	if seconds<=0.:return "Gliders out of range"
	return "Gliders in range for %s s"%("<0.1" if seconds<.1 else "%.1f"%seconds)

func equipment_hint()->String:
	if game.fan:
		if _contract()>=0 and game.restriction!="fixed":return "The fan sweeps both grades and clears dust automatically."
		if game.restriction=="fixed":return "Challenge    /    Fixed fan. Its wind still clears dust and stops Runner sprints."
		if app.aiming:return fan_hint(app.wind.angle(app.cursor))
		return "G    /    Aim between waves. Wind clears dust and stops Runner sprints in the highlighted area."
	if game.restriction=="dry":return "Challenge    /    No sump pump. The Spillway stays available."
	if game.rules.has_method("pump"):
		return key_label("tool")+"    /    Dry one numbered bank for 16 s each wave. The Spillway still works there."
	return key_label("tool")+"    /    Lift one loose wreck each wave    /    %d scrap or %d if scorched. Lifting clears the jam."%[Game.WRECK_CAP,Game.scorched_price(Game.WRECK_CAP)]

func _spell_timing(id:String)->String:
	var time:float=game.spell_seconds(id)
	var text:="%d"%roundi(time) if is_equal_approx(time,roundf(time)) else "%.1f"%time
	return Words.line("{duration} s fuse",{"duration":text}) if id=="charge" else Words.line("Lasts {duration} s",{"duration":text})

func spell_aim(id:String)->String:
	var name_:String=Actions.NAMES[Actions.IDS.find(id)]
	return Words.line("{spell}    /    Click the road    /    {timing}    /    {cost} scrap    /    Esc to cancel",{"spell":Words.text(name_),"timing":_spell_timing(id),"cost":game.spell_cost(id)})

func spell_hint(id:String)->String:
	var i:=Actions.IDS.find(id)
	var title:="%s  %s"%[key_label(id),Words.text(Actions.NAMES[i])]
	if i>=game.spell_count:return Words.line("{spell}    /    Unlocks at stop {stop}",{"spell":title,"stop":Actions.STOPS[i]})
	if id=="spill" and game.restriction=="dry_shift":return title+"    /    Unavailable on a dry shift."
	var use:=""
	match id:
		"spill":use="Slow traffic or cut a tow"
		"charge":use=Words.line("Blast ground traffic for {amount} damage",{"amount":int(game.spell_damage())})
		"blockade":use="Stop road traffic until the barrier breaks"
	if id=="spill" and game.spell_ready(id) and game.charging_ram():use=Words.line("Press {key} now to stop the ram",{"key":key_label("spill")})
	var parts:=[title,use,_spell_timing(id)]
	var levels:int=game.spell_levels.get(id,0)
	if levels&1:parts.append("−12% cost")
	if levels&2:parts.append("+12% durability" if id=="blockade" else "+12% radius")
	if levels&4:parts.append("+12% damage" if id=="charge" else "+12% duration")
	var left:float=game.spell_cooldown(id)
	if left>0.:parts.append(Words.line("Ready in {time} s",{"time":ceili(left)}))
	elif game.phase=="wave" and not game.spell_ready(id):parts.append(game.spell_reason(id))
	else:parts.append(Words.line("{duration} s cooldown",{"duration":int(Actions.COOLDOWNS[i])}))
	if Words.language():
		for j in parts.size():parts[j]=Words.text(parts[j])
	return "   /   ".join(parts)

func hint():
	var key:=hit(app.cursor)
	var msg: String = ""
	var tint:=PAPER
	var wreck:Dictionary = app.wreck_at(app.cursor)
	if key=="reserve":
		msg=reserve_hint()
		tint=GOLD
	elif key.begins_with("enemy"):
		var id:=int(key.substr(5))
		msg=vehicle_hint(id)
	elif key in game.tower_types():
		var t:Dictionary=game.tower_spec(key)
		msg=t.description if key!="standpipe" else t.description.replace("one water","one "+_unit())
		if key=="winch" and game.restriction=="manual":
			msg="Slows one truck. Marked heavies pay +1 scrap. This challenge requires hand collection."
		if _contract()>=0:
			var terms:Dictionary=game.field_stats(key,1)
			msg+="    /    "+performance(terms)+"   /   "+FieldPerks.effect(key,terms)
		else:
			if t.damage>0:msg+="    /    %d base damage"%t.damage
			msg+="    /    %s range"%reach_text(t.range)
		if t.cost>game.scrap:
			msg+="     /     Need %d more scrap"%(t.cost-game.scrap)
			tint=GOLD
	elif key=="view_refit":
		msg="Compare upgrades. Choose one before spending scrap."
		tint=GOLD
	elif key in ["upgrade","alternate"]:
		msg=refit_hint(game.tower_at(app.selected),key=="alternate")
	elif key in ["aim","tool"] or (game.fan and (app.aiming or app.wind.hit(app.cursor))):
		msg=equipment_hint()
		tint=GOLD
	elif key=="yard":
		msg="V    /    Take all %d scrap between waves. This keeps your auto-collect setting."%unclaimed_value()
		tint=GOLD
	elif key=="sweep":
		msg="V   /   Auto-collect after 3 clear seconds. Click sooner if a Picker or heavy is within 5 m behind."
		if game.fan:
			msg="V   /   Auto-collect needs 3 clear seconds. While chalk hangs in the yard, the crew works only inside the fan arc."
		elif game.map.equipment.has("piled"):
			msg="V   /   Auto-collect after 3 clear seconds. Pickers, flatbeds or heavies within 5 m behind reset the timer."
	elif key=="van_pause":
		msg=key_label("pause")+"    /    Pause and choose Crew van to replace one crew with no posts on the road."
		tint=AQUA
	elif key=="repair":
		msg=repair_hint()
		tint=AQUA if game.can_repair() else GOLD
	elif key=="ledger":
		msg="Open scrap ledger"
	elif key=="speed":
		msg=key_label("speed")+("    /    Return to normal speed" if app.speed==2 else "    /    Double speed")
	elif key=="sound":
		msg=key_label("sound")+("    /    Restore sound" if app.muted else "    /    Mute sound")
	elif key=="pause":
		msg=key_label("pause")+"    /    Pause and settings"
	elif key=="help":
		msg=help_hint(app.prefs.tilt,Dry.active(game),key_label("help"),key_label("tilt"))
	elif key=="reel":
		msg="R    /    Quick winch    •    1 s for up to 18 scrap. Click first for full value." if game.fitting==4 else "R    /    Reel in one loose wreck in 2.25 s. Pickers interrupt. Click early to beat a crush."
	elif key=="surge":
		msg=key_label("surge")+"    /    Surge costs 1 "+_unit()+"    /    Push traffic into open road    /    "+surge_state(game.tower_at(app.selected))
		tint=AQUA
	elif key=="priority":
		var t:Dictionary=game.tower_at(app.selected)
		msg=key_label("priority")+"    /    Smart, first, last, strongest or weakest.    "+OrderNotes.NOTES[t.type]
	elif key=="launch":
		msg=launch_hint(game)
		if game.wrecks:
			msg="Starting now discards %d scrap. "%unclaimed_value()+("Press V to take it first." if game.yard_ready() else "Click each wreck to recover it first.")
			tint=ORANGE
	elif key in Actions.IDS:
		msg=spell_hint(key)
		tint=GOLD
	elif key=="sell":
		msg="Sell this post for %d scrap."%game.tower_at(app.selected).get("refund",0)
	elif app.lifting:
		if game.rules.has_method("pump"):
			msg=pump_hint(app.pump_target(app.cursor))
		elif wreck:
			if wreck.owner>=0 or wreck.hooked or not game.rules.can_collect(game,wreck):
				msg="Yard crane    /    Free this load first. The crane only lifts loose wrecks."
				tint=ORANGE
			else:
				msg=crane_hint(wreck)
		else:msg="Yard crane    /    Choose a loose wreck to bank    /    Lifting clears the jam"
	elif app.aimed_spell:
		var point:Vector2=game.spill_aim(Map.ground(app.cursor-app.layer.position))
		msg=spell_aim(app.aimed_spell)
		tint=GOLD
		if app.on_board(app.cursor) and not game.map.spill_site(point):
			msg="Aim at the road.    /    Esc to cancel"
			tint=ORANGE
	elif wreck and not app.dragging:
		msg=wreck_hint(wreck)
		tint=GOLD
	elif app.chosen!="" and app.on_board(app.cursor):
		var point:=Notes.foot(game,app.cursor-app.layer.position)
		var reason:String=game.site_reason(point,app.chosen)
		if reason:
			# The specific refusal is beside the cursor. Keep the order
			# and price on the desk instead of repeating the refusal.
			var offer:Dictionary=game.tower_spec(app.chosen)
			msg=Words.line("{name}    /    {price} scrap    /    {reason}    •    Esc to cancel",{"name":Words.text(offer.name),"price":offer.cost,"reason":Words.text(Notes.order(game))})
			tint=ORANGE
		else:
			var spec:Dictionary=game.tower_spec(app.chosen)
			var note:="Clear footing"
			if game.map.equipment.has("piled"):note="Open concrete pad"
			if app.chosen=="comb":note="Strip crosses the marked lane"
			if app.chosen=="mortar":note=FieldPerks.conditions("mortar",game.field_stats("mortar",1)) if _contract()>=0 else "Stripes halve blast radius"
			if app.chosen=="standpipe" and game.map.equipment.has("pressure"):note="Connected to main"
			if app.chosen in ["repeater","flak","watch"] and game.convoy.has("k"):
				note+="    /    "+air_hint(point,game.field_stats(app.chosen,1).range if _contract()>=0 else spec.range)
			msg=Words.line("{name}    /    {price} scrap    /    {reason}    •    Esc to cancel",{"name":Words.text(spec.name),"price":spec.cost,"reason":Words.text(note)})
			tint=PAPER
	elif game.phase=="build" and game.wrecks:
		msg=("Press V to take all %d scrap before the next wave." if game.yard_ready() else "Click the wrecks to recover %d scrap before the next wave.")%unclaimed_value()
		tint=GOLD
	elif _lost and _hauler:
		msg=breach_receipt()
		tint=ORANGE
	elif app.duration>0:
		msg=app.notice
		tint=GOLD
	elif not Dry.active(game) and game.mode==2 and game.inspection() and game.phase=="wave" and app.selected<0:
		msg="Boss armour adds %d plates. Cover the final approach."%Game.DROUGHT_PLATES
	elif game.phase=="build" and game.wave==1 and game.towers.size()<=1 and app.selected<0:
		var order:="Drag a crew onto marked ground."
		if game.fan:order="Cover both grades. The fan clears dust."
		if game.map.equipment.has("piled"):order="Drag a crew to a numbered pad."
		var tactic:=first_move(game)
		if tactic:order=tactic
		elif _contract()==3:order=game.map.equipment.ultra_note
		elif game.challenge:order=Shifts.TWISTS[_line_stop()] if _contract()==1 else survey.ORDERS[game.map.id]
		msg=entry_goal(game)+"    /    "+Words.text(order)
	elif game.overtime and game.phase=="build" and app.selected<0:
		msg=forecast()
		tint=ICE
	elif game.phase=="build" and app.selected>=0 and "k" in game.dispatch().formation:
		var post:Dictionary=game.tower_at(app.selected)
		if post and post.type in ["repeater","flak","watch"]:
			msg=air_hint(Vector2(post.x,post.z),post.range)
	elif cab_hint and not key and app.on_board(app.cursor):
		msg=cab_hint
	elif game.phase=="build" and app.selected<0 and not app.chosen:
		# Keep the short forecast, alert and inbound count on the upper
		# rail. The longer manifest hint fits the idle strip by the dock.
		msg=game.dispatch().get("brief","")
	if msg:
		# Include the glyph in the measured panel. Fix the baseline above the
		# dock even when a long refusal or a crew description needs smaller type.
		var icon:=36 if app.chosen in PaintCode.DEPTS else 0
		var zoom:=ui_zoom()
		var px:=fit_size(msg,font,18,floori(1248./zoom)-icon-32)
		var text_width:=ceili(font.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x/8.)*8
		var w:=text_width+32+icon
		_space(Vector2(640,720-80*zoom),minf(zoom,1248./w),1.)
		var y:=roundi(720-80*zoom)
		var x:=640-w/2
		slab(Rect2(x,y-36,w,36),Color("0c1417f7"))
		if icon:
			PaintCode.draw(self,app.chosen,Vector2(x+20,y-18),32)
			box(x+icon,y-28,1,20,RULE)
		label(x+icon+16,y-12,msg,px,tint,text_width)

var _opening:={}
func opening_forecast()->String:
	var id:=Vector2i(app.stop,app.mode)
	if not _opening.has(id):_opening[id]=forecast(Game.new(app.stop,app.mode))
	return _opening[id]

func forecast(board=null)->String:
	if board==null:board=game
	var note:=pressure(board)
	return "%d inbound · %s · %s  /  %s"%[note.total,note.label,note.advice,_first_group(board)]

func launch_hint(board)->String:
	# The upper strip already gives the count and key threat. At the
	# Works, the tide clock can take the place of the usual advice.
	var line:="Space    /    Wave %02d    •    %s"%[wave_number(board),_first_group(board)]
	if alarm.cue=="tide":line+="    •    "+str(pressure(board).advice)
	return line

func _first_group(board)->String:
	# Include Drought reinforcements and grade assignments in both views.
	var row:Dictionary=board.dispatch()
	var first:String=row.formation.strip_edges().get_slice(" ",0)
	var parts:=PackedStringArray()
	var text:="First group  "
	if board.phase=="build":
		# Show one entry per class, ordered by first arrival. Alternating
		# convoys can have eight cabs and still need room for grade counts.
		var seen:={}
		for code in first:
			if seen.has(code):continue
			seen[code]=true
			var spec:Dictionary=board.convoy[code]
			var n:=first.count(code)
			parts.append(("%d×"%n if n>1 else "")+call_sign(spec)+" "+gate_debit(spec,board))
		text+=" ".join(parts)+" / "+_unit()+" each"
	else:
		var count:=0
		var code:=""
		for ch in first+" ":
			if ch!=code:
				if count:parts.append(("%d× "%count if count>1 else "")+call_sign(board.convoy[code]))
				code=ch
				count=0
			count+=1
		text+="   ".join(parts)
	if row.has("grades"):
		var ground:=[0,0]
		for i in first.length():
			if board.convoy[first[i]].type!="kite":ground[board.map.traffic.grade(row,i)]+=1
		if ground[0]+ground[1]>0:text+=" · %d upper, %d lower"%ground
	return text

func frame(x,y,w,h,heading):
	slab(Rect2(x-3,y,w+6,h+6),DARK,9)
	slab(Rect2(x,y,w,h),EDGE,8)
	slab(Rect2(x+2,y+2,w-4,h-4),INK,6)
	_enamel(Rect2(x+8,y+7,w-16,54),BASE)
	stationery(self,Vector2(x+42,y+33),13)
	label(x+72,y+45,heading,32,CHALK,-1,heavy)
	box(x+24,y+60,w-48,1,RULE)

func button(key,x,y,w,msg,primary:=false):
	_key(key,Rect2(x,y,w,40),IRON,primary)
	label(x,y+27,msg,19,DARK if primary else PAPER,w)

const ROAD_NOTES:={
	"deadwater":"A wreck in the crossing slows both passes.",
	"limekiln":"Watch the two grades join above the hairpins.",
	"salt":"Gates close south to north. Freight may wait.",
	"coast":"Bank 2 floods below. You can spill on either road."
}

func _spell_notes()->Array:
	var names:=preload("res://src/spell_notes.gd").SHORT
	var rows:=["OPTIONAL SPELLS    /    PRESS A KEY AND CLICK THE ROAD"]
	for i in game.spell_count:
		var id:String=Actions.IDS[i]
		rows.append("%s    %s    /    %s    ·    %d scrap"%[key_label(id),Actions.NAMES[i],names[i],game.spell_cost(id)])
	if rows.size()<4:rows.append("Each spell recharges and resets between waves.")
	if rows.size()<4:rows.append("A spill can also stop a ram or a repair.")
	return rows

func _crew_hotkeys()->String:
	var keys:=PackedStringArray()
	var stock:=true
	for i in game.tower_types().size():
		var key:=key_label("crew"+str(i+1))
		if key!=str(i+1):stock=false
		keys.append(key)
	return "1–%d"%keys.size() if stock else "  ".join(keys)

func field_notes() -> Array:
	var pads:bool=game.map.equipment.has("piled")
	var binding:String="The fan automatically clears dust." if game.fan else Words.line("Use {left} or {right} to choose a refit.",{"left":key_label("left"),"right":key_label("right")})
	if _contract()>=0:binding=Words.line("{upgrade} upgrades. Choose {left} or {right} after III.",{"upgrade":key_label("upgrade"),"left":key_label("left"),"right":key_label("right")})
	if game.map.equipment.has("tool"):
		var tool:Dictionary=game.map.equipment.tool
		binding="%s    /    %s"%[key_label("tool") if tool.key=="C" else tool.key,tool.get("guide",tool.label)]
	match game.restriction:
		"manual":binding="Click %d wrecks before the wave ends."%game.map.equipment.quota
		"fixed":binding="The fan stays fixed for the whole shift."
		"dry":binding="No pump. Cover the flooded banks."
	var brief:=["PROTECT THE DIESEL DEPOT" if game.reserve_id=="fuel" else "PROTECT THE DEPOT","Hold %d waves. Kills, marks and salvage earn scrap."%game.waves.size(),
		"Waves 1–%d pay %d each. Keep %s above zero."%[game.waves.size()-1,Game.CLEAR_BONUS,_unit()],
		ROAD_NOTES[game.map.id]]
	if Dry.active(game):
		brief=["THE DRY ROAD","Ten waves. Protect the water depot.",
			"Last Draw takes 4 plus 8 per tank. Hit the",
			"rear tank to cut the loss. Stop the cab to drop all."]
	if game.reserve_id=="fuel":
		brief[2]="Keep one drum at the berth. Spells cost scrap."
	if game.limited():brief[2]=limit_note()
	if _contract()==3:
		brief=["ULTRA    /    ENCOUNTER %d OF 3"%(game.map.equipment.ultra_leg+1),game.map.equipment.ultra_note,
			"Keep the same six crews through all three.","A loss sends you back to the first encounter."]
	elif _contract()==2:
		brief=["INFINITE    /    "+_stamp_progress(),"Bank a stamp at 5, 10 and 15 waves held.",
			"Stand down between waves. Keep all stamps.",ROAD_NOTES[game.map.id]]
	elif _contract()==1:
		brief=["CHALLENGE    /    "+Words.caps(Shifts.CHALLENGES[_line_stop()]),Shifts.TWISTS[_line_stop()],
			"Hold %d waves for the fourth star."%game.waves.size(),ROAD_NOTES[game.map.id]]
	elif game.overtime:
		brief=["OVERTIME    /    "+inspection_label(),"Keep water above zero. Each clear counts.",
			"Pause between waves to stand down.",ROAD_NOTES[game.map.id]]
	return [
		brief,
		["READ THE QUEUE","Jam +%d%% blast. Heavy splash gets +15%%."%roundi((Game.JAM_MULTIPLIER-1)*100),
			"Amber below HP tracks lost time. At %.0f s, heat"%Game.DELAY_LIMIT,
			"signals slow immunity. Hover to check the limit."],
		["SALVAGE","Wrecks start at %d. Light traffic adds 6 on the"%Game.WRECK_BASE,
			"first two, then 3 up to %d. Heavies crush them."%Game.WRECK_CAP,
			"Loose wrecks pay out at wave clear." if _contract()>=0 else "A win banks loose Last Draw tanks." if Dry.active(game) else "The next wave or the end of the run clears it."],
		_spell_notes(),
		["BUILD    /    "+_crew_hotkeys(),
			"Only numbered pads carry towers." if pads else "Build on marked ground. Keep a clear shot.",
			"Choose a pad near the rail queue." if pads else Words.line("Stripes halve blasts. {key} changes targeting.",{"key":key_label("priority")}),
			binding]
	]

func behavior(i:int) -> String:
	var spec:Dictionary=game.convoy.values()[i]
	if spec.has("toll_line"):return "Keep firing during the %.1f s ram countdown."%spec.ram_seconds
	if game.limited() and spec.get("trial","")=="train":return "Cut a trailer loose to reduce the load."
	if spec.has("trial"):
		var entry:Array=Dry.JOBS[spec.type]
		return entry[1]+" "+entry[2]+"."
	if spec.type=="boss" and game.mode==2:return "Fire at the first warning, before %d plates lock on."%Game.DROUGHT_PLATES
	if spec.has("hint"): return spec.hint
	if spec.type=="kite" and game.fan: return "Cuts over the kilns. Flies high from wave %d."%game.map.high_from
	if spec.type=="tipper": return "Chalk slows direct fire beyond 3 m by a quarter." if game.line_contract>=0 else "Dust blocks direct ground shots beyond 3 m."
	if spec.type=="scrapper": return "Hooks in %s s. Break its cable to free the load."%game.hook_seconds
	if spec.type=="bike": return "Passes jams. Faster on shoulders from wave %d."%game.map.shoulder_run
	return BEHAVIOR[vehicle_slot(spec)-5] if vehicle_slot(spec)<12 else ""

func guide_behavior(index:int)->String:
	var spec:Dictionary=game.convoy.values()[index]
	if Dry.active(game):return behavior(index)
	if not app.profile.knows("v:"+spec.get("machine",spec.type)):return ""
	return behavior(index)

const TILTS:=["STANDARD   35°","OVERHEAD   48°","LOW   29°"]
const CAMERA_KEYS:="Pan   /   Arrows, middle drag or two-finger scroll     Zoom   /   + −, wheel or pinch     K   /   Tilt     Home or 0   /   Whole map"

static func help_hint(tilt:int,trial:=false,help_key:="H",tilt_key:="K")->String:
	if trial:return help_key+" or L    /    Convoy and counters    •    "+tilt_key+"    /    Cycle camera tilt    "+TILTS[tilt]
	return help_key+"    /    Quick help    •    L    /    Field guide    •    "+tilt_key+"    /    Cycle camera tilt    "+TILTS[tilt]

func guide():
	frame(80,24,1120,608,"QUICK HELP     /     "+Words.caps(game.map.title))
	if Dry.active(game):label(976,64,"TRIAL    /    EACH LOAD",16,GOLD,192)
	else:button("catalog",976,40,192,"L    /    FIELD GUIDE")
	# The campaign register can include the local job, escorts and the
	# returning crews' old counters. Reserve the command rail below them.
	var step:=mini(64,448/game.convoy.size())
	var compact:=step<40
	for i in game.convoy.size():
		var y:int=96+i*step
		var spec:Dictionary=game.convoy.values()[i]
		if i%2==0:box(112,y,544,step-1,WELL)
		var note:=guide_behavior(i)
		var mid:=y+step/2
		if not note:
			label(176,mid+6,"NOT YET SEEN",16,SUB)
			continue
		var span:=mini(step-4,56)
		if spec.has("trial"):Dry.ink(self,spec,Vector2(144,mid),span)
		else:portrait(vehicle_slot(spec),144-span/2,mid-span/2,span)
		var heading:=Words.caps(vehicle_name(spec))
		var markers:=mid-2
		label(176,markers,heading,16 if compact else 18,ICE if spec.type=="kite" else GOLD)
		label(528,markers,"−%d "%arrival_load(spec)+_stock(),15,SUB,120)
		label(176,markers+(15 if compact else 19),note,fit_size(note,book,14 if compact else 17,472),PAPER,-1,book)
	box(672,96,1,448,EDGE)
	var y:=116
	for row in field_notes():
		label(696,y,row[0],fit_size(row[0],font,19,472),ORANGE)
		for j in range(1,row.size()):
			y+=20
			label(696,y,row[j],fit_size(row[j],book,18,472),PAPER,-1,book)
		y+=28
	box(112,552,1056,1,EDGE)
	label(112,576,Words.line("{launch}   Start wave       {speed}   Speed       {pause}   Pause       {sound}   Sound       {help}   Quick help       {full}   Full screen       F3   Performance",{"launch":key_label("launch"),"speed":key_label("speed"),"pause":key_label("pause"),"sound":key_label("sound"),"help":key_label("help"),"full":WindowControls.hint()}),17,PAPER,1056)
	label(112,596,"%s     /     Esc   Pause or cancel     /     Right-click or Ctrl + click on Mac to cancel"%("Click wrecks early to secure their value" if _contract()>=0 else "Manual salvage only" if game.restriction=="manual" else "V   Take loose scrap between waves or toggle auto-collect"),17,SUB,1056)
	label(112,616,CAMERA_KEYS.replace(" K "," "+key_label("tilt")+" "),17,GOLD,1056)
	button("resume",544,656,192,"ESC    /    BACK")

# The running ledger and the final accounts share one signed breakdown.
func ledger_rows() -> Array:
	var d:Dictionary=game.ledger
	# Later stops issue different amounts at the start of the shift.
	var opening:int=game.scrap+d.spent+d.repairs-d.bounty-d.tags-d.salvage-d.waves-d.sales
	var rows:=[["Opening stock",opening],["Kill bounties",d.bounty],
		["Tow hook marks",d.tags],["Wreck salvage",d.salvage],["Cleared roads",d.waves],
		["Tower sales",d.sales],["Crews, refits and spells",-d.spent],
		["Crew van    /    No repairs" if game.fitting==Game.CREW_VAN else "Depot repairs    /    %d of %d"%[game.repairs,game.repair_limit()],-d.repairs]]
	if _contract()>=0:rows.pop_back()
	return rows

func _accounts(x:int,right:int,start:int,pitch:int,size:int):
	var lines:=ledger_rows()
	for i in lines.size():
		var y:=start+pitch*i
		var amount:int=lines[i][1]
		if i%2==0:box(x-5,y-size+2,right-x+98,pitch-1,WELL)
		label(x,y,lines[i][0],size,PAPER,-1,book)
		label(right,y,"%+d"%amount if amount else "0",size,ORANGE if amount<0 else IVORY,94)

static func loss_line(summary:Dictionary) -> String:
	var abandoned:int=summary.lost-summary.crushed-summary.stolen-summary.rebuilt
	return "%d STOLEN     /     %d REBUILT     /     %d CRUSHED     /     %d LEFT BEHIND"%[
		summary.stolen,summary.rebuilt,summary.crushed,abandoned]

func ledger():
	frame(400,80,480,528,"SCRAP LEDGER")
	_accounts(436,750,171,28,20)
	box(436,381,408,1,EDGE)
	label(436,412,"AVAILABLE",23,GOLD)
	nut(755,404,10,GOLD)
	label(750,412,str(game.scrap),23,GOLD,94,heavy)
	slab(Rect2(433,426,414,50),WELL)
	if game.fitting==Game.CREW_VAN:
		# Relief replaces the water allowance. Two opposing arrows read
		# like the interchange mark painted on the van doors.
		for d in [-1,1]:
			var p:=Vector2(457,452-5*d)
			draw_line(p-Vector2(11*d,0),p+Vector2(11*d,0),IVORY,2,true)
			draw_polyline([p+Vector2(6*d,-4),p+Vector2(11*d,0),p+Vector2(6*d,4)],IVORY,2,true)
	elif _contract()>=0:nut(457,452,9,GOLD)
	elif game.repairs<game.repair_limit():Reserve.stamp(self,Vector2(457,452),game.reserve_id,Reserve.ink(game.reserve_id))
	else:draw_line(Vector2(449,452),Vector2(465,452),EDGE,2,true)
	var cost:="All repairs used" if game.repairs>=game.repair_limit() else "Next repair    /    %d scrap for 1 %s"%[game.repair_cost(),_unit()]
	var hint_text:="[J]   Repair before or during waves %d–%d."%[Game.REPAIR_WAVE,game.waves.size()]
	if game.fitting==Game.CREW_VAN:
		cost="Crew van    /    No depot repairs"
		hint_text="Crew change used this shift." if game.relieved else "Pause between waves from wave 6 for one change."
	elif game.overtime:
		hint_text="[J]   One portable repair from wave 5." if game.fitting==5 else "[J]   From wave 5. Extra %d-scrap seal after 15, 20, 25…"%Game.RETURN_REPAIR
		if _contract()==2 and game.fitting!=5:
			hint_text="[J]   Extra %d-scrap repair after wave %d and every 5 waves after."%[Game.RETURN_REPAIR,game.waves.size()+5-game.infinite_origin]
		if game.fitting!=5 and game.repairs>=game.repair_limit():cost="Next seal after wave %d"%next_repair_wave(game)
	if _contract()>=0:
		cost="Loose wrecks pay at wave clear"
		hint_text="Click early to bank scrap before a Picker or a heavy reaches it."
		if game.restriction=="manual":hint_text="Only wrecks you collect by hand count toward the contract."
	label(481,457,cost,19,AQUA)
	label(432,502,hint_text,fit_size(hint_text,book,17,408),SUB,416,book)
	box(436,518,408,1,EDGE)
	var w:Dictionary=game.pickups
	label(432,543,"WRECKS    /    %d SAVED    /    %d STOLEN    /    %d REBUILT"%[w.saved,w.stolen,w.rebuilt],17,IVORY,416)
	label(432,564,"%d CRUSHED    /    %d LEFT BEHIND"%[w.crushed,w.discarded],17,SUB,416)
	button("resume",544,656,192,"ESC    /    BACK")

# Enamel fascia with pressed screws and a folded hazard stripe. The sill is
# shared by the scale selector, pause controls and the end of a shift.
func stamp_width(stamp:String) -> int:
	return maxi(162,ceili(heavy.get_string_size(stamp,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x)+6)

func _fascia(r:Rect2,heading:String,stamp:String,paint:Color=IVORY):
	var x:=r.position.x
	var y:=r.position.y
	var h:=r.size.y
	var w:=r.size.x
	var accent:=ORANGE if paint==RUST else AQUA
	slab(r.grow(4),DARK,10)
	slab(r.grow(1),EDGE,8)
	slab(r,INK,7)
	_margin(x,y+8,h-16)
	_enamel(Rect2(x+25,y+7,w-31,66),BASE,6)
	stationery(self,Vector2(x+68,y+39),15.)
	label(x+101,y+54,heading,39,PAPER,-1,heavy)
	var space:=stamp_width(stamp)
	slab(Rect2(r.end.x-42-space,y+21,space+12,34),WELL,4)
	label(r.end.x-36-space,y+44,stamp,18,accent,space,heavy)
	for i in 5:
		var p:=Vector2(r.end.x-100-space+i*10,y+28)
		draw_line(p,p+Vector2(-10,19),ENAMEL if paint!=RUST else RUST,5,true)
	for corner in [x+35,r.end.x-18]:
		_stud(corner,y+18)
		_stud(corner,y+59)
	box(x+33,y+h-16,w-66,1,RULE)
	_stud(x+9,y+16)
	_stud(x+9,y+h-17)

func _star(point:Vector2,radius:float,earned:bool):
	var shape:=PackedVector2Array()
	for i in 10:
		var dir:=Vector2.from_angle(-PI/2+i*PI/5)
		shape.append((point+dir*radius*(.49 if i%2 else 1.)).round())
	draw_colored_polygon(shape,GOLD if earned else WELL)
	shape.append(shape[0])
	draw_polyline(shape,IVORY if earned else BRASS,2,true)
	if earned: draw_line(shape[0],point+Vector2(0,2),CHALK,2,true)

# The same label, control and hint columns serve the title and pause desks.
# Sixteen rows on a two-pixel grid with a full divider between groups.
const SET_X:=620
const SET_WIDTH:=420
const SET_BUTTON:=132
const SET_HEIGHT:=32
const SET_SCALES:=preload("res://src/profile.gd").SCALES
const PRESETS:=["LOW","MEDIUM","HIGH"]
const DETAIL:=[
	"Low uses fewer effects. Shadows need High.",
	"Medium uses only ground shadows.",
	"High adds shadows from the sun."
]

# Large display preferences get larger type within the same fitted sheet.
func _setting_size(base:int)->int:
	return base+maxi(Legible.text_size,int(app.prefs.scale>100)+int(app.prefs.scale>115))

func _setting_section(y:int,title_text:String):
	if y>84:box(244,y-2,796,1,RULE)
	label(248,y+22,title_text,fit_size(title_text,heavy,_setting_size(17),160),AQUA,-1,heavy)

func _setting_name(y:int,title_text:String,shortcut:=""):
	label(432,y+22,title_text,_setting_size(20),IVORY,-1,book)
	if shortcut:keycap(580,y+7,shortcut)

func _setting_choice(key:String,r:Rect2,title_text:String,selected:bool):
	_key(key,r,IRON,selected)
	label(r.position.x,r.position.y+22,title_text,fit_size(title_text,heavy,_setting_size(18),int(r.size.x)-8),STAMP if selected else CHALK,r.size.x,heavy)

func _meter(key:String,y:int,title_text:String):
	var value:int=app.prefs[key]
	_setting_name(y,title_text)
	label(548,y+22,"%d%%"%value,_setting_size(19),AQUA,64,heavy)
	var track:=Rect2(SET_X+40,y,340,SET_HEIGHT)
	var hot:=_register(key,track)
	slab(track,WELL)
	for i in 20:
		var lit:=i*5<value
		var col:=AQUA if lit else IRON
		var h:=20 if i%5==4 else 16
		var x:=track.position.x+11+i*16
		box(x,y+16-h/2,12,h,col.lightened(.2) if hot else col)
		if lit:box(x,y+16-h/2,12,2,CHALK)
	_adjuster(key,y)

func volume_at(key:String,point:Vector2) -> int:
	var track:Rect2=controls[key]
	var fraction:=clampf((point.x-track.position.x)/track.size.x,0,1)
	# A click lights the selected segment. The left gutter selects zero.
	return 5*clampi(ceili((fraction*340.-10.01)/16.),0,20)

func _adjuster(key:String,y:int):
	var bounds:=Vector2i(SET_SCALES.front(),SET_SCALES.back()) if key=="scale" else Vector2i(0,100)
	for up in [false,true]:
		var x:=SET_X+SET_WIDTH-SET_HEIGHT if up else SET_X
		var limit:bool=app.prefs[key]==(bounds.y if up else bounds.x)
		_key(key+("_up" if up else "_down"),Rect2(x,y,SET_HEIGHT,SET_HEIGHT),BASE if limit else IRON)
		box(x+8,y+14,16,4,EDGE if limit else CHALK)
		if up:box(x+14,y+8,4,16,EDGE if limit else CHALK)

func _switch(key:String,y:int,enabled:bool,x:=SET_X,w:=SET_BUTTON):
	var r:=Rect2(x,y,w,SET_HEIGHT)
	var available:bool=key!="shadows" or app.quality.tier==2
	if available:_key(key,r,IRON,enabled)
	else:_enamel(r,BASE,4)
	var ink:=STAMP if enabled else CHALK if available else EDGE
	label(x+32,y+22,"ON" if enabled else "OFF",18,ink,w-44,heavy)
	box(x+16,y+6,20,20,WELL)
	if enabled:
		draw_polyline([Vector2(x+20,y+16),Vector2(x+25,y+21),Vector2(x+32,y+11)],CHALK,3,true)

func _setting_toggle(key:String,y:int,caption:String,state:bool,detail:String,shortcut:=""):
	_setting_name(y,caption,shortcut)
	_switch(key,y,state,SET_X,SET_BUTTON)
	label(764,y+21,detail,fit_size(detail,book,_setting_size(16),276),SUB,-1,book)

func _setting_options(key:String,y:int,choices:Array,selection:int):
	for i in choices.size():
		_setting_choice(key+str(i),Rect2(SET_X+144*i,y,SET_BUTTON,SET_HEIGHT),choices[i],i==selection)

func settings():
	if keyboard.active:
		keyboard.paint(self)
		return
	_fascia(Rect2(208,8,864,704),"SETTINGS","REGIONAL LINE" if app.title_scene else Words.caps(game.map.title))
	box(416,84,1,552,RULE)
	_setting_section(84,"AUDIO")
	_meter("music",84,"Music")
	_meter("effects",118,"Sound effects")
	_setting_toggle("sound",152,"Mute all sound",app.muted,"Keeps your volume settings.","M")

	_setting_section(188,"DISPLAY AND GRAPHICS")
	_setting_toggle("fullscreen",188,"Full screen",app.prefs.fullscreen,"Ctrl + Cmd + F on Mac    ·    F11 elsewhere")
	_setting_choice("keyboard",Rect2(244,256,160,32),"KEY BINDINGS",false)
	_setting_name(222,"Graphics quality")
	_setting_options("graphics",222,PRESETS,app.prefs.graphics)
	var tier:int=app.quality.tier
	_setting_toggle("shadows",256,"Cast shadows",tier==2 and app.prefs.shadows,DETAIL[tier])
	var hint_text:="Lowers detail if the game slows down."
	if tier<app.prefs.graphics:hint_text="Now %s. Pick a quality to try again."%PRESETS[tier].capitalize()
	_setting_toggle("auto_graphics",290,"Automatic quality",app.prefs.auto_graphics,hint_text)

	_setting_section(326,"CAMERA")
	_setting_name(326,"Tilt","T" if app is SceneTree else "K")
	_setting_options("tilt",326,TILTS,app.prefs.tilt)

	_setting_section(362,"GAMEPLAY")
	_setting_toggle("fade_hud",362,"Hide game bars",app.prefs.get("fade_hud",false),"Move to the top or bottom to show them.","F8")

	_setting_name(396,"Post stage tags")
	_setting_options("tag_mode",396,["ALWAYS","ON HOVER","OFF"],app.prefs.get("tag_mode",0))

	_setting_section(432,"ACCESSIBILITY")
	var move:="Shift + arrows    Move aim"
	var use:="Shift + Enter       Click road"
	for dept in 4:
		var y:=462+20*dept
		var ink:Color=Legible.PIGMENT[dept] if app.prefs.colorblind else PaintCode.COLOURS[dept]
		slab(Rect2(248,y,24,16),ink,2)
		if app.prefs.colorblind:Legible.ticks(self,dept,Vector2(251,y+6),4.5,Legible.stencil(dept))
		var sample:String=["Gunnery","Road gang","Salvage","Signals"][dept]
		label(280,y+13,sample,15,PAPER,-1,book)
	label(248,565,move,fit_size(move,book,15,160),PAPER,-1,book)
	label(248,586,use,fit_size(use,book,15,160),PAPER,-1,book)
	_setting_toggle("colorblind",432,"Colour-blind cues",app.prefs.colorblind,"Distinct colours and bars on cards and tags.")
	_setting_name(466,"Interface size")
	_adjuster("scale",466)
	slab(Rect2(SET_X+40,466,340,SET_HEIGHT),WELL)
	label(SET_X+40,488,"%d%%"%app.prefs.scale,_setting_size(20),AQUA,340,heavy)

	_setting_name(500,"Text size")
	_setting_options("text_size",500,["DEFAULT","LARGE","LARGER"],app.prefs.get("text_size",0))
	_setting_toggle("shake",534,"Screen shake",app.prefs.get("shake",false),"Brief recoil on heavy impacts.")
	_setting_name(568,"Story subtitles")
	_setting_options("story_captions",568,["TIMED","HOLD","OFF"],app.prefs.get("story_captions",0))

	_setting_section(604,"ADVANCED")
	_setting_name(604,"Benchmark")
	if app.title_scene and app.return_to=="menu":
		label(548,626,"6 min each",fit_size("6 min each",book,_setting_size(16),64),SUB,64,book)
		_setting_choice("benchmark",Rect2(SET_X,604,204,SET_HEIGHT),"60 FPS",false)
		_setting_choice("uncapped",Rect2(SET_X+216,604,204,SET_HEIGHT),"UNCAPPED",false)
	else:label(SET_X,626,"Start a benchmark from Settings on the title screen.",_setting_size(17),SUB,-1,book)
	box(244,640,796,1,EDGE)
	button("resume",544,656,192,"ESC    /    BACK",true)

func gauge_level(amount:int,progress:float,drain:=0)->float:
	return lerpf(float(drain),float(amount),clampf(progress,0.,1.))

func _gauge(p:Vector2,amount:int,progress:float,drain:=0):
	var level:=gauge_level(amount,progress,drain)
	# Match the depot's capacity, including the smaller Drought supply.
	var capacity:int=game.starting_water()
	var tick:=PI*1.5/capacity
	var fill:=Reserve.ink(game.reserve_id) if amount>5 else ORANGE
	draw_circle(p,82,DARK,true,-1.,true)
	draw_circle(p,78,EDGE,true,-1.,true)
	draw_circle(p,73,WELL,true,-1.,true)
	draw_circle(p,66,BASE,true,-1.,true)
	for i in capacity:
		var angle:=PI*.75+i*tick
		var paint:=fill if i<level else EDGE
		draw_arc(p,60,angle+.026,angle+tick-.035,4,paint,7,true)
		if i%5==0:
			var spoke:=Vector2.from_angle(angle)
			draw_line(p+spoke*67,p+spoke*71,CHALK,2,true)
	Reserve.stamp(self,p-Vector2(0,32),game.reserve_id,fill)
	label(p.x-50,p.y+13,"%02d"%(ceili(level) if drain else amount),42,ORANGE if drain else PAPER,100,heavy)
	label(p.x-40,p.y+37,_stock(),16,SUB,80)
	var needle:=Vector2.from_angle(PI*.75+level*tick)
	draw_line(p+needle*51,p+needle*72,CHALK,3,true)
	for s in [-1,1]: _stud(p.x+43*s,p.y+45)

func objective_line()->String:
	if Dry.active(game):return "THE DRY ROAD     /     KEEP WATER THROUGH WAVE 10"
	match _contract():
		3:return "ULTRA    /    %d OF 3    •    %s"%[game.map.equipment.ultra_leg+1,game.map.equipment.ultra_note]
		0:return Words.line("CAMPAIGN    /    HOLD {waves} WAVES    •    2 STARS AT 12 {resource}    •    3 AT 18",{"waves":game.waves.size(),"resource":Words.text(_stock())})
		1:return Words.line("{challenge}    /    {rule}    •    FOURTH STAR",{"challenge":Words.caps(Shifts.CHALLENGES[_line_stop()]),"rule":Words.text(_challenge_rule())})
		2:return "INFINITE    /    %d HELD    •    BEST %d    •    %d/%d STAMPS    •    %s"%[
			game.infinite_held(),_infinite_record(),_infinite_stamps(),_line_rules().INFINITE_LIMIT,_stamp_progress()]
	if game.overtime:
		return "OVERTIME    /    %d COMPLETE    •    BEST    %d    •    %s"%[game.wave-1,app.profile.overtime_best(game.stop,game.mode),inspection_label()]
	if game.challenge:
		if game.restriction=="manual":return "CHALLENGE    /    %d OF %d BY HAND"%[game.hand_salvage() if _contract()>=0 else game.pickups.saved,game.map.equipment.quota]
		return "CHALLENGE    /    "+survey.ORDERS[game.map.id].to_upper()
	var status:="ON TRACK" if game.challenge_met() else "MISSED"
	if game.map.goal>0:status="%d SAVED"%game.pickups.saved
	elif game.fan and game.wave<game.waves.size()-1:status="PENDING"
	elif game.map.equipment.has("rebuild_limit"):status="%d REBUILT"%game.pickups.rebuilt
	return _stock()+" GOAL    %d       •       %s    /    %s"%[game.map.star_water,game.map.objective,status]

# Regional shifts rejoin the line. Quick play and legacy saves can also
# leave for the title. Select the route before registering the hit boxes.
func _line_exit_only()->bool:
	return false

func pause_panel():
	_fascia(Rect2(280,112,720,496),"PAUSED",Words.caps(game.map.title))
	var wave:Dictionary=game.dispatch()
	var status:="BUILD" if game.phase=="build" else "%d LEFT"%game.remaining
	label(320,230,"WAVE  %02d     /     %s"%[wave_number(),status],18,IVORY,256)
	var heading:String=Words.caps(wave.name)
	label(320,264,heading,fit_size(heading,heavy,28,252),CHALK,256,heavy)
	_gauge(Vector2(448,360),game.water,1.)
	nut(376,464,11,GOLD)
	label(400,472,Words.line("{amount}   SCRAP",{"amount":game.scrap}),22,GOLD)
	box(600,208,1,296,EDGE)
	if app.lesson:button("skip_training",328,488,240,"SKIP TRAINING")
	_menu_row("resume","RESUME",Rect2(624,208,336,40),true)
	if _contract()==3:label(624,282,"ENCOUNTER %d OF 3"%(game.map.equipment.ultra_leg+1),18,SUB,336)
	else:_menu_row("retry_wave","RETRY WAVE %02d"%wave_number(),Rect2(624,256,336,40),false,app.can_retry_wave())
	_menu_row("settings","SETTINGS",Rect2(624,304,336,40))
	_menu_row("help","FIELD GUIDE",Rect2(624,352,336,40))
	var van:bool=game.fitting==Game.CREW_VAN and not app.lesson
	var can_end:bool=game.overtime and game.phase=="build" and game.wave>1
	if van:
		if van_ready():
			button("van",328,488,240,"CREW VAN")
		else:
			var state:="USED" if game.relieved else "WAVE 6" if game.wave<Game.RELIEF_WAVE else "AT BUILD" if game.phase=="wave" else "NO SLOT"
			label(320,504,"CREW VAN   /   "+state,16,SUB,256)
	if can_end:
		button("restart",624,400,164,"RESTART STOP")
		button("stand_down",796,400,164,"STAND DOWN")
	elif not _line_exit_only() and (not Dry.active(game) or app.prefs.dry_road):
		_menu_row("restart","RESTART STOP",Rect2(624,400,336,40))
	var bottom:=432 if _line_exit_only() and not can_end else 464
	box(624,bottom-16,336,1,EDGE)
	if _line_exit_only():button("route",624,bottom,336,"LEAVE FOR "+route_name())
	elif Dry.active(game) and not app.prefs.dry_road:button("menu",624,464,336,"LEAVE FOR TITLE")
	else:
		button("route",624,464,164,"CHANGE CREWS" if Dry.active(game) else "CAMPAIGN")
		button("menu",796,464,164,"MAIN MENU")
	box(320,536,640,1,EDGE)
	var copy:="Continue restores the start of this wave." if game.phase=="wave" else "Continue restores your latest build."
	if _contract()==3:copy="Return to replay this encounter. Earlier encounters stay saved."
	elif _contract()==2:copy="Leaving ends this run. Your best wave, stars and banked stamps stay on file."
	elif _line_exit_only():copy="Leaving ends this attempt and clears the wave backup."
	elif game.overtime and game.phase=="build" and game.wave>1:copy="Stand down ends this shift. Campaign keeps your build for Continue."
	elif Dry.active(game):copy="Leaving ends this trial. Your campaign checkpoint stays in place."
	var objective:=objective_line()
	label(320,560,objective,fit_size(objective,font,17,640),GOLD,640)
	label(320,584,copy,fit_size(copy,book,17,640),SUB,640,book)

func route_name()->String:return "ULTRA" if _contract()==3 else "CAMPAIGN"

func leave_confirm(drops_attempt:bool,target:String):
	_fascia(Rect2(272,176,736,368),"LEAVE THIS STOP?","WAVE %02d"%wave_number())
	var notice:="Leaving discards this attempt and its wave backup."
	if _contract()==3:notice="Return to replay this encounter. Earlier encounters stay saved."
	elif _contract()==2:notice="Leaving ends this run. Your best wave, stars and banked stamps stay on file."
	elif not drops_attempt:
		notice="Continue restores the start of this wave." if game.phase=="wave" else "Continue restores your latest build."
	label(312,296,Words.caps(game.map.title),25,GOLD,656,heavy)
	label(312,328,notice,20,CHALK,656,book)
	button("resume",512,352,256,"ESC   /   STAY PAUSED",true)
	box(312,416,656,1,EDGE)
	var destination:="MAIN MENU" if target=="menu" else "CREW SELECTION" if Dry.active(game) else route_name()
	_key("leave_now",Rect2(512,448,256,40),RUST)
	label(512,475,"LEAVE FOR "+destination,19,PAPER,256)

func debrief_tip()->Array:
	if game.restriction=="manual" and game.water>0:
		return ["Collect wrecks by hand", "before the next wave."]
	match game.last_leak:
		"Bowser","Breaker":
			return ["Cover the next bend", "with a second damage crew."]
		"Glider","Patch balloon":
			return ["Cover the flight path.", "Ground traps miss aircraft."]
		"Runner","Ice runner":
			return ["Keep a fast crew near", "the depot for stragglers."]
		"Toll collector":
			return ["Cover the last bend.", "Keep firing as it charges."]
		"Auger":
			return ["Fit the Listening set to", "bypass the drill shield."]
	if game.scrap>=100:return ["Spend spare scrap on a", "refit before the next wave."]
	return ["Place a crew at a bend", "to cover both approaches."]

func report_columns(best:Dictionary):
	for x in [504,776]:box(x,200,1,232,EDGE)
	var heading:="BEST CREW" if best else "NEXT TRY"
	for i in 3:label(240+i*272,216,["DEPOT",heading,"SALVAGE"][i],18,AQUA,256)
	if best:return
	var hint:=debrief_tip()
	var cab:String=game.last_leak if game.phase=="lost" and game.last_leak else game.map.title
	_enamel(Rect2(520,264,240,56),BASE)
	label(528,300,Words.caps(cab),fit_size(Words.caps(cab),heavy,23,224),GOLD,224,heavy)
	for i in 2:label(512,360+i*24,hint[i],19,PAPER,256,book)

# Next or retry is always first in the tab order. Only a choice below
# the divider may throw away and restart the entire shift.
func result_actions(retry:bool,following:String,route_text:String,extra:String):
	var upper:=[]
	if _contract()==3:
		if following:upper.append(["next_stop",Words.line("START {stop}",{"stop":Words.caps(following)})])
		route_text="ULTRA CONTRACTS"
	elif retry:upper.append(["retry_wave","Y   /   RETRY WAVE %02d"%wave_number()])
	elif following:upper.append(["next_stop",Words.line("NEXT STOP   /   {stop}",{"stop":Words.caps(following)})])
	if _contract() in [0,1] and game.phase=="won":upper.append(["keep_going","KEEP GOING   /   INFINITE"])
	if route_text:upper.append(["route",route_text])
	if upper.is_empty():
		upper.append([extra,"FIELD GUIDE" if extra=="help" else "MAIN MENU"])
		extra=""
	var width:=256 if upper.size()==3 else 320
	var first:=640-(upper.size()*(width+16)-16)/2
	for i in upper.size():
		var x:=first+i*(width+16)
		var text:String=upper[i][1]
		_key(upper[i][0],Rect2(x,536,width,40),IRON,i==0)
		label(x,563,text,fit_size(text,font,19,width-16),DARK if not i else PAPER,width)
	box(240,588,800,1,RULE)
	if _contract()==3:
		if extra:button(extra,480,600,320,"FIELD GUIDE")
		return
	if extra:button(extra,312,600,320,"FIELD GUIDE" if extra=="help" else "MAIN MENU")
	button("restart",648 if extra else 480,600,320,"RESTART STOP")

func _best_tower(best:Dictionary):
	var hub:=Vector2(640,312)
	draw_circle(hub,66,WELL,true,-1.,true)
	draw_circle(hub,62,IRON,true,-1.,true)
	for i in 24:
		var dir:=Vector2.from_angle(TAU*i/24.)
		draw_line(hub+dir*40,hub+dir*58,EDGE,2,true)
	draw_circle(hub,49,BASE,true,-1.,true)
	var crew:String=game.tower_spec(best.type).name
	if best.has("stage"):
		crew=Offer.heading(game,best)
	elif best.level>1:
		var path:Dictionary=game.tower_paths(best.type)[best.branch]
		crew+="    /    "+(path.cap_name if best.level==3 else path.name)
	portrait(tower_slot(CATALOGUE.find(best.type),best.branch),584,256,112,best.branch,best.level)
	label(512,400,Words.caps(crew),fit_size(Words.caps(crew),heavy,18,248),IVORY,256,heavy)
	label(512,424,"Most impact this shift",17,SUB,256,book)

func _earnings():
	nut(912,280,21,GOLD)
	label(784,360,str(game.ledger.salvage),47,IVORY,256,heavy)
	label(784,424,"Scrap from wrecks",17,SUB,256,book)

func _rating(won:bool):
	var goals:Array
	var earned:Array
	if _contract()==0:
		goals=["HOLD THE DEPOT","KEEP 12 "+_stock(),"KEEP 18 "+_stock()]
		var rating:int=_line_rules().campaign_stars(game.water) if won else 0
		earned=[rating>=1,rating>=2,rating>=3]
	else:
		goals=["HOLD THE DEPOT","KEEP %d "%game.map.star_water+_stock(),game.map.objective]
		earned=[won,won and game.water>=game.map.star_water,won and game.challenge_met()]
	for i in 3:
		var x:=240+i*272
		var p:=Vector2(x+28,480)
		var tick:=clampf((_summary_time-.13-i*.16)/.34,0.,1.)
		var raised:bool=earned[i] and tick>0
		_enamel(Rect2(x,456,256,48),IRON if raised else BASE)
		_star(p,15+(4.*sin(tick*PI) if raised else 0.),raised)
		label(x+56,487,goals[i],fit_size(goals[i],heavy,19,192),GOLD if raised else SUB,-1,heavy)

# Campaign, challenge and Infinite share this receipt in all eight yards.
func _contract_result(won:bool):
	match _contract():
		3:
			_enamel(Rect2(240,456,800,48),IRON if won else BASE)
			var leg:int=game.map.equipment.ultra_leg
			var combined:int=game.map.equipment.get("ultra_carried",0)+game.water
			var status:="Contract lost. Start from the first encounter."
			if won:
				if leg==2:
					var best:int=line_book.ultra_best(_line_stop()) if line_book else combined
					status="SEAL EARNED    /    %d OF 60 RESERVE    /    BEST %d"%[combined,best]
				else:status="ENCOUNTER %d HELD    /    %d RESERVE BANKED    /    SIX CREWS LOCKED"%[leg+1,combined]
			label(248,487,status,fit_size(status,heavy,20,776),GOLD if won else SUB,784,heavy)
		0:_rating(won)
		1:
			_enamel(Rect2(240,456,800,48),IRON if won else BASE)
			_star(Vector2(268,480),16.,won)
			var text:String=Words.line("FOURTH STAR    /    FIRST CLEAR EARNS {amount} TRAINING STAMPS",{"amount":_line_rules().CHALLENGE_BONUS}) if won else Shifts.TWISTS[_line_stop()]
			label(296,487,text,fit_size(text,heavy,19,724),GOLD if won else SUB,728,heavy)
		2:
			var totals:=[str(game.infinite_held()),str(_infinite_record()),"%d / %d"%[_infinite_stamps(),_line_rules().INFINITE_LIMIT]]
			for i in 3:
				var x:=240+272*i
				_enamel(Rect2(x,456,256,48),IRON)
				label(x+8,486,["WAVES HELD","BEST WAVE","STAMPS BANKED"][i],16,IVORY,136,heavy)
				label(x+144,489,totals[i],fit_size(totals[i],heavy,25,96),GOLD,104,heavy)

func wave_stamp(_mode:int,wave:int,total:int) -> String:
	if _contract()==3:return "ULTRA    /    %d OF 3"%(game.map.equipment.ultra_leg+1)
	if _contract()==2:return "INFINITE   /   %d HELD"%game.infinite_held()
	var kind:="CHALLENGE" if _contract()==1 else "CAMPAIGN" if _contract()==0 else "QUICK PLAY"
	return "%s   /   WAVE %02d OF %02d"%[kind,wave,total]

func loss_reason()->String:
	if game.water>0 and game.restriction=="manual":
		return "Manual salvage    /    %d of %d wrecks banked"%[game.hand_salvage() if _contract()>=0 else game.pickups.saved,game.map.equipment.quota]
	if not _fatal:return "Last through the gate    /    "+game.last_leak
	var text:=Words.line("{who} took the last {amount} {resource}",{"who":Words.text(_fatal.unit),"amount":_fatal.amount,"resource":Words.text(_unit())})
	if _fatal.stolen:text+="    /    %d scrap stolen"%_fatal.stolen
	return text

func outcome():
	var won:bool=app.modal=="won"
	var caption:="DEPOT HELD" if won else "DEPOT DRY"
	var stamp:String=wave_stamp(game.mode,game.wave,game.waves.size())
	if _contract()==2:
		caption="INFINITE CLOSED" if won else "INFINITE OVER"
	elif game.overtime:
		caption="SHIFT CLOSED" if won else "DEPOT DRY"
		stamp="OVERTIME"
	elif game.challenge:caption="CHALLENGE CLEAR" if won else "CHALLENGE FAILED"
	_fascia(Rect2(200,56,880,608),caption,stamp,IVORY if won else RUST)
	var line:String=game.map.title
	if not won:line=loss_reason()
	elif game.overtime:line=game.map.title+"    /    Stood down between waves"
	elif _contract()==1:line=game.map.title+"    /    "+Shifts.CHALLENGES[_line_stop()]
	elif game.challenge:line=game.map.title+"    /    "+survey.CHALLENGES[game.map.id]
	var trial:bool=Dry.active(game)
	label(240,168,line,fit_size(line,font,21,472 if trial else 800),CHALK)
	if trial:label(784,168,"TRIAL   /   CAMPAIGN UNCHANGED",17,SUB,256)
	box(240,184,800,1,EDGE)
	report_columns(_summary.best)
	var drain:int=_fatal.get("amount",0) if not won and not game.water else 0
	_gauge(Vector2(368,312),game.water,smoothstep(.12 if drain else 0.,.81,_summary_time),drain)
	label(240,424,"Reserve left",17,SUB,256,book)
	if _summary.best:_best_tower(_summary.best)
	_earnings()
	box(240,440,800,1,EDGE)
	if _contract()>=0:_contract_result(won)
	elif game.overtime:
		_enamel(Rect2(240,456,800,48),IRON)
		label(264,488,"WAVES COMPLETE",20,IVORY,-1,heavy)
		label(440,490,str(game.wave-1),30,GOLD,160,heavy)
		box(640,464,1,32,EDGE)
		label(672,488,"BEST WAVE",20,IVORY,-1,heavy)
		label(856,490,str(app.profile.overtime_best(game.stop,game.mode)),30,AQUA,160,heavy)
	elif game.challenge or trial:
		var detail:String=survey.ORDERS[game.map.id] if game.challenge else "REPAIRS    %d            WRECKS SAVED    %d            WAVES CLEARED    %d"%[game.repairs,_summary.saved,game.wave-int(not won)]
		if game.restriction=="manual":detail+="    /    %d banked"%game.pickups.saved
		_enamel(Rect2(240,456,800,48),IRON)
		label(240,488,detail,fit_size(detail,heavy,21,776),GOLD,800,heavy)
	else:_rating(won)
	if not won and game.map.id=="deadwater" and game.last_leak=="Toll collector":
		label(240,525,"Clear wrecks before the ram reaches them and cover the last bend.",17,SUB,800)
	if trial and not app.prefs.dry_road:
		button("menu",512,536,256,"MAIN MENU",true)
		return
	result_actions(app.can_retry_wave(),app.next_stop_name(),"CHANGE CREWS" if trial else "CAMPAIGN","" if _line_exit_only() else "menu")

func confirm():
	var previous=app.checkpoint_preview()
	_fascia(Rect2(272,176,736,368),"REPLACE CHECKPOINT?","DIESEL BERTH" if previous.reserve_id=="fuel" else Words.caps(previous.map.title))
	var notice:="%s  %02d     /     %s"%["OVERTIME" if previous.overtime else "WAVE",previous.wave,Words.caps(previous.dispatch().name)]
	label(312,296,notice,fit_size(notice,heavy,25,656),GOLD,656,heavy)
	button("resume",512,320,256,"KEEP CURRENT RUN",true)
	box(312,384,656,1,EDGE)
	label(312,416,"Starting over replaces this run with a fresh build on wave 1.",20,CHALK,656,book)
	label(312,440,"Your best results stay on file.",18,SUB,656,book)
	_key("replace",Rect2(512,464,256,40),RUST)
	label(512,491,"START OVER",19,PAPER,256)
