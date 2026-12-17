extends SceneTree
## The four-post order walks the line until its first actual loss.
## Subsequent runs are isolated practice. A lost wave never opens a stop.
const Runs=preload("res://test/frontier/line/modes_runs.gd")
const Gate=preload("res://test/season/gate.gd")
const Book=Runs.Book
var errors:=0
func check(ok:bool,why:String):
	if ok:return
	push_error(why)
	errors+=1

func _initialize():
	var original:=Book.new(false)
	var running:=true
	var totals:=[0,0,0,0]
	for i in Book.IDS.size():
		var k:String=Book.IDS[i]
		var g=Runs.issue(i,0) if i<8 else Gate.issue(k,"weak")
		var pilot
		if i<8:pilot=Runs.pilot(g,i)
		else:
			pilot=Gate.new()
			pilot.plan=Gate.order(g,"weak")
		var frames:=0
		var stock:=[]
		var script:=[]
		while g.phase=="build" and stock.size()<g.waves.size():
			pilot.prepare(g,i>=8)
			check(g.start_wave(),k+" launch")
			var ticks:=0
			while g.phase=="wave" and ticks<2400:
				if i<8:pilot.act(g,false,ticks)
				for frame in 6:
					g.step(1./60.)
					frames+=1
					if g.phase!="wave":break
				g.events.clear()
				ticks+=1
			check(g.phase!="wave" and g.scrap>=0,k+" stalled")
			stock.append(g.water)
			for t in g.towers:
				if t.type not in script:script.append(t.type)
		var won:bool=g.phase=="won"
		var score:int=g.run_summary().stars if won else 0
		check(won or g.phase=="lost",k+" did not end")
		check(g.towers.size()<=4 and g.spell_casts.is_empty() and g.repairs==0,k+" four posts, no spells")
		var receipt:={"site":k,"fresh":running,"frames":frames,"reserve":stock,"spare":g.scrap,"stars":score,"posts":g.towers.size(),"jobs":script}
		print("FOUR ",JSON.stringify(receipt))
		totals[0]+=frames
		totals[1]+=score
		if running:
			check(original.available(i),k+" locked")
			check(original.stamp(i,g)==won,k+" stamp outcome")
			totals[2]+=frames
			totals[3]+=score
			if not won:running=false
		elif won:check(not original.stamp(i,g),k+" cannot stamp a locked stop")
	check(original.total()==totals[3] and original.available(2) and not original.available(3),"first loss at Salt")
	print("FOUR_END ",totals," ",errors," failed")
	quit(int(errors>0))
