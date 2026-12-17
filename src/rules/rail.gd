extends "res://src/rules/traffic.gd"
## Northbound freight. Road and shoulder share each gate. The three
## barriers fall in train order, never all at once. Distances are measured
## along the road, so a wreck on an adjacent rung cannot stop this train.
const HEADWAY:=1140
const FIRST:=240
const STRIDE:=105
const CLOSED:=300
const LINE:=2.75
const GATE_OFFSET:=1.31
# The lane closes on red. Raise the retractable arm only after the last
# committed trailer has left the slot, even if an interlock holds the train.
var occupied:=0
var centers:Array[float]=[]
var rail_tick:=0
var down:=0
var hold:=0
var retreat:=false

func compile_approaches(map, _data:Dictionary)->void:
	for sample in map.equipment.crossings:
		centers.append(map.distances[sample])
	# Trigger the boss warning on the actual exit apron of crossing one.
	map.equipment.drought_line=centers[2]+2.

func reset()->void:
	occupied=0
	rail_tick=0
	hold=0
	retreat=false
	down=0

func until(i:int)->int:
	return FIRST+i*STRIDE-rail_tick

func freight_alarm()->int:
	var left:=until(0)
	if down:return -1
	if retreat:return 0
	return ceili(left/60.) if left>0 and left<=180 else 0

# A committed vehicle has priority over the locomotive. Hold the consist
# and all three signal clocks if the cab would otherwise enter an occupied
# crossing. The exit remains open and no new ground traffic can enter.
const APPROACH:=111
const DECK_MARGIN:=1.95

func blocked(g,i:int)->bool:
	for e in g.enemies:
		if e.type=="kite":continue
		var offset:float=e.distance-centers[i]
		if offset>-LINE and offset<2.35+(TRAILER if e.tow>=0 else 0.):
			return true
	# The yard gang clears the loose deck just before a train commits.
	# Never intercept a tow or pay the full tool bonus for an automatic lift.
	for w in g.wrecks.duplicate():
		if absf(w.distance-centers[i])>DECK_MARGIN:continue
		if w.owner>=0 or w.hooked or not g.collect(w.id,false):return true
		g.events.back().deck=i
	return false

func shares_road(_map,e:Dictionary,w:Dictionary)->bool:
	if not down:return true
	for i in 3:
		if down&(1<<i) and e.distance<=centers[i]-LINE and w.distance>centers[i]-LINE:
			return false
	return true

func tick(g)->void:
	_step_clock(g)
	occupied=0
	if not down:return
	for i in 3:
		if not down&(1<<i):continue
		var arm:=centers[i]-GATE_OFFSET
		for e in g.enemies:
			if e.type!="kite" and absf(e.distance-arm)<e.length*.5+.095:
				occupied|=1<<i
				break
		if occupied&(1<<i):continue
		for w in g.wrecks:
			if absf(w.distance-arm)<1.09:
				occupied|=1<<i
				break

func _step_clock(g)->void:
	# A solid queue can bridge two closed crossings. Back the shunter
	# out instead of waiting for a driver who is waiting for the train.
	# If the southern exit had already opened, reclose it first and
	# wait for committed traffic to clear the return path.
	if retreat:
		if rail_tick>FIRST+STRIDE+APPROACH and blocked(g,0):return
		rail_tick-=1
		if rail_tick<=FIRST+APPROACH:down=0
		if rail_tick<=0:reset()
		return
	if down:
		for i in 3:
			if until(i)==-APPROACH and blocked(g,i):
				hold+=1
				if hold>=CLOSED:
					retreat=true
					down=(1<<(i+1))-1
				return
	hold=0
	rail_tick=(rail_tick+1)%HEADWAY
	down=0
	for i in 3:
		var wait:=until(i)
		if wait<=0 and wait>-CLOSED:down|=1<<i

func barrier(g,e:Dictionary,next:float)->float:
	if not down or e.type=="kite":return next
	for i in 3:
		if down&(1<<i):
			var stop:=centers[i]-LINE
			if e.distance<=stop and next>stop:
				g._jam(e)
				return stop
	return next


func reverse_limit(_map,distance:float)->float:
	var limit:=-INF
	for center in centers:
		if distance>center-LINE:limit=maxf(limit,center+2.35)
	return limit
