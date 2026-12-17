extends "res://src/hud.gd"
## A roster, a shop plate and three ranks and one capstone. Inspect a skill first,
## then sign the order. A change of mind costs nothing after purchase.
const Trade=preload("res://src/regional/line/trade.gd")
const Records=preload("res://src/regional/line/book.gd")
const Portrait=preload("res://src/regional/line/training_plate.gd")
const SpellData=Records.SpellBook
const SPELL_SKILLS:=[
	["Wider pool","Longer flood"],
	["Wider blast","Heavier blast"],
	["Stronger frame","Longer hold"]]
const SPELL_EFFECTS:=[
	["Pool radius  +12%","Duration  +12%"],
	["Blast radius  +12%","Damage  +12%"],
	["Durability  +12%","Duration  +12%"]]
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
var spell_tab:=false
var spell_slot:=0
var title_host

# Title and campaign share one verified route book. A rehearsal remains
# a separate practice shift and never writes a roster or receipt.
static func open_title(host):
	var desk=load("res://src/regional/line/training_desk.gd").new()
	desk.name="TrainingDesk"
	desk.title_host=host
	desk.manual_bindings=host.prefs.get("bindings",{})
	var data:=Records.new(not host.profile_path.is_empty())
	data.import_profile(host.profile)
	var mode=host.process_mode
	host.process_mode=Node.PROCESS_MODE_DISABLED
	host.hide()
	host.get_parent().add_child(desk)
	desk.closed.connect(func():
		host.process_mode=mode
		host.show()
		host.overlay.queue_redraw()
		desk.queue_free(),CONNECT_ONE_SHOT)
	desk.open(data)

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
	spell_tab=false
	index=Records.ISSUE.keys()
	if job not in index:job=index[0]
	refunding=false
	show()
	_select(job)
	if records.warning:message=records.warning

func close():
	if not visible:return
	hide()
	_cancel()
	if photo:
		photo.queue_free()
		photo=null
	closed.emit()

func _cancel():
	if menu_cursor:menu_cursor.clear()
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
	return i<0 or records.branch_tip(job,i)>=0

func _fitted()->int:
	return records.active.get(job,-1)

func _on_path(index:int,tip:int)->bool:
	return index==tip or (index>=0 and index<3 and tip>=index)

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
				message=Words.line("Returned {cost} to the book.",{"cost":_price(n)})
			else:message="Could not save the refund."
		return
	message=""
	match key:
		"back":close()
		"practice":
			if not title_host:return
			close()
			load("res://src/rehearsal.gd").new().open(title_host)
		"crews","spells":
			spell_tab=key=="spells"
			_cancel()
		"reset":
			if records.ranks or records.spell_levels:
				_cancel()
				refunding=true
		"factory":
			if not spell_tab and records.unlocked(job):focus=-1
		"sign":
			if spell_tab:
				_sign_spell()
				return
			if not records.unlocked(job) or _on_path(focus,_fitted()):return
			var done:=false
			if _owned(focus):done=records.fit(job,focus)
			elif records.can_buy(job,focus):done=records.buy(job,focus)
			else:return
			message=Words.line("{skill} selected.",{"skill":Words.text(Trade.path_label(_fitted()))}) if done else "Could not save the order."
		_:
			if spell_tab:
				if key.begins_with("spell/"):spell_slot=int(key.right(1))
			elif key.begins_with("crew/"):_select(key.trim_prefix("crew/"))
			elif key.begins_with("node/"):focus=int(key.right(1))
	queue_redraw()

func _at_point(point:Vector2)->String:
	for k in controls:
		if controls[k].has_point(point):return k
	return ""

func _cycle(step:int):
	if spell_tab:
		_choose("spell/"+str(posmod(spell_slot+step,9)))
		return
	var current:=index.find(job)
	_select(index[posmod(current+step,index.size())])

