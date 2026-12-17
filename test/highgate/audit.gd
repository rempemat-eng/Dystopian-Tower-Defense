extends RefCounted
## Refuse a lower resolution, editor, VM or clipped traffic window.
const LIVE:=["deadwater","limekiln","salt","coast","canal","mill","dock","thaw"]
const STUDY:=["siphon","draw","registry","ferry"]
const TITLES:=["Deadwater Pass","Limekiln Cut","Salt Exchange","Low Tide Works","Ropewalk","Rag mill","Dry Dock 12","The thaw line","The long siphon","First draw","Wind registry","Chain ferry"]
const FULL:=Vector2i(3456,2168)
const FILE:="High Gate.txt"

static func title(site:String)->String:
	return TITLES[(LIVE+STUDY).find(site)]

static func _exec(command:String,args:PackedStringArray)->String:
	var lines:=[]
	return "\n".join(lines).strip_edges() if OS.execute(command,args,lines)==0 else ""

static func matches(subject:String,pattern:String)->bool:
	var test:=RegEx.new()
	return test.compile(pattern)==OK and test.search(subject)!=null

static func audit(screen:int)->Dictionary:
	var size:=DisplayServer.screen_get_size(screen)
	var tools:=OS.get_name()=="macOS"
	var hardware:=_exec("/usr/sbin/system_profiler",["SPDisplaysDataType"]).to_lower() if tools else ""
	var gpu:=RenderingServer.get_video_adapter_name()
	var proof:={
		"os":OS.get_name(),"system":OS.get_version(),"architecture":Engine.get_architecture_name(),
		"processor":OS.get_processor_name(),"gpu":gpu,
		"renderer":RenderingServer.get_current_rendering_method(),"driver":RenderingServer.get_current_rendering_driver_name(),
		"display":DisplayServer.get_name(),"screen":[size.x,size.y],"screen_index":screen,
		"revision":ProjectSettings.get_setting("application/gate/revision"),
		"release":OS.has_feature("release") and not OS.is_debug_build(),"engine":Engine.get_version_info().string,
		"hosted":OS.has_environment("GITHUB_ACTIONS") or OS.has_environment("CI") or OS.has_environment("SSH_CONNECTION"),
		"machine":_exec("/usr/sbin/sysctl",["-n","hw.model"]) if tools else "",
		"vm":_exec("/usr/sbin/sysctl",["-n","kern.hv_vmm_present"]) if tools else "",
		"apple_gpu":matches(hardware,"apple m[0-9]"),
		"metal":matches(hardware,"metal[^\n]*(supported|metal [0-9]|family)"),
		"virtual_display":matches(hardware,"virtual display|airplay|dummy|sidecar|mirror: on|displaylink"),
	}
	return proof

static func native(size:Array)->bool:
	# Numbers decoded from JSON are floats. Compare dimensions individually.
	return size.size()==2 and size[0]==FULL.x and size[1]==FULL.y

static func unsuitable(host:Dictionary)->Array:
	var why:=[]
	if host.os!="macOS" or host.architecture not in ["arm64","arm64e"] or not host.apple_gpu or not host.metal:
		why.append("Requires physical Apple Silicon and hardware Metal support.")
	if host.hosted or host.virtual_display or host.vm not in ["0",""] or not matches(host.machine,"^(Mac|MacBook(Pro|Air)?|Macmini|iMac(Pro)?|MacPro)[0-9]+,[0-9]+$"):
		why.append("Virtual, hosted or unverified computer or display.")
	var gpu:String=host.gpu.to_lower()
	if not matches(gpu,"apple m[0-9]") or matches(gpu,"llvmpipe|virtual|software|swiftshader|parallels|virgl|vmware|softpipe"):
		why.append("Missing or non-hardware GPU.")
	if host.display=="headless" or host.screen.size()!=2 or host.screen[0]<FULL.x or host.screen[1]<FULL.y:
		why.append("The reference display must expose at least 3456 × 2168 physical pixels.")
	if not host.release or not matches(str(host.engine),"^4[.]7[.]2[.-]stable"):
		why.append("Use the release app built with Godot 4.7.2.")
	if host.renderer!="gl_compatibility" or host.driver!="opengl3":
		why.append("The renderer differs from the shipping Compatibility settings.")
	return why

static func read_file(path:String)->Dictionary:
	if not FileAccess.file_exists(path):return {}
	var data=JSON.parse_string(FileAccess.get_file_as_string(path))
	return data if data is Dictionary else {}

static func save(path:String,text:String)->bool:
	var f:=FileAccess.open(path,FileAccess.WRITE)
	if not f:return false
	f.store_string(text)
	var ok:=f.get_error()==OK
	f.close()
	return ok

static func statistics(us:Array)->Dictionary:
	if us.is_empty():return {}
	var total:=0
	var hitches:=[]
	var late:=false
	for item in us:
		if not (item is int or item is float) or item<=0:return {}
		if item>33333 and not late:hitches.append(roundi(total*.001))
		late=item>33333
		total+=int(item)
	var sorted:=us.duplicate()
	sorted.sort()
	var count:=ceili(us.size()/100.)
	var tail:=0
	for i in count:tail+=int(sorted[-1-i])
	return {"frames":us.size(),"fps":1e6*us.size()/total,"low":1e6*count/tail,"seconds":total*.000001,
		"average":total*.001/us.size(),"p99":sorted[ceili(us.size()*.99)-1]*.001,"worst":sorted[-1]*.001,"hitches":hitches}

