extends SceneTree
## Take a fresh Infinite order through paid waves. Compare direct and
## resumed bank receipts in infinite_test.gd, including the losing wave.
const Runs=preload("res://test/frontier/line/modes_runs.gd")
const Gate=preload("res://test/season/gate.gd")
const Book=Runs.Book
var errors:=0

func verify(result:bool,label:String):
	if result:return
	errors+=1
	push_error(label)

func _initialize():
	var site:=OS.get_cmdline_user_args()[0]
	var idx:int=Book.IDS.find(site)
	var g=Runs.issue(idx,2)
	var book:=Book.new(false)
	for j in idx+1:book.results[Book.IDS[j]]={Book.CAMPAIGN:Vector2i(2,14)}
	var earned:=book.earned()
	var presents:=[]
	g.infinite_clear.connect(func(held):
		verify(book.bank_infinite(idx,held),"record")
		if held%5==0:
			presents.append([held,g.water,book.balance()-earned]))
	var pilot
	if idx<8:pilot=Runs.pilot(g,idx)
	else:
		pilot=Gate.new()
		pilot.plan=Gate.order(g,"good")
		var slot:int=Gate._file(site,"orders").get_script_constant_map().get("BERTH",{}).get("good",0)
		if g.towers.is_empty():verify(g.build(g.map.sites[slot],Gate.starter(site,"good")),"first hire")
	var watch:=[]
	var total:=0
	for w in 16:
		if g.phase!="build":break
		pilot.prepare(g,idx<8)
		verify(g.start_wave(),"launch")
		var t:=0
		while g.phase=="wave" and t<3000:
			if idx<8:pilot.act(g,true,t)
			else:pilot.act(g,t)
			for frame in 6:
				g.step(1./60.)
				total+=1
				if g.phase!="wave":break
			g.events.clear()
			t+=1
		verify(t<3000,"no stall")
		watch.append(g.water)
		verify(book.balance()==earned+mini(g.infinite_held()/5,3),"settle immediately")
	verify(g.phase=="build" and g.infinite_held()==16,"survive to 16")
	verify(presents.size()==3 and book.best_infinite(idx)==16,"record cap")
	verify(book.stars(idx)==2 and book.infinite_points(idx)==3,"campaign unchanged")
	print("BONUS ",site," ",watch," ",presents," ",total," ",errors," failed")
	quit(int(errors!=0))
