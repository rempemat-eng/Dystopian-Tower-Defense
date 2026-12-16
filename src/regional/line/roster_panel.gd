extends "res://src/regional/ledger.gd"
## The signed order survives a cancelled edit. A crew already on the
## docket trades places with the selected slot rather than duplicating it.
signal closed
const Book=preload("res://src/regional/line/book.gd")
const Trade=preload("res://src/regional/line/trade.gd")
const ROLES:={
	"repeater":"Cut down riders and aircraft.",
	"comb":"Slow wheels at a bend.",
	"mortar":"Hit a whole traffic jam.",
	"winch":"Hold a truck and reel in scrap.",
	"pitch":"Burn a queue at close range.",
	"flak":"Catch aircraft in groups.",
	"sight":"Keep one heavy in view.",
	"rack":"Strip plates in bursts.",
	"watch":"Mark targets for other crews.",
	"standpipe":"Push riders into traffic.",
	"gang":"Cut carts off Chain tractors.",
	"block":"Stop a Pinch cab from sprinting.",
	"decant":"Drain a Skin cart early.",
	"bell":"Reveal a cab through blinds.",
	"sorter":"Strip protective felt.",
	"scale":"Open slings before landing.",
	"capstan":"Pull floats off a Pontoon van.",
	"condenser":"Expose a target in steam.",
	"grit":"Pull skis off Ice runners.","blade":"Cut plate at the verge.","nest":"Track separate light cabs."}
var records:Book
var index:=-1
var order:=[]
var slot:=0
var candidate:=0
var hover_id:=""
var press_id:=""
var notice:=""
var jobs:=Book.ISSUE.keys()
const LEFT:=32
const WIDTH:=1216

func _init():
	hide()

func _ready():
	# The print atlas sizes its ink to the actual viewport.
	app={"rigs":get_viewport()}
	get_viewport().size_changed.connect(queue_redraw)

func _process(_delta):pass
func _unhandled_input(_event):pass

func open(sheets:Book,site:int)->bool:
	if not sheets.available(site):return false
	records=sheets
	index=site
	order=records.loadout(site)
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
	var other:=order.find(job)
	if other!=-1:order[other]=order[slot]
	order[slot]=job
	notice=""

func _activate(code:String):
	if code.begins_with("slot"):
		_pick(int(code.trim_prefix("slot")))
	elif code in jobs:
		_choose(code)
	elif code=="defaults":
		order=records.defaults(index)
		_pick(0)
	elif code=="confirm":
		if records.assign(index,order):_leave()
		else:notice="Could not sign this order. The previous order still stands."
	elif code=="cancel":_leave()
	queue_redraw()

func _hit_order(p:Vector2)->String:
	for key in controls:
		if controls[key].has_point(p):return key
	return ""

func _vertical(direction:int):
	# The final cell is Restore. Stay in the same crew column on wrap.
	var cells:=ceili(jobs.size()/4.)*4
	candidate=posmod(candidate+4*direction,cells)
	while candidate>=jobs.size():candidate=posmod(candidate+4*direction,cells)

func _input(event):
	if not visible:return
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
			_:
				var at:int=event.keycode-KEY_1
				if at<0 or at>=order.size():return
				_pick(at)
		get_viewport().set_input_as_handled()
		queue_redraw()
	elif event is InputEventMouse:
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
	draw_string(f,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,w,size,ink)

func _mark(job:String,p:Vector2,size:int,alpha:=1.):
	slab(Rect2(p-Vector2.ONE*size*.5,Vector2.ONE*size),Color(PaintCode.tint(job).darkened(.27),alpha),3)
	PaintCode.draw(self,job,p,size,alpha)

func _practice(job:String)->String:
	if not records.active.has(job):return ""
	return Trade.path_label(records.active[job])

func _order_slot(i:int):
	var stride:=float(WIDTH+8)/order.size()
	var r:=Rect2(roundf(LEFT+i*stride),101,roundf(stride)-8,72)
	var p:=r.position
	var job:String=order[i]
	var focus:=i==slot
	_face("slot"+str(i),r,PaintCode.wash(job,MARGIN if focus else BASE))
	if focus:box(p.x+5,p.y+1,r.size.x-10,3,GOLD)
	_line(p.x+11,p.y+24,"%02d"%(i+1),17,GOLD if focus else SUB,36)
	_mark(job,p+Vector2(23,46),32)
	_line(p.x+49,p.y+31,Trade.NAMES[job].to_upper(),19,PAPER,int(r.size.x-55))
	var fitted:=_practice(job)
	_line(p.x+49,p.y+53,fitted if fitted else "Standard issue",15,GOLD if fitted else SUB,int(r.size.x-55),book)

