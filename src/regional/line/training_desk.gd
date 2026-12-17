extends "res://src/hud.gd"
## A roster, a shop plate and two ordered branches. Inspect a skill first,
## then sign the order. A change of mind costs nothing after purchase.
const Trade=preload("res://src/regional/line/trade.gd")
const Records=preload("res://src/regional/line/book.gd")
const Portrait=preload("res://src/regional/line/training_plate.gd")
const PRINT:=Rect2(288,152,216,192)
const CARD:=Vector2(216,152)
const INFO:=Color("31494a")
const CARD_INK:=Color("223538")
const FIELD:=Color("152326")
const MUTE:=Color("9aaea9")
const GILT:=Color("dabe92")
signal closed
var records
var job:="repeater"
var focus:=0
var index:=[]
var press:=""
var hover:=""
var refunding:=false
var message:=""
var photo:Portrait
var overflow:=false
var available:=0
var paid:=0

func _init():
	hide()

func _ready():
	app={"cursor":Vector2(-1,-1)}
	get_viewport().size_changed.connect(_on_size)
	set_process(false)

func _on_size():
	if visible:queue_redraw()

func _process(_dt):pass

func open(data):
	records=data
	index=Records.ISSUE.keys()
	if job not in index:job=index[0]
	refunding=false
	show()
	_select(job)

func close():
	if not visible:return
	hide()
	_cancel()
	if photo:
		photo.queue_free()
		photo=null
	closed.emit()

func _cancel():
	controls.clear()
	hover=""
	press=""
	message=""
	refunding=false
	queue_redraw()

func _select(key:String):
	job=key
	focus=records.active.get(job,0)
	_cancel()

func _owned(i:int)->bool:
	return i<0 or i in records.ranks.get(job,[])

func _fitted()->int:
	return records.active.get(job,-1)

func _on_path(index:int,tip:int)->bool:
	return index==tip or (index>=0 and tip>=index and tip-index<=tip%3)

func _label_for(i:int)->String:
	return "No training" if i<0 else Trade.JOBS[job][i][0]

func _choose(key:String):
	if refunding:
		if key=="cancel":_cancel()
		if key=="refund":
			var n:int=records.earned()-records.balance()
			_cancel()
			if records.reset_skills():
				focus=0
				message="Returned "+_price(n)+" to the book."
			else:message="Could not save the refund."
		return
	message=""
	match key:
		"back":close()
		"reset":
			if records.ranks:
				_cancel()
				refunding=true
		"factory":
			if records.unlocked(job):focus=-1
		"sign":
			if not records.unlocked(job) or _on_path(focus,_fitted()):return
			var done:=false
			if _owned(focus):done=records.fit(job,focus)
			elif records.can_buy(job,focus):done=records.buy(job,focus)
			else:return
			message=Trade.path_label(_fitted())+" selected." if done else "Could not save the order."
		_:
			if key.begins_with("crew/"):_select(key.trim_prefix("crew/"))
			elif key.begins_with("node/"):focus=int(key.right(1))
	queue_redraw()

func _at_point(point:Vector2)->String:
	for k in controls:
		if controls[k].has_point(point):return k
	return ""

func _cycle(step:int):
	var current:=index.find(job)
	_select(index[posmod(current+step,index.size())])

func _input(event:InputEvent):
	if not is_visible_in_tree():return
	if navigate(event):return
	get_viewport().set_input_as_handled()
	if event is InputEventKey and event.pressed and not event.echo:
		press=""
		if refunding:
			if event.keycode==KEY_ESCAPE:_choose("cancel")
			elif event.keycode==KEY_Y:_choose("refund")
			return
		match event.keycode:
			KEY_UP:_cycle(-1)
			KEY_DOWN:_cycle(1)
			KEY_0:_choose("factory")
			KEY_R:_choose("reset")
			KEY_ENTER,KEY_KP_ENTER:_choose("sign")
			KEY_ESCAPE:close()
			_:
				if event.keycode>=KEY_1 and event.keycode<=KEY_6:
					_choose("node/"+str(event.keycode-KEY_1))
	if event is InputEventMouse:
		app.cursor=event.position
		var key:=_at_point(event.position)
		if key!=hover:
			hover=key
			queue_redraw()
		if event is InputEventMouseButton:
			if event.pressed and not refunding and event.position.x<276:
				if event.button_index==MOUSE_BUTTON_WHEEL_DOWN:_cycle(1)
				elif event.button_index==MOUSE_BUTTON_WHEEL_UP:_cycle(-1)
			if event.button_index!=MOUSE_BUTTON_LEFT:return
			if event.pressed:press=key
			else:
				var ready:=not key.is_empty() and press==key
				press=""
				if ready:_choose(key)
			queue_redraw()

