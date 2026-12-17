extends "res://src/hud.gd"
## One annotated survey, with the dispatch docket on a separate sheet of steel.
const Chart=preload("res://src/regional/line/relief_map.gd")
const Logbook=preload("res://src/regional/line/book.gd")
const FOLD:=8
const CONTRACTS:=["campaign","challenge","infinite"]
const MODES_Y:=288
const STAMP_INK:=Color("203234")
const PAPER_INK:=Color("f2dfb8")
const START:=Rect2(936,576,320,40)
signal depart
signal request(page:String)
var ultra:=false
var challenge:=false
var infinite:=false
var confirm_reset:=false
var stamps
var stop:=0
var mode:=Logbook.Shifts.mode(0,0)
var over:=""
var notice:=""
var sheet:=Print.new()
var press:=""

class Print extends Node2D:
	var chart:=Chart.new()
	var first:=0
	var stamps
	func box(x,y,w,h,c):draw_rect(Rect2(x,y,w,h),c)
	func _draw():chart.print_chart(self,stamps,first,Logbook.IDS.size())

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

func show_map(keep_contract:=false):
	# Field cards temporarily own input, even while this desk is hidden.
	set_process_input(true)
	show()
	over=""
	var previous:=contract() if keep_contract else 0
	ultra=false
	selected_stop(stop)
	if previous and stamps.cleared(stop):_set_contract(previous)
	sheet.queue_redraw()

func selected_stop(index:int):
	var keep_ultra:bool=ultra and stamps.ultra_open()
	stop=clampi(index,0,Logbook.IDS.size()-1)
	var first:=stop-stop%FOLD
	if sheet.first!=first:
		sheet.first=first
		sheet.queue_redraw()
		over=""
	_set_contract(3 if keep_ultra else 0)
	confirm_reset=false
	notice="" if stamps.available(stop) else Words.line("Hold {previous} to open {stop}.",{"previous":Words.text(Logbook.NAMES[stop-1]),"stop":Words.text(Logbook.NAMES[stop])})
	press=""
	queue_redraw()

func contract()->int:
	return 3 if ultra else 1 if challenge else 2 if infinite else 0

func _set_contract(index:int):
	if index==3 and not stamps.ultra_open():return
	if index!=0 and not stamps.cleared(stop):
		notice="Clear %s to open Challenge and Infinite."%Logbook.NAMES[stop]
		return
	ultra=index==3
	sheet.visible=not ultra
	challenge=index==1
	infinite=index==2
	mode=Logbook.Shifts.mode(stop,index)
	notice=""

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
			KEY_LEFT,KEY_UP:selected_stop(posmod(stop-1,Logbook.IDS.size()))
			KEY_RIGHT,KEY_DOWN:selected_stop((stop+1)%Logbook.IDS.size())
			KEY_PAGEUP:_open("first_page")
			KEY_PAGEDOWN:_open("next_page")
			KEY_ESCAPE:_open("title")
			KEY_A:_open("archive")
			KEY_R:_open("roster")
			KEY_T:_open("training")
			KEY_C:_open("challenge")
			KEY_I:_open("infinite")
			KEY_U:_open("ultra")
			KEY_P:_open("campaign")
			KEY_ENTER,KEY_KP_ENTER,KEY_SPACE:issue()
			_:
				if ultra and event.keycode>=KEY_1 and event.keycode<=KEY_4:selected_stop((stop/4)*4+event.keycode-KEY_1)
				elif ultra:return
				elif event.keycode>=KEY_1 and event.keycode<=KEY_8 and sheet.first+event.keycode-KEY_1<Logbook.IDS.size():selected_stop(sheet.first+event.keycode-KEY_1)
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
				elif k.begins_with("stop"):selected_stop(int(k.trim_prefix("stop")))
				else:_open(k)
			else:press=""
			queue_redraw()

func _open(k:String):
	press=""
	if k=="ultra":
		if stamps.ultra_open():_set_contract(3)
		else:notice="Clear Tap street to open Ultra Challenge."
		queue_redraw()
		return
	if ultra:
		if k=="title":_set_contract(0)
		elif k=="roster":
			if not stamps.ultra_leg(stop):request.emit(k)
			else:notice="The six crews stay together for this contract."
		elif k.begins_with("set"):selected_stop(k.trim_prefix("set").to_int()*4)
		elif k in ["first_page","next_page"]:selected_stop(posmod(stop+(-4 if k=="first_page" else 4),16))
		queue_redraw()
		return
	match k:
		"first_page":
			if sheet.first:selected_stop(FOLD-1)
		"next_page":
			if sheet.first==0 and Logbook.IDS.size()>FOLD:selected_stop(FOLD)
		"reset":confirm_reset=true
		"cancel":confirm_reset=false
		"erase":
			confirm_reset=false
			if stamps.reset_line():
				selected_stop(0)
				notice="Route cleared. Your settings and earlier four-stop records are safe."
				sheet.queue_redraw()
		"campaign","challenge","infinite":_set_contract(CONTRACTS.find(k))
		"roster":
			if stamps.available(stop):request.emit(k)
			else:notice="Open this stop first to choose its crew."
		_:request.emit(k)
	queue_redraw()