func _cell(j:int):
	var r:=Rect2(LEFT+(j%4)*306,219+floori(j/4.)*60,298,56)
	var p:=r.position
	if j==jobs.size():
		_face("defaults",r,INK)
		label(p.x,p.y+37,"D    /    RESTORE DEFAULTS",18,ICE,r.size.x,heavy)
		return
	var job:String=jobs[j]
	var place:=order.find(job)
	var unlocked:=records.unlocked(job)
	var focus:=job==hover_id or (not hover_id in jobs and j==candidate)
	_face(job,r,PaintCode.wash(job,MARGIN if place>=0 else BASE) if unlocked else Color("182528"))
	if focus:box(p.x+1,p.y+3,3,50,GOLD if unlocked else BRASS)
	_mark(job,p+Vector2(27,30),34,1. if unlocked else .42)
	_line(p.x+52,p.y+25,Trade.NAMES[job].to_upper(),18,PAPER if unlocked else SUB,158)
	_line(p.x+52,p.y+46,ROLES[job],15,SUB if unlocked else Color("a4b4af"),236,book)
	var status:=""
	if place>=0:status="SLOT %d"%(place+1)
	elif not unlocked:status="STOP %02d"%(Book.ISSUE[job]+1)
	elif records.active.has(job):status="FITTED"
	if status:_line(p.x+224,p.y+24,status,15,BRASS if not unlocked else GOLD,68)

func _draw():
	controls.clear()
	_visible_plates.clear()
	if not visible or order.is_empty():return
	var room:=get_viewport_rect().size
	box(0,0,room.x,room.y,WELL)
	var amount:=minf(room.x/1280.,room.y/720.)
	_zone=Transform2D(0.,Vector2.ONE*amount,0.,(room-Vector2(1280,720)*amount)*.5)
	draw_set_transform_matrix(_zone)
	box(0,0,1280,69,INK)
	box(0,68,1280,2,BRASS)
	stationery(self,Vector2(54,34),20)
	_line(94,46,"CREW ORDER",33,PAPER,244)
	_line(336,44,"MAIN 06     /     %02d    %s"%[index+1,Book.NAMES[index].to_upper()],22,ICE,620)
	_line(1040,43,"%02d / %02d   CREWS ISSUED"%[records.unlocked_jobs().size(),jobs.size()],19,BRASS,207)
	_line(LEFT,92,"1–%d    SELECT A SLOT"%order.size(),16,ICE,295)
	_line(340,92,"Choose a crew below. Two assigned crews swap places.",17,SUB,888,book)
	for i in order.size():_order_slot(i)
	_line(LEFT,207,"ALL CREWS",18,BRASS,165)
	var helper:="Reach the numbered stop to unlock a crew."
	if records.unlocked_jobs().size()==jobs.size():helper="Every crew can travel. Training stays with the crew."
	_line(195,207,helper,17,SUB,639,book)
	_line(910,207,"ARROWS    BROWSE          SPACE    ASSIGN",17,ICE,338)
	for j in jobs.size()+1:_cell(j)
	var job:String=hover_id if hover_id in jobs else jobs[candidate]
	var fitted:=_practice(job)
	var detail:String=Trade.NAMES[job]+"    /    "
	if not records.unlocked(job):detail+="Available at "+Book.NAMES[Book.ISSUE[job]]+"."
	elif fitted:detail+=fitted+"    /    "+Trade.JOBS[job][records.active[job]][1]
	else:detail+=Book.Fields.CARDS["t:"+job][3]
	_line(LEFT,607,notice if notice else detail,18,ORANGE if notice else PAPER,WIDTH,book)
	box(0,632,1280,88,INK)
	box(0,632,1280,2,BRASS)
	_line(LEFT,684,"%d / %d   SLOTS FULL"%[order.size(),records.capacity(index)],19,BRASS,192)
	_line(231,684,"Save to use this order at "+Book.NAMES[index]+".",18,SUB,471,book)
	_face("cancel",Rect2(725,651,210,51),BASE)
	label(725,683,"ESC    /    CANCEL",18,PAPER,210,heavy)
	_face("confirm",Rect2(948,651,300,51),ENAMEL)
	label(948,684,"ENTER    /    SAVE ORDER",21,PAPER,300,heavy)
	for x in [13,1266]:
		for y in [34,675]:_stud(x,y)
