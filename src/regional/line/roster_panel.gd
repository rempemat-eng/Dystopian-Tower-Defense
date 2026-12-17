extends "res://src/regional/ledger.gd"
## The signed order survives a cancelled edit. A crew already on the
## docket trades places with the selected slot rather than duplicating it.
signal closed
const Book=preload("res://src/regional/line/book.gd")
const Trade=preload("res://src/regional/line/trade.gd")
const ReliefOrders=preload("res://src/regional/line/relief_orders.gd")
const ROLES:={
	"bore":"Pierce a straight queue.",
	"ball":"Shove a queue and hit two.",
	"ferry_hand":"Cross between bends to fire.",
	"repeater":"Cut down riders and aircraft.",
	"comb":"Slow wheels at a bend.",
	"mortar":"Hit a whole traffic jam.",
	"winch":"Hold the most valuable cab.",
	"pitch":"Burn a queue at close range.",
	"flak":"Catch aircraft in groups.",
	"sight":"Keep one heavy in view.",
	"rack":"Strip plates in bursts.",
	"watch":"Mark targets for other crews.",
	"standpipe":"Push one cab and slow two.",
	"gang":"Snag loads or cut carts loose.",
	"block":"Brake cabs. Stop Pinch sprints.",
	"decant":"Cut loads. Drain Skin carts.",
	"bell":"Boost a hit, especially through felt.",
	"sorter":"Strip felt or expose bare cabs.",
	"scale":"Brake freight or open slings.",
	"capstan":"Hold riders or pull down floats.",
	"condenser":"Cool guns faster near steam.",
	"grit":"Slow fast cabs or strip skis.","blade":"Cut plate at the verge.","nest":"Track separate light cabs."}
var ultra:=false
var records:Book
var index:=-1
var order:=[]
var proposal:=[]
var previous_order:=[]
var slot:=0
var candidate:=0
var hover_id:=""
var press_id:=""
var notice:=""
var jobs:=Book.ISSUE.keys()
const LEFT:=32
const WIDTH:=1208

func _init():
	hide()

func _ready():
	# The print atlas sizes its ink to the actual viewport.
	app={"rigs":get_viewport(),"cursor":Vector2(-1,-1)}
	get_viewport().size_changed.connect(queue_redraw)

func _process(_delta):pass
func _unhandled_input(_event):pass

func open(sheets:Book,site:int,for_ultra:=false,campaign:=true)->bool:
	ultra=for_ultra
	if ultra and (not sheets.ultra_open() or sheets.ultra_leg(site)):return false
	if not sheets.available(site):return false
	records=sheets
	index=site
	previous_order=[]
	proposal=ReliefOrders.PLANS.get(Book.IDS[site],[]) if campaign and not ultra else []
	if proposal and not records._valid_team(site,proposal[0]):proposal=[]
	order=records.ultra_loadout(site) if ultra else records.loadout(site)
	controls.clear()
	_pick(0)
	show()
	queue_redraw()
	return true

func _pick(which:int):
	slot=which
	candidate=jobs.find(order[slot])
	notice=""
	hover_id=""
	press_id=""

func _leave():
	press_id=""
	controls.clear()
	hide()
	closed.emit()

func _choose(job:String):
	candidate=jobs.find(job)
	if not records.unlocked(job):
		notice="Reach %s to call in this crew."%Book.NAMES[Book.ISSUE[job]]
		return
	previous_order=[]
	var other:=order.find(job)
	if other!=-1:order[other]=order[slot]
	order[slot]=job
	notice=""

func _activate(code:String):
	if code.begins_with("slot"):
		_pick(int(code.trim_prefix("slot")))
	elif code in jobs:
		_choose(code)
	elif code=="alternative" and proposal:
		if previous_order:
			order=previous_order
			previous_order=[]
		else:
			previous_order=order
			order=proposal[0].duplicate()
		_pick(0)
	elif code=="defaults":
		previous_order=[]
		order=records.defaults(index)
		if ultra:
			for job in records.unlocked_jobs():
				if order.size()>=6:break
				if job not in order:order.append(job)
		_pick(0)
	elif code=="confirm":
		var ok:=records.ultra_assign(index,order) if ultra else records.assign(index,order)
		if ok:_leave()
		else:notice="Could not sign this order. The previous order still stands."
	elif code=="cancel":_leave()
	queue_redraw()

