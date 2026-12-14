extends RefCounted
## Slot order is a dispatch decision. Atlas cells, discoveries and save keys
## always use the catalogue id, never the position printed on the keycap.
const Cards=preload("res://src/crew_cards.gd")
const ISSUED:=[5,7,9,10]
const SLOTS:=[5,5,6,6]
const DEFAULTS:=[
	["repeater","comb","mortar","winch","sight"],
	["repeater","pitch","mortar","winch","flak"],
	["repeater","comb","mortar","winch","flak","sight"],
	["repeater","standpipe","mortar","winch","flak","rack"]
]
const JOBS:=["Direct","Road strip","Blast","Recover","Focus","Burn","Air","Barrage","Spotter","Wash"]
const SOURCE:=["Pass","Pass","Pass","Pass","Pass","Cut","Cut","Salt","Salt","Works"]

static func defaults(stop:int)->Array:
	return DEFAULTS[stop].duplicate()

static func available(stop:int,portable:=false)->Array:
	return Cards.TYPES.keys().slice(0,10 if portable else ISSUED[stop])

static func valid(stop:int,keys:Variant,portable:=false)->bool:
	if not keys is Array or stop<0 or stop>=SLOTS.size() or keys.size()!=SLOTS[stop]:return false
	var seen:={}
	var pool:=available(stop,portable)
	for key in keys:
		if not key is String or key not in pool or seen.has(key):return false
		seen[key]=true
	return true

static func relief(keys:Array)->bool:
	return "flak" in keys or "repeater" in keys
