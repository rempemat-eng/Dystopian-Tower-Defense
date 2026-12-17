extends SceneTree
## Exercise the actual view, controls, slot ordering and storage calls.
const Desk=preload("res://src/regional/line/training_desk.gd")
const Book=preload("res://src/regional/line/book.gd")
var desk:=Desk.new()
var record:=Book.new(false)
var checks:=0
var failed:=0
var returned:=0
func check(ok:bool,why:String):
	checks+=1
	if not ok:
		push_error(why)
		failed+=1

func key(code:int,hold:=false):
	var press:=InputEventKey.new()
	press.keycode=code
	press.pressed=true
	press.echo=hold
	desk._input(press)

func click(id:String,release:=""):
	if not desk.controls.has(id):
		check(false,"Missing "+id)
		return
	var event:=InputEventMouseButton.new()
	event.position=desk.controls[id].get_center()
	event.button_index=MOUSE_BUTTON_LEFT
	event.pressed=true
	desk._input(event)
	event.pressed=false
	if release and desk.controls.has(release):event.position=desk.controls[release].get_center()
	desk._input(event)

func _initialize():call_deferred("_test")

func _test():
	root.add_child(desk)
	desk.closed.connect(func():returned+=1)
	key(KEY_R)
	check(not desk.visible and not desk.refunding,"Dormant until opened")
	desk.open(record)
	for i in 2:await process_frame
	check(desk.controls.size()>=25 and desk.index.size()==Book.ISSUE.size(),"Full register")
	for id in Book.ARCHIVE_ISSUE:
		check(id not in desk.index and ("crew/"+id) not in desk.controls,"No selection of archived "+id)
	click("spells")
	for i in 2:await process_frame
	check(desk.spell_tab and not desk.overflow and "sign" not in desk.controls,"Spell order needs stamps")
	click("spell/7")
	key(KEY_ENTER)
	check(not record.spell_levels and desk.spell_slot==7,"Preview a later spell without buying")
	key(KEY_C)
	for i in 2:await process_frame
	click("crew/nest")
	key(KEY_ENTER)
	check(desk.job=="nest" and not record.ranks and not record.unlocked("nest"),"Inspect a locked tree")
	for i in range(desk.index.find("nest"),desk.index.size()):key(KEY_DOWN)
	key(KEY_ENTER)
	check(desk.job=="repeater" and not record.ranks,"Cannot overspend opening book")
	for i in 8:
		record.results[Book.IDS[i]]={}
		record.challenges[Book.IDS[i]]=true
		for mode in 3:record.results[Book.IDS[i]][Book.MODES[mode]]=Vector2i(3,15)
	for id in Book.IDS:
		if id not in Book.FIRST_EIGHT:record.results[id]={Book.CAMPAIGN:Vector2i(2,14)}
	var initial:=record.balance()
	key(KEY_S)
	for i in 2:await process_frame
	for j in 9:
		key(KEY_1+j)
		key(KEY_ENTER,true)
		check(desk.spell_slot==j and not desk._signed_spell(j),"Repeated key does not buy")
		key(KEY_ENTER)
		for i in 2:await process_frame
		check(not desk.overflow and desk._signed_spell(j) and record.balance()==initial-j-1,"Purchase spell upgrade "+str(j))
	click("sign")
	check(not desk._signed_spell(8) and record.balance()==initial-8,"Refund one spell upgrade")
	key(KEY_R)
	for i in 2:await process_frame
	click("refund")
	check(record.spell_levels.is_empty() and record.balance()==initial,"Reset when no crew training bought")
	key(KEY_C)
	for job in desk.index:
		desk._select(job)
		for j in 2:await process_frame
		check(not desk.overflow and desk.controls.size()>=25,"Three ranks and both perks fit on "+job)
		click("node/1")
		key(KEY_ENTER)
		check(not record.ranks.has(job),"No skipped prerequisite")
		click("node/0","node/3")
		check(desk.focus==1,"No choice on a drag release")
		for node in 4:
			key(KEY_1+node)
			key(KEY_ENTER,true)
			check(node not in record.ranks.get(job,[]),"No key-repeat spending")
			var then:=record.balance()
			key(KEY_ENTER)
			check(then-record.balance()==record.cost(node) and desk._fitted()==node,"Sign and fit "+job)
			key(KEY_ENTER)
			check(then-record.balance()==record.cost(node),"No duplicate charge")
		var bank:=record.balance()
		key(KEY_0)
		key(KEY_ENTER)
		check(not record.active.has(job) and record.balance()==bank,"Disable training free")
		for node in [0,4,1,3,2,4]:
			var perk:int=record.ranks[job].back() if node<3 else node
			key(KEY_1+node)
			key(KEY_ENTER)
			check(desk._fitted()==perk and record.ranks[job]==[0,1,2,perk] and record.balance()==bank,"Refit free "+job)
	key(KEY_R)
	for i in 2:await process_frame
	check(desk.refunding and desk.controls.size()==2,"Confirmation owns input")
	var prior:=record.balance()
	key(KEY_ENTER)
	key(KEY_1)
	key(KEY_ESCAPE)
	check(not desk.refunding and record.balance()==prior and desk.focus==4 and not returned,"Escape leaves skills intact")
	key(KEY_R)
	for i in 2:await process_frame
	click("refund")
	check(not record.active and not record.ranks and record.balance()==initial and not desk.refunding,"Refund every crew")
	key(KEY_ESCAPE)
	key(KEY_ESCAPE)
	check(returned==1 and not desk.visible,"Close exactly once")
	print("Training desk: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