func issue():
	if not visible:return
	if not stamps.available(stop):
		notice=Words.line("Hold {previous} to open {stop}.",{"previous":Words.text(Logbook.NAMES[stop-1]),"stop":Words.text(Logbook.NAMES[stop])})
		queue_redraw()
		return
	# Number keys and a returning profile take the same dispatch path.
	if contract()!=0 and not stamps.cleared(stop):
		selected_stop(stop)
		return
	mode=Logbook.Shifts.mode(stop,contract())
	hide()
	depart.emit()

func _text(x,y,s,n,color,width=-1,f=font):
	s=Words.text(str(s))
	if width>0:
		while n>13 and f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x>width:n-=1
	menu_text(f,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,width,n,color)

func _wrap(y,s:String,n:int,colour:Color):
	s=Words.text(s)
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
	var site:Vector2=Chart.site(i,Logbook.IDS.size())
	var key:="stop"+str(i)
	var chosen:=i==stop
	var open:bool=stamps.available(i)
	var col:=GOLD if chosen else (ICE if open else Color("c4ae91"))
	var name_:String=Words.caps(Logbook.NAMES[i])
	var w:=168
	var at:=Rect2(site.x-w*.5,site.y+4,w,32)
	controls[key]=Rect2(at.position.x-4,site.y-64,w+8,120)
	if chosen or over==key:
		slab(at.grow(3.),col,5)
		for side in [-1,1]:
			var a:=Vector2(site.x+side*(.5*w+8),site.y-42)
			draw_polyline([a-Vector2(11.*side,0),a,a+Vector2(0,17)],col,2.,true)
	slab(at,Color("19282b") if open else Color("383434"),4)
	slab(Rect2(at.position+Vector2(3,3),Vector2(30,26)),col,2)
	label(at.position.x+3,at.position.y+20,"%02d"%(i+1),17,STAMP_INK,30,heavy)
	_text(at.position.x+40,at.position.y+22,name_,18,col if chosen or not open else PAPER_INK,w-42,heavy)
	var cleared:bool=stamps.cleared(i)
	var w2:=128 if cleared else 60
	var x:=site.x-w2*.5
	slab(Rect2(x,at.end.y-1,w2,20),STAMP_INK,3)
	_hardness(Vector2(x+8,at.end.y+14),i,open)
	if cleared:
		box(x+58,at.end.y+3,1,12,RULE)
		for j in 3:
			_star_mark(Vector2(x+70+j*14,at.end.y+9),6.,GOLD if j<stamps.stars(i) else EDGE)
		_star_mark(Vector2(x+116,at.end.y+9),6.,ICE if stamps.challenges.has(Logbook.IDS[i]) else RULE)
	elif not open:_lock(Vector2(at.end.x-9,at.position.y+4),BRASS)

func _lock(p:Vector2,c:Color):
	draw_arc(p,4.,PI,TAU,10,c,2.,true)
	slab(Rect2(p-Vector2(6,0),Vector2(12,9)),c,2)
	box(p.x-1,p.y+3,2,4,WELL)

func _hardness(p:Vector2,index:int,open:=true):
	for j in 5:
		var height:=6+2*j
		box(p.x+9*j,p.y-height,6,height,(GOLD if open else BRASS) if j<Logbook.Shifts.HARDNESS[index] else EDGE)

func _star_mark(p:Vector2,r:float,c:Color):
	var poly:=PackedVector2Array()
	for i in 10:poly.append(p+Vector2.from_angle(i*PI/5-PI*.5)*r*(.46 if i%2 else 1.))
	draw_colored_polygon(poly,c)

func _legend():
	var regions:=[[42,120,"I    /    DRY COUNTRY",PAPER_INK],[648,620,"II    /    THE HARBOUR",ICE],[705,112,"III    /    THE NORTH",PAPER]]
	if stamps.ultra_open():regions[2][1]=150
	if sheet.first:
		regions=[[42,120,"IV    /    THE RETURN",PAPER_INK],[688,620,"CHAIN CHANNEL",ICE]]
	for ref in regions:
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

