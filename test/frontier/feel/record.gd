extends SceneTree
## Solo the effects through the normal Godot master bus at the default
## effects setting. Record three calls for each region on a common clock.
## godot --headless -s test/frontier/feel/record.gd -- /absolute/path.wav
const Bank = preload("res://test/frontier/feel/chimes.gd")
const SPAN := 4.2
const MARKS := [.10,1.62,2.59]

func _initialize():call_deferred("run")

func run():
	var args := OS.get_cmdline_user_args()
	if args.size()!=1 or not args[0].ends_with(".wav"):
		push_error("Supply a WAV destination after --")
		quit(1)
		return
	var banks:Array[Bank]=[]
	for name_ in ["water","fuel","oil"]:
		var bank:=Bank.new(name_)
		root.add_child(bank)
		bank.set_levels(0,85)
		banks.append(bank)
	var recorder:=AudioEffectCapture.new()
	var hz:=int(AudioServer.get_mix_rate())
	var frames:=roundi(hz*SPAN*banks.size())
	recorder.buffer_length=SPAN*banks.size()+2.
	var index:=AudioServer.get_bus_effect_count(0)
	AudioServer.add_bus_effect(0,recorder)
	var cue:=0
	var deadline:=Time.get_ticks_msec()+60000
	while recorder.get_frames_available()<frames and Time.get_ticks_msec()<deadline:
		var t:=recorder.get_frames_available()/float(hz)
		if cue<9 and t>=floori(cue/3.)*SPAN+MARKS[cue%3]:
			var bank:=banks[floori(cue/3.)]
			match cue%3:
				0:bank.play("start")
				1:bank.event({"kind":"leak","value":3,"lost":3})
				2:bank.play("clear")
			cue+=1
		await process_frame
	AudioServer.remove_bus_effect(0,index)
	if cue!=9 or recorder.get_frames_available()<frames or recorder.get_discarded_frames():
		push_error("Incomplete dispatch recording")
		quit(1)
		return
	var data:=recorder.get_buffer(frames)
	var bytes:=PackedByteArray()
	bytes.resize(frames*4)
	var peak:=0.
	for i in frames:
		peak=maxf(peak,maxf(absf(data[i].x),absf(data[i].y)))
		bytes.encode_s16(4*i,roundi(data[i].x*32767.))
		bytes.encode_s16(4*i+2,roundi(data[i].y*32767.))
	if peak>.999 or peak<.03:
		push_error("Silent or clipped recording")
		quit(1)
		return
	var reel:=AudioStreamWAV.new()
	reel.format=AudioStreamWAV.FORMAT_16_BITS
	reel.mix_rate=hz
	reel.stereo=true
	reel.data=bytes
	print("Local calls   %.2f dBFS   %d frames   %d Hz"%[linear_to_db(peak),frames,hz])
	quit(reel.save_to_wav(args[0]))