func _hit_order(p:Vector2)->String:
	for key in controls:
		if controls[key].has_point(p):return key
	return ""

func _vertical(direction:int):
	# Skip unused cells in the last row. Stay in the same crew column on wrap.
	var cells:=ceili(jobs.size()/4.)*4
	candidate=posmod(candidate+4*direction,cells)
	while candidate>=jobs.size():candidate=posmod(candidate+4*direction,cells)

func _input(event):
	if not visible:return
	if navigate(event):return
	if event is InputEventKey:
		if not event.pressed or event.echo or event.meta_pressed or event.ctrl_pressed:return
		press_id=""
		hover_id=""
		notice=""
		match event.keycode:
			KEY_LEFT:candidate=posmod(candidate-1,jobs.size())
			KEY_RIGHT:candidate=posmod(candidate+1,jobs.size())
			KEY_UP:_vertical(-1)
			KEY_DOWN:_vertical(1)
			KEY_SPACE:_activate(jobs[candidate])
			KEY_ESCAPE:_activate("cancel")
			KEY_ENTER,KEY_KP_ENTER:_activate("confirm")
			KEY_D:_activate("defaults")
			KEY_V:
				if not proposal:return
				_activate("alternative")
			_:
				var at:int=event.keycode-KEY_1
				if at<0 or at>=order.size():return
				_pick(at)
		get_viewport().set_input_as_handled()
		queue_redraw()
	elif event is InputEventMouse:
		app.cursor=event.position
		var key:=_hit_order(event.position)
		if key!=hover_id:
			hover_id=key
			if key in jobs:notice=""
			queue_redraw()
		if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
			get_viewport().set_input_as_handled()
			var issue:bool=not event.pressed and press_id!="" and press_id==key
			press_id=key if event.pressed else ""
			if issue:_activate(key)
			queue_redraw()

func _face(key:String,r:Rect2,paint:Color):
	controls[key]=_zone*r
	if key==hover_id:paint=paint.lightened(.08)
	if key==press_id:paint=paint.darkened(.18)
	_enamel(r,paint)

func _line(x:float,y:float,s:String,n:int,ink:Color,w:int,f:Font=heavy):
	var size:=fit_size(s,f,n,w)
	menu_text(f,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,w,size,ink)

func _mark(job:String,p:Vector2,size:int,alpha:=1.):
	slab(Rect2(p-Vector2.ONE*size*.5,Vector2.ONE*size),Color(PaintCode.sign_ink(job).darkened(.27),alpha),3)
	PaintCode.draw(self,job,p,size,alpha)

func _practice(job:String)->String:
	if not records.active.has(job):return ""
	return Trade.path_label(records.active[job])

func _order_slot(i:int):
	var stride:=floori(float(WIDTH+8)/order.size()/8)*8
	var start:=LEFT+roundi((WIDTH+8-stride*order.size())/16.)*8
	var r:=Rect2(start+i*stride,104,stride-8,64)
	var p:=r.position
	var job:String=order[i]
	var focus:=i==slot
	_face("slot"+str(i),r,PaintCode.wash(job,MARGIN if focus else BASE))
	if focus:box(p.x+5,p.y+1,r.size.x-10,3,GOLD)
	_line(p.x+8,p.y+20,"%02d"%(i+1),17,GOLD if focus else SUB,36)
	_mark(job,p+Vector2(24,40),32)
	_line(p.x+48,p.y+28,Trade.NAMES[job].to_upper(),19,PAPER,int(r.size.x-56))
	var fitted:=_practice(job)
	_line(p.x+48,p.y+48,fitted if fitted else "Standard issue",15,GOLD if fitted else SUB,int(r.size.x-56),book)

