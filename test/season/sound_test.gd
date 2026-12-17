extends SceneTree
const Plant=preload("res://test/season/site_sound.gd")
const Audio=preload("res://src/regional/feel/chimes.gd")
var faults:=0
func check(v:bool,what:String):
	if not v:
		push_error(what)
		faults+=1

func _initialize():
	call_deferred("exercise")

func exercise():
	var a:=Audio.new("water")
	root.add_child(a)
	var calls:=0
	for key in ["siphon","draw","registry","ferry"]:
		var sensor:=Plant.new()
		var state:=a._rng.state
		sensor.fit(a,key)
		check(state==a._rng.state,"Action sounds changed random stream")
		var job={"map":{"id":key},"phase":"wave","wave":1,"enemies":[],"towers":[],"rules":{}}
		match key:
			"siphon":job.rules.open=0.
			"draw":job.enemies=[{"type":"shutter","id":1,"screen":0.}]
			"registry":job.rules=preload("res://src/regional/registry/wind.gd").new()
			"ferry":job.rules.lifted=0
		check(sensor.cues(job,1.).is_empty(),key+" seek")
		match key:
			"siphon":job.rules.open=3.8
			"draw":job.enemies[0].screen=.68
			"registry":job.rules.clock=9.3
			"ferry":job.rules.lifted=1
		var fired:=sensor.cues(job,1.1)
		check(fired.size()==1,key+" missing cue")
		for cue in fired:
			check(a._clips.has(cue) and a._clips[cue].get_length()>.10,key+" empty cue")
			a.play(cue)
			calls+=1
		check(sensor.cues(job,1.1).is_empty() and sensor.cues(job,1.2).is_empty(),key+" repeated on hold")
		check(sensor.cues(job,20.).is_empty(),key+" stray seek cue")
		job.phase="build"
		check(sensor.cues(job,20.2).is_empty(),key+" release in briefing")
	a.mute(true)
	a.queue_free()
	await process_frame
	await process_frame
	print("District mechanisms ",calls," tested, failures ",faults)
	quit(int(faults>0))
