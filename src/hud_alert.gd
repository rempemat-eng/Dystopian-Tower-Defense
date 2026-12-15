extends RefCounted
## One clock above the road. The vehicles still carry local progress marks.
## Competing deadlines favour a boss, then the nearest hook or rebuild.
const Signals:=preload("res://src/boss_signals.gd")
const Recovery:=preload("res://src/rules/recovery.gd")
const WARNINGS:={
	"spill":"SPILL ON BOSS    /    +%d PLATES",
	"ram":"TOLL COLLECTOR    /    "+Signals.WARNINGS.ram,
	"rake":Signals.NAMES.rake+"    /    "+Signals.WARNINGS.rake,
	"jack":Signals.NAMES.jack+"    /    "+Signals.WARNINGS.jack,
	"tug":Signals.NAMES.tug+"    /    "+Signals.WARNINGS.tug,
	"flag":"ROAD BOSS    /    STOP THE PASS",
	"buffer":"BREAKER    /    SOAK BEFORE SHOVE",
	"hook":"PICKER    /    COLLECT BEFORE TOW",
	"weld":"FLATBED    /    REBUILD IN",
}
var cue:=""
var left:=0
var bank:=-1

func read(g):
	cue=""
	left=0
	bank=-1
	var first:=INF
	if g.phase=="wave":
		for e in g.enemies:
			if e.type=="boss" and e.warning>0.:
				var signal_id:=Signals.warning(g,e)
				if signal_id!="miss":
					cue=signal_id
					left=ceili(10.*e.warning)
					return
			if e.get("flag",0.)>0. and e.flag<first:
				first=e.flag
				cue="flag"
			elif e.get("compression",0.)>0. and 1.-e.compression<first:
				first=1.-e.compression
				cue="buffer"
			if e.hook>=0:
				var t:float=e.get("hook_seconds",g.hook_seconds)-e.hook_time
				if t<first:
					first=t
					cue="hook"
			elif e.get("working",false) and Recovery.SECONDS-e.repair<first:
				first=Recovery.SECONDS-e.repair
				cue="weld"
		if cue:
			left=maxi(1,ceili(10.*first))
			return
		if g.has_method("is_field_trial") and g.tractor:
			cue="train"
			left=g.tractor.tanks
			return
		if g.map.traffic.has_method("freight_alarm"):
			left=g.map.traffic.freight_alarm()
			if left:cue="freight"
	if g.rules.has_method("pump"):_tide(g.rules)

func _tide(sea):
	if sea.surge:
		cue="surge"
		left=ceili(sea.surge/60.)
		return
	var next:=99999
	for i in 3:
		var delay:int=sea.wait(i)
		var cycle:int=sea.INTERVAL*3
		# The pump can leave an already-flooded shoulder dry. If the
		# scheduled flood falls inside pump time it resumes at expiry.
		if sea.pumped==i and sea.left>0:
			var since:=posmod(cycle-delay,cycle)
			if sea.left>delay or since+sea.left<sea.LENGTH:delay=sea.left
		if not delay:continue
		if delay<next:
			next=delay
			bank=i
	cue="tide"
	left=ceili(next/60.)

func text(g)->String:
	match cue:
		"":return ""
		"train":return ["LAST DRAW    /    CAB ONLY    /    −4 WATER","LAST DRAW    /    ONE TANK    /    −12 WATER","LAST DRAW    /    TWO TANKS    /    −20 WATER"][left]
		"freight":return "ORE TRAIN    /    GATES IN %d s"%left if left>0 else "ORE TRAIN    /    GATES DOWN"
		"tide":
			var pattern:="BANK %d    /    FLOODS %d s AFTER START" if g.phase=="build" else "BANK %d    /    FLOODS IN %d s"
			return pattern%[bank+1,left]
		"surge":return "SURGE    /    %d s LEFT"%left
	var words:String=WARNINGS[cue]
	if cue=="spill":
		if not g.charged or g.water<=g.spill_cost():words="BOSS    /    +%d PLATES IN"
		words=words%g.DROUGHT_PLATES
	return "%s    %.1f s"%[words,left*.1]
