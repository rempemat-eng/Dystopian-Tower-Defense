extends RefCounted
## The saved preset is a ceiling. Adaptive reductions last for this session.
## Clicking a preset retries it. A new process starts at the saved ceiling.
# 1280×720 is the input and layout coordinate system. Letterboxing belongs
# to the root Window. Every visible pixel gets its own world sample.
const DESIGN := Vector2i(1280,720)
static func native_size(output:Vector2i)->Vector2i:
	if output.x<=0 or output.y<=0:return DESIGN
	var k:=minf(output.x/1280.,output.y/720.)
	return Vector2i((Vector2(DESIGN)*k).round()).max(Vector2i.ONE)

const NAMES := ["Low","Medium","High"]
const LIMIT_US := 20000
const WINDOW_US := 1000000
const WINDOWS := 3
var tier := 2
var automatic := true
var _previous := -1
var _elapsed := 0
var _frames := 0
var _slow := 0
var _stalls := 0

func configure(selected:int,enabled:bool):
	tier=clampi(selected,0,2)
	automatic=enabled
	reset_window()

func reset_window():
	_previous=-1
	_frames=0
	_elapsed=0
	_slow=0
	_stalls=0

func sample(now:int,active:bool)->bool:
	if not active or not automatic or tier==0:
		if _previous>=0:reset_window()
		return false
	var elapsed:=now-_previous
	var first:=_previous<0
	_previous=now
	if first or elapsed<=0:return false
	# A dialog or a wake from sleep can outlast an entire window.
	# Start fresh after one such gap, but keep the timestamp. Repeated
	# multi-second renders on a struggling device must still reach Low.
	if elapsed>WINDOW_US:
		_elapsed=0
		_frames=0
		_slow=0
		_stalls=_stalls+1 if elapsed<10*WINDOW_US else 0
		if _stalls<WINDOWS:return false
	else:
		_stalls=0
		_elapsed+=elapsed
		_frames+=1
		if _elapsed<WINDOW_US:return false
		_slow=_slow+1 if _elapsed>LIMIT_US*_frames else 0
		_elapsed=0
		_frames=0
		if _slow<WINDOWS:return false
	tier-=1
	reset_window()
	return true