static func check(row:Dictionary,key:String,lap:int,host:Dictionary)->Array:
	if row.has("blocked"):return [row.blocked.reason]
	if not row.has_all(["host","watch","dispatch","frame_us","revision","stop","pass","mode"]):return ["Incomplete launch or no sample."]
	var why:=[]
	var snap:Dictionary=row.host
	var meter:Dictionary=row.watch
	if row.stop!=key or row["pass"]!=lap or row.revision!=host.revision or snap.greybox!=(key in STUDY):
		why.append("Requested stop or build did not match.")
	if snap.gpu!=host.gpu or snap.renderer!=host.renderer or snap.driver!=host.driver or snap.godot!=host.engine or snap.arch!=host.architecture or not snap.release:
		why.append("Renderer, engine or device changed.")
	if row.mode!="full" or not snap.inside or snap.screen_index!=host.screen_index or snap.screen[0]!=host.screen[0] or snap.screen[1]!=host.screen[1] or not native(snap.goal) or not native(snap.window) or not native(snap.world):
		why.append("Short or non-native sample.")
	if snap.vsync or snap.cap or snap.auto or snap.preset!=2 or not snap.shadows or snap.msaa!=Viewport.MSAA_4X or not is_equal_approx(snap.pitch,35.) or not is_equal_approx(snap.zoom,1.65):
		why.append("The run must be uncapped High with shadows, 4× MSAA and 35° Play.")
	if not snap.focus or not meter.in_focus or snap.audio=="Dummy":why.append("The app lost focus or ran silently.")
	if not meter.valid or not meter.settings_ok or meter.drawn<meter.frames-1 or meter.peak<=0 or meter.posts<=0 or meter.render.calls<=0 or meter.render.sun_count<1 or meter.render.atlas!=4096:
		why.append("Draw count, scene, shadow map or timing checks failed.")
	if not row.dispatch.has_all(["wave","start","x","z","seconds","mean_actors"]) or row.dispatch.seconds!=60 or row.dispatch.wave!=meter.wave or row.dispatch.start!=meter.point or meter.wave<=floori(2.*snap.waves/3.) or absf(meter.simulation_s-60.)>.25:
		why.append("Missing late traffic or incomplete minute.")
	var s:=statistics(row.frame_us)
	if s.is_empty() or s.frames!=meter.frames or s.seconds<60. or absf(s.seconds-meter.seconds)>.001 or absf(s.fps-meter.fps)>.001 or absf(s.low-meter.low)>.001 or absf(s.worst-meter.worst)>.001 or absf(s.average-meter.average)>.001 or absf(s.p99-meter.p99)>.001:
		why.append("Raw timing and summary do not agree.")
	elif s.fps<60.:
		why.append("Mean below 60 FPS.")
	return why

static func repeats(one:Dictionary,two:Dictionary)->Array:
	if not one.has("dispatch") or not two.has("dispatch"):return []
	for k in ["wave","start","x","z"]:
		if one.dispatch.get(k)!=two.dispatch.get(k):return ["Different dispatch or camera between launches."]
	var first:=statistics(one.get("frame_us",[]))
	var second:=statistics(two.get("frame_us",[]))
	for t in first.get("hitches",[]):
		for v in second.get("hitches",[]):
			if absf(t-v)<=120.:return ["Repeated stall over 33 ms near %.2f s."%(t*.001)]
	return []

static func report(folder:String,host:Dictionary,include_controls:bool,extra:Array=[])->String:
	var sites:=LIVE+STUDY if include_controls else STUDY
	var faults:=unsuitable(host)+extra
	var lines:=PackedStringArray(["Dustline  /  Uncapped High  /  "+("12 stops" if include_controls else "4 detached stops"),
		"%s  ·  %s %s  ·  %s  ·  %s / %s"%[host.gpu if host.gpu else "No renderer",host.os,host.system,host.architecture,host.renderer,host.driver],
		"Screen %s  ·  %s  ·  %s"%[host.screen,host.engine,host.revision],
		"Target 3456 × 2168  ·  Play 165%  ·  35°  ·  High  ·  shadows  ·  4× MSAA  ·  VSync off  ·  no cap",
		"","Stop  |  Run  |  Wave  |  Start s  |  FPS  |  1% low  |  Mean ms  |  p99 ms  |  Worst ms  |  Draw calls"])
	var count:=0
	for key in sites:
		var pair:=[]
		for lap in [1,2]:
			var filename:="%s-%d.json"%[key,lap]
			var row:=read_file(folder+"/"+filename)
			if row.is_empty():continue
			pair.append(row)
			for note in check(row,key,lap,host):faults.append("%s %d — %s"%[title(key),lap,note])
			if not row.has("watch"):continue
			count+=1
			var r:Dictionary=row.watch
			lines.append("%s | %d | %d | %.1f | %.2f | %.2f | %.3f | %.3f | %.3f | %d"%[title(key),lap,r.wave,r.point*.1,r.fps,r.low,r.average,r.p99,r.worst,r.render.calls])
		if pair.size()==2:
			for note in repeats(pair[0],pair[1]):faults.append(title(key)+" — "+note)
	if count<sites.size()*2:faults.append("Finished %d of %d required samples."%[count,sites.size()*2])
	var result:="BLOCKED" if faults else ("NEEDS REVIEW" if include_controls else "CONTROLS REQUIRED")
	lines.insert(0,result)
	lines.append("")
	for issue in faults:lines.append(issue)
	if not include_controls:lines.append("Run all 12 stops to include the eight campaign controls.")
	lines.append("1% low uses the mean duration of the slowest 1% of frames, rounded up to whole frames.")
	lines.append("A release decision needs a real Mac, a foreground run and review of the slowest frames. No automatic pass.")
	var body:="\n".join(lines)+"\n"
	if not save(folder+"/"+FILE,body):return "BLOCKED — could not save result"
	return result
