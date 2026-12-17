extends RefCounted
## Shared language for dispatch cards and the brief in-shift guide.
## Training and workshop fittings can alter the issue prices and timings.
const Rules=preload("res://src/spells.gd")
const FIRST:={
	"s:spill":"Flood the road to slow a queue, cut a tow or stop a ram.",
	"s:charge":"Aim ahead of a queue to catch it in the blast.",
	"s:blockade":"Drop a scrap chassis to hold a queue under fire."
}
const CARDS:={
	"s:spill":[Rules.NAMES[0],"The pump crew floods the road to slow traffic, free a tow or interrupt a ram.",
		"A heavy about to break through, or a Picker towing a valuable wreck.",
		"Click where cabs are queuing. During a ram countdown, the Spillway targets the ram directly."],
	"s:charge":[Rules.NAMES[1],"Quarry hands throw a charge onto the road. A short fuse gives moving cabs time to reach the blast.",
		"Trucks bunched at a bend or crossing.",
		"Aim a little ahead of moving traffic. Wait for the next queue if only one bike is coming."],
	"s:blockade":[Rules.NAMES[2],"A recovery crew drags a chassis across one lane. Traffic stops until the frame breaks or the crew pulls it clear.",
		"Fast traffic about to leave your strongest firing position.",
		"Block the far end of a bend so the queue forms inside your crews’ range."]
}
const SHORT:=["Slow traffic or cut a tow","Blast a queue","Hold one lane"]

static func actions(g,bindings:Dictionary={})->String:
	var items:=PackedStringArray()
	for i in g.spell_count:
		var key:=preload("res://src/access/bindings.gd").caption(bindings,Rules.IDS[i])
		if i==0 and g.restriction=="dry_shift":
			items.append(key+"   Spillway off")
			continue
		items.append("%s   %s   %d scrap"%[key,Rules.NAMES[i],g.spell_cost(Rules.IDS[i])])
	return "      ·      ".join(items)
