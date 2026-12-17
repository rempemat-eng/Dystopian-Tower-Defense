extends "res://src/hud.gd"
## One annotated survey, with the dispatch docket on a separate sheet of steel.
const Chart=preload("res://src/regional/line/relief_map.gd")
const Logbook=preload("res://src/regional/line/book.gd")
const MODES_Y:=416
const STAMP_INK:=Color("203234")
const PAPER_INK:=Color("f2dfb8")
const START:=Rect2(936,576,320,40)
signal depart
signal request(page:String)
var challenge:=false
var confirm_reset:=false
var stamps
var stop:=0
var mode:=1
var over:=""
var notice:=""
var sheet:=Print.new()
var press:=""

class Print extends Node2D:
	var chart:=Chart.new()
	var stamps
	func box(x,y,w,h,c):draw_rect(Rect2(x,y,w,h),c)
	func _draw():chart.print_chart(self,stamps)

func _fit_sheet():
	Frame.fit(get_window())
	queue_redraw()

func _ready():
	get_window().size_changed.connect(_fit_sheet)
	_fit_sheet()
	app={"cursor":Vector2(-1,-1)}
	sheet.stamps=stamps
	add_child(sheet)
	sheet.show_behind_parent=true

func _process(_delta):pass

func show_map():
	# Field cards temporarily own input, even while this desk is hidden.
	set_process_input(true)
	show()
	over=""
	selected_stop(stop)
	sheet.queue_redraw()

func selected_stop(index:int):
	stop=clampi(index,0,7)
	challenge=false
	confirm_reset=false
	notice="" if stamps.available(stop) else "Hold %s to open %s."%[Logbook.NAMES[stop-1],Logbook.NAMES[stop]]
	press=""
	queue_redraw()

func _key_at(p:Vector2)->String:
	for k in controls:
		if controls[k].has_point(p):return k
	return ""

func _input(event:InputEvent):
	if not visible:return
	if navigate(event):return
	if confirm_reset:
		if event is InputEventKey and event.pressed and not event.echo:
			if event.keycode==KEY_ESCAPE:_open("cancel")
			if event.keycode==KEY_Y:_open("erase")
		elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
			if event.pressed:press=_key_at(event.position)
			elif press in ["cancel","erase"] and press==_key_at(event.position):_open(press)
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_LEFT,KEY_UP:selected_stop((stop+7)%8)
			KEY_RIGHT,KEY_DOWN:selected_stop((stop+1)%8)
			KEY_ESCAPE:_open("title")
			KEY_A:_open("archive")
			KEY_R:_open("roster")
			KEY_T:_open("training")
			KEY_C:_open("challenge")
			KEY_D:mode=(mode+1)%3
			KEY_ENTER,KEY_KP_ENTER,KEY_SPACE:issue()
			_:
				if event.keycode>=KEY_1 and event.keycode<=KEY_8:selected_stop(event.keycode-KEY_1)
				else:return
		get_viewport().set_input_as_handled()
		queue_redraw()
	if event is InputEventMouse:
		app.cursor=event.position
		var k:=_key_at(event.position)
		if k!=over:
			over=k
			queue_redraw()
		if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
			get_viewport().set_input_as_handled()
			if event.pressed:press=k
			elif press and press==k:
				press=""
				if k=="send":issue()
				elif k.begins_with("stop"):selected_stop(int(k.right(1)))
				elif k.begins_with("mode"):mode=int(k.right(1))
				else:_open(k)
			else:press=""
			queue_redraw()

func _open(k:String):
	press=""
	match k:
		"reset":confirm_reset=true
		"cancel":confirm_reset=false
		"erase":
			confirm_reset=false
			if stamps.reset_line():
				selected_stop(0)
				notice="Route cleared. Your settings and earlier four-stop records are safe."
				sheet.queue_redraw()
		"challenge":
			if stamps.cleared(stop):challenge=not challenge
			else:notice="Hold this stop first to open its challenge."
		"roster":
			if stamps.available(stop):request.emit(k)
			else:notice="Open this stop first to choose its crew."
		_:request.emit(k)
	queue_redraw()

func issue():
	if not visible:return
	if not stamps.available(stop):
		notice="Hold %s to open %s."%[Logbook.NAMES[stop-1],Logbook.NAMES[stop]]
		queue_redraw()
		return
	hide()
	depart.emit()

func _text(x,y,s,n,color,width=-1,f=font):
	if width>0:
		while n>13 and f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x>width:n-=1
	menu_text(f,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,width,n,color)

