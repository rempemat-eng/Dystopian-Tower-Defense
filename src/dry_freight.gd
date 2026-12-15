extends RefCounted
## Extra traffic issued by the linked route. Keep the local final machine
## on its own letter and preserve unlinked contracts and older saves.
const Queue=preload("res://src/grade_traffic.gd")
const BREAKER:={"name":"Breaker","type":"breaker","trial":"breaker","length":1.59,
	"hp":84,"speed":3.2,"reward":2,"damage":2,"compression":0.,"passing":false,
	"hint":"Shoves after 1 s in a queue. Wash the buffer first."}
const CHIEF:={"type":"chief","name":"Road boss","trial":"chief","speed":3.45,"length":1.8,
	"hp":128,"damage":4,"reward":4,"flag":0.,"flag_used":false,
	"hint":"Flags an escort past a jam. Wash the car during the signal."}
const DRAW:={"type":"boss","machine":"draw","name":"Last Draw","trial":"train","speed":2.05,"length":2.42,
	"hp":340,"damage":20,"reward":50,"hint":"Cut 8 from the raid per trailer. The cab takes 4."}

static func apply(g):
	if g.map.id not in ["limekiln","canal","mill","salt","coast","dock","thaw"]:return
	g.convoy.z=BREAKER.duplicate()
	if g.map.id in ["salt","coast","dock","thaw"]:g.convoy.o=CHIEF.duplicate()
	if g.map.id=="dock":g.convoy.D=DRAW.duplicate()