func _input(event:InputEvent):
	if not is_visible_in_tree():return
	if navigate(event):return
	get_viewport().set_input_as_handled()
	if event is InputEventKey and event.pressed and not event.echo:
		press=""
		hover=""
		if refunding:
			if event.keycode==KEY_ESCAPE:_choose("cancel")
			elif event.keycode==KEY_Y:_choose("refund")
			return
		match event.keycode:
			KEY_LEFT,KEY_RIGHT:
				var step:=1 if event.keycode==KEY_RIGHT else -1
				if spell_tab:_cycle(step)
				else:
					var index_hint:=focus if focus>=0 else (4 if step>0 else 0)
					_choose("node/"+str(posmod(index_hint+step,5)))
			KEY_UP:_cycle(-1)
			KEY_DOWN:_cycle(1)
			KEY_C:_choose("crews")
			KEY_S:_choose("spells")
			KEY_P:_choose("practice")
			KEY_0:_choose("factory")
			KEY_R:_choose("reset")
			KEY_ENTER,KEY_KP_ENTER:_choose("sign")
			KEY_ESCAPE:close()
			_:
				if spell_tab and event.keycode>=KEY_1 and event.keycode<=KEY_9:
					_choose("spell/"+str(event.keycode-KEY_1))
				elif event.keycode>=KEY_1 and event.keycode<=KEY_5:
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
	text=Words.text(text)
	while n>13 and f.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x>w:n-=1
	if f.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x>w+.5:overflow=true
	menu_text(f,Vector2(x,y),text,align,w,n,c)