func _cell(j:int):
	var r:=Rect2(LEFT+(j%4)*304,208+floori(j/4.)*64,296,56)
	var p:=r.position
	var job:String=jobs[j]
	var place:=order.find(job)
	var unlocked:=records.unlocked(job)
	var focus:=job==hover_id or (not hover_id in jobs and j==candidate)
	_face(job,r,PaintCode.wash(job,MARGIN if place>=0 else BASE) if unlocked else Color("182528"))
	if focus:box(p.x+1,p.y+3,3,50,GOLD if unlocked else BRASS)
	_mark(job,p+Vector2(24,28),32,1. if unlocked else .42)
	_line(p.x+48,p.y+24,Trade.NAMES[job].to_upper(),18,PAPER if unlocked else SUB,158)
	_line(p.x+48,p.y+44,ROLES[job],15,SUB if unlocked else Color("a4b4af"),236,book)
	var status:=""
	if place>=0:status="SLOT %d"%(place+1)
	elif not unlocked:status="STOP %02d"%(Book.ISSUE[job]+1)
	elif records.active.has(job):status="FITTED"
	if status:_line(p.x+224,p.y+24,status,15,BRASS if not unlocked else GOLD,68)

func _draw():
	controls.clear()
	_visible_plates.clear()
	if not visible or order.is_empty():return
	_space()
	draw_rect(Frame.bounds(),WELL)
	box(0,-Frame.extra,1280,72+Frame.extra,INK)
	box(0,70,1280,2,BRASS)
	stationery(self,Vector2(48,36),20)
	_line(88,48,"ULTRA CREWS" if ultra else "CREW ORDER",32,PAPER,232)
	_line(336,44,"REGIONAL LINE    /    %02d    %s"%[index+1,Book.NAMES[index].to_upper()],21,ICE,440)
	_line(800,44,"%02d / %02d    CREWS ISSUED"%[records.unlocked_jobs().size(),jobs.size()],18,BRASS,200)
	box(1016,16,1,40,RULE)
	_face("confirm",Rect2(944,592,296,40),GOLD)
	label(944,619,"ENTER    SAVE ORDER",20,INK,296,heavy)
	_line(LEFT,96,"1–%d    SELECT A SLOT"%order.size(),16,ICE,288)
	_line(336,96,"Choose a crew below. Two assigned crews swap places.",17,SUB,600,book)
	_line(944,96,"%d / %d    SLOTS FULL"%[order.size(),6 if ultra else records.capacity(index)],16,BRASS,296)
	for i in order.size():_order_slot(i)
	_line(LEFT,196,"ALL CREWS",18,BRASS,280)
	var helper:="Reach the numbered stop to unlock a crew."
	if records.unlocked_jobs().size()==jobs.size():helper="Training stays with a crew at every stop."
	if ultra:helper="These six crews serve all three encounters."
	elif index>=8:helper="Place the first crew when you arrive or choose another."
	_line(336,196,helper,17,SUB,592,book)
	_line(944,196,"ARROWS    BROWSE       SPACE    ASSIGN",16,ICE,296)
	for j in jobs.size():_cell(j)
	if proposal:
		# Last two empty cells beside the final two crew cards.
		_line(648,550,proposal[1].to_upper(),18,BRASS,284)
		_line(648,572,proposal[2],15,PAPER,284,book)
		_face("alternative",Rect2(944,536,296,40),IRON)
		label(944,562,"V    UNDO PREVIEW" if previous_order else "V    TRY THIS ORDER",18,ICE,296,heavy)
	_face("defaults",Rect2(1048,16,192,40),IRON)
	label(1048,42,"D    RESTORE DEFAULTS",17,PAPER,192,heavy)
	var job:String=hover_id if hover_id in jobs else jobs[candidate]
	var fitted:=_practice(job)
	var detail:String=Trade.NAMES[job]+"    /    "
	if not records.unlocked(job):detail+="Available at "+Book.NAMES[Book.ISSUE[job]]+"."
	elif fitted:detail+=fitted+"    /    "+Trade.JOBS[job][records.active[job]][1]
	else:detail+=Book.Fields.CARDS["t:"+job][3]
	_line(LEFT,616,notice if notice else detail,18,ORANGE if notice else PAPER,896,book)
	box(0,640,1280,80+Frame.extra,INK)
	box(0,640,1280,2,BRASS)
	button("cancel",544,656,192,"ESC    /    BACK")
	for x in [16,1264]:
		for y in [36,676]:_stud(x,y)
