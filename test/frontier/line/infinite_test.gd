extends SceneTree
## Play one live dispatch tick on both sides of every book boundary. Clear
## the rest of each convoy synthetically here. modes_runs replays full waves.
const Runs=preload("res://test/frontier/line/modes_runs.gd")
const Snapshot=preload("res://src/wave_start.gd")
var checks:=0
var failures:=0

func check(value:bool,why:String):
	checks+=1
	if not value:
		failures+=1
		push_error(why)

func trip(index:int,contract:int):
	var g=Runs.issue(index,contract)
	var label:="%s / %d   "%[g.map.id,contract]
	var receipt:=Runs.Book.new(false)
	for site in range(index+1):
		receipt.results[Runs.Book.IDS[site]]={Runs.Book.CAMPAIGN:Vector2i(2,13)}
	var before:=receipt.earned()
	var stars:=receipt.total()
	var delivered:=[]
	g.infinite_clear.connect(func(held):
		delivered.append(held)
		receipt.bank_infinite(index,held))
	check(not g.keep_going(),label+"only from a victory")
	if contract!=2:
		g.wave=g.waves.size()
		g.phase="won"
		g.water=9
		var scrap:int=g.scrap
		var posts:Array=g.towers.duplicate(true)
		check(g.keep_going() and not g.keep_going(),label+"continue exactly once")
		check(g.water==9 and g.towers==posts and g.scrap==scrap+g.clear_bonus(g.waves.size()),label+"field, stock and one normal wave grant")
		check(not g.challenge and g.restriction=="" and g.charged,label+"lift challenge restrictions")
		if contract==1 and index==2:
			check(g.rules.build_reason(g.map,g.map.sites[1])=="",label+"pad 02 reopens")
	check(g.line_contract==2 and g.overtime and g.infinite_held()==0,label+"no free progress")
	var length:int=g.waves.size()
	var last:float=g.waves.back().scale
	# A direct launch starts on the first campaign ticket. Always cover
	# a complete generated book as well, even on the longer eastern stops.
	var held_total:=maxi(21,length+5 if contract==2 else 0)
	for n in range(1,held_total+1):
		var order:Dictionary=g.dispatch()
		check(order==g.dispatch() and order.formation!="",label+"stable forecast")
		var valid:=true
		for c in order.formation:
			if c!=" " and not g.convoy.has(c):valid=false
		check(valid and (not order.has("grades") or order.grades.length()==order.formation.length()),label+"usable formation")
		if g.wave>length:
			check(order.scale>last,label+"escalating strength")
			last=order.scale
			check(g.inspection()==((g.wave-length)%5==0),label+"local machine cycle")
		if n==5:
			var retry:=Snapshot.new()
			retry.take(g,0.)
			g.start_wave()
			g.water=0
			g._finish_wave()
			check(receipt.infinite_points(index)==0 and retry.restore(g),label+"lost fifth wave pays nothing and can be retried")
		check(g.start_wave(),label+"launch")
		g.step(.1)
		check(not g.enemies.is_empty(),label+"first arrival on the right road")
		g.enemies.clear()
		g._finish_wave()
		check(g.phase=="build" and g.waves.size()==length and delivered.size()==n and g.infinite_held()==n,label+"bounded book and one receipt")
		check(receipt.earned()==before+mini(n/5,3) and receipt.best_infinite(index)==n,label+"pay immediately, continue recording")
	g.start_wave()
	g.water=0
	g._finish_wave()
	check(g.phase=="lost" and not receipt.stamp(index,g) and receipt.total()==stars,label+"loss does not overwrite the campaign")
	check(receipt.earned()==before+3 and receipt.best_infinite(index)==held_total and receipt.cleared(index),label+"previous rewards survive")

func _initialize():
	for index in Runs.Book.IDS.size():
		for contract in 3:trip(index,contract)
	print("Infinite: %d checks, %d failed"%[checks,failures])
	quit(int(failures>0))