func _contracts():
	for i in CONTRACTS.size():
		var k:String=CONTRACTS[i]
		var selected:=contract()==i
		var locked:bool=i>0 and not stamps.cleared(stop)
		var x:=936+i*108
		var rect:=Rect2(x,MODES_Y,104,40)
		controls[k]=rect
		var hot:=over==k or selected
		slab(rect,ICE if selected else EDGE if hot else RULE,4)
		slab(rect.grow(-1.),ENAMEL if selected else RULE if hot else WELL,3)
		var ink:=PAPER if selected or hot else SUB
		if locked:_lock(Vector2(x+14,MODES_Y+18),BRASS)
		var offset:=16 if locked else 0
		label(x+offset,MODES_Y+26,k.to_upper(),16,ink,104-offset,heavy)
		if selected:box(x+8,MODES_Y+36,88,2,ICE)

func _order():
	var title:String=Logbook.LEVELS[stop]
	var detail:String=Logbook.MOVE[stop]
	var length:=Words.line("{waves} WAVES",{"waves":Logbook.Shifts.count(stop,contract())})
	if challenge:
		title=Logbook.Shifts.CHALLENGES[stop]
		detail=Logbook.Shifts.TWISTS[stop]
	if infinite:
		title="Endurance"
		detail="Keep the depot supplied for as many waves as you can. Beat your own record."
		length="NO LIMIT"
	_text(936,356,Words.caps(title),19,GOLD,224,heavy)
	label(1168,356,length,17,PAPER,88,heavy)
	_wrap(380,detail,16,PAPER)
	if challenge:
		var earned:bool=stamps.challenges.has(Logbook.IDS[stop])
		_text(936,440,"Fourth star earned. Replay for practice." if earned else Words.line("First clear earns a fourth star and {points} stamps.",{"points":Logbook.CHALLENGE_BONUS}),16,ICE,320,book)
	elif infinite:
		_text(936,440,"One stamp each for holding 5, 10 and 15 waves.",16,ICE,320,book)
	else:
		# The rating thresholds apply to the stock still in the depot.
		for j in 3:
			var x:=936+108*j
			for star in j+1:_star_mark(Vector2(x+6+13*star,434),6.,GOLD)
			_text(x+19+13*j,440,["Clear","12+ left","18+ left"][j],16,PAPER,84-13*j,book)

func _records():
	var cleared:bool=stamps.cleared(stop)
	var best:int=stamps.best_campaign(stop).y
	var record:int=stamps.best_infinite(stop)
	box(936,456,320,1,RULE)
	for j in CONTRACTS.size():
		var y:=480+j*32
		_text(936,y,CONTRACTS[j].to_upper(),16,ICE if j==contract() else SUB,88,heavy)
		if j>0:box(1032,y-21,224,1,RULE)
	for j in 3:_star_mark(Vector2(1040+j*18,474),7.,GOLD if j<stamps.stars(stop) else RULE)
	_text(1096,480,(Words.line("Best   {remaining} {unit} left",{"remaining":best,"unit":Words.text(Reserve.unit(Logbook.STOCK[stop]))})) if cleared else "Not yet held",16,PAPER,160,book)
	_star_mark(Vector2(1040,506),7.,ICE if stamps.challenges.has(Logbook.IDS[stop]) else RULE)
	_text(1056,512,Logbook.Shifts.CHALLENGES[stop],17,PAPER,200,book)
	_text(1032,544,Words.line("Best wave   {wave}",{"wave":record}) if record else "No record yet",16,PAPER,118,book)
	_text(1160,544,Words.line("{earned} / {total} STAMPS",{"earned":stamps.infinite_points(stop),"total":Logbook.INFINITE_LIMIT}),16,ICE,96,heavy)

