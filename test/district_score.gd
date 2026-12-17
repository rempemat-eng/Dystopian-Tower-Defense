extends SceneTree
const Audio = preload("res://src/audio.gd")
const Book = preload("res://src/regional/line/book.gd")

func _initialize():
	call_deferred("check")

func check():
	var sound:=Audio.new()
	root.add_child(sound)
	sound.mute(true)
	var used:={}
	for stop in Book.IDS:
		var key:=str(Audio.DISTRICT_SCORE.get(stop,stop))
		if not Audio.SCORES.has(key):
			printerr("No registered district for ",stop)
			quit(1)
			return
		sound.sync_music("build",false,stop)
		var score:=sound._score
		var a:AudioStreamOggVorbis=score.get_sync_stream(0)
		var b:AudioStreamOggVorbis=score.get_sync_stream(1)
		if a!=Audio.SCORES[key][0] or a==b or not (a.loop and b.loop) or absf(a.get_length()-b.get_length())>.001 or a.bpm!=b.bpm or a.beat_count!=b.beat_count:
			printerr("Arrangement error for ",stop)
			quit(1)
			return
		sound.sync_music("wave",false,stop)
		if score!=sound._score:
			printerr("Traffic reset the beat on ",stop)
			quit(1)
			return
		used[key]=true
	var failed:=int(used.size()!=7 or Book.IDS.size()!=16)
	print("SCORE ",Book.IDS.size()," shifts, ",used.size()," distinct synchronized pairs, ",failed," failed")
	sound.free()
	quit(failed)
