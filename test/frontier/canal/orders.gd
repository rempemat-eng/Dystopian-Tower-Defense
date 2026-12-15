extends RefCounted
## Greedy building plans. Each 2-item purchase either hires [key, plot index]
## or refits [one-based post ID, branch], using real prices and valid sites.
const Layout=preload("res://test/frontier/canal/definition.gd")
const TITLE:=["Bollards","Empty return","East watch","Yard shift","Tail race"]
const FIRST:=[["gang",1],["repeater",6]]
const STEPS:=[
	[[1,0],[2,0],[1,0],[2,0],[3,1],[3,1],["mortar",2],[4,0],[4,0],["sight",9],[5,0],[5,0],["winch",7],[6,0],[6,0]],
	[[2,1],[1,0],[1,0],[3,1],[3,1],[2,1],["rack",3],[4,0],[4,0],["sight",7],[5,0],[5,0],["winch",2],[6,0],[6,0]],
	[[3,1],[2,1],[3,1],["sight",9],[4,0],[4,0],[1,0],[1,0],[2,1],["mortar",7],[5,0],[5,0],["rack",8],[6,0],[6,0]],
	[[1,1],[2,0],[1,1],["sight",3],[4,1],[4,1],[2,0],[3,1],[3,1],["winch",9],[5,1],[5,1],["rack",10],[6,1],[6,1]],
	[[2,1],[3,1],[3,1],["sight",11],[4,0],[4,0],["mortar",10],[5,0],[5,0],["rack",9],[6,1],[6,1],[2,1],[1,1],[1,1]]]
const EXTRA:=[["repeater",11],[7,1],[7,1],["sight",5],[8,0],[8,0],["sight",4],[9,0],[9,0]]
var active:=true
var queue:Array

func _init(order:=0,working:=true):
	queue=FIRST+STEPS[order]+EXTRA
	if order==4:
		queue[1]=["repeater",8]
		queue[FIRST.size()+STEPS[order].size()]=["repeater",7]
	active=working

func buy(g)->void:
	if active:g.clear_yard()
	while queue:
		var a:Array=queue.front()
		if a[0] is String:
			if not g.build(Layout.PLOTS[a[1]],a[0]):return
		else:
			if not g.upgrade(a[0],a[1]):return
		queue.pop_front()

func act(g)->void:
	if not active:return
	if g.rules.prize(g):g.rules.wind(g)
	for w in g.wrecks.duplicate():g.collect(w.id)
	if g.charged and not g.challenge:
		for e in g.enemies:
			if e.type=="boss" and e.warning>0.:
				g.use_spill(Vector2(e.x,e.z))
				break
