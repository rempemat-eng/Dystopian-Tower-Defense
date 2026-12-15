extends RefCounted
## Slot order is a dispatch decision. Atlas cells, discoveries and save keys
## always use the catalogue id, never the position printed on the keycap.
const Cards=preload("res://src/crew_cards.gd")
# Catalogue index and commissioning order are independent. Moving a crew
# earlier must never change a saved key, portrait slot, or transfer clearance.
const ISSUE_STOP:=[0,0,0,0,0,1,0,2,2,3]
const SHORT_NAMES:=["Pass","Cut","Salt","Works"]
const SLOTS:=[5,5,6,6]
const DEFAULTS:=[
	["repeater","comb","mortar","winch","sight"],
	["repeater","pitch","mortar","winch","flak"],
	["repeater","comb","mortar","winch","flak","sight"],
	["repeater","standpipe","mortar","winch","flak","rack"]
]
const JOBS:=["Road + air","Slow a lane","Hit jams","Reel wrecks","Hunt trucks","Burn jams","Gliders only","Strip armor","Spot targets","Push back"]

static func source(index:int)->String:
	return SHORT_NAMES[ISSUE_STOP[index]]

static func defaults(stop:int)->Array:
	return DEFAULTS[stop].duplicate()

static func available(stop:int,portable:=false)->Array:
	var keys:=Cards.TYPES.keys()
	if portable:return keys
	var local:=[]
	for i in keys.size():
		if ISSUE_STOP[i]<=stop:local.append(keys[i])
	return local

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
