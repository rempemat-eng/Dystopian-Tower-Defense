extends SceneTree
## The currently issued visiting jobs travel west twice. Use the linked controller,
## its real Ledger buttons and the picking transform. Only prior clearances
## and test funds are supplied. No saves or live profiles are opened.
const Linked=preload("res://src/regional/line/linked.gd")
const Book=preload("res://src/regional/line/book.gd")
const Issue=preload("res://src/regional/line/commission.gd")
const Shifts=preload("res://src/regional/line/shifts.gd")
var Visitors=(preload("res://src/regional/line/portable.gd").VISITORS+["blade","nest"]).filter(func(job):return job in Book.ISSUE)
const Map=preload("res://src/map.gd")
var scene:Linked
var book:=Book.new(false)
var count:=0
var failed:=0
var label:=""
var site:=0
var finished:=0

func expect(ok:bool,why:String)->bool:
	count+=1
	if not ok:
		if failed<15:push_error(label+" / "+why)
		failed+=1
	return ok

func ordered(g,short:bool):
	expect(Issue.issue(g,book,site,short),"Commission")
	Shifts.apply(g,site,0)

func paint():
	scene._process(.016)
	scene.overlay.queue_redraw()
	await process_frame
	await process_frame

func mouse(p:Vector2,down:bool):
	var event:=InputEventMouseButton.new()
	event.position=p
	event.button_index=MOUSE_BUTTON_LEFT
	event.pressed=down
	scene._input(event)

func move(p:Vector2,held:=false):
	var event:=InputEventMouseMotion.new()
	event.position=p
	event.button_mask=MOUSE_BUTTON_MASK_LEFT if held else 0
	scene._input(event)

func click(p:Vector2):
	mouse(p,true)
	mouse(p,false)

func control(key:String,held:=false)->bool:
	var hits:Dictionary=scene.overlay.controls
	if not expect(hits.has(key),"Missing control "+key):return false
	var point:Vector2=hits[key].get_center()
	if not expect(scene.overlay.hit(point)==key,"Wrong control under pointer "+key):return false
	move(point)
	mouse(point,true)
	if not held:mouse(point,false)
	return true

func footing(job:String)->Vector2:
	var g=scene.game
	var sites:Array=g.map.sites.duplicate()
	if not g.map.equipment.has("piled"):
		for z in range(-7,8):
			for x in range(-12,13):sites.append(Vector2(x,z))
	for at:Vector2 in sites:
		var p:=Map.screen(at)+scene.layer.position
		if p.x<95. or p.x>1185. or p.y<117. or p.y>546.:continue
		if not scene.on_board(p) or scene.wind.hit(p) or scene.tower_at_pixel(p)>=0:continue
		if g.legal_site(at,job):return p
	return Vector2.INF

func model(id:int):
	var live=scene.rigs.travellers
	return live.live.get(id,live.returns.fixtures.get(-id,live.relief.fixtures.get(-id)))

func play(job:String,branch:int):
	var g=scene.game
	var drag:=branch==1
	label="%s %s branch %d"%[g.map.id,job,branch]
	var p:=footing(job)
	if not expect(p.is_finite(),"No visible legal site"):return
	var money:int=g.scrap
	if not control(job,drag):return
	if not expect(scene.chosen==job,"Select crew"):return
	move(p,drag)
	await paint()
	expect(scene.rigs.trade==job and scene.rigs.approved and is_instance_valid(scene.rigs.stake),"Preview accepted")
	if drag:mouse(p,false)
	else:click(p)
	if not expect(g.towers.size()==2 and g.towers.back().type==job and scene.chosen=="","Place on release" if drag else "Place on click"):return
	var post:Dictionary=g.towers.back()
	var id:int=post.id
	expect(g.scrap==money-g.tower_spec(job).cost,"Build cost")
	await paint()
	expect(is_instance_valid(model(id)) and not scene.rigs.trade,"Body replaces preview")
	click(p)
	if not expect(scene.selected==id,"Pick installed post"):return
	await paint()
	for next in range(2,7):
		var fork:=next==4
		if not expect(scene.overlay.controls.has("alternate")==fork,"Only III offers Q and E"):return
		var button:="alternate" if fork and branch else "upgrade"
		for key in [KEY_U] if fork else [KEY_Q,KEY_E]:
			var event:=InputEventKey.new()
			event.pressed=true
			event.keycode=key
			scene._input(event)
			if not expect(post.stage==next-1,"Cannot buy with an inactive key"):return
		if not expect(scene.overlay.controls.has(button),"Upgrade offered"):return
		move(scene.overlay.controls[button].get_center())
		await paint()
		money=g.scrap
		var price:int=post.upgrade_cost
		if not control(button):return
		var level:int=[0,1,1,1,2,2,3][next]
		expect(post.stage==next and post.level==level and post.branch==(branch if next>=4 else -1) and g.scrap==money-price,"Commit correct branch and amount")
		await paint()
		var actor=model(id)
		expect(is_instance_valid(actor) and actor.get_meta("grade",actor.get_meta("revision",0))==level,"Live post revision")
	expect(not scene.overlay.controls.has("upgrade") and not scene.overlay.controls.has("alternate"),"Stop at capstone")
	money=g.scrap
	var refund:int=post.refund
	if not control("sell"):return
	await paint()
	expect(scene.selected==-1 and g.towers.size()==1 and g.scrap==money+refund,"Sale pays once")
	expect(model(id)==null and scene.overlay.controls.has(job),"Restore dock after sale")
	finished+=1

func run_site():
	scene.stop=site
	scene.profile.set_lesson_complete(site)
	var capacity:=book.capacity(site)
	for row in ceili(float(Visitors.size())/capacity):
		var list:Array=Visitors.slice(row*capacity,(row+1)*capacity)
		var order:=list.duplicate()
		for job in Book.DEFAULTS[site]:
			if job in order:continue
			if order.size()==capacity:break
			order.append(job)
		expect(book.assign(site,order),"Sign a full order")
		scene.new_run(false,[site,1,0,false])
		scene.tutor.close()
		scene._overview()
		scene.game.scrap=8000
		scene.prefs.scale=[90,100,115][(site+row)%3]
		move(Vector2(666,244))
		await paint()
		for job in list:
			for branch in 2:
				await play(job,branch)
				if failed:return
	print("Verified ",Book.NAMES[site]," / ",Visitors.size()," jobs / both paths")

func _initialize():call_deferred("verify")
func verify():
	var before:=Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)
	scene=Linked.new()
	for id in Book.IDS:book.results[id]={"Standard":Vector2i(2,10)}
	scene.commission=ordered
	root.add_child(scene)
	scene.set_process(false)
	var args:=OS.get_cmdline_user_args()
	var stops:=[int(args[0])] if args else [0,1,2,3]
	for spot in stops:
		site=spot
		await run_site()
		if failed:break
	expect(finished==stops.size()*2*Visitors.size(),"All visitor transactions completed")
	scene.queue_free()
	await process_frame
	await process_frame
	var after:=Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)
	expect(after<=before,"Controller teardown left %d nodes off the tree"%int(after-before))
	print("Visiting crews in play: %d transactions, %d checks, %d failed"%[finished,count,failed])
	quit(1 if failed else 0)