func _blurb(p:Vector2,text:String,colour:Color,width:=188):
	text=Words.text(text)
	for n in [16,15,14]:
		var lines:=PackedStringArray()
		var phrase:=""
		for word in text.split(" ",false):
			var test:=word if phrase=="" else phrase+" "+word
			if book.get_string_size(test,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x>width:
				lines.append(phrase)
				phrase=word
			else:phrase=test
		lines.append(phrase)
		if lines.size()>3 and n!=14:continue
		if lines.size()>3:overflow=true
		for i in lines.size():_line(p.x,p.y+i*19,lines[i],n,colour,width,book)
		return

func _price(n:int)->String:
	return Words.count("{count} stamp","{count} stamps",n)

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
	_line(88,48,"TRAINING",32,PAPER,136)
	_button("crews",Rect2(232,16,132,40),"C    CREWS",INFO if spell_tab else GOLD,PAPER if spell_tab else INK)
	_button("spells",Rect2(372,16,132,40),"S    SPELLS",GOLD if spell_tab else INFO,INK if spell_tab else PAPER)
	if title_host:_button("practice",Rect2(512,16,132,40),"P    PRACTICE",INFO,PAPER)
	box(664,16,1,40,RULE)
	_punch(Vector2(696,36),GOLD)
	_line(720,48,"%02d"%available,32,GOLD,72)
	_line(792,32,"STAMPS LEFT",17,GOLD,216)
	_line(792,52,Words.line("{earned} EARNED    /    {spent} SPENT",{"earned":records.earned(),"spent":paid}),15,SUB,216)
	box(1016,16,1,40,RULE)
	_button("reset",Rect2(1048,16,192,40),"R    REFUND ALL",IRON if paid else WELL,PAPER if paid else MUTE,paid>0)

func _index():
	_enamel(Rect2(16,80,248,552),INK)
	_line(32,104,"CREW REGISTER",19,ICE,137)
	_line(176,104,"%02d / %02d"%[records.unlocked_jobs().size(),index.size()],17,BRASS,70,heavy,HORIZONTAL_ALIGNMENT_RIGHT)
	box(32,112,216,1,RULE)
	var pitch:=mini(24,floori(504./index.size()))
	for i in index.size():
		var key:String=index[i]
		var code:="crew/"+key
		var hot:=hover==code
		var chosen:=key==job
		var allowed:bool=records.unlocked(key)
		var row:=Rect2(24,120+i*pitch,232,pitch)
		controls[code]=row
		var y:=row.position.y
		if chosen or hot:
			slab(row,(GOLD if chosen else INFO).darkened(.1 if code==press else .0),2)
		else:box(32,y+pitch-1,212,1,Color("2c4143"))
		var tint:=INK if chosen else PAPER if allowed else MUTE
		_line(34,y+18,"%02d"%(i+1),15,INK if chosen else BRASS if allowed else EDGE,29)
		_line(68,y+18,Trade.NAMES[key],18,tint,134,font)
		if not allowed:
			_lock(234,y+12,tint)
		else:
			var ink:Color=INK if chosen else ICE
			var stage:int=records.active.get(key,-1)
			for k in 3:
				var x:=208+9*k
				if _on_path(k,stage):box(x,y+8,6,9,ink)
				else:box(x,y+12,6,2,ink if k in records.ranks.get(key,[]) else RULE)
			if stage>=3:_line(236,y+18,"A" if stage==3 else "B",15,ink,12)

func _profile():
	var order:int=Records.ISSUE[job]
	var ready:bool=records.unlocked(job)
	var tint:Color=GILT if order<5 else Color("8ebab3") if order<7 else Color("bdccd3")
	_enamel(Rect2(280,80,232,392),tint,6)
	_line(296,104,"%02d    /    "%(order+1)+Words.caps(Records.NAMES[order]),16,INK,194)
	_line(296,136,Words.caps(Trade.NAMES[job]),31,WELL,201)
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
	_line(296,400,Words.caps(Trade.path_label(_fitted())) if ready else Words.caps(Records.NAMES[order]),23,WELL,199)
	var factory:=_fitted()<0
	_button("factory",Rect2(296,416,200,40),"0     NO TRAINING",INK if focus<0 else Color("3a4b45"),ICE if factory else PAPER,ready)

func _pipe(a:Vector2,z:Vector2,tint:Color):
	draw_line(a,z,DARK,8.,true)
	draw_line(a,z,tint,3.,true)

func _branches():
	_line(552,104,"TRAIN IN ORDER    /    EACH RANK ADDS TO THE LAST",18,ICE,388)
	_line(948,104,"LEFT / RIGHT   OR   1–5    INSPECT",18,BRASS,300,heavy,HORIZONTAL_ALIGNMENT_RIGHT)
	for i in 3:
		var x:=552+240*i
		_pipe(Vector2(x-24 if i else 512,204),Vector2(x,204),ICE if _on_path(i,_fitted()) else EDGE)
		_tile(i,Rect2(Vector2(x,128),CARD))
	_line(552,307,"AT RANK 3    /    CHOOSE ONE CAPSTONE",18,ICE,385)
	_line(944,307,"SWAP BETWEEN THEM FOR FREE",17,BRASS,304,heavy,HORIZONTAL_ALIGNMENT_RIGHT)
	for i in 2:_tile(3+i,Rect2(552+360*i,320,336,152))

func _tile(slot:int,r:Rect2):
	var name_:String=Trade.JOBS[job][slot][0]
	var key:="node/"+str(slot)
	var owned:=_owned(slot)
	var fitted:=_on_path(slot,_fitted())
	var ready:bool=records.unlocked(job) and (slot==0 or _owned(mini(2,slot-1)))
	var p:=r.position
	var w:=int(r.size.x)
	var trim:=ICE if owned else BRASS if ready else MUTE
	controls[key]=r
	if slot==focus or hover==key:slab(r.grow(3),GOLD if slot==focus else ICE,5)
	var body:=ENAMEL if fitted else INFO if owned else CARD_INK if ready else INK
	_enamel(r,body.darkened(.17) if key==press else body,4)
	slab(Rect2(p+Vector2(13,11),Vector2(24,22)),trim,2)
	_line(p.x+13,p.y+28,str(slot+1),17,INK,24,heavy,HORIZONTAL_ALIGNMENT_CENTER)
	if slot>=3:_line(p.x+48,p.y+28,"A" if slot==3 else "B",17,trim,24)
	if owned:
		var status:="ACTIVE" if fitted else "FREE SWAP" if slot>=3 else "PAID"
		_line(p.x+45,p.y+28,status,17,PAPER if fitted else ICE,w-64,heavy,HORIZONTAL_ALIGNMENT_RIGHT)
	else:
		var c:=GOLD if ready else MUTE
		_punch(p+Vector2(w-103,23),c)
		_line(p.x+w-84,p.y+28,_price(records.cost(slot)).to_upper(),16,c,74)
	_line(p.x+12,p.y+56,Words.caps(name_),21,PAPER if ready else IVORY,w-25)
	box(p.x+13,p.y+64,w-28,1,Color(PAPER,.20))
	_blurb(p+Vector2(13,89),Trade.JOBS[job][slot][1],PAPER if fitted else SUB,w-28)
	if slot<3:
		for i in 3:box(p.x+13+i*48,p.y+123,43,5,trim if i<=slot else RULE)
	if not ready:_lock(p.x+w-25,p.y+132,EDGE)

func _order():
	_enamel(Rect2(280,488,968,144),INK,6)
	var ready:bool=records.unlocked(job)
	var owned:=_owned(focus)
	var fitted:=_on_path(focus,_fitted())
	var active:bool=ready and not fitted and (owned or records.can_buy(job,focus))
	var state:="ACTIVE"
	var timing:="Ranks stay active with either capstone."
	if not ready:
		state="CREW LOCKED"
		timing=Words.line("Reach {stop} on the Regional Line.",{"stop":Words.text(Records.NAMES[Records.ISSUE[job]])})
	elif not fitted:
		if owned:
			state="SWITCH"
			timing="Keep purchases and turn off training." if focus<0 else Words.line("Use {skill} for free.",{"skill":Words.text(Trade.path_label(records.branch_tip(job,focus)))})
		elif focus>0 and not _owned(mini(2,focus-1)):
			state="LOCKED"
			timing=Words.line("First buy {skill}.",{"skill":Words.text(_label_for(mini(2,focus-1)))})
		elif not active:
			state="NEED STAMPS"
			timing=Words.line("Earn {cost} more to fit {skill}.",{"cost":_price(records.cost(focus)-available),"skill":Words.text(_label_for(focus))})
		else:
			state="BUY & FIT"
			timing=Words.line("Activate {skill} for {cost}.",{"skill":Words.text(Trade.path_label(focus)),"cost":_price(records.cost(focus))})
	if message:timing=message
	_line(304,520,"TRAINING ORDER",16,BRASS,238)
	_line(304,552,Words.caps(_label_for(focus)),27,PAPER,291)
	_line(600,552,timing,18,ICE,400,font)
	box(304,576,920,1,RULE)
	_line(304,608,Words.line("Stamps train crews for every stop. In play, press {up} twice, choose {left} or {right}, then press {up} twice to finish.",{"up":key_label("upgrade"),"left":key_label("left"),"right":key_label("right")}),17,SUB,884,book)
	_button("sign",Rect2(1016,520,208,40),("ENTER    " if active else "")+Words.text(state),GOLD if active else IRON,INK if active else SUB,active)

func _signed_spell(slot:int)->bool:
	var bits:int=records.spell_levels.get(SpellData.IDS[slot/3],0)
	return bool(bits & Records.SPELL_BITS[slot%3])

func _sign_spell():
	var id:String=SpellData.IDS[spell_slot/3]
	var buy:=not _signed_spell(spell_slot)
	if not records.spell_available(id) or (buy and records.balance()<1):return
	if records.train_spell(id,Records.SPELL_BITS[spell_slot%3],buy):
		message="Active on every stop." if buy else "Returned 1 stamp to the book."
	else:message="Could not save the order."
	queue_redraw()

func _spell_orders():
	_line(32,110,"REGIONAL LINE    /    SPELL UPGRADES",19,ICE,456)
	_line(488,110,"Choose any upgrade. All three work together.",18,PAPER,410,book)
	_line(908,110,"LEFT / RIGHT   OR   1–9    CHOOSE AN UPGRADE",17,BRASS,332,heavy,HORIZONTAL_ALIGNMENT_RIGHT)
	for i in SpellData.IDS.size():
		var y:=128+i*120
		var unlocked:bool=records.spell_available(SpellData.IDS[i])
		var stop:int=SpellData.STOPS[i]-1
		var accent:=GILT if unlocked else EDGE
		_enamel(Rect2(24,y,272,104),INK)
		slab(Rect2(24,y,5,104),accent,1)
		_line(48,y+27,Words.line("STOP {number}    /    {name}",{"number":"%02d"%(stop+1),"name":Words.caps(Records.NAMES[stop])}),16,accent,232)
		_line(48,y+60,Words.caps(SpellData.NAMES[i]),27,PAPER if unlocked else SUB,228)
		_line(48,y+86,key_label(SpellData.IDS[i])+"    /    READY TO TRAIN" if unlocked else "LOCKED",16,ICE if unlocked else MUTE,190)
		if not unlocked:_lock(264,y+80,MUTE)
		for j in 3:
			var slot:int=3*i+j
			var id:="spell/"+str(slot)
			var x:=312+j*320
			var r:=Rect2(x,y,304,104)
			controls[id]=r
			var fitted:=_signed_spell(slot)
			if spell_slot==slot or hover==id:slab(r.grow(3),GOLD if spell_slot==slot else ICE,5)
			var tint:=ENAMEL if fitted else CARD_INK if unlocked else INK
			_enamel(r,tint.darkened(.17) if id==press else tint,4)
			var c:=ICE if fitted else GOLD if unlocked else MUTE
			slab(Rect2(x+16,y+13,24,22),c,2)
			_line(x+16,y+30,str(slot+1),17,INK,24,heavy,HORIZONTAL_ALIGNMENT_CENTER)
			_line(x+52,y+30,"ACTIVE" if fitted else "1 STAMP",16,c,232,heavy,HORIZONTAL_ALIGNMENT_RIGHT)
			var heading:String="Scrap saving" if j==0 else SPELL_SKILLS[i][j-1]
			var effect:String="Scrap cost  −12%" if j==0 else SPELL_EFFECTS[i][j-1]
			_line(x+16,y+61,Words.caps(heading),23,PAPER if unlocked else SUB,272)
			_line(x+16,y+87,effect,17,ICE if unlocked else MUTE,266,book)
	var row:=spell_slot/3
	var col:=spell_slot%3
	var ready:bool=records.spell_available(SpellData.IDS[row])
	var owned:=_signed_spell(spell_slot)
	var enabled:=ready and (owned or available>=1)
	var action:="REFUND" if owned else "BUY & FIT"
	var copy:="Return one stamp and remove this upgrade." if owned else "Spend one stamp to keep this upgrade."
	if not ready:
		action="LOCKED"
		copy=Words.line("Reach {stop} to train this spell.",{"stop":Words.text(Records.NAMES[SpellData.STOPS[row]-1])})
	elif not enabled:
		action="NEED A STAMP"
		copy="Earn stamps by clearing a stop or improving a result."
	_enamel(Rect2(24,488,1232,144),INK,6)
	_line(48,520,Words.caps(SpellData.NAMES[row]),16,BRASS,312)
	_line(48,552,("SCRAP SAVING" if col==0 else SPELL_SKILLS[row][col-1].to_upper()),27,PAPER,312)
	_line(368,552,message if message else copy,18,ICE,634,book)
	box(48,576,1184,1,RULE)
	_line(48,608,"Crews and spells share stamps. Refund any spell upgrade here for its full cost.",17,SUB,960,book)
	_button("sign",Rect2(1024,520,208,40),("ENTER    " if enabled else "")+Words.text(action),GOLD if enabled else IRON,INK if enabled else SUB,enabled)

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
	_line(380,336,Words.line("Return {cost} and clear all crew and spell training.",{"cost":_price(paid)}),20,PAPER,520,book)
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
	if spell_tab:_spell_orders()
	else:
		_order()
		_index()
		_profile()
		_branches()
	_title_block()
	_footer()
	if refunding:_confirmation()
