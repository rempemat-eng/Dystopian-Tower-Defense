extends SceneTree
## Reproduce the incoming volley independently of GPU timing. The order
## and advance sequence match probe.seek up to the start of wave 11's
## timed sample. The last 0.1 s is a nominal tick, not an observed Mac frame.
const Runs=preload("res://test/frontier/line/modes_runs.gd")

func _initialize():
	var book_index:int=Runs.Book.IDS.find("thaw")
	var game=Runs.issue(book_index,0)
	var worker=Runs.pilot(game,book_index)
	var mid:=ceili(game.waves.size()*.5)
	var volleys:=0
	var first:=[]
	while game.phase=="build" and game.wave<=mid:
		worker.prepare(game,true)
		var wave:int=game.wave
		if not game.start_wave():break
		for tick in 2300:
			if game.phase!="wave":break
			worker.act(game,true,tick)
			if wave==mid and tick>=233:
				for sample in 6:game.step(1./60.)
				var actions:=[]
				for event in game.events:
					actions.append([event.kind,event.get("type","")])
				print("VOLLEY ",JSON.stringify([wave,tick,actions]))
				if tick==241:
					print("EARLIER ",JSON.stringify({"shots":volleys,"first_wave_tick":first}))
					quit()
					return
			else:
				game.step(.1)
				for event in game.events:
					if event.kind=="shot" and event.type=="repeater":
						volleys+=1
						if first.is_empty():first=[wave,tick]
			game.events.clear()
	push_error("Reference order did not reach the expected window")
	quit(1)