func _wrap(y,s:String,n:int,colour:Color):
	var ln:=""
	for word in s.split(" "):
		var proposal:=word if ln=="" else ln+" "+word
		if book.get_string_size(proposal,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x>316.:
			_text(936,y,ln,n,colour,-1,book)
			ln=word
			y+=20
		else:ln=proposal
	_text(936,y,ln,n,colour,-1,book)
	return y

func _seal(p:Vector2):
	draw_arc(p,24,0,TAU,56,ICE,2.,true)
	draw_arc(p,20,0,TAU,56,ICE,1.,true)
	draw_set_transform(p,0.)
	Reserve.stamp(self,Vector2.ZERO,"water",ICE)
	for i in 4:
		var u:=Vector2.from_angle(i*PI/2)
		draw_line(u*20.,u*26.,ICE,3.,true)
	draw_set_transform(Vector2.ZERO,0.)

func _plate(i:int):
	var site:Vector2=Chart.P[i]
	var key:="stop"+str(i)
	var chosen:=i==stop
	var open:bool=stamps.available(i)
	var col:=GOLD if chosen else (ICE if open else Color("c4ae91"))
	var name_:String=Logbook.NAMES[i].to_upper()
	var w:=168
	var at:=Rect2(site.x-w*.5,site.y+4,w,32)
	controls[key]=Rect2(at.position.x-4,site.y-76,w+8,112)
	if chosen or over==key:
		slab(at.grow(3.),col,5)
		for side in [-1,1]:
			var a:=Vector2(site.x+side*(.5*w+8),site.y-42)
			draw_polyline([a-Vector2(11.*side,0),a,a+Vector2(0,17)],col,2.,true)
	slab(at,Color("19282b") if open else Color("383434"),4)
	slab(Rect2(at.position+Vector2(3,3),Vector2(30,26)),col,2)
	label(at.position.x+3,at.position.y+20,"%02d"%(i+1),17,STAMP_INK,30,heavy)
	_text(at.position.x+40,at.position.y+22,name_,18,col if chosen or not open else PAPER_INK,w-42,heavy)
	if stamps.cleared(i):
		slab(Rect2(site.x-26,at.end.y,52,19),STAMP_INK,3)
		for j in 3:
			_star_mark(Vector2(site.x+(j-1)*15,at.end.y+7),5.,GOLD if j<stamps.stars(i) else EDGE)
	elif not open:
		var pin:=Vector2(at.end.x-6,at.position.y-3)
		draw_arc(pin,4.,PI,TAU,10,INK,2.,true)
		slab(Rect2(pin-Vector2(7,0),Vector2(14,10)),INK,2)
		box(pin.x-2,pin.y+3,4,4,BRASS)

func _star_mark(p:Vector2,r:float,c:Color):
	var poly:=PackedVector2Array()
	for i in 10:poly.append(p+Vector2.from_angle(i*PI/5-PI*.5)*r*(.46 if i%2 else 1.))
	draw_colored_polygon(poly,c)

func _legend():
	for ref in [[42,120,"I    /    DRY COUNTRY",PAPER_INK],[648,620,"II    /    THE HARBOUR",ICE],[705,112,"III    /    THE NORTH",PAPER]]:
		var w:=heavy.get_string_size(ref[2],HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+24
		slab(Rect2(ref[0]-8,ref[1]-20,w,27),Color("182729c9"),2)
		_text(ref[0],ref[1],ref[2],18,ref[3],-1,heavy)
	# A compass and a short survey chain in the map margin.
	var p:=Vector2(75,557)
	draw_arc(p,20,0,TAU,58,STAMP_INK,1.3,true)
	draw_line(p-Vector2(27,0),p+Vector2(27,0),STAMP_INK,1.4,true)
	draw_colored_polygon([p+Vector2(0,-27),p+Vector2(7,10),p,p+Vector2(-7,10)],PAPER_INK)
	draw_colored_polygon([p+Vector2(0,24),p+Vector2(7,-6),p,p+Vector2(-7,-6)],INK)
	label(61,524,"N",17,PAPER_INK,28,heavy)
	for i in 6:box(39+i*22,605,22,5,PAPER_INK if i%2 else INK)
	_text(40,600,"ROUTE SURVEY",15,PAPER_INK,-1,heavy)

func _ticket():
	var stock:String=Logbook.STOCK[stop]
	var tint:Color=Reserve.ink(stock)
	var ready:bool=stamps.available(stop)
	var win:Vector2i=stamps.best(stop,mode)
	_enamel(Rect2(912,72,368,568),INK,6)
	slab(Rect2(936,96,64,64),tint,4)
	label(936,144,"%02d"%(stop+1),48,WELL,64,heavy)
	_text(1016,116,Logbook.AREA[stop],16,tint,-1,heavy)
	_text(1016,152,Logbook.NAMES[stop].to_upper(),32,PAPER,240,heavy)
	box(936,176,320,1,EDGE)
	Reserve.stamp(self,Vector2(948,200),stock,tint)
	_text(968,208,Logbook.UNITS[stop],19,tint,-1,heavy)
	_text(1184,208,"10 WAVES",18,SUB,72,heavy)
	_wrap(232,Logbook.BEAT[stop],17,PAPER)
	_text(936,304,Logbook.LEVELS[stop].to_upper(),18,GOLD,-1,heavy)
	_wrap(328,Logbook.MOVE[stop],16,SUB)
	box(936,376,320,1,RULE)
	for i in 3:_star_mark(Vector2(948+24*i,396),9.,GOLD if i<win.x else EDGE)
	_text(1024,402,("Best stock    %d"%win.y if win.x else "No clear on "+Logbook.MODES[mode]) if ready else "Route locked",17,PAPER,184)
	_text(1208,402,"D    MODE",14,SUB,48,heavy)
	for i in 3:
		var rect:=Rect2(936+i*112,MODES_Y,96,40)
		var k:="mode"+str(i)
		controls[k]=rect
		slab(rect,ENAMEL if mode==i else RULE if over==k else WELL,4)
		if mode==i:box(rect.position.x+8,rect.end.y-4,80,2,ICE)
		label(rect.position.x,MODES_Y+26,Logbook.MODES[i].to_upper(),17,PAPER if i==mode else SUB,96,heavy)
	_text(936,480,["20 stock    /    One free spill, longer hooks","20 stock    /    Standard loads and hooks","15 stock    /    Extra tanker escorts"][mode],16,SUB,320)
	box(936,496,320,1,RULE)
	if stamps.cleared(stop):
		_text(936,536,"C    CHALLENGE"+("    HELD" if stamps.challenges.has(Logbook.IDS[stop]) else ""),17,PAPER,176,heavy)
		_switch("challenge",512,challenge,1124)
	else:
		_text(936,536,"Clear this stop to unlock its challenge.",17,SUB,320,book)
	var fill:=GOLD if ready else RULE
	_enamel(START,fill.darkened(.1) if press=="send" else fill.lightened(.12) if over=="send" else fill,4)
	if ready:
		_text(952,603,"START CHALLENGE" if challenge else "REPLAY SHIFT" if stamps.cleared(stop) else "TAKE THE WATCH",21,INK,204,heavy)
		slab(Rect2(1176,584,64,24),INK,3)
		label(1176,602,"ENTER",16,PAPER,64,heavy)
	else:
		label(936,603,"HOLD "+Logbook.NAMES[stamps.first_open()].to_upper()+" FIRST",19,SUB,320,heavy)

func _dispatch_note():
	var text:String=notice if notice else stamps.warning
	if not text:
		if challenge:text=CHALLENGES[stop]+"    /    Two stamps on your first clear"
		elif stamps.total()==24:text="All 24 stars earned. Two bonus stamps added."
		elif stamps.results.size()==8:text="All eight held. The infirmary has heat and the farms have water."
		else:text="Hold all ten waves to open the next stop. Stars earn stamps."
	_text(40,682,text,17,ICE if challenge else PAPER,472,book)

func _draw():
	_visible_plates.clear()
	controls.clear()
	controls["send"]=START
	_space()
	_legend()
	for i in 8:_plate(i)
	box(904,72,416,568,WELL)
	_ticket()
	box(0,-Frame.extra,1280,72+Frame.extra,INK)
	box(0,70,1280,2,BRASS)
	box(0,72,16,568,INK)
	_seal(Vector2(48,36))
	_text(88,46,"REGIONAL LINE",30,PAPER,216,heavy)
	_tab("roster",320,16,120,"R    CREWS")
	_tab("training",448,16,120,"T    TRAINING")
	_tab("archive",576,16,120,"A    FIELD GUIDE")
	_tab("classic",704,16,120,"QUICK PLAY")
	_text(848,43,"%d / 8 HELD"%stamps.results.size(),17,SUB,80,heavy)
	_star_mark(Vector2(944,36),9.,GOLD)
	_text(960,43,"%02d / 24"%stamps.total(),17,GOLD,64,heavy)
	_text(1032,43,"%02d STAMPS"%stamps.balance(),17,ICE,80,heavy)
	box(1116,16,1,40,EDGE)
	_tab("reset",1128,16,120,"RESET LINE")
	box(0,640,1280,80+Frame.extra,INK)
	box(0,640,1280,2,BRASS)
	_dispatch_note()
	button("title",544,656,192,"ESC    /    BACK")
	for x in [16,1264]:
		for y in [36,676]:_stud(x,y)
	if confirm_reset:
		controls.clear()
		draw_rect(Frame.bounds(),Color("0b1114d9"))
		_enamel(Rect2(336,216,608,288),INK,8)
		_text(376,280,"RESET REGIONAL LINE?",32,GOLD,-1,heavy)
		_text(376,328,"Erase all eight stops, training, cards and crew choices?",21,PAPER,528)
		_text(376,360,"Your Quick play saves and settings stay. This cannot be undone.",19,SUB,528)
		_tab("cancel",376,424,232,"ESC    KEEP PROGRESS")
		_tab("erase",672,424,232,"Y    RESET THE LINE")

const CHALLENGES:=["24 hand pickups","Fan direction locked","Pad 02 closed","No sump pump","No Spillway","No Spillway","No Spillway","No Spillway"]

func _tab(k:String,x:int,y:int,w:int,caption:String,height:=40):
	var bounds:=Rect2(x,y,w,height)
	controls[k]=bounds
	var picked:=k==over or (k=="challenge" and challenge)
	slab(bounds,ENAMEL if picked else RULE,4)
	slab(bounds.grow(-1),WELL if press==k else ENAMEL if picked else Color("27393c"),3)
	label(x,y+height*.5+6,caption,17,ORANGE if k in ["reset","erase"] else PAPER if picked else ICE,w,heavy)