func _ticket():
	var stock:String=Logbook.STOCK[stop]
	var tint:Color=Reserve.ink(stock)
	var ready:bool=stamps.available(stop)
	_enamel(Rect2(912,72,368,568),INK,6)
	slab(Rect2(936,96,64,64),tint,4)
	label(936,144,"%02d"%(stop+1),48,WELL,64,heavy)
	_text(1016,116,Logbook.AREA[stop],16,tint,-1,heavy)
	_text(1016,152,Words.caps(Logbook.NAMES[stop]),32,PAPER,240,heavy)
	box(936,176,320,1,EDGE)
	Reserve.stamp(self,Vector2(948,199),stock,tint)
	_text(968,206,Logbook.UNITS[stop],18,tint,128,heavy)
	_text(1096,206,Words.line("HARDNESS  {level} / 5",{"level":Logbook.Shifts.HARDNESS[stop]}),16,SUB,108,heavy)
	_hardness(Vector2(1212,205),stop)
	_wrap(232,Logbook.BEAT[stop],17,PAPER)
	_contracts()
	_order()
	_records()
	var fill:=GOLD if ready else RULE
	_enamel(START,fill.darkened(.1) if press=="send" else fill.lightened(.12) if over=="send" else fill,4)
	if ready:
		var launch:=["REPLAY CAMPAIGN" if stamps.cleared(stop) else "TAKE THE WATCH","START CHALLENGE","START INFINITE"]
		_text(952,603,launch[contract()],21,INK,204,heavy)
		slab(Rect2(1176,584,64,24),INK,3)
		label(1176,602,"ENTER",16,PAPER,64,heavy)
	else:
		label(936,603,Words.line("HOLD {stop} FIRST",{"stop":Words.caps(Logbook.NAMES[stop-1])}),19,SUB,320,heavy)

func _dispatch_note():
	var text:String=notice if notice else stamps.warning
	if not text:
		if stamps.ultra_open() and stamps.ultra_seals.is_empty():text="Ultra Challenge is open. Press U for the contracts."
		elif stamps.total()==Logbook.IDS.size()*4:text=Words.line("All {total} stars earned. The whole line is secure.",{"total":stamps.total()})
		elif stamps.results.size()==Logbook.IDS.size():text="Every stop held. The towns can draw their share."
		else:text="Hold every wave to open the next stop. Stars earn stamps."
	_text(40,682,text,17,PAPER,472,book)
	if stamps.cleared(stop):
		_text(792,682,"P    CAMPAIGN         C    CHALLENGE         I    INFINITE",17,ICE,456,heavy)
	else:
		_text(792,682,"Clear this stop to unlock Challenge and Infinite.",17,SUB,456,book)

func _draw():
	_visible_plates.clear()
	controls.clear()
	if ultra:
		preload("res://src/regional/line/ultra_panel.gd").draw(self)
		return
	controls["send"]=START
	_space()
	_legend()
	if Logbook.IDS.size()>FOLD:
		for j in 2:
			var first:=j*FOLD
			var x:=280+176*j
			var key:="next_page" if j else "first_page"
			var caption:=Words.line("STOPS   {first} – {last}",{"first":"%02d"%(first+1),"last":"%02d"%mini(first+FOLD,Logbook.IDS.size())})
			if first==sheet.first:
				slab(Rect2(x,88,168,40),PAPER_INK,4)
				label(x,114,caption,18,STAMP_INK,168,heavy)
			else:
				_tab(key,x,88,168,caption)
				var side:=1 if j else -1
				var arrow:=Vector2(x+84+side*66,108)
				draw_polyline([arrow-Vector2(4*side,6),arrow,arrow-Vector2(4*side,-6)],ICE,1.7,true)
	if stamps.ultra_open():_tab("ultra",632,88,240,"U    ULTRA CHALLENGE")
	for i in range(sheet.first,mini(sheet.first+FOLD,Logbook.IDS.size())):_plate(i)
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
	_text(848,43,Words.line("{count} / {total} HELD",{"count":stamps.results.size(),"total":Logbook.IDS.size()}),17,SUB,80,heavy)
	_star_mark(Vector2(944,36),9.,GOLD)
	_text(960,43,"%02d / %d"%[stamps.total(),Logbook.IDS.size()*4],17,GOLD,64,heavy)
	_text(1032,43,Words.line("{count} STAMPS",{"count":"%02d"%stamps.balance()}),17,ICE,80,heavy)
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
		_text(376,328,"Erase all stops, training, cards and crew choices?",21,PAPER,528)
		_text(376,360,"Your Quick play saves and settings stay. This cannot be undone.",19,SUB,528)
		_tab("cancel",376,424,232,"ESC    KEEP PROGRESS")
		_tab("erase",672,424,232,"Y    RESET THE LINE")

func _tab(k:String,x:int,y:int,w:int,caption:String,height:=40):
	var bounds:=Rect2(x,y,w,height)
	controls[k]=bounds
	var picked:=k==over
	slab(bounds,ENAMEL if picked else RULE,4)
	slab(bounds.grow(-1),WELL if press==k else ENAMEL if picked else Color("27393c"),3)
	label(x,y+height*.5+6,caption,17,ORANGE if k in ["reset","erase"] else PAPER if picked else ICE,w,heavy)
