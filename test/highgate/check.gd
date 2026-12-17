extends RefCounted
const Audit=preload("res://audit.gd")
func test(tree:SceneTree):
	var bad:=[]
	if ResourceLoader.exists("res://src/regional/ferry/register.gd"):
		bad.append("Detached code in control")
	for prefix in ["res://","res://trial/"]:
		var sampler=load(prefix+"sampler.gd")
		if not sampler or not sampler.can_instantiate():bad.append("Sampler "+prefix)
		var book=load(prefix+"src/regional/line/book.gd")
		if not book or book.IDS!=Audit.LIVE:bad.append("Ledger "+prefix)
		for team in ["pass","coast","inland","quay"]:
			var pilot=load(prefix+"test/frontier/line/"+team+"_pilot.gd")
			if not pilot or not pilot.can_instantiate():bad.append("Pilot "+team)
	var gate=load("res://trial/test/season/gate.gd")
	for key in Audit.STUDY:
		for script in ["register","scenery","play","orders"]:
			var app=gate._file(key,script)
			if not app or not app.can_instantiate():bad.append("Missing "+key+" "+script)
		var g=gate.issue(key)
		if not g or g.map.id!=key or g.waves.size()<25:bad.append("Missing waves "+key)
	var seq:=[]
	seq.resize(100)
	seq.fill(12500)
	seq[17]=56000
	var s:=Audit.statistics(seq)
	if absf(s.low-1000./56.)>.0001 or absf(s.fps-100000000./1293500.)>.0001 or s.worst!=56.:bad.append("Timing math")
	var duplicate:={"dispatch":{"wave":22,"start":45,"x":.25,"z":0.},"frame_us":seq}
	if Audit.repeats(duplicate,duplicate).is_empty():bad.append("Repeat hitches")
	var h:=Audit.audit(0)
	h.hosted=true
	if Audit.unsuitable(h).is_empty():bad.append("Hosted Mac accepted")
	var spec:=h.duplicate()
	spec.merge({"os":"macOS","architecture":"arm64","apple_gpu":true,"metal":true,"hosted":false,"virtual_display":false,"vm":"0","machine":"Mac16,6","gpu":"Apple M4 Max","display":"macOS","screen":[3456,2234],"release":true,"engine":"4.7.2-stable (official)","renderer":"gl_compatibility","driver":"opengl3"},true)
	if not Audit.unsuitable(spec).is_empty():bad.append("Physical Mac check")
	var raw:=[]
	raw.resize(4800)
	raw.fill(12500)
	var data:=Audit.statistics(raw)
	data.merge({"in_focus":true,"valid":true,"settings_ok":true,"drawn":4800,"peak":22,"posts":8,"render":{"calls":701,"sun_count":1,"atlas":4096},"simulation_s":60.,"wave":22,"point":45})
	var packet:={"frame_us":raw,"dispatch":{"wave":22,"start":45,"x":.25,"z":0.,"seconds":60.,"mean_actors":12.},"stop":"ferry","pass":2,"mode":"full","watch":data,"revision":spec.revision,
		"host":{"greybox":true,"gpu":spec.gpu,"renderer":spec.renderer,"driver":spec.driver,"godot":spec.engine,"arch":spec.architecture,"release":true,
		"screen":spec.screen,"screen_index":spec.screen_index,"inside":true,"window":[3456,2168],"world":[3456,2168],"goal":[3456,2168],"vsync":0,"cap":0,"auto":false,"preset":2,"shadows":true,"msaa":Viewport.MSAA_4X,"pitch":35.,"zoom":1.65,"audio":"CoreAudio","focus":true,"waves":26}}
	var faults:=Audit.check(JSON.parse_string(JSON.stringify(packet)),"ferry",2,spec)
	if faults:bad.append("Valid synthetic sample rejected "+str(faults))
	packet.host.world=[3456,1944]
	if Audit.check(packet,"ferry",2,spec).is_empty():bad.append("Letterbox accepted")
	packet.host.world=[3456,2168]
	packet.frame_us.pop_back()
	if Audit.check(packet,"ferry",2,spec).is_empty():bad.append("Mismatched samples")
	if bad:
		for fault in bad:push_error(fault)
		tree.quit(2)
		return
	print("12 launch paths, private map IDs, raw timing and repeat-hitch guards loaded. No hardware verdict.")
	tree.quit()