func _line(x:float,y:float,text:String,n:int,c:Color,w:int,f:Font=heavy,align:=HORIZONTAL_ALIGNMENT_LEFT):
	while n>13 and f.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x>w:n-=1
	if f.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x>w+.5:overflow=true
	menu_text(f,Vector2(x,y),text,align,w,n,c)

func _blurb(p:Vector2,text:String,colour:Color):
	for n in [16,15,14]:
		var lines:=PackedStringArray()
		var phrase:=""
		for word in text.split(" ",false):
			var test:=word if phrase=="" else phrase+" "+word
			if book.get_string_size(test,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x>188:
				lines.append(phrase)
				phrase=word
			else:phrase=test
		lines.append(phrase)
		if lines.size()>3 and n!=14:continue
		if lines.size()>3:overflow=true
		for i in lines.size():_line(p.x,p.y+i*19,lines[i],n,colour,188,book)
		return

func _price(n:int)->String:
	return "%d stamp"%n if n==1 else "%d stamps"%n

func _button(id:String,r:Rect2,caption:String,tint:Color,ink:Color,enabled:=true):
	if enabled:controls[id]=r
	var hot:=hover==id and enabled
	var colour:=tint.lightened(.10) if hot else tint
	_enamel(r,colour.darkened(.19) if press==id and hot else colour,4)
	_line(r.position.x+6,r.get_center().y+7,caption,20,ink,int(r.size.x)-12,heavy,HORIZONTAL_ALIGNMENT_CENTER)
	if hot:box(r.position.x+10,r.end.y-4,r.size.x-20,1,ink)

func _lock(x:float,y:float,c:Color):
	draw_arc(Vector2(x,y-2),3.7,PI,TAU,16,c,1.7,true)
	slab(Rect2(x-5.6,y-2,11.2,8),c,1)
	box(x-.8,y+.6,1.6,3.4,INK)

func _punch(at:Vector2,tint:Color):
	# A punch through the right edge, with the two-stroke Union mark.
	slab(Rect2(at-Vector2(12,9),Vector2(24,18)),tint,2)
	for x in [-12,12]:draw_circle(at+Vector2(x,0),2.75,INK)
	for x in [-6,6]:
		for y in [-6,-2,2,6]:box(at.x+x,at.y+y,1,2,INK)
	draw_colored_polygon([at+Vector2(-4,0),at+Vector2(0,-6),at+Vector2(4,0)],INK)
	draw_polyline([at+Vector2(-3,2),at+Vector2(-1,5),at+Vector2(2,5),at+Vector2(3,2)],INK,1.8,true)

func _title_block():
	box(0,-Frame.extra,1280,72+Frame.extra,INK)
	box(0,70,1280,2,BRASS)
	stationery(self,Vector2(48,36),20)
	_line(88,48,"CREW TRAINING",32,PAPER,232)
	_line(336,44,"REGIONAL LINE    /    UNION DISPATCH",21,ICE,320)
	box(664,16,1,40,RULE)
	_punch(Vector2(696,36),GOLD)
	_line(720,48,"%02d"%available,32,GOLD,72)
	_line(792,32,"STAMPS LEFT",17,GOLD,216)
	_line(792,52,"%d EARNED    /    %d SPENT"%[records.earned(),paid],15,SUB,216)
	box(1016,16,1,40,RULE)
	_button("reset",Rect2(1048,16,192,40),"R    REFUND ALL",IRON if paid else WELL,PAPER if paid else MUTE,paid>0)

func _index():
	_enamel(Rect2(16,80,248,552),INK)
	_line(32,104,"CREW REGISTER",19,ICE,137)
	_line(176,104,"%02d / %02d"%[records.unlocked_jobs().size(),index.size()],17,BRASS,70,heavy,HORIZONTAL_ALIGNMENT_RIGHT)
	box(32,112,216,1,RULE)
	for i in index.size():
		var key:String=index[i]
		var code:="crew/"+key
		var hot:=hover==code
		var chosen:=key==job
		var allowed:bool=records.unlocked(key)
		var row:=Rect2(24,120+i*24,232,24)
		controls[code]=row
		var y:=row.position.y
		if chosen or hot:
			slab(row,(GOLD if chosen else INFO).darkened(.1 if code==press else .0),2)
		else:box(32,y+23,212,1,Color("2c4143"))
		var tint:=INK if chosen else PAPER if allowed else MUTE
		_line(34,y+18,"%02d"%(i+1),15,INK if chosen else BRASS if allowed else EDGE,29)
		_line(68,y+18,Trade.NAMES[key],18,tint,134,font)
		if not allowed:
			_lock(234,y+12,tint)
		else:
			for k in 6:
				var ink:Color=INK if chosen else ICE
				var mark:Color=ink if k in records.ranks.get(key,[]) else Color("896c39") if chosen else RULE
				var x:=209+12*(k%3)
				var z:=y+7+8*(k/3)
				if _on_path(k,records.active.get(key,-1)):box(x-1,z-1,9,6,ink)
				else:box(x,z+1,7,2,mark)

func _profile():
	var order:int=Records.ISSUE[job]
	var ready:bool=records.unlocked(job)
	var tint:Color=GILT if order<5 else Color("8ebab3") if order<7 else Color("bdccd3")
	_enamel(Rect2(280,80,232,392),tint,6)
	_line(296,104,"%02d    /    "%(order+1)+Records.NAMES[order].to_upper(),16,INK,194)
	_line(296,136,Trade.NAMES[job].to_upper(),31,WELL,201)
	box(296,144,200,1,Color(INK,.46))
	for i in 13:box(297+16*i,155,1,184,Color(INK,.112))
	for i in 12:box(296,158+16*i,197,1,Color(INK,.112))
	for side in [1,-1]:
		for edge in [1,-1]:
			var x:int=393+side*96
			var y:int=248+edge*92
			box(x,y,-side*11,1,Color(INK,.55))
			box(x,y,1,-edge*10,Color(INK,.55))
	if _can_print:
		if not photo:
			photo=Portrait.new()
			add_child(photo)
		var density:=get_viewport_transform().get_scale().x
		photo.issue(job,Vector2i((PRINT.size*density).round()))
		draw_texture_rect(photo.get_texture(),PRINT,false)
	box(296,352,200,1,Color(INK,.46))
	_line(296,376,"ACTIVE" if ready else "AVAILABLE FROM",15,INK,191)
	_line(296,400,Trade.path_label(_fitted()).to_upper() if ready else Records.NAMES[order].to_upper(),23,WELL,199)
	var factory:=_fitted()<0
	_button("factory",Rect2(296,416,200,40),"0     NO TRAINING",INK if focus<0 else Color("3a4b45"),ICE if factory else PAPER,ready)

func _pipe(a:Vector2,z:Vector2,tint:Color):
	draw_line(a,z,DARK,8.,true)
	draw_line(a,z,tint,3.,true)

func _branches():
	_line(552,104,"Skills on the same branch work together.",18,PAPER,516,book)
	_line(1072,104,"1–6    CHOOSE A SKILL",18,BRASS,176,heavy,HORIZONTAL_ALIGNMENT_RIGHT)
	var pivot:=Vector2(532,296)
	_pipe(Vector2(508,296),pivot,BRASS)
	for branch in 2:
		var pin:=Vector2(532,204+192*branch)
		var opened:bool=_on_path(branch*3,_fitted())
		var tint:=AQUA if opened else EDGE
		_pipe(pivot,pin,tint)
		_pipe(pin,pin+Vector2(30,0),tint)
		for j in 2:
			var start:=pin+Vector2(234+j*240,0)
			_pipe(start,start+Vector2(30,0),AQUA if _on_path(j+1+3*branch,_fitted()) else EDGE)
		for i in 3:
			var slot:=branch*3+i
			_tile(slot,Rect2(Vector2(552+240*i,128+192*branch),CARD))
		draw_circle(pin,10.,DARK,true,-1,true)
		_line(523,pin.y+5,"A" if not branch else "B",15,tint,18,heavy,HORIZONTAL_ALIGNMENT_CENTER)
	nut(532,296,7,BRASS)

func _tile(slot:int,r:Rect2):
	var name_:String=Trade.JOBS[job][slot][0]
	var key:="node/"+str(slot)
	var owned:=_owned(slot)
	var fitted:=_on_path(slot,_fitted())
	var ready:bool=records.unlocked(job) and (slot%3==0 or _owned(slot-1))
	var p:=r.position
	var trim:=ICE if owned else BRASS if ready else MUTE
	controls[key]=r
	if slot==focus or hover==key:slab(r.grow(3),GOLD if slot==focus else ICE,5)
	var body:=ENAMEL if fitted else INFO if owned else CARD_INK if ready else INK
	_enamel(r,body.darkened(.17) if key==press else body,4)
	slab(Rect2(p+Vector2(13,11),Vector2(24,22)),trim,2)
	_line(p.x+13,p.y+28,str(slot+1),17,INK,24,heavy,HORIZONTAL_ALIGNMENT_CENTER)
	if owned:
		_line(p.x+45,p.y+28,"ACTIVE" if fitted else "OWNED",17,PAPER if fitted else ICE,151,heavy,HORIZONTAL_ALIGNMENT_RIGHT)
	else:
		var c:=GOLD if ready else MUTE
		_punch(p+Vector2(113,23),c)
		_line(p.x+132,p.y+28,_price(records.cost(slot)).to_upper(),16,c,74)
	_line(p.x+12,p.y+56,name_.to_upper(),21,PAPER if ready else IVORY,191)
	box(p.x+13,p.y+64,188,1,Color(PAPER,.20))
	_blurb(p+Vector2(13,85),Trade.JOBS[job][slot][1],PAPER if fitted else SUB)
	if not ready:_lock(p.x+191,p.y+136,EDGE)

func _order():
	_enamel(Rect2(280,488,968,144),INK,6)
	var ready:bool=records.unlocked(job)
	var owned:=_owned(focus)
	var fitted:=_on_path(focus,_fitted())
	var active:bool=ready and not fitted and (owned or records.can_buy(job,focus))
	var state:="ACTIVE"
	var timing:="Switch branches for free. Keep all purchases."
	if not ready:
		state="CREW LOCKED"
		timing="Reach "+Records.NAMES[Records.ISSUE[job]]+" on the Regional Line."
	elif not fitted:
		if owned:
			state="SWITCH"
			timing="Keep purchases and turn off training." if focus<0 else "Use "+Trade.path_label(records.branch_tip(job,focus))+" for free."
		elif focus%3 and not _owned(focus-1):
			state="LOCKED"
			timing="First buy "+_label_for(focus-1)+" on this branch."
		elif not active:
			state="NEED STAMPS"
			timing="Earn "+_price(records.cost(focus)-available)+" more to fit "+_label_for(focus)+"."
		else:
			state="BUY & FIT"
			timing="Activate "+Trade.path_label(focus)+" for "+_price(records.cost(focus))+"."
	if message:timing=message
	_line(304,520,"TRAINING ORDER",16,BRASS,238)
	_line(304,552,_label_for(focus).to_upper(),27,PAPER,291)
	_line(600,552,timing,18,ICE,400,font)
	box(304,576,920,1,RULE)
	_line(304,608,"Buy skills with stamps. During a shift, spend scrap on either refit path. Both keep your active skills.",17,SUB,884,book)
	_button("sign",Rect2(1016,520,208,40),("ENTER    " if active else "")+state,GOLD if active else IRON,INK if active else SUB,active)

func _footer():
	box(0,640,1280,80+Frame.extra,INK)
	box(0,640,1280,2,BRASS)
	button("back",544,656,192,"ESC    /    BACK")
	for x in [16,1264]:
		for y in [36,676]:_stud(x,y)

func _confirmation():
	controls.clear()
	draw_rect(Frame.bounds(),Color("071012cc"))
	_enamel(Rect2(336,216,608,288),BASE,8)
	_punch(Vector2(393,267),GOLD)
	_line(426,277,"REFUND ALL TRAINING?",27,PAPER,445)
	box(380,296,519,1,BRASS)
	_line(380,336,"Return "+_price(paid)+" and clear all crew training.",20,PAPER,520,book)
	_line(380,368,"Your route, stars and crews stay unlocked.",18,SUB,520,book)
	_button("cancel",Rect2(376,424,232,40),"ESC     KEEP SKILLS",GOLD,INK)
	_button("refund",Rect2(672,424,232,40),"Y     REFUND ALL",IRON,ORANGE)

func _draw():
	if not records or not visible:return
	_space()
	controls.clear()
	_visible_plates.clear()
	overflow=false
	available=records.balance()
	paid=records.earned()-available
	draw_rect(Frame.bounds(),WELL)
	# Survey paper behind the drilled rails. Sparse registration crosses
	# remain visible through the hinge gaps.
	for j in 38:box(280+26*j,78,1,562,Color(ICE,.048))
	for j in 22:box(276,84+26*j,1003,1,Color(ICE,.048))
	_order()
	_index()
	_profile()
	_branches()
	_title_block()
	_footer()
	if refunding:_confirmation()
