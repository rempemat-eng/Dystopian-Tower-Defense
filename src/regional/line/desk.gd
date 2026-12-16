extends "res://src/hud.gd"
## One annotated survey, with the dispatch docket on a separate sheet of steel.
const Chart=preload("res://src/regional/line/relief_map.gd")
const Logbook=preload("res://src/regional/line/book.gd")
const MODES_Y:=488
const STAMP_INK:=Color("203234")
const PAPER_INK:=Color("f2dfb8")
const START:=Rect2(938,567,304,56)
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

func _ready():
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
	if confirm_reset:
		if event is InputEventKey and event.pressed and not event.echo:
			if event.keycode==KEY_ESCAPE:_open("cancel")
			if event.keycode==KEY_ENTER:_open("erase")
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
	draw_string(f,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,width,n,color)

func _wrap(y,s:String,n:int,colour:Color):
	var ln:=""
	for word in s.split(" "):
		var proposal:=word if ln=="" else ln+" "+word
		if book.get_string_size(proposal,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x>289.:
			_text(944,y,ln,n,colour,-1,book)
			ln=word
			y+=n+6
		else:ln=proposal
	_text(944,y,ln,n,colour,-1,book)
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
	var w:=int(maxf(114,heavy.get_string_size(name_,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+52))
	var at:=Rect2(roundf(site.x-w*.5),site.y+5,w,32)
	controls[key]=Rect2(at.position.x-4,site.y-77,w+8,119)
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
	for ref in [[42,122,"I    /    DRY COUNTRY",PAPER_INK],[643,610,"II    /    THE HARBOUR",ICE],[705,114,"III    /    THE NORTH",PAPER]]:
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
	_text(40,600,"06    /    SURVEY",15,PAPER_INK,-1,heavy)

func _ticket():
	var stock:String=Logbook.STOCK[stop]
	var tint:Color=Reserve.ink(stock)
	var ready:bool=stamps.available(stop)
	var win:Vector2i=stamps.best(stop,mode)
	_enamel(Rect2(911,72,363,577),INK,6)
	slab(Rect2(937,100,67,66),tint,5)
	label(937,151,"%02d"%(stop+1),54,WELL,67,heavy)
	_text(1019,121,Logbook.AREA[stop],16,tint,-1,heavy)
	_text(1017,158,Logbook.NAMES[stop].to_upper(),34,PAPER,224,heavy)
	box(938,184,305,1,EDGE)
	Reserve.stamp(self,Vector2(951,208),stock,tint)
	_text(974,216,Logbook.UNITS[stop],20,tint,-1,heavy)
	_text(1135,214,"10  WAVES",18,SUB,-1,heavy)
	_wrap(258,Logbook.BEAT[stop],17,PAPER)
	_text(944,350,Logbook.LEVELS[stop].to_upper(),19,GOLD,-1,heavy)
	_wrap(375,Logbook.MOVE[stop],16,SUB)
	box(938,432,305,1,RULE)
	for i in 3:_star_mark(Vector2(952+22*i,457),9.,GOLD if i<win.x else EDGE)
	_text(1022,463,("Best stock    %d"%win.y if win.x else "No clear on "+Logbook.MODES[mode]) if ready else "Route locked",17,PAPER,220)
	for i in 3:
		var rect:=Rect2(938+i*103,MODES_Y,98,34)
		var k:="mode"+str(i)
		controls[k]=rect
		slab(rect,ENAMEL if mode==i else RULE if over==k else WELL,3)
		label(rect.position.x,MODES_Y+23,Logbook.MODES[i].to_upper(),17,PAPER if i==mode else SUB,98,heavy)
	_text(941,546,["20 stock    /    One free spill, longer hooks","20 stock    /    Standard loads and hooks","15 stock    /    Extra tanker escorts"][mode],16,SUB,301)
	controls["send"]=START
	var fill:=GOLD if ready else RULE
	slab(START,fill.darkened(.1) if press=="send" else fill.lightened(.12) if over=="send" else fill)
	if ready:
		_text(958,604,"CHALLENGE" if challenge else "REPLAY SHIFT" if stamps.cleared(stop) else "TAKE THE WATCH",25,INK,-1,heavy)
		slab(Rect2(1166,579,62,32),INK,3)
		label(1166,601,"ENTER",17,PAPER,62,heavy)
	else:
		label(START.position.x,604,"HOLD "+Logbook.NAMES[stamps.first_open()].to_upper()+" FIRST",20,SUB,304,heavy)

func _draw():
	_visible_plates.clear()
	controls.clear()
	_space()
	_legend()
	for i in 8:_plate(i)
	box(-40,-40,1350,118,INK)
	box(905,72,425,660,WELL)
	box(0,73,1280,3,BRASS)
	box(-14,73,30,590,INK)
	box(-20,643,1330,102,INK)
	_seal(Vector2(49,37))
	_text(92,49,"MAIN 06",35,PAPER,-1,heavy)
	_text(224,45,"REGIONAL LINE",24,ICE,-1,heavy)
	_tab("archive",420,16,138,"A   FIELD GUIDE")
	_tab("roster",570,16,118,"R   CREWS")
	_tab("training",700,16,157,"T   TRAINING")
	_text(890,45,"%d / 8 HELD"%stamps.results.size(),19,SUB,-1,heavy)
	_star_mark(Vector2(1020,37),10.,GOLD)
	_text(1041,45,"%02d / 24"%stamps.total(),20,GOLD,-1,heavy)
	_text(1131,45,"%02d STAMPS"%stamps.balance(),21,ICE,122,heavy)
	_ticket()
	box(0,643,1280,2,BRASS)
	for x in [15,1265]:
		for y in [37,678]:_stud(x,y)
	var footer:String=notice if notice else stamps.warning
	if not footer:
		footer="All eight held. The infirmary has heat and the farms have their morning draw." if stamps.results.size()==8 else "Hold through wave ten to open the next stop. Stars earn training stamps."
	if stamps.total()==24:footer="24 stars across Main 06. Your stamp balance includes the two-stamp completion bonus."
	if challenge:footer="Challenge    /    "+CHALLENGES[stop]+"    /    2 stamps on your first clear"
	_text(40,674,footer,18,PAPER,782)
	_text(40,701,"1–8    CHANGE STOP          D    DIFFICULTY          ENTER    DISPATCH",15,SUB,479,heavy)
	_tab("title",534,679,115,"ESC   TITLE",29)
	_tab("classic",660,679,146,"CLASSIC ROUTE",29)
	_tab("reset",820,661,101,"RESET",40)
	if stamps.cleared(stop):
		_tab("challenge",938,661,304,"C    /    CHALLENGE    "+("ON" if challenge else "OFF")+("    HELD" if stamps.challenges.has(Logbook.IDS[stop]) else ""),40)
	else:_text(953,687,"Challenges open after a clear.",18,SUB,282)
	if confirm_reset:
		controls.clear()
		box(-300,-200,2000,1300,Color("0b1114d9"))
		_enamel(Rect2(326,222,628,264),INK,8)
		_text(370,284,"RESET REGIONAL LINE?",32,GOLD,-1,heavy)
		_text(370,329,"Erase all eight stops, training, cards and crew choices?",21,PAPER)
		_text(370,358,"Your classic route and settings stay. This cannot be undone.",19,SUB)
		_tab("cancel",369,396,241,"ESC    KEEP PROGRESS")
		_tab("erase",635,396,274,"ENTER    RESET THE LINE")

const CHALLENGES:=["24 hand pickups","Fan direction locked","Pad 02 closed","No sump pump","No Spillway","No Spillway","No Spillway","No Spillway"]

func _tab(k:String,x:int,y:int,w:int,caption:String,height:=42):
	var bounds:=Rect2(x,y,w,height)
	controls[k]=bounds
	var picked:=k==over or (k=="challenge" and challenge)
	slab(bounds,ENAMEL if picked else RULE,4)
	slab(bounds.grow(-1),WELL if press==k else ENAMEL if picked else Color("27393c"),3)
	label(x,y+height*.5+6,caption,17,GOLD if k=="erase" else PAPER if picked else ICE,w,heavy)
