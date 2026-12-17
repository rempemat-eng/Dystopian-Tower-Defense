extends RefCounted
## 30 fps High by default. On CPU-only hosts record the two halves in
## parallel at Medium, keeping the full clock, audio and simulation.
var fps:=30
var quality:=2
var first:=0
var until:int
var front:=false

func _init(seconds:int):
	var args:=OS.get_cmdline_user_args()
	front="front" in args
	if front or "back" in args:
		fps=15
		quality=1
	until=seconds*fps
	if front:until=until/2
	elif "back" in args:first=until/2

func lens(rigs:SubViewport,frame:int):
	# Do not draw duplicate 3D frames on the second worker. The driver
	# and mixer still run from frame zero. Warm up before the join.
	if not first:return
	var mode:=SubViewport.UPDATE_DISABLED if frame<first-3 else SubViewport.UPDATE_WHEN_VISIBLE
	if rigs.render_target_update_mode!=mode:rigs.render_target_update_mode=mode
